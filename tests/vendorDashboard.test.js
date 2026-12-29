import test from 'node:test';
import assert from 'node:assert/strict';
import bcrypt from 'bcrypt';
import prisma from '../src/config/db.js';
import { loginUser } from '../src/services/auth/login.service.js';
import { refreshTokens } from '../src/services/auth/tokens.service.js';
import { getDashboardStatus, buildDashboardStatus } from '../src/services/vendorDashboard.js';
import { vendorLoginProfile } from '../src/services/auth/_helpers.js';

const profile = {
  kycStatus: 'APPROVED', profileStatus: 'DRAFT',
  documents: [{ type: 'PAN' }, { type: 'AADHAR' }],
  capabilities: [{ subcategory: { serviceCategory: { offeringKind: 'SERVICE' } } }],
  _count: { listings: 1, venueProperties: 0 },
};

for (const [kycStatus, editable, action] of [
  ['PENDING', true, 'COMPLETE_KYC'],
  ['SUBMITTED', false, 'AWAITING_APPROVAL'],
  ['REJECTED', true, 'RESUBMIT_KYC'],
]) {
  test(kycStatus + ' vendors can see the dashboard but cannot manage listings', () => {
    const data = buildDashboardStatus({ ...profile, kycStatus, kyc: { rejectionReason: 'Fix PAN' } });
    assert.equal(vendorLoginProfile({ kycStatus }).nextStep, 'DASHBOARD');
    assert.equal(data.nextAction, action);
    assert.equal(data.permissions.canEditKyc, editable);
    assert.equal(data.permissions.canSubmitKyc, editable);
    assert.equal(data.permissions.canCreateService, false);
    assert.equal(data.permissions.canAccessWallet, false);
    assert.equal(data.rejectionReason, kycStatus === 'REJECTED' ? 'Fix PAN' : null);
    assert.equal(data.subscription, null);
  });
}

test('approved vendor sees capability and active plan limits separately', () => {
  const data = buildDashboardStatus(profile, {
    source: 'DEFAULT_FREE_PLAN', plan: { maxActiveServiceListings: 1, maxActiveVenueProperties: 2 },
  });
  assert.equal(data.permissions.canCreateService, true);
  assert.equal(data.permissions.canEditKyc, false);
  assert.equal(data.services.remaining, 0);
  assert.deepEqual(data.services.slotBlockers, ['ACTIVE_LIMIT_REACHED']);
  assert.equal(data.permissions.canCreateVenueProperty, false);
  assert.deepEqual(data.venues.blockers, ['NO_APPROVED_VENUE_PROPERTY_CAPABILITY']);
  assert.deepEqual(buildDashboardStatus(profile, null).services.slotBlockers, ['NO_EFFECTIVE_PLAN']);
});

test('submitted vendor receives both tokens, refreshes and stays subject to suspension', async t => {
  const password = 'test-only-password';
  const user = { id: 'v1', email: 'vendor@example.test', password: await bcrypt.hash(password, 4),
    isActive: true, emailVerifiedAt: new Date(), role: 'VENDOR' };
  const mock = (model, method, fn) => {
    const target = prisma[model];
    const original = target[method];
    target[method] = fn;
    t.after(() => { target[method] = original; });
    assert.equal(prisma[model][method], fn);
  };
  mock('user', 'findUnique', async () => user);
  mock('vendorProfile', 'findUnique', async () => ({ ...profile, kycStatus: 'SUBMITTED' }));
  mock('refreshToken', 'create', async () => ({}));
  mock('refreshToken', 'update', async () => ({}));
  mock('refreshToken', 'findUnique', async () => ({
    userId: user.id, id: 'r1', isRevoked: false, expiresAt: new Date(Date.now() + 60000),
  }));
  const transaction = Object.getOwnPropertyDescriptor(prisma, '$transaction');
  Object.defineProperty(prisma, '$transaction', { ...transaction, value: async ops => Promise.all(ops) });
  t.after(() => Object.defineProperty(prisma, '$transaction', transaction));
  const login = () => loginUser({ email: user.email, password });
  const result = await login();
  assert.ok(result.accessToken && result.refreshToken);
  assert.deepEqual(result.user.vendorProfile, { kycStatus: 'SUBMITTED', nextStep: 'DASHBOARD' });
  const refreshed = await refreshTokens(result.refreshToken);
  assert.ok(refreshed.accessToken && refreshed.refreshToken);
  assert.equal(refreshed.user.vendorProfile.nextStep, 'DASHBOARD');
  assert.equal((await getDashboardStatus(user.id)).nextAction, 'AWAITING_APPROVAL');
  user.isActive = false;
  await assert.rejects(login(), { statusCode: 403 });
  await assert.rejects(refreshTokens(refreshed.refreshToken), { statusCode: 403 });
});

test('vendor can edit but cannot submit until both documents are saved', () => {
  const status = buildDashboardStatus({ ...profile, kycStatus: 'PENDING', documents: [{ type: 'PAN' }] });
  assert.equal(status.permissions.canEditKyc, true);
  assert.equal(status.permissions.canSubmitKyc, false);
  assert.deepEqual(status.missingDocuments, ['AADHAR']);
});
