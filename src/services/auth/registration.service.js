import { hashPassword } from '../../utils/password.js';
import * as userRepo from '../../repositories/user.repository.js';
import {
  sanitizeUser,
  assertEmailAndPhoneAvailable,
} from './_helpers.js';
import { validateRegistrationTokens, consumeRegistrationToken } from './registrationVerification.service.js';

export const registerCustomer = async ({ firstName, lastName, email, phone, password, emailVerificationToken, phoneVerificationToken }) => {
  await assertEmailAndPhoneAvailable({ email, phone });
  const verification = await validateRegistrationTokens({ email, phone, emailVerificationToken, phoneVerificationToken });
  const passwordHash = await hashPassword(password);

  const user = await userRepo.createCustomer({
    firstName,
    lastName,
    email,
    phone: verification.verifiedPhone,
    password: passwordHash,
    verified: true,
  });
  await consumeRegistrationToken(verification.emailVerification.id);

  return {
    user: sanitizeUser(user),
    emailVerificationRequired: false,
    phoneVerificationRequired: false,
  };
};

export const registerAgent = async ({
  firstName,
  lastName,
  email,
  phone,
  password,
  emailVerificationToken,
  phoneVerificationToken,
}) => {
  await assertEmailAndPhoneAvailable({ email, phone });
  const verification = await validateRegistrationTokens({ email, phone, emailVerificationToken, phoneVerificationToken });
  const passwordHash = await hashPassword(password);

  const user = await userRepo.createAgent({
    firstName,
    lastName,
    email,
    phone: verification.verifiedPhone,
    password: passwordHash,
    verified: true,
  });
  await consumeRegistrationToken(verification.emailVerification.id);

  // Include the initial KYC state in the signup response.
  return {
    user: sanitizeUser(user, {
      vendorProfile: { kycStatus: 'PENDING' },
    }),
    emailVerificationRequired: false,
    phoneVerificationRequired: false,
  };
};
