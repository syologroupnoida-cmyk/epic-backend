import { z } from 'zod';

export const NOTIFICATION_TYPES = [
  'GENERAL', 'KYC_SUBMITTED', 'KYC_APPROVED', 'KYC_REJECTED', 'LEAD_ASSIGNED',
  'PAYMENT_STATUS_CHANGED', 'ORDER_STATUS_CHANGED', 'SALES_MEETING_STATUS_CHANGED',
];
export const listNotificationsSchema = z.object({
  unreadOnly: z.enum(['true', 'false']).optional().transform((value) => value === 'true'),
  type: z.enum(NOTIFICATION_TYPES).optional(),
  take: z.coerce.number().int().min(1).max(100).default(20),
  skip: z.coerce.number().int().min(0).default(0),
}).strict();
