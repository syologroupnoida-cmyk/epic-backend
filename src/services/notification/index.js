import { ApiError } from '../../utils/ApiError.js';
import * as repo from '../../repositories/notification.repository.js';
import { emitToUser } from '../socket/index.js';

const emitCreated = (item) => emitToUser(item.userId, 'notification:new', item);
export const createNotification = async ({ userId, type = 'GENERAL', title, message, actionUrl, metadata }) => {
  const item = await repo.create({ userId, type, title, message, actionUrl: actionUrl ?? null, metadata: metadata ?? undefined });
  emitCreated(item);
  return item;
};
export const createNotifications = async ({ userIds, ...notification }) => {
  const items = await repo.createManyForUsers({ userIds: [...new Set(userIds)], notification });
  items.forEach(emitCreated);
  return items;
};
export const notifySafely = async (payload) => {
  try { return await createNotification(payload); } catch (error) { console.error('[notification] Failed:', error?.message); return null; }
};
export const notifyManySafely = async (payload) => {
  try { return await createNotifications(payload); } catch (error) { console.error('[notification] Failed:', error?.message); return []; }
};
export const notifyAdminsSafely = async (notification) => {
  try { return await createNotifications({ userIds: await repo.findActiveAdminIds(), ...notification }); }
  catch (error) { console.error('[notification] Admin notification failed:', error?.message); return []; }
};
export const listMyNotifications = ({ userId, query }) => repo.listForUser({ userId, ...query });
export const getUnreadCount = async (userId) => ({ unreadCount: await repo.countUnread(userId) });
export const markNotificationRead = async ({ userId, notificationId }) => {
  const existing = await repo.findForUser(notificationId, userId);
  if (!existing) throw ApiError.notFound('Notification not found.');
  if (!existing.readAt) await repo.markRead(notificationId, userId);
  return repo.findForUser(notificationId, userId);
};
export const markAllNotificationsRead = async (userId) => ({ updatedCount: (await repo.markAllRead(userId)).count });
export const deleteNotification = async ({ userId, notificationId }) => {
  const result = await repo.remove(notificationId, userId);
  if (!result.count) throw ApiError.notFound('Notification not found.');
  return { deleted: true };
};
