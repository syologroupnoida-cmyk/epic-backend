import test from 'node:test';
import assert from 'node:assert/strict';
import {
  registerSchema,
  sendRegistrationEmailOtpSchema,
  verifyRegistrationEmailOtpSchema,
  checkRegistrationPhoneSchema,
} from '../src/validators/auth.validator.js';
import { normalizeIndianMobile } from '../src/services/sms/msg91.provider.js';

test('registration requires both pre-verification proof tokens', () => {
  const base = {
    firstName: 'Epic', lastName: 'Customer', email: 'user@example.com',
    phone: '9876543210', password: 'Password1', role: 'CLIENT',
  };
  assert.equal(registerSchema.safeParse(base).success, false);
  assert.equal(registerSchema.safeParse({
    ...base,
    emailVerificationToken: 'e'.repeat(43),
    phoneVerificationToken: 'p'.repeat(43),
  }).success, true);
});

test('pre-registration email and phone request schemas are strict', () => {
  assert.equal(sendRegistrationEmailOtpSchema.safeParse({ email: 'USER@Example.com', firstName: 'Epic' }).success, true);
  assert.equal(verifyRegistrationEmailOtpSchema.safeParse({ email: 'user@example.com', otp: '123456' }).success, true);
  assert.equal(checkRegistrationPhoneSchema.safeParse({ phone: '9876543210' }).success, true);
  assert.equal(checkRegistrationPhoneSchema.safeParse({ phone: '9876543210', otp: '123456' }).success, false);
});

test('MSG91 phone normalization accepts Indian national and +91 formats', () => {
  assert.equal(normalizeIndianMobile('9876543210'), '9876543210');
  assert.equal(normalizeIndianMobile('+91 98765 43210'), '9876543210');
  assert.throws(() => normalizeIndianMobile('1234567890'));
});
