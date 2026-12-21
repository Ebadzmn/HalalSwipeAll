import { Match, Message, Profile, User } from '../../database/models';
import { NotFoundError } from '../../common/errors/not-found.error';
import { BadRequestError } from '../../common/errors/bad-request.error';
import { ForbiddenError } from '../../common/errors/forbidden.error';
import { getIO } from '../../sockets/socket.server';
import mongoose from 'mongoose';
import { hasMutualLike } from '../../common/utils/match-guard.util';

export class ChatService {
  /**
   * Ensures both participants are regular members ('USER') of opposite genders ('MALE' <-> 'FEMALE').
   */
  private async assertValidOppositeGenderPair(userAId: string, userBId: string): Promise<void> {
    if (userAId === userBId) {
      throw new BadRequestError('Cannot start a match conversation with yourself');
    }

    const [users, profiles] = await Promise.all([
      User.find({ _id: { $in: [userAId, userBId] } }).select('_id role').lean(),
      Profile.find({ userId: { $in: [userAId, userBId] } }).select('userId gender').lean(),
    ]);

    if (users.length !== 2 || users.some((u) => u.role !== 'USER')) {
      throw new ForbiddenError('Matches and conversations are restricted to verified member accounts');
    }

    const pA = profiles.find((p) => p.userId.toString() === userAId);
    const pB = profiles.find((p) => p.userId.toString() === userBId);
    if (!pA || !pB || pA.gender === pB.gender) {
      throw new ForbiddenError('Same-gender matching or messaging is not permitted');
    }
  }

  /**
   * Helper to find or resolve a Match document whether given a Match ObjectId or partner userId
   */
  private async resolveMatch(userId: string, matchIdOrPartnerId: string) {
    // 1. Try finding by direct Match _id if it's a valid 24-char hex ObjectId
    if (mongoose.Types.ObjectId.isValid(matchIdOrPartnerId)) {
      const match = await Match.findById(matchIdOrPartnerId);
      if (match && (match.user1Id.toString() === userId || match.user2Id.toString() === userId)) {
        if (match.status === 'UNMATCHED') {
          throw new ForbiddenError('This match has ended');
        }
        await this.assertValidOppositeGenderPair(
          match.user1Id.toString(),
          match.user2Id.toString(),
        );
        if (!(await hasMutualLike(match.user1Id.toString(), match.user2Id.toString()))) {
          throw new ForbiddenError('You can message only after you both match');
        }
        return match;
      }
    }

    // 2. If matchId is in format "match_<partnerId>_..." or is a userId, extract partnerId
    let partnerId = matchIdOrPartnerId;
    if (matchIdOrPartnerId.startsWith('match_')) {
      const parts = matchIdOrPartnerId.split('_');
      if (parts.length >= 2 && mongoose.Types.ObjectId.isValid(parts[1])) {
        partnerId = parts[1];
      }
    }

    if (mongoose.Types.ObjectId.isValid(partnerId) && partnerId !== userId) {
      await this.assertValidOppositeGenderPair(userId, partnerId);

      const existingMatch = await Match.findOne({
        $or: [
          { user1Id: userId, user2Id: partnerId },
          { user1Id: partnerId, user2Id: userId },
        ],
      });
      if (existingMatch) {
        if (existingMatch.status === 'UNMATCHED') {
          throw new ForbiddenError('This match has ended');
        }
        if (!(await hasMutualLike(userId, partnerId))) {
          throw new ForbiddenError('You can message only after you both match');
        }
        return existingMatch;
      }

      // No mutual match: messaging is not allowed (match required first)
      throw new ForbiddenError('You can message only after you both match');
    }

    return null;
  }

  async getMessages(userId: string, matchId: string, page = 1, limit = 50) {
    const match = await this.resolveMatch(userId, matchId);

    if (!match) {
      throw new NotFoundError('Match chat not found');
    }

    const resolvedMatchId = match._id.toString();
    const skip = (page - 1) * limit;

    const messages = await Message.find({
      $or: [{ matchId: resolvedMatchId }, { matchId }],
    })
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit)
      .populate('senderId', 'email');

    return messages.reverse();
  }

  async sendMessage(senderId: string, matchId: string, content: string, mediaUrl?: string) {
    const match = await this.resolveMatch(senderId, matchId);

    if (!match) {
      throw new NotFoundError('Match not found');
    }

    const resolvedMatchId = match._id.toString();
    const receiverId = match.user1Id.toString() === senderId ? match.user2Id : match.user1Id;

    const effectiveContent = (content && content.trim().length > 0) 
      ? content.trim() 
      : (mediaUrl ? '📷 Photo' : '');

    const message = await Message.create({
      matchId: resolvedMatchId,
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
