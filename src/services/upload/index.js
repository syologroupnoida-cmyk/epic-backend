import { randomUUID } from 'node:crypto';
import { uploadBuffer } from '../../utils/cloudinary.js';
import { ApiError } from '../../utils/ApiError.js';

const sanitizeName = (name) =>
  (name || 'file').replace(/\.[^.]+$/, '').replace(/[^a-zA-Z0-9-_]/g, '_').slice(0, 80);

/**
 * Generic image/document upload. Stores under epic-wedplanner/<purpose>/<userId>/ so
 * audit and per-user cleanup are trivial later.
 *
 * Naming behavior:
 *   - If `name` is provided → publicId = sanitized name (overwrites prior).
 *     Use this for "slots" like `pan-card`, `aadhaar-front`, `company-logo` —
 *     re-uploading replaces the previous file in the same slot.
 *   - If `name` is NOT provided → publicId = `<timestamp>-<originalname>`.
 *     Use this for ad-hoc uploads where each upload should be preserved.
 *
 * Returns the public URL and metadata. KYC document references are persisted
 * when the vendor saves a document or submits a legacy form. KYC uploads always use fresh IDs.
 */
export const uploadImage = async ({ buffer, mimetype, originalname, purpose, userId, name }) => {
  if (!buffer || buffer.length === 0) {
    throw ApiError.badRequest('Empty file.');
  }

  const isPdf = mimetype === 'application/pdf';
  const isKyc = purpose.startsWith('kyc-');
  const hasCustomName = !isKyc && Boolean(name);
  const publicId = hasCustomName
    ? sanitizeName(name)
    : `${Date.now()}-${sanitizeName(originalname)}`;

  try {
    const result = await uploadBuffer({
      buffer,
      folder: `epic-wedplanner/${purpose}/${userId}`,
      publicId: isKyc ? randomUUID() : publicId,
      resourceType: isPdf ? 'raw' : 'image',
      overwrite: hasCustomName, // named slots overwrite; ad-hoc uploads don't
    });

    return {
      url: result.secure_url,
      publicId: result.public_id,
      format: result.format ?? null,
      width: result.width ?? null,
      height: result.height ?? null,
      bytes: result.bytes ?? buffer.length,
      resourceType: result.resource_type,
    };
  } catch (error) {
    console.error('[upload] Cloudinary upload failed:', error?.message);
    throw new ApiError(502, 'Upload failed. Please try again.');
  }
};
