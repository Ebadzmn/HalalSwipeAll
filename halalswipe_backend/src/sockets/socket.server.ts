import { touchActivity } from '../common/utils/activity.util';
import { Server as HttpServer } from 'http';
import { Server as SocketIOServer, Socket } from 'socket.io';
import { env } from '../config/env.config';
import { logger } from '../config/logger';
import { JwtUtil } from '../common/utils/jwt.util';
import { registerChatSocket } from './chat.socket';
import { registerCallSocket } from './call.socket';

let io: SocketIOServer | null = null;

export const initializeSocket = (httpServer: HttpServer): SocketIOServer => {
  io = new SocketIOServer(httpServer, {
    cors: {
      origin: env.CORS_ORIGIN || '*',
      methods: ['GET', 'POST'],
      credentials: true,
    },
    pingInterval: 10000, // 10s keep-alive ping for Cloudflare Tunnel
    pingTimeout: 10000,  // 10s wait for pong
    transports: ['websocket', 'polling'],
    allowUpgrades: true,
  });

  // Socket Authentication Middleware
  io.use((socket: Socket, next) => {
    const token = socket.handshake.auth.token || socket.handshake.headers.authorization?.split(' ')[1];

    if (!token) {
      return next(new Error('Authentication token is missing'));
    }

    try {
      const decoded = JwtUtil.verifyAccessToken(token);
      (socket as any).user = decoded;
      next();
    } catch (err) {
      return next(new Error('Authentication failed'));
    }
  });

  io.on('connection', (socket: Socket) => {
    const user = (socket as any).user;
    logger.info(`🔌 WebSocket Client connected: User ${user?.id} (Socket ID: ${socket.id})`);

    // Join user's personal room for direct events/notifications
    if (user?.id) {
      socket.join(`user:${user.id}`);
      touchActivity(String(user.id));
    }

    registerChatSocket(io!, socket);
    registerCallSocket(io!, socket);

    socket.on('disconnect', () => {
      logger.info(`🔌 WebSocket Client disconnected: User ${user?.id}`);
    });
  });

  return io;
};

export const getIO = (): SocketIOServer => {
  if (!io) {
    throw new Error('Socket.io has not been initialized');
  }
  return io;
};
