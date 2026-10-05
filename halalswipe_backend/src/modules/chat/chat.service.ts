import { Match, Message } from '../../database/models';
import { NotFoundError } from '../../common/errors/not-found.error';
import { getIO } from '../../sockets/socket.server';

export class ChatService {
  async getMessages(userId: string, matchId: string, page = 1, limit = 50) {
    const match = await Match.findById(matchId);

    if (!match || (match.user1Id.toString() !== userId && match.user2Id.toString() !== userId)) {
      throw new NotFoundError('Match chat not found');
    }

    const skip = (page - 1) * limit;

    const messages = await Message.find({ matchId })
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit)
      .populate('senderId', 'email');

    return messages.reverse();
  }

  async sendMessage(senderId: string, matchId: string, content: string, mediaUrl?: string) {
    const match = await Match.findById(matchId);

    if (!match || (match.user1Id.toString() !== senderId && match.user2Id.toString() !== senderId)) {
      throw new NotFoundError('Match not found');
    }

    const receiverId = match.user1Id.toString() === senderId ? match.user2Id : match.user1Id;

    const effectiveContent = (content && content.trim().length > 0) 
      ? content.trim() 
      : (mediaUrl ? '📷 Photo' : '');

    const message = await Message.create({
      matchId,
      senderId,
      receiverId,
      content: effectiveContent,
      mediaUrl,
    });

    const populatedMessage = await Message.findById(message._id).populate('senderId', 'email');

    // Real-time broadcast via Socket.io
    try {
      const io = getIO();
      // Broadcast to both match room and direct receiver user room (ensures 100% delivery even if match room rejoined)
      io.to(`match:${matchId}`).emit('new_message', populatedMessage);
      io.to(`user:${receiverId.toString()}`).emit('new_message', populatedMessage);
      io.to(`user:${receiverId.toString()}`).emit('notification_new_message', {
        matchId,
        senderId,
        content: effectiveContent,
        mediaUrl,
      });
    } catch {
      // socket io might not be hooked in isolated tests
    }

    return populatedMessage;
  }
}
