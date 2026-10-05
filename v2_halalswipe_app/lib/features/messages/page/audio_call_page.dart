import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/agora_call_service.dart';
import '../../../core/services/socket_service.dart';
import '../../../core/utils/safe_image.dart';
import '../data/call_repository.dart';
import 'messages_page.dart';

class AudioCallPage extends StatefulWidget {
  final ConversationItem item;
  final bool isIncoming;
  final String? incomingChannelName;
  final String? incomingToken;

  const AudioCallPage({
    super.key,
    required this.item,
    this.isIncoming = false,
    this.incomingChannelName,
    this.incomingToken,
  });

  @override
  State<AudioCallPage> createState() => _AudioCallPageState();
}

class _AudioCallPageState extends State<AudioCallPage>
    with SingleTickerProviderStateMixin {
  final AgoraCallService _agoraService = AgoraCallService();
  final SocketService _socketService = SocketService();
  final CallRepository _callRepo = CallRepository();

  late final AnimationController _rippleController;
  Timer? _callTimer;
  int _secondsElapsed = 0;
  bool _isConnected = false;
  bool _isMuted = false;
  bool _isRemoteMuted = false;
  bool _isSpeakerOn = false;
  bool _isCallEnded = false;
  String _channelName = '';
  String _callStatusText = 'Calling...';

  late String _displayName;
  late String _displayAvatar;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _channelName = widget.incomingChannelName ??
        'call_${widget.item.id}_${DateTime.now().millisecondsSinceEpoch}';

    _displayName = widget.item.name;
    _displayAvatar = widget.item.avatarUrl;

    _setupCall();
  }

  Future<void> _setupCall() async {
    // 1. Request Microphone permission
    final hasPermissions = await _agoraService.requestPermissions(isVideo: false);
    if (!hasPermissions) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Microphone permission is required')),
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
          _callStatusText = widget.isIncoming ? 'Connected' : 'Ringing...';
        });
      }
    };

    _agoraService.onUserJoined = (uid) {
      if (mounted && !_isCallEnded) {
        setState(() {
          _isConnected = true;
          _callStatusText = 'Connected';
        });
        _startTimer();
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
      if (mounted && !_isCallEnded) {
        developer.log('👋 [AudioCallPage] Partner went offline, terminating call gracefully');
        _terminateCall(reason: 'Partner left call');
      }
    };

    // 3. Setup Socket Callbacks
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
        developer.log('🛑 [AudioCallPage] Remote call_ended received, closing screen');
        _terminateCall(reason: data['reason'] ?? 'Call ended by remote user');
      }
    };

    // 4. Fetch Token & Join Agora Audio Channel
    String? token = widget.incomingToken;
    if (token == null || token.isEmpty) {
      final tokenRes = await _callRepo.getCallToken(channelName: _channelName);
      token = tokenRes?.token ?? '';
    }

    if (_isCallEnded) return;

    await _agoraService.initializeEngine(isVideo: false);

    if (_isCallEnded) return;

    await _agoraService.joinChannel(
      channelName: _channelName,
      token: token,
      isVideo: false,
    );

    // 5. Send Socket Signaling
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
        isVideo: false,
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

    developer.log('🛑 [AudioCallPage] Terminating call (reason: $reason, sendSignal: $sendSocketSignal)');

    // 1. Cancel timer & ripple animation
    _callTimer?.cancel();
    _callTimer = null;
    try {
      _rippleController.stop();
    } catch (_) {}

    // 2. Optionally notify other peer & record duration
    if (sendSocketSignal) {
      try {
        final targetReceiverId = widget.item.partnerUserId ?? widget.item.id;
        _socketService.sendCallEnd(
          targetUserId: targetReceiverId,
          channelName: _channelName,
          reason: reason,
          matchId: widget.item.id,
          durationSeconds: _secondsElapsed,
          isVideo: false,
          wasConnected: _isConnected || _secondsElapsed > 0,
        );
      } catch (e) {
        developer.log('⚠️ [AudioCallPage] Error sending socket call_end: $e');
      }
    }

    // 3. Clear listeners to prevent cascading callbacks
    _agoraService.onUserOffline = null;
    _agoraService.onUserJoined = null;
    _socketService.onCallEnded = null;

    // 4. Safely leave Agora channel
    try {
      await _agoraService.leaveChannel();
    } catch (e) {
      developer.log('⚠️ [AudioCallPage] Error leaving channel: $e');
    }

    // 5. Navigate back safely to previous screen
    if (mounted) {
      final durationStr = _formatDuration(_secondsElapsed);
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop('Audio call ended ($durationStr)');
      }
    }
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    try {
      _rippleController.dispose();
    } catch (_) {}
    if (!_isCallEnded) {
      _isCallEnded = true;
      _agoraService.leaveChannel();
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
        backgroundColor: const Color(0xFF240610), // Deep wine background
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Top Halal & Wali Protection Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.shield_rounded,
                      color: Color(0xFF10B981),
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Wali Chaperone Active • Halal Monitored',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              if (_isRemoteMuted) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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

              const Spacer(flex: 2),

              // Partner Avatar with Animated Ripple when calling
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _rippleController,
                      builder: (context, child) {
                        return Container(
                          width: 170 + (_rippleController.value * 40),
                          height: 170 + (_rippleController.value * 40),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF9E1B47).withValues(
                              alpha: (1.0 - _rippleController.value) * 0.35,
                            ),
                          ),
                        );
                      },
                    ),
                    Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF9E1B47),
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: SafeImage.networkOrFile(
                          avatarToUse,
                          fit: BoxFit.cover,
                          fallbackWidget: Container(
                            color: const Color(0xFF380D1D),
                            child: const Icon(
                              Icons.person,
                              size: 70,
                              color: Colors.white54,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Name
              Text(
                _displayName,
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 8),

              // Call Status / Elapsed Time
              Text(
                _isConnected ? _formatDuration(_secondsElapsed) : _callStatusText,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: _isConnected
                      ? const Color(0xFF10B981)
                      : Colors.white.withValues(alpha: 0.7),
                ),
              ),

              const Spacer(flex: 3),

              // Controls Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Mute / Unmute Button
                    _buildControlBtn(
                      icon: _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                      label: _isMuted ? 'Muted' : 'Mute',
                      isActive: _isMuted,
                      onTap: () async {
                        final newState = !_isMuted;
                        await _agoraService.toggleMute(newState);
                        setState(() {
                          _isMuted = newState;
                        });
                      },
                    ),

                    // End Call Button
                    GestureDetector(
                      onTap: () => _terminateCall(reason: 'Call completed', sendSocketSignal: true),
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE53935),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x66E53935),
                              blurRadius: 16,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.call_end_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),

                    // Speakerphone Toggle Button
                    _buildControlBtn(
                      icon: _isSpeakerOn
                          ? Icons.volume_up_rounded
                          : Icons.volume_down_rounded,
                      label: _isSpeakerOn ? 'Speaker' : 'Earpiece',
                      isActive: _isSpeakerOn,
                      onTap: () async {
                        final newState = !_isSpeakerOn;
                        await _agoraService.setSpeakerphone(newState);
                        setState(() {
                          _isSpeakerOn = newState;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlBtn({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.15),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
                width: 1.5,
              ),
            ),
            child: Icon(
              icon,
              color: isActive ? const Color(0xFF5E0B25) : Colors.white,
              size: 26,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}
