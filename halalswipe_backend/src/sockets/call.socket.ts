import { Server, Socket } from 'socket.io';
import mongoose from 'mongoose';
import { hasMutualLike } from '../common/utils/match-guard.util';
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

      // Calls are allowed only between two users who have matched (ACTIVE match).
      let activeMatch: any = null;
      try {
        if (data.matchId && mongoose.Types.ObjectId.isValid(data.matchId)) {
          activeMatch = await Match.findById(data.matchId);
        }
        if (!activeMatch && user?.id && data.receiverId && mongoose.Types.ObjectId.isValid(data.receiverId)) {
          activeMatch = await Match.findOne({
            $or: [
              { user1Id: user.id, user2Id: data.receiverId },
              { user1Id: data.receiverId, user2Id: user.id },
            ],
          });
        }
      } catch (e) {
        logger.warn(`Failed to resolve match for call: ${e}`);
      }

      const isParticipant =
        activeMatch &&
        (activeMatch.user1Id.toString() === user?.id || activeMatch.user2Id.toString() === user?.id);

      const mutual = isParticipant
        ? await hasMutualLike(activeMatch.user1Id.toString(), activeMatch.user2Id.toString())
        : false;

      if (!isParticipant || !mutual || activeMatch.status === 'UNMATCHED') {
        logger.warn(`Blocked call from ${user?.id}: no active match`);
        socket.emit('call_error', {
          code: 'MATCH_REQUIRED',
          message: 'You can call only after you both match',
          channelName: data.channelName,
        });
        // Existing call screens already close on call_ended, so reuse it for the caller.
        socket.emit('call_ended', {
          by: 'system',
          channelName: data.channelName,
          reason: 'You can call only after you both match',
        });
        return;
      }

      targetUserId =
        activeMatch.user1Id.toString() === user.id
          ? activeMatch.user2Id.toString()
          : activeMatch.user1Id.toString();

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

      // Persist a summary message only for a real, mutual match.
      let validMatch = false;
      if (matchDoc && user?.id) {
        validMatch =
          matchDoc.status !== 'UNMATCHED' &&
          (await hasMutualLike(matchDoc.user1Id.toString(), matchDoc.user2Id.toString()));
      }
      const effectiveMatchId = validMatch ? matchDoc._id.toString() : undefined;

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
          if (matchDoc && validMatch) {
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

