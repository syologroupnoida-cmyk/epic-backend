import { env } from '../../config/env.js';
import { ApiError } from '../../utils/ApiError.js';

const VERIFY_PATH = '/api/v5/widget/verifyAccessToken';

export const normalizeIndianMobile = (identifier) => {
  const digits = String(identifier ?? '').replace(/\D/g, '');
  const national = digits.length === 12 && digits.startsWith('91') ? digits.slice(2) : digits;
  if (!/^[6-9]\d{9}$/.test(national)) {
    throw ApiError.badRequest('A valid Indian mobile number is required.', { code: 'INVALID_VERIFIED_PHONE' });
  }
  return national;
};

export const verifyMsg91AccessToken = async (accessToken) => {
  if (!env.MSG91_AUTH_KEY) throw ApiError.internal('Phone verification is not configured.', { code: 'MSG91_NOT_CONFIGURED' });
  let response;
  try {
    response = await fetch(`${env.MSG91_BASE_URL}${VERIFY_PATH}`, {
      method: 'POST',
      headers: { authkey: env.MSG91_AUTH_KEY, 'content-type': 'application/json' },
      body: JSON.stringify({ 'access-token': accessToken }),
      signal: AbortSignal.timeout(env.MSG91_TIMEOUT_MS),
    });
  } catch (error) {
    console.error('[msg91] verifyAccessToken request failed:', error?.message ?? error);
    throw new ApiError(502, 'Phone verification provider is temporarily unavailable.', { code: 'MSG91_UNAVAILABLE' });
  }
  let payload;
  try { payload = await response.json(); } catch {
    throw new ApiError(502, 'Phone verification provider returned an invalid response.', { code: 'MSG91_INVALID_RESPONSE' });
  }
  if (!response.ok || payload?.type !== 'success') {
    throw ApiError.badRequest('Phone verification token is invalid, expired, or already used.', { code: 'MSG91_TOKEN_INVALID' });
  }
  return normalizeIndianMobile(payload.message);
};
