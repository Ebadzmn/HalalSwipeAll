import { Server, Socket } from 'socket.io';
import { logger } from '../config/logger';
import { Match, Message, Profile } from '../database/models';

export const registerCallSocket = (io: Server, socket: Socket): void => {
  const user = (socket as any).user;

  // WebRTC / Agora 1-to-1 or Barakah Room call invitation
  socket.on(
    'call_invite',
    async (data: {
      matchId: string;
      receiverId: string;
      channelName: string;
      isVideo: boolean;
      isBarakahRoom?: boolean;
      callerName?: string;
      callerAvatar?: string;
      token?: string;
    }) => {
      let targetUserId = data.receiverId;

      // If receiverId might be a matchId or matchId is supplied, auto-resolve target partner userId
      if (data.matchId) {
        try {
          const match = await Match.findById(data.matchId);
          if (match) {
            targetUserId =
              match.user1Id.toString() === user?.id
                ? match.user2Id.toString()
                : match.user1Id.toString();
          }
        } catch (e) {
          logger.warn(`Failed to resolve match for call: ${e}`);
        }
      }

      // Resolve real caller name & avatar from database
      let resolvedCallerName = data.callerName;
      let resolvedCallerAvatar = data.callerAvatar;

      try {
        const callerProfile = await Profile.findOne({ userId: user?.id });
        if (callerProfile) {
          if (callerProfile.fullName) resolvedCallerName = callerProfile.fullName;
          if (callerProfile.photos && callerProfile.photos.length > 0) {
            resolvedCallerAvatar = callerProfile.photos[0];
          }
        }
      } catch (err) {
        logger.warn(`Failed to fetch caller profile: ${err}`);
      }

      logger.info(`Call initiated by ${user?.id} (${resolvedCallerName || 'User'}) to ${targetUserId}`);

      const payload = {
        callerId: user?.id,
        callerName: resolvedCallerName || 'HalalSwipe User',
        callerAvatar: resolvedCallerAvatar || '',
        matchId: data.matchId,
        channelName: data.channelName,
        isVideo: data.isVideo,
        isBarakahRoom: !!data.isBarakahRoom,
        token: data.token,
      };

      // Emit to resolved target user room
      io.to(`user:${targetUserId}`).emit('incoming_call', payload);
      // Also emit to provided receiverId if different as fallback
      if (data.receiverId && data.receiverId !== targetUserId) {
        io.to(`user:${data.receiverId}`).emit('incoming_call', payload);
      }
    },
  );

  // Call acceptance
  socket.on(
    'call_accept',
    async (data: { callerId: string; channelName: string; receiverName?: string; token?: string }) => {
      let resolvedReceiverName = data.receiverName;
      let resolvedReceiverAvatar = '';

      try {
        const receiverProfile = await Profile.findOne({ userId: user?.id });
        if (receiverProfile) {
          if (receiverProfile.fullName) resolvedReceiverName = receiverProfile.fullName;
          if (receiverProfile.photos && receiverProfile.photos.length > 0) {
            resolvedReceiverAvatar = receiverProfile.photos[0];
          }
        }
      } catch (_) {}

      logger.info(`Call accepted by ${user?.id} (${resolvedReceiverName || 'User'}) for caller ${data.callerId}`);
      io.to(`user:${data.callerId}`).emit('call_accepted', {
        receiverId: user?.id,
        receiverName: resolvedReceiverName || 'User',
        receiverAvatar: resolvedReceiverAvatar,
        channelName: data.channelName,
        token: data.token,
      });
    },
  );

  // Call rejection or termination
  socket.on(
    'call_end',
    async (data: {
      targetUserId: string;
      channelName: string;
      reason?: string;
      matchId?: string;
      durationSeconds?: number;
      isVideo?: boolean;
      wasConnected?: boolean;
    }) => {
      let targetUserId = data.targetUserId;
      let matchDoc: any = null;

      // Resolve targetUserId and matchDoc with robust fallback
      if (data.matchId) {
        try {
          matchDoc = await Match.findById(data.matchId);
        } catch (_) {}
      }

      // If match not found by matchId (e.g. client sent userId or mismatch), search by user pairs
      if (!matchDoc && user?.id && targetUserId) {
        try {
          matchDoc = await Match.findOne({
            $or: [
              { user1Id: user.id, user2Id: targetUserId },
              { user1Id: targetUserId, user2Id: user.id },
            ],
          });
        } catch (_) {}
      }

      if (matchDoc) {
        targetUserId =
          matchDoc.user1Id.toString() === user?.id
            ? matchDoc.user2Id.toString()
            : matchDoc.user1Id.toString();
      }

      const effectiveMatchId = matchDoc ? matchDoc._id.toString() : data.matchId;

      logger.info(`Call ended by ${user?.id} for target ${targetUserId}, match: ${effectiveMatchId}, reason: ${data.reason}, duration: ${data.durationSeconds}s`);

      // 1. Emit call_ended event to counterpart user(s)
      io.to(`user:${targetUserId}`).emit('call_ended', {
        by: user?.id,
        channelName: data.channelName,
        reason: data.reason || 'Call ended',
      });
      if (data.targetUserId && data.targetUserId !== targetUserId) {
        io.to(`user:${data.targetUserId}`).emit('call_ended', {
          by: user?.id,
          channelName: data.channelName,
          reason: data.reason || 'Call ended',
        });
      }

      // 2. Best Practice: Save Call Duration Summary message to Chat
      if (effectiveMatchId && user?.id && targetUserId) {
        try {
          const isVideo = data.isVideo ?? false;
          const wasConnected = data.wasConnected ?? ((data.durationSeconds ?? 0) > 0);
          const duration = data.durationSeconds ?? 0;

          let messageContent = '';
          if (wasConnected && duration > 0) {
            const minutes = String(Math.floor(duration / 60)).padStart(2, '0');
            const seconds = String(duration % 60).padStart(2, '0');
            const durationStr = `${minutes}:${seconds}`;
            messageContent = isVideo
              ? `📹 Video call ended (${durationStr})`
              : `📞 Audio call ended (${durationStr})`;
          } else if (wasConnected) {
            messageContent = isVideo ? '📹 Video call ended' : '📞 Audio call ended';
          } else {
            messageContent = isVideo ? '📹 Missed video call' : '📞 Missed audio call';
          }

          // Create message record in database
          const newMsg = await Message.create({
            matchId: effectiveMatchId,
            senderId: user.id,
            receiverId: targetUserId,
            content: messageContent,
          });

          // Update match timestamp so it bumps to the top of conversations
          if (matchDoc) {
            matchDoc.updatedAt = new Date();
            await matchDoc.save();
          }

          const populatedMessage = await Message.findById(newMsg._id).populate('senderId', 'email');

          // Broadcast real-time message to match chat room & direct user rooms of BOTH users
          io.to(`match:${effectiveMatchId}`).emit('new_message', populatedMessage);
          io.to(`user:${targetUserId}`).emit('new_message', populatedMessage);
          io.to(`user:${user.id}`).emit('new_message', populatedMessage);

          io.to(`user:${targetUserId}`).emit('notification_new_message', {
            matchId: effectiveMatchId,
            senderId: user.id,
            content: messageContent,
          });

          logger.info(`Call summary message saved and broadcasted: "${messageContent}" in match ${effectiveMatchId}`);
        } catch (msgErr) {
          logger.warn(`Failed to create call end message: ${msgErr}`);
        }
      }
    },
  );
};

