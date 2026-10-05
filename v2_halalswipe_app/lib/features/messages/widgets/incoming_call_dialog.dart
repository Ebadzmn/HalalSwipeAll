import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../page/messages_page.dart';
import '../page/video_call_page.dart';
import '../page/audio_call_page.dart';
import '../../../core/services/socket_service.dart';
import '../../../core/utils/safe_image.dart';

class IncomingCallDialog extends StatelessWidget {
  final Map<String, dynamic> callData;

  const IncomingCallDialog({super.key, required this.callData});

  static void show(BuildContext context, Map<String, dynamic> callData) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => IncomingCallDialog(callData: callData),
    );
  }

  @override
  Widget build(BuildContext context) {
    final callerName = callData['callerName'] ?? 'HalalSwipe Match';
    final callerAvatar = callData['callerAvatar'] ?? '';
    final callerId = callData['callerId'] ?? '';
    final channelName = callData['channelName'] ?? '';
    final token = callData['token'] ?? '';
    final isVideo = callData['isVideo'] == true;
    final matchId = callData['matchId']?.toString() ?? '';

    return Dialog(
      backgroundColor: const Color(0xFF240610),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Halal / Wali Tag
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.shield_rounded, color: Color(0xFF10B981), size: 14),
                  const SizedBox(width: 4),
                  Text(
                    'Halal Call Request',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Caller Avatar
            CircleAvatar(
              radius: 44,
              backgroundColor: const Color(0xFF9E1B47),
              backgroundImage: callerAvatar.isNotEmpty ? SafeImage.provider(callerAvatar) : null,
              child: callerAvatar.isEmpty
                  ? const Icon(Icons.person, size: 44, color: Colors.white)
                  : null,
            ),
            const SizedBox(height: 14),

            // Caller Name
            Text(
              callerName,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),

            // Call Type text
            Text(
              isVideo ? 'Incoming Video Call...' : 'Incoming Audio Call...',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 28),

            // Action Buttons (Decline / Accept)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Decline Button
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () {
                        SocketService().sendCallEnd(
                          targetUserId: callerId,
                          channelName: channelName,
                          reason: 'Call declined',
                          matchId: matchId.isNotEmpty ? matchId : null,
                          durationSeconds: 0,
                          isVideo: isVideo,
                          wasConnected: false,
                        );
                        Navigator.of(context).pop();
                      },
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE53935),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.call_end_rounded, color: Colors.white, size: 28),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Decline',
                      style: GoogleFonts.inter(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),

                // Accept Button
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.of(context).pop(); // Dismiss Dialog
                        final item = ConversationItem(
                          id: matchId.isNotEmpty ? matchId : callerId,
                          partnerUserId: callerId,
                          name: callerName,
                          avatarUrl: callerAvatar,
                          lastMessage: '',
                          time: '',
                          unreadCount: 0,
                          isOnline: true,
                        );

                        if (isVideo) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => VideoCallPage(
                                item: item,
                                isIncoming: true,
                                incomingChannelName: channelName,
                                incomingToken: token,
                              ),
                            ),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AudioCallPage(
                                item: item,
                                isIncoming: true,
                                incomingChannelName: channelName,
                                incomingToken: token,
                              ),
                            ),
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: const BoxDecoration(
                          color: Color(0xFF10B981),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isVideo ? Icons.videocam_rounded : Icons.call_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Accept',
                      style: GoogleFonts.inter(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
