import { asyncHandler } from '../utils/asyncHandler.js';
import { sendSuccess } from '../utils/response.js';
import * as service from '../services/notification/index.js';

export const listMine = asyncHandler(async (req, res) => sendSuccess(res, {
  message: 'Notifications retrieved.', data: await service.listMyNotifications({ userId: req.user.id, query: req.query }),
}));
export const unreadCount = asyncHandler(async (req, res) => sendSuccess(res, {
  message: 'Unread notification count retrieved.', data: await service.getUnreadCount(req.user.id),
}));
export const markRead = asyncHandler(async (req, res) => sendSuccess(res, {
  message: 'Notification marked as read.',
  data: await service.markNotificationRead({ userId: req.user.id, notificationId: req.params.notificationId }),
}));
export const markAllRead = asyncHandler(async (req, res) => sendSuccess(res, {
  message: 'All notifications marked as read.', data: await service.markAllNotificationsRead(req.user.id),
}));
export const remove = asyncHandler(async (req, res) => sendSuccess(res, {
  message: 'Notification deleted.',
  data: await service.deleteNotification({ userId: req.user.id, notificationId: req.params.notificationId }),
}));
