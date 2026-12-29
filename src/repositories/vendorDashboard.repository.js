import prisma from '../config/db.js';

export const findDashboardProfile = (userId) => prisma.vendorProfile.findUnique({
  where: { userId },
  select: {
    kycStatus: true,
    profileStatus: true,
    kyc: { select: { rejectionReason: true, submittedAt: true, reviewedAt: true } },
    documents: {
      where: { documentNumber: { not: null }, documentUrl: { not: null }, documentPublicId: { not: null } },
      select: { type: true },
    },
    capabilities: {
      where: {
        status: 'APPROVED',
        subcategory: { isActive: true, serviceCategory: { isActive: true } },
      },
      select: { subcategory: { select: { serviceCategory: { select: { offeringKind: true } } } } },
    },
    _count: {
      select: {
        listings: { where: { status: 'ACTIVE', listingType: 'SERVICE' } },
        venueProperties: { where: { status: 'ACTIVE' } },
      },
    },
  },
});
