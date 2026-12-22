import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';

import '../../../core/services/agora_call_service.dart';
import '../../../core/services/socket_service.dart';
import '../../../core/utils/safe_image.dart';
import '../data/call_repository.dart';
import 'messages_page.dart';

class VideoCallPage extends StatefulWidget {
  final ConversationItem item;
  final bool isIncoming;
  final String? incomingChannelName;
  final String? incomingToken;
  /// Barakah Room: multi-party room. No ring/accept/end signalling, no chat
  /// call summary, and one person leaving does not end it for the others.
  final bool isBarakahRoom;

  const VideoCallPage({
    super.key,
    required this.item,
    this.isIncoming = false,
    this.isBarakahRoom = false,
    this.incomingChannelName,
    this.incomingToken,
  });

  @override
  State<VideoCallPage> createState() => _VideoCallPageState();
}

class _VideoCallPageState extends State<VideoCallPage> {
  final AgoraCallService _agoraService = AgoraCallService();
  final SocketService _socketService = SocketService();
  final CallRepository _callRepo = CallRepository();

  VideoViewController? _localController;
  VideoViewController? _remoteController;

  Timer? _callTimer;
  int _secondsElapsed = 0;
  bool _isConnected = false;
  bool _isMuted = false;
  bool _isVideoOff = false;
  bool _isRemoteVideoOff = false;
  bool _isRemoteMuted = false;
  bool _isFrontCamera = true;
  bool _isCallEnded = false;
  int? _remoteUid;
  final List<int> _remoteUids = [];
  String _channelName = '';
  String _callStatusText = 'Connecting camera...';

  // Display metadata
  late String _displayName;
  late String _displayAvatar;

  @override
  void initState() {
    super.initState();
    _channelName = widget.incomingChannelName ??
        'call_${widget.item.id}_${DateTime.now().millisecondsSinceEpoch}';

    _displayName = widget.item.name;
    _displayAvatar = widget.item.avatarUrl;

    _setupCall();
  }

  Future<void> _setupCall() async {
    // 1. Check Permissions
    final hasPermissions = await _agoraService.requestPermissions(isVideo: true);
    if (!hasPermissions) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera & Microphone permissions are required for video call')),
        );
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }
      return;
    }

    // 2. Setup Agora Callbacks
    _agoraService.onJoinChannelSuccess = (uid) {
      if (mounted && !_isCallEnded) {
        setState(() {
          _callStatusText = widget.isBarakahRoom
              ? 'Waiting for others to join...'
              : (widget.isIncoming ? 'Connected' : 'Ringing...');
        });
      }
    };

    _agoraService.onUserJoined = (uid) {
      if (mounted && !_isCallEnded) {
        if (!_remoteUids.contains(uid)) _remoteUids.add(uid);
        // In a group room keep showing the current speaker tile; just record the newcomer.
        if (widget.isBarakahRoom && _remoteUid != null && _remoteUid != uid) {
          setState(() {});
          return;
        }
        // Initialize persistent remote controller once
        _remoteController?.dispose();
        _remoteController = VideoViewController.remote(
          rtcEngine: _agoraService.engine!,
          canvas: VideoCanvas(uid: uid),
          connection: RtcConnection(channelId: _channelName),
        );

        setState(() {
          _remoteUid = uid;
          _isConnected = true;
          _callStatusText = 'Connected';
        });
        _startTimer();
      }
    };

    _agoraService.onUserMuteVideo = (uid, muted) {
      if (mounted && !_isCallEnded) {
        setState(() {
          _isRemoteVideoOff = muted;
        });
      }
    };

    _agoraService.onUserMuteAudio = (uid, muted) {
      if (mounted && !_isCallEnded) {
        setState(() {
          _isRemoteMuted = muted;
        });
      }
    };

    _agoraService.onUserOffline = (uid) {
      if (mounted && !_isCallEnded && widget.isBarakahRoom) {
        _remoteUids.remove(uid);
        if (_remoteUid == uid) {
          _remoteController?.dispose();
          _remoteController = null;
          final next = _remoteUids.isNotEmpty ? _remoteUids.first : null;
          if (next != null && _agoraService.engine != null) {
            _remoteController = VideoViewController.remote(
              rtcEngine: _agoraService.engine!,
              canvas: VideoCanvas(uid: next),
              connection: RtcConnection(channelId: _channelName),
            );
          }
          setState(() {
            _remoteUid = next;
            if (next == null) _callStatusText = 'Waiting for others to join...';
          });
        } else {
          setState(() {});
        }
        return;
      }
      if (mounted && !_isCallEnded) {
        developer.log('👋 [VideoCallPage] Partner went offline, terminating call gracefully');
        _terminateCall(reason: 'Partner left call');
      }
    };

    // 3. Setup Socket Callbacks (1-to-1 calls only)
    if (!widget.isBarakahRoom) {
      _socketService.onCallAccepted = (data) {
        if (mounted && !_isCallEnded) {
          setState(() {
            _callStatusText = 'Connected';
            if (data['receiverName'] != null && data['receiverName'].toString().isNotEmpty) {
              _displayName = data['receiverName'];
            }
            if (data['receiverAvatar'] != null && data['receiverAvatar'].toString().isNotEmpty) {
              _displayAvatar = data['receiverAvatar'];
            }
          });
        }
      };

      _socketService.onCallEnded = (data) {
        if (mounted && !_isCallEnded) {
          developer.log('🛑 [VideoCallPage] Remote call_ended received, closing screen');
          _terminateCall(reason: data['reason'] ?? 'Call ended by remote user');
        }
      };
    }

    // 4. Fetch Token & Initialize Engine
    String? token = widget.incomingToken;
    if (token == null || token.isEmpty) {
      final tokenRes = await _callRepo.getCallToken(channelName: _channelName);
      token = tokenRes?.token ?? '';
    }

    if (_isCallEnded) return;

    await _agoraService.initializeEngine(isVideo: true);

    // Initialize persistent local controller once
    if (_agoraService.engine != null && !_isCallEnded) {
      _localController = VideoViewController(
        rtcEngine: _agoraService.engine!,
        canvas: const VideoCanvas(uid: 0),
      );
      if (mounted) setState(() {});
    }

    if (_isCallEnded) return;

    await _agoraService.joinChannel(
      channelName: _channelName,
      token: token,
      isVideo: true,
    );

    // 5. Send Socket Signaling (not for the Barakah group room)
    if (widget.isBarakahRoom) return;
    final targetReceiverId = widget.item.partnerUserId ?? widget.item.id;

    if (widget.isIncoming) {
      _socketService.sendCallAccept(
        callerId: targetReceiverId,
        channelName: _channelName,
        token: token,
      );
    } else {
      _socketService.sendCallInvite(
        matchId: widget.item.id,
        receiverId: targetReceiverId,
        channelName: _channelName,
        isVideo: true,
        token: token,
      );
    }
  }

  void _startTimer() {
    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && !_isCallEnded) {
        setState(() {
          _secondsElapsed++;
        });
      }
    });
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Safe and Atomic Call Termination
  Future<void> _terminateCall({required String reason, bool sendSocketSignal = false}) async {
    if (_isCallEnded) return;
    _isCallEnded = true;

    developer.log('🛑 [VideoCallPage] Terminating call (reason: $reason, sendSignal: $sendSocketSignal)');

    // 1. Cancel timer
    _callTimer?.cancel();
    _callTimer = null;

    // 2. Optionally notify other peer & record duration (never for Barakah group room)
    if (sendSocketSignal && !widget.isBarakahRoom) {
      try {
        final targetReceiverId = widget.item.partnerUserId ?? widget.item.id;
        _socketService.sendCallEnd(
          targetUserId: targetReceiverId,
          channelName: _channelName,
          reason: reason,
          matchId: widget.item.id,
          durationSeconds: _secondsElapsed,
          isVideo: true,
          wasConnected: _remoteUid != null || _secondsElapsed > 0,
        );
      } catch (e) {
        developer.log('⚠️ [VideoCallPage] Error sending socket call_end: $e');
      }
    }

    // 3. Clear listeners to prevent cascading callbacks
    _agoraService.onUserOffline = null;
    _agoraService.onUserJoined = null;
    if (!widget.isBarakahRoom) _socketService.onCallEnded = null;

    // 4. Safely detach and leave Agora channel
    try {
      await _agoraService.leaveChannel();
    } catch (e) {
      developer.log('⚠️ [VideoCallPage] Error leaving channel: $e');
    }

    // 5. Safely dispose controllers
    try {
      _localController?.dispose();
      _remoteController?.dispose();
      _localController = null;
      _remoteController = null;
    } catch (e) {
      developer.log('⚠️ [VideoCallPage] Error disposing controllers: $e');
    }

    // 6. Navigate back safely to previous screen
    if (mounted) {
      final durationStr = _formatDuration(_secondsElapsed);
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop('Video call ended ($durationStr)');
      }
    }
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    if (!_isCallEnded) {
      _isCallEnded = true;
      _agoraService.leaveChannel();
      try {
        _localController?.dispose();
        _remoteController?.dispose();
      } catch (_) {}
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final avatarToUse = _displayAvatar.isNotEmpty ? _displayAvatar : widget.item.avatarUrl;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _terminateCall(reason: 'Call ended by user', sendSocketSignal: true);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Remote Partner Video or Camera Off View
            if (_remoteController != null && _remoteUid != null && !_isRemoteVideoOff && !_isCallEnded)
              AgoraVideoView(
                controller: _remoteController!,
              )
            else
              _buildCameraOffRemoteView(avatarToUse),

            // 2. Dark Gradients (Top & Bottom for Contrast)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 180,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.85),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 180,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.85),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // 3. Top Status Bar & Partner Information
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Partner Info
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundImage: avatarToUse.isNotEmpty ? SafeImage.provider(avatarToUse) : null,
                              child: avatarToUse.isEmpty
                                  ? const Icon(Icons.person, size: 18, color: Colors.white)
                                  : null,
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _displayName,
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  _isConnected
                                      ? _formatDuration(_secondsElapsed)
                                      : _callStatusText,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: _isConnected
                                        ? const Color(0xFF10B981)
                                        : Colors.amberAccent,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        // Wali Shield Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFF10B981).withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.shield_rounded,
                                color: Color(0xFF10B981),
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Wali Monitored',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // 3.1 Partner Muted Alert Pill (shown when partner mutes mic)
                    if (_isRemoteMuted) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE53935).withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.mic_off_rounded, color: Colors.white, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              '$_displayName muted their microphone',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // 4. Floating Picture-in-Picture (Self Video Preview)
            Positioned(
              top: 110,
              right: 18,
              child: Container(
                width: 110,
                height: 155,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.45),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: _isVideoOff
                      ? Container(
                          color: const Color(0xFF240610),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.videocam_off_rounded,
                                color: Colors.white70,
                                size: 32,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Camera Off',
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        )
                      : (_localController != null && !_isCallEnded
                          ? AgoraVideoView(
                              controller: _localController!,
                            )
                          : Container(
                              color: Colors.black87,
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              ),
                            )),
                ),
              ),
            ),

            // 5. Bottom Video Controls Bar
            Positioned(
              bottom: 30,
              left: 20,
              right: 20,
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Flip Camera
                    _buildRoundBtn(
                      icon: Icons.flip_camera_ios_rounded,
                      isActive: false,
                      onTap: () async {
                        await _agoraService.switchCamera();
                        setState(() {
                          _isFrontCamera = !_isFrontCamera;
                        });
                      },
                    ),

                    // Toggle Video Cam On/Off
                    _buildRoundBtn(
                      icon: _isVideoOff
                          ? Icons.videocam_off_rounded
                          : Icons.videocam_rounded,
                      isActive: _isVideoOff,
                      onTap: () async {
                        final newState = !_isVideoOff;
                        await _agoraService.toggleVideo(newState);
                        setState(() {
                          _isVideoOff = newState;
                        });
                      },
                    ),

                    // Toggle Mic Mute
                    _buildRoundBtn(
                      icon: _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                      isActive: _isMuted,
                      onTap: () async {
                        final newState = !_isMuted;
                        await _agoraService.toggleMute(newState);
                        setState(() {
                          _isMuted = newState;
                        });
                      },
                    ),

                    // End Call Button (Red)
                    GestureDetector(
                      onTap: () => _terminateCall(reason: 'Call completed', sendSocketSignal: true),
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE53935),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x66E53935),
                              blurRadius: 14,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.call_end_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Fullscreen UI when partner's camera is turned off
  Widget _buildCameraOffRemoteView(String avatarUrl) {
    return Container(
      color: const Color(0xFF1E050D), // Deep modest burgundy
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF9E1B47),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: SafeImage.networkOrFile(
                      avatarUrl,
                      fit: BoxFit.cover,
                      fallbackWidget: Container(
                        color: const Color(0xFF380D1D),
                        child: const Icon(Icons.person, size: 64, color: Colors.white54),
                      ),
                    ),
                  ),
                ),
                if (_isRemoteVideoOff)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE53935),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.videocam_off_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              _displayName,
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _isRemoteVideoOff ? Icons.videocam_off_rounded : Icons.info_outline_rounded,
                    color: Colors.white70,
                    size: 15,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _isRemoteVideoOff ? 'Camera is turned off' : 'Waiting for video...',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoundBtn({
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.2),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 1.2,
          ),
        ),
        child: Icon(
          icon,
          color: isActive ? const Color(0xFF5E0B25) : Colors.white,
          size: 24,
        ),
      ),
    );
  }
}
