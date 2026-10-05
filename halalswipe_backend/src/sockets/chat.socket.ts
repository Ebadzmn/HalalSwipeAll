import { Server, Socket } from 'socket.io';
import { logger } from '../config/logger';

export const registerChatSocket = (io: Server, socket: Socket): void => {
  const user = (socket as any).user;

  // Join match chat room
  socket.on('join_match_chat', (data: { matchId: string }) => {
    socket.join(`match:${data.matchId}`);
    logger.info(`User ${user?.id} joined match room match:${data.matchId}`);
  });

  // Typing indicator
  socket.on('typing_start', (data: { matchId: string }) => {
    socket.to(`match:${data.matchId}`).emit('user_typing', {
      userId: user?.id,
      matchId: data.matchId,
      isTyping: true,
    });
  });

  socket.on('typing_stop', (data: { matchId: string }) => {
    socket.to(`match:${data.matchId}`).emit('user_typing', {
      userId: user?.id,
      matchId: data.matchId,
      isTyping: false,
    });
  });

  // Message read receipts
  socket.on('mark_messages_read', (data: { matchId: string; messageIds: string[] }) => {
    socket.to(`match:${data.matchId}`).emit('messages_read_receipt', {
      matchId: data.matchId,
      readBy: user?.id,
      messageIds: data.messageIds,
    });
  });
};
