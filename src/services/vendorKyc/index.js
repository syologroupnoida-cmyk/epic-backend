import { ApiError } from '../../utils/ApiError.js';
import { env } from '../../config/env.js';
import * as kycRepo from '../../repositories/vendorKyc.repository.js';
import * as catalogRepo from '../../repositories/serviceCatalog.repository.js';
import * as cityRepo from '../../repositories/city.repository.js';
import { toSlug } from '../../utils/slug.js';
import {
  sendVendorApprovedNotice,
  sendVendorRejectedNotice,
} from '../mail/index.js';
import { notifyAdminsSafely, notifySafely } from '../notification/index.js';

// Vendor-facing login page. Centralized here so all KYC outcome emails point
// to the same URL — change once when the frontend route changes.
const VENDOR_LOGIN_URL = `${env.FRONTEND_URL}/vendor/login`;

// Legacy provider fields remain in the database for migration compatibility.
const stripInternalDocFields = (documents) =>
  (documents ?? []).map(({ thirdPartyResponse, thirdPartyVerified, thirdPartyProvider, thirdPartyVerifiedAt, ...rest }) => rest);

const buildVendorKycView = (profile) => ({
  kycStatus: profile.kycStatus,
  kyc: profile.kyc ?? null,
  registration: {
    contactPersonName: `${profile.user.firstName} ${profile.user.lastName}`.trim(),
    mobileNumber: profile.user.phone,
    email: profile.user.email,
  },
  documents: stripInternalDocFields(profile.documents),
  approval: buildApprovalSummary(profile.kycStatus),
});

/**
 * Frontend-friendly summary of where the vendor stands in the approval
 * pipeline. Derived from `kycStatus` — single source of truth in the DB.
 */
const buildApprovalSummary = (kycStatus) => {
  switch (kycStatus) {
    case 'PENDING':
      return {
        status: 'KYC_NOT_SUBMITTED',
        adminApproved: false,
        canLogin: true,
        message: 'Please complete and submit your KYC to continue.',
      };
    case 'SUBMITTED':
      return {
        status: 'PENDING_ADMIN_REVIEW',
        adminApproved: false,
        canLogin: true,
        message:
          'Your application is under review. You can track the review on your dashboard.',
      };
    case 'APPROVED':
      return {
        status: 'APPROVED',
        adminApproved: true,
        canLogin: true,
        message: 'Your KYC is approved. You can use your vendor account.',
      };
    case 'REJECTED':
      return {
        status: 'REJECTED',
        adminApproved: false,
        canLogin: true,
        message:
          'Your KYC was rejected. Please review the reason, fix the issues, and resubmit.',
      };
    default:
      return {
        status: 'UNKNOWN',
        adminApproved: false,
        canLogin: false,
        message: null,
      };
  }
};

/**
 * Persist only fields not already collected during vendor registration.
 */
const mapPayloadToKyc = (payload, primaryCity) => ({
  businessName: payload.companyName,
  companyName: payload.companyName,
  contactPerson: payload.contactPerson,
  description: payload.description,
  whatsappNumber: payload.whatsappNumber,
  primaryCityId: primaryCity.id,
  // Keep the submitted display name as an audit snapshot. The relation ID is
  // the source of truth for filtering and profile creation.
  primaryOperatingCity: primaryCity.name,
  serviceCategoryIds: payload.serviceCategoryIds,
  serviceSubcategoryIds: payload.serviceSubcategoryIds,
  addressStreet: payload.businessAddress.street,
  addressLocality: payload.businessAddress.locality,
  addressCity: payload.businessAddress.city,
  addressState: payload.businessAddress.state,
  addressPincode: payload.businessAddress.pincode,
  addressCountryCode: payload.businessAddress.countryCode,
  facebookUrl: payload.socialLinks.facebook ?? null,
  instagramUrl: payload.socialLinks.instagram ?? null,
  source: payload.source,
  sourceNote: payload.sourceNote,
});

export const getMyKycStatus = async (vendorUserId) => {
  const profile = await kycRepo.findVendorProfile(vendorUserId);
  if (!profile) {
    throw ApiError.notFound('Vendor profile not found.');
  }
  return buildVendorKycView(profile);
};

const DOCUMENT_INPUTS = {
  pan: { type: 'PAN', purpose: 'kyc-pan' },
  aadhaar: { type: 'AADHAR', purpose: 'kyc-aadhaar' },
  gst: { type: 'GSTIN', purpose: 'kyc-gst' },
  cin: { type: 'CIN', purpose: 'kyc-cin' },
};

export const assertKycEditable = async (vendorUserId) => {
  const profile = await kycRepo.findVendorKycStatus(vendorUserId);
  if (!profile) throw ApiError.notFound('Vendor profile not found.');
  if (profile.kycStatus === 'APPROVED' || profile.kycStatus === 'SUBMITTED') {
    throw ApiError.forbidden('KYC is under review or already approved.');
  }
};

export const buildDocumentValidationResult = ({ type, number }) => ({
  type,
  valid: true,
  normalizedNumber: type === 'AADHAR' ? `XXXXXXXX${number.slice(-4)}` : number,
});

const mapDocumentsForSubmission = ({ vendorUserId, documents }) => {
  return Object.entries(DOCUMENT_INPUTS).flatMap(([key, config]) => {
    const document = documents[key];
    if (!document) return [];

    const expectedPrefix = `epic-wedplanner/${config.purpose}/${vendorUserId}/`;
    let parsedUrl;
    let decodedPath;
    try {
      parsedUrl = new URL(document.url);
      decodedPath = decodeURIComponent(parsedUrl.pathname);
    }
    catch { throw ApiError.badRequest(`Invalid ${key} document URL.`); }
    const validCloudinaryAsset = parsedUrl.protocol === 'https:' &&
      parsedUrl.hostname === 'res.cloudinary.com' &&
      decodedPath.startsWith(`/${env.CLOUDINARY_CLOUD_NAME}/`) &&
      document.publicId.startsWith(expectedPrefix) &&
      /^[a-zA-Z0-9_-]+$/.test(document.publicId.slice(expectedPrefix.length)) &&
      (decodedPath.endsWith('/' + document.publicId) ||
        decodedPath.replace(/\.[a-zA-Z0-9]+$/, '').endsWith('/' + document.publicId));
    if (!validCloudinaryAsset) {
      throw ApiError.badRequest(`${key} document must be uploaded by this vendor using purpose ${config.purpose}.`);
    }

    return [{
      type: config.type,
      documentNumber: config.type === 'AADHAR'
        ? `XXXXXXXX${document.number.slice(-4)}`
        : document.number,
      documentUrl: document.url,
      documentPublicId: document.publicId,
    }];
  });
};

export const saveDocument = async (vendorUserId, key, input) => {
  const [document] = mapDocumentsForSubmission({ vendorUserId, documents: { [key]: input } });
  const saved = await kycRepo.saveDocument(vendorUserId, document);
  return { ...saved, isSaved: true };
};

export const submitMyKyc = async ({ vendorUserId, payload }) => {
  const profile = await kycRepo.findVendorProfile(vendorUserId);
  if (!profile) {
    throw ApiError.notFound('Vendor profile not found.');
  }
  if (profile.kycStatus === 'APPROVED') {
    throw ApiError.forbidden(
      'Your KYC is already approved. Contact support to update business details.',
    );
  }
  if (profile.kycStatus === 'SUBMITTED') {
    throw ApiError.forbidden(
      'A KYC submission is already under review. Please wait for admin response.',
    );
  }

  const [{ categories, subcategories }, primaryCity] = await Promise.all([
    catalogRepo.findCatalogSelections(payload),
    cityRepo.findActiveCityById(payload.primaryCityId),
  ]);
  if (!primaryCity) {
    throw ApiError.badRequest('Select an active primary city.');
  }
  const foundCategoryIds = new Set(categories.map(({ id }) => id));
  const foundSubcategoryIds = new Set(subcategories.map(({ id }) => id));
  const invalidServiceCategoryIds = payload.serviceCategoryIds.filter((id) => !foundCategoryIds.has(id));
  const invalidServiceSubcategoryIds = payload.serviceSubcategoryIds.filter((id) => !foundSubcategoryIds.has(id));
  const mismatchedServiceSubcategoryIds = subcategories
    .filter(({ serviceCategoryId }) => !foundCategoryIds.has(serviceCategoryId))
    .map(({ id }) => id);

  if (invalidServiceCategoryIds.length || invalidServiceSubcategoryIds.length || mismatchedServiceSubcategoryIds.length) {
    throw ApiError.badRequest(
      'Select valid service categories and subcategories. Every subcategory must belong to a selected category.',
      { invalidServiceCategoryIds, invalidServiceSubcategoryIds, mismatchedServiceSubcategoryIds },
    );
  }

  const kycFields = mapPayloadToKyc(payload, primaryCity);
  const documents = payload.documents && mapDocumentsForSubmission({ vendorUserId, documents: payload.documents });
  const { kyc, profile: updatedProfile } = await kycRepo.upsertKycAndMarkSubmitted({
    vendorUserId,
    kyc: kycFields,
    documents,
  });

  await notifyAdminsSafely({
    type: 'KYC_SUBMITTED',
    title: 'New vendor KYC submitted',
    message: `${payload.companyName} submitted KYC for review.`,
    actionUrl: `/admin/vendors/${vendorUserId}/kyc`,
    metadata: { vendorUserId },
  });

  return {
    kycStatus: updatedProfile.kycStatus,
    kyc,
    approval: buildApprovalSummary(updatedProfile.kycStatus),
  };
};

export const listKycForAdmin = async (query) => {
  const { items, total } = await kycRepo.listKycSubmissions(query);
  // Expose only the document fields used by manual review.
  const cleanItems = items.map((item) => ({
    ...item,
    documents: stripInternalDocFields(item.documents),
  }));
  return { items: cleanItems, total };
};

export const getKycForAdmin = async (vendorUserId) => {
  const profile = await kycRepo.findVendorProfile(vendorUserId);
  if (!profile) throw ApiError.notFound('Vendor KYC submission not found.');

  return {
    ...profile,
    documents: stripInternalDocFields(profile.documents),
  };
};

// Only a submitted application can be approved after manual document review.
const APPROVABLE_KYC_STATES = ['SUBMITTED'];

export const approveVendorKyc = async ({ vendorUserId, adminId }) => {
  const profile = await kycRepo.findVendorProfile(vendorUserId);
  if (!profile) {
    throw ApiError.notFound('Vendor profile not found.');
  }
  if (!APPROVABLE_KYC_STATES.includes(profile.kycStatus)) {
    throw ApiError.badRequest(
      `Cannot approve KYC from status ${profile.kycStatus}. ` +
        `Vendor must be in one of: ${APPROVABLE_KYC_STATES.join(', ')}.`,
    );
  }
  const pan = profile.documents.find((doc) => doc.type === 'PAN');
  const aadhaar = profile.documents.find((doc) => doc.type === 'AADHAR');
  if (!profile.kyc || !pan?.documentNumber || !pan?.documentUrl ||
      !aadhaar?.documentNumber || !aadhaar?.documentUrl ||
      profile.documents.some((doc) => !doc.documentNumber || !doc.documentUrl)) {
    throw new ApiError(422, 'PAN and Aadhaar numbers and card images are required before approval.');
  }

  const businessName = profile.kyc.businessName ?? profile.kyc.companyName;
  const slugBase = toSlug(businessName ?? '') || 'vendor';
  const profileSlug = profile.slug ?? `${slugBase}-${vendorUserId.toLowerCase()}`;

  const { kyc, profile: updatedProfile, capabilities, user } = await kycRepo.approveKyc({
    vendorUserId,
    adminId,
    profileSlug,
    expectedSubmittedAt: profile.kyc.submittedAt,
  });

  // Fire-and-forget approval email. Approval still succeeds if SMTP fails —
  // admin can resend manually if needed.
  sendVendorApprovedNotice({
    to: user.email,
    firstName: user.firstName,
    loginUrl: VENDOR_LOGIN_URL,
  }).catch((err) =>
    console.error('[kyc] Failed to send vendor-approved notice:', err?.message),
  );

  await notifySafely({
    userId: vendorUserId,
    type: 'KYC_APPROVED',
    title: 'KYC approved',
    message: 'Your business verification was approved.',
    actionUrl: '/vendor/dashboard',
    metadata: { reviewedBy: adminId },
  });

  return {
    kycStatus: updatedProfile.kycStatus,
    kyc,
    businessProfile: updatedProfile,
    capabilities,
    approval: { ...buildApprovalSummary(updatedProfile.kycStatus), canLogin: user.isActive },
  };
};

// Allowed source states for /reject:
//   SUBMITTED → REJECTED  — normal review-time rejection
//   APPROVED  → REJECTED  — mistake-undo for an accidental approval
// All other states (NOT_SUBMITTED, IN_PROGRESS, REJECTED) are blocked.
const REJECTABLE_KYC_STATES = ['SUBMITTED', 'APPROVED'];

export const rejectVendorKyc = async ({ vendorUserId, adminId, reason }) => {
  const profile = await kycRepo.findVendorProfile(vendorUserId);
  if (!profile) {
    throw ApiError.notFound('Vendor profile not found.');
  }
  if (!REJECTABLE_KYC_STATES.includes(profile.kycStatus)) {
    throw ApiError.badRequest(
      `Cannot reject KYC from status ${profile.kycStatus}. ` +
        `Vendor must be in one of: ${REJECTABLE_KYC_STATES.join(', ')}.`,
    );
  }
  if (!profile.kyc) {
    throw ApiError.conflict('KYC submission not found. Refresh before reviewing it.');
  }
  const wasApproved = profile.kycStatus === 'APPROVED';

  const { kyc, profile: updatedProfile, user } = await kycRepo.rejectKyc({
    vendorUserId,
    adminId,
    reason,
    expectedKycStatus: profile.kycStatus,
    expectedSubmittedAt: profile.kyc.submittedAt,
  });

  // Audit trail — explicit log line for the rarer "approval undone" path so it's
  // easy to grep through logs later if a vendor disputes the decision.
  if (wasApproved) {
    console.log(
      `[admin-audit] KYC_APPROVAL_REVERTED_AND_REJECTED vendor=${vendorUserId} by admin=${adminId} reason="${reason}"`,
    );
  }

  // Fire-and-forget rejection email so vendor knows to log back in and fix.
  sendVendorRejectedNotice({
    to: user.email,
    firstName: user.firstName,
    reason,
    loginUrl: VENDOR_LOGIN_URL,
  }).catch((err) =>
    console.error('[kyc] Failed to send vendor-rejected notice:', err?.message),
  );

  await notifySafely({
    userId: vendorUserId,
    type: 'KYC_REJECTED',
    title: 'KYC needs changes',
    message: reason,
    actionUrl: '/vendor/kyc',
    metadata: { reviewedBy: adminId },
  });

  return {
    kycStatus: updatedProfile.kycStatus,
    kyc,
    approval: { ...buildApprovalSummary(updatedProfile.kycStatus), canLogin: user.isActive },
  };
};
