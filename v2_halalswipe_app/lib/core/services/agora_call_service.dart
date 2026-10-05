import 'dart:developer' as developer;
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/agora_config.dart';

class AgoraCallService {
  static final AgoraCallService _instance = AgoraCallService._internal();
  factory AgoraCallService() => _instance;
  AgoraCallService._internal();

  RtcEngine? _engine;
  RtcEngine? get engine => _engine;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  int? _remoteUid;
  int? get remoteUid => _remoteUid;

  bool _isJoined = false;
  bool get isJoined => _isJoined;

  Function(int uid)? onUserJoined;
  Function(int uid)? onUserOffline;
  Function(int uid, bool muted)? onUserMuteVideo;
  Function(int uid, bool muted)? onUserMuteAudio;
  Function(int uid)? onJoinChannelSuccess;
  Function()? onLeaveChannel;

  /// Request runtime permissions for Mic & Camera
  Future<bool> requestPermissions({required bool isVideo}) async {
    final micStatus = await Permission.microphone.request();
    if (!micStatus.isGranted) {
      developer.log('⚠️ [Agora] Microphone permission not granted');
      return false;
    }

    if (isVideo) {
      final camStatus = await Permission.camera.request();
      if (!camStatus.isGranted) {
        developer.log('⚠️ [Agora] Camera permission not granted');
        return false;
      }
    }

    return true;
  }

  /// Initialize the Agora RTC Engine
  Future<void> initializeEngine({required bool isVideo}) async {
    if (_isInitialized && _engine != null) {
      developer.log('⚡ [Agora] Engine already initialized');
      return;
    }

    try {
      _engine = createAgoraRtcEngine();
      await _engine!.initialize(
        const RtcEngineContext(
          appId: AgoraConfig.appId,
          channelProfile: ChannelProfileType.channelProfileCommunication,
        ),
      );

      _engine!.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            developer.log('✅ [Agora] Successfully joined channel: ${connection.channelId}');
            _isJoined = true;
            if (onJoinChannelSuccess != null) {
              onJoinChannelSuccess!(connection.localUid ?? 0);
            }
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            developer.log('👤 [Agora] Remote user joined: $remoteUid in channel: ${connection.channelId}');
            _remoteUid = remoteUid;
            if (onUserJoined != null) {
              onUserJoined!(remoteUid);
            }
          },
          onUserMuteVideo: (RtcConnection connection, int remoteUid, bool muted) {
            developer.log('📹 [Agora] Remote user $remoteUid mute video: $muted');
            if (onUserMuteVideo != null) {
              onUserMuteVideo!(remoteUid, muted);
            }
          },
          onUserMuteAudio: (RtcConnection connection, int remoteUid, bool muted) {
            developer.log('🎤 [Agora] Remote user $remoteUid mute audio: $muted');
            if (onUserMuteAudio != null) {
              onUserMuteAudio!(remoteUid, muted);
            }
          },
          onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
            developer.log('👋 [Agora] Remote user offline: $remoteUid, reason: $reason');
            if (_remoteUid == remoteUid) {
              _remoteUid = null;
            }
            if (onUserOffline != null) {
              onUserOffline!(remoteUid);
            }
          },
          onLeaveChannel: (RtcConnection connection, RtcStats stats) {
            developer.log('🚪 [Agora] Left channel: ${connection.channelId}');
            _isJoined = false;
            _remoteUid = null;
            if (onLeaveChannel != null) {
              onLeaveChannel!();
            }
          },
          onError: (ErrorCodeType err, String msg) {
            developer.log('❌ [Agora] Error ($err): $msg');
          },
        ),
      );

      if (isVideo) {
        await _engine!.enableVideo();
        await _engine!.startPreview();
        try {
          await _engine!.setupLocalVideo(
            const VideoCanvas(
              uid: 0,
              renderMode: RenderModeType.renderModeHidden,
              mirrorMode: VideoMirrorModeType.videoMirrorModeAuto,
            ),
          );
        } catch (_) {}
      } else {
        await _engine!.enableAudio();
        try {
          await _engine!.setEnableSpeakerphone(false);
        } catch (_) {}
      }

      _isInitialized = true;
      developer.log('🚀 [Agora] RTC Engine initialized successfully (isVideo: $isVideo)');
    } catch (e) {
      developer.log('❌ [Agora] Initialization exception: $e');
    }
  }

  /// Join channel with Token and ChannelName
  Future<void> joinChannel({
    required String channelName,
    required String token,
    int uid = 0,
    required bool isVideo,
  }) async {
    if (_engine == null) {
      await initializeEngine(isVideo: isVideo);
    }

    try {
      await _engine!.joinChannel(
        token: token,
        channelId: channelName,
        uid: uid,
        options: ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          channelProfile: ChannelProfileType.channelProfileCommunication,
          publishCameraTrack: isVideo,
          publishMicrophoneTrack: true,
          autoSubscribeAudio: true,
          autoSubscribeVideo: isVideo,
        ),
      );
      developer.log('📞 [Agora] Join channel request sent for: $channelName');
    } catch (e) {
      developer.log('❌ [Agora] Join channel failed: $e');
    }
  }

  /// Toggle Microphone
  Future<void> toggleMute(bool isMuted) async {
    if (_engine != null) {
      await _engine!.muteLocalAudioStream(isMuted);
    }
  }

  /// Toggle Camera Video
  Future<void> toggleVideo(bool isVideoOff) async {
    if (_engine != null) {
      await _engine!.muteLocalVideoStream(isVideoOff);
    }
  }

  /// Switch Camera Front / Back
  Future<void> switchCamera() async {
    if (_engine != null) {
      await _engine!.switchCamera();
    }
  }

  /// Toggle Speakerphone / Earpiece
  Future<void> setSpeakerphone(bool isSpeakerOn) async {
    if (_engine != null) {
      await _engine!.setEnableSpeakerphone(isSpeakerOn);
    }
  }

  /// Leave Channel and release resources
  Future<void> leaveChannel() async {
    try {
      if (_engine != null) {
        await _engine!.leaveChannel();
        await _engine!.stopPreview();
      }
    } catch (e) {
      developer.log('⚠️ [Agora] Error leaving channel: $e');
    } finally {
      _isJoined = false;
      _remoteUid = null;
    }
  }

  /// Full disposal of engine
  Future<void> dispose() async {
    try {
      await leaveChannel();
      if (_engine != null) {
        await _engine!.release();
        _engine = null;
      }
    } catch (e) {
      developer.log('⚠️ [Agora] Error disposing engine: $e');
    } finally {
      _isInitialized = false;
    }
  }
}
