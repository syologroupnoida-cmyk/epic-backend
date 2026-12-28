import { sendError } from '../utils/response.js';

export const createRateLimit = ({
  windowMs,
  max,
  getKey = (req) => req.ip,
  message = 'Too many requests. Please try again later.',
  code = 'RATE_LIMITED',
}) => {
  const hits = new Map();
  return (req, res, next) => {
    const key = getKey(req);
    if (!key) return next();
    const now = Date.now();
    const timestamps = (hits.get(key) ?? []).filter((timestamp) => timestamp > now - windowMs);
    if (timestamps.length >= max) {
      const retryAfterSeconds = Math.ceil((timestamps[0] + windowMs - now) / 1000);
      res.setHeader('Retry-After', retryAfterSeconds);
      return sendError(res, {
        statusCode: 429,
        message,
        details: { code, limit: max, windowSeconds: Math.round(windowMs / 1000), retryAfterSeconds },
      });
    }
    timestamps.push(now);
    hits.set(key, timestamps);
    return next();
  };
};
