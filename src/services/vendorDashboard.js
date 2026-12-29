import { findDashboardProfile } from '../repositories/vendorDashboard.repository.js';
import { getEffectiveSubscription } from './vendorSubscription/index.js';
import { ApiError } from '../utils/ApiError.js';

const actions = {
  PENDING: 'COMPLETE_KYC',
  SUBMITTED: 'AWAITING_APPROVAL',
  REJECTED: 'RESUBMIT_KYC',
  APPROVED: 'DASHBOARD',
};

export const buildDashboardStatus = (profile, effective) => {
  const { kycStatus, profileStatus, kyc, capabilities, _count } = profile;
  const approved = kycStatus === 'APPROVED';
  const editable = ['PENDING', 'REJECTED'].includes(kycStatus);
  const saved = new Set(profile.documents.map(doc => doc.type));
  const missingDocuments = ['PAN', 'AADHAR'].filter(type => !saved.has(type));
  const kinds = new Set(capabilities.map(c => c.subcategory.serviceCategory.offeringKind));
  const plan = effective?.plan;

  const listingAccess = (kind, active, limit) => {
    const blockers = [];
    if (!approved) blockers.push('KYC_' + kycStatus);
    else if (!kinds.has(kind)) blockers.push('NO_APPROVED_' + kind + '_CAPABILITY');
    const slotBlockers = [...blockers];
    if (approved && !plan) slotBlockers.push('NO_EFFECTIVE_PLAN');
    if (plan && active >= limit) slotBlockers.push('ACTIVE_LIMIT_REACHED');
    return {
      canCreateDraft: !blockers.length,
      blockers,
      active,
      limit: limit ?? null,
      remaining: plan ? Math.max(0, limit - active) : null,
      hasAvailableSlot: !slotBlockers.length,
      slotBlockers,
    };
  };

  const services = listingAccess('SERVICE', _count.listings, plan?.maxActiveServiceListings);
  const venues = listingAccess('VENUE_PROPERTY', _count.venueProperties, plan?.maxActiveVenueProperties);
  return {
    kycStatus,
    profileStatus,
    missingDocuments,
    nextAction: actions[kycStatus],
    rejectionReason: kycStatus === 'REJECTED' ? kyc?.rejectionReason ?? null : null,
    submittedAt: kyc?.submittedAt ?? null,
    reviewedAt: kyc?.reviewedAt ?? null,
    subscription: plan ? {
      source: effective.source,
      planId: plan.id,
      code: plan.code,
      displayName: plan.displayName,
      kind: plan.kind,
      endsAt: effective.subscription?.endsAt ?? null,
    } : null,
    permissions: {
      canViewDashboard: true,
      canViewKyc: true,
      canEditKyc: editable,
      canUploadKycDocuments: editable,
      canSubmitKyc: editable && missingDocuments.length === 0,
      canManageProfile: approved,
      canManageListings: approved,
      canCreateService: services.canCreateDraft,
      canCreateVenueProperty: venues.canCreateDraft,
      canAccessSubscription: approved,
      canAccessWallet: approved,
      canAccessLeads: approved,
    },
    services,
    venues,
  };
};

export const getDashboardStatus = async (vendorUserId) => {
  const profile = await findDashboardProfile(vendorUserId);
  if (!profile) throw ApiError.notFound('Vendor profile not found.');
  const effective = profile.kycStatus === 'APPROVED'
    ? await getEffectiveSubscription(vendorUserId, { allowMissing: true })
    : null;
  return buildDashboardStatus(profile, effective);
};
