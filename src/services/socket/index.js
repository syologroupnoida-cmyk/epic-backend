import { Server } from 'socket.io';
import { env } from '../../config/env.js';
import { verifyAccessToken } from '../../utils/jwt.js';

let io;
const allowedOrigins = env.CORS_ORIGIN === '*' ? '*' : env.CORS_ORIGIN.split(',').map((origin) => origin.trim());
const readToken = (socket) => {
  const token = socket.handshake.auth?.token ?? socket.handshake.headers?.authorization;
  return token ? String(token).replace(/^Bearer\s+/i, '') : null;
};
export const initializeSocketServer = (httpServer) => {
  io = new Server(httpServer, { cors: { origin: allowedOrigins, credentials: true } });
  io.use((socket, next) => {
    try {
      const token = readToken(socket);
      if (!token) return next(new Error('AUTHENTICATION_REQUIRED'));
      const payload = verifyAccessToken(token);
      socket.user = { id: payload.sub, role: payload.role, email: payload.email };
      return next();
    } catch { return next(new Error('INVALID_ACCESS_TOKEN')); }
  });
  io.on('connection', (socket) => socket.join(`user:${socket.user.id}`));
  return io;
};
export const emitToUser = (userId, event, payload) => {
  if (io) io.to(`user:${userId}`).emit(event, payload);
};
export const closeSocketServer = async () => {
  if (io) await io.close();
  io = undefined;
};
