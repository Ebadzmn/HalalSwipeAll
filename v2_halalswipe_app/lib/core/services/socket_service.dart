import 'dart:developer' as developer;
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../constants/api_endpoints.dart';
import 'service_locator.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  bool get isConnected => _socket?.connected ?? false;
  String? _activeMatchId;

  void Function(dynamic data)? onNewMessage;
  void Function(dynamic data)? onNotificationNewMessage;
  void Function(dynamic data)? onUserTyping;
  void Function(dynamic data)? onMessagesReadReceipt;
  void Function(dynamic data)? onIncomingCall;
  void Function(dynamic data)? onCallAccepted;
  void Function(dynamic data)? onCallEnded;
  void Function(dynamic data)? onNewMatch;
  void Function(dynamic data)? onRoadmapStartRequested;
  void Function(dynamic data)? onRoadmapStartAccepted;
  void Function(dynamic data)? onRoadmapStartDeclined;
  void Function(dynamic data)? onRoadmapStageUpdated;

  /// Extract host from ApiEndpoints.baseUrl (e.g. http://10.10.7.39:5000)
  String get _socketBaseUrl {
    final uri = Uri.parse(ApiEndpoints.baseUrl);
    final portPart = uri.hasPort ? ':${uri.port}' : '';
    return '${uri.scheme}://${uri.host}$portPart';
  }

  void connect() {
    final token = ServiceLocator.storageService.getToken();
    if (token == null || token.isEmpty) {
      developer.log('⚠️ [SocketService] Cannot connect: No auth token found');
      return;
    }

    if (_socket != null && _socket!.connected) {
      developer.log('⚡ [SocketService] Already connected');
      if (_activeMatchId != null && _activeMatchId!.isNotEmpty) {
        _socket!.emit('join_match_chat', {'matchId': _activeMatchId});
        developer.log('💬 [SocketService] Re-verified match room: match:$_activeMatchId');
      }
      return;
    }

    final url = _socketBaseUrl;
    developer.log('🔌 [SocketService] Connecting to $url with token...');

    try {
      _socket = IO.io(
        url,
        IO.OptionBuilder()
            .setTransports(['websocket']) // Use pure WebSocket to avoid Cloudflare HTTP-polling dropouts
            .enableAutoConnect()
            .enableReconnection()
            .setReconnectionAttempts(999999) // Auto-reconnect continuously on network/tunnel drops
            .setReconnectionDelay(2000)
            .setReconnectionDelayMax(5000)
            .setAuth({'token': token})
            .setExtraHeaders({'Authorization': 'Bearer $token'})
            .build(),
      );

      _socket!.onConnect((_) {
        developer.log('✅ [SocketService] Connected to WebSocket server (ID: ${_socket?.id})');
        if (_activeMatchId != null && _activeMatchId!.isNotEmpty) {
          _socket!.emit('join_match_chat', {'matchId': _activeMatchId});
          developer.log('💬 [SocketService] Auto-joined match room upon connect: match:$_activeMatchId');
        }
      });

      _socket!.on('reconnect', (_) {
        developer.log('🔄 [SocketService] Reconnected to WebSocket server');
        if (_activeMatchId != null && _activeMatchId!.isNotEmpty) {
          _socket!.emit('join_match_chat', {'matchId': _activeMatchId});
          developer.log('💬 [SocketService] Re-joined match room upon reconnect: match:$_activeMatchId');
        }
      });

      _socket!.onConnectError((err) {
        developer.log('❌ [SocketService] Connection Error: $err');
      });

      _socket!.onError((err) {
        developer.log('❌ [SocketService] Error: $err');
      });

      _socket!.onDisconnect((_) {
        developer.log('🔌 [SocketService] Disconnected');
      });

      // Listen for events from server
      _socket!.on('new_message', (data) {
        developer.log('📨 [SocketService] new_message: $data');
        if (onNewMessage != null) {
          onNewMessage!(data);
        }
      });

      _socket!.on('notification_new_message', (data) {
        developer.log('🔔 [SocketService] notification_new_message: $data');
        if (onNotificationNewMessage != null) {
          onNotificationNewMessage!(data);
        }
      });

      _socket!.on('user_typing', (data) {
        if (onUserTyping != null) {
          onUserTyping!(data);
        }
      });

      _socket!.on('messages_read_receipt', (data) {
        if (onMessagesReadReceipt != null) {
          onMessagesReadReceipt!(data);
        }
      });

      _socket!.on('incoming_call', (data) {
        developer.log('📞 [SocketService] incoming_call: $data');
        if (onIncomingCall != null) {
          onIncomingCall!(data);
        }
      });

      _socket!.on('call_accepted', (data) {
        developer.log('✅ [SocketService] call_accepted: $data');
        if (onCallAccepted != null) {
          onCallAccepted!(data);
        }
      });

      _socket!.on('call_ended', (data) {
        developer.log('🛑 [SocketService] call_ended: $data');
        if (onCallEnded != null) {
          onCallEnded!(data);
        }
      });

      _socket!.on('new_match', (data) {
        developer.log('💞 [SocketService] new_match: $data');
        if (onNewMatch != null) {
          onNewMatch!(data);
        }
      });

      _socket!.on('roadmap_start_requested', (data) {
        developer.log('🕌 [SocketService] roadmap_start_requested: $data');
        if (onRoadmapStartRequested != null) {
          onRoadmapStartRequested!(data);
        }
      });

      _socket!.on('roadmap_start_accepted', (data) {
        developer.log('🎉 [SocketService] roadmap_start_accepted: $data');
        if (onRoadmapStartAccepted != null) {
          onRoadmapStartAccepted!(data);
        }
      });

      _socket!.on('roadmap_start_declined', (data) {
        developer.log('💬 [SocketService] roadmap_start_declined: $data');
        if (onRoadmapStartDeclined != null) {
          onRoadmapStartDeclined!(data);
        }
      });

      _socket!.on('roadmap_stage_updated', (data) {
        developer.log('🔄 [SocketService] roadmap_stage_updated: $data');
        if (onRoadmapStageUpdated != null) {
          onRoadmapStageUpdated!(data);
        }
      });
    } catch (e) {
      developer.log('❌ [SocketService] Exception initializing socket: $e');
    }
  }

  void sendCallInvite({
    required String matchId,
    required String receiverId,
    required String channelName,
    required bool isVideo,
    bool isBarakahRoom = false,
    String? callerName,
    String? callerAvatar,
    String? token,
  }) {
    if (_socket != null && _socket!.connected) {
      developer.log('📞 [SocketService] Sending call invite to $receiverId (channel: $channelName)');
      _socket!.emit('call_invite', {
        'matchId': matchId,
        'receiverId': receiverId,
        'channelName': channelName,
        'isVideo': isVideo,
        'isBarakahRoom': isBarakahRoom,
        'callerName': callerName,
        'callerAvatar': callerAvatar,
        'token': token,
      });
    }
  }

  void sendCallAccept({
    required String callerId,
    required String channelName,
    String? receiverName,
    String? token,
  }) {
    if (_socket != null && _socket!.connected) {
      developer.log('✅ [SocketService] Sending call accept for $callerId (channel: $channelName)');
      _socket!.emit('call_accept', {
        'callerId': callerId,
        'channelName': channelName,
        'receiverName': receiverName,
        'token': token,
      });
    }
  }

  void sendCallEnd({
    required String targetUserId,
    required String channelName,
    String reason = 'Call ended',
    String? matchId,
    int? durationSeconds,
    bool? isVideo,
    bool? wasConnected,
  }) {
    if (_socket != null && _socket!.connected) {
      developer.log('🛑 [SocketService] Sending call end to $targetUserId (reason: $reason, duration: $durationSeconds, isVideo: $isVideo)');
      _socket!.emit('call_end', {
        'targetUserId': targetUserId,
        'channelName': channelName,
        'reason': reason,
        'matchId': matchId,
        'durationSeconds': durationSeconds,
        'isVideo': isVideo,
        'wasConnected': wasConnected,
      });
    }
  }

  void joinMatchChat(String matchId) {
    _activeMatchId = matchId;
    if (_socket != null && _socket!.connected) {
      _socket!.emit('join_match_chat', {'matchId': matchId});
      developer.log('💬 [SocketService] Joined match room: match:$matchId');
    }
  }

  void leaveMatchChat(String matchId) {
    if (_activeMatchId == matchId) {
      _activeMatchId = null;
    }
    if (_socket != null && _socket!.connected) {
      _socket!.emit('leave_match_chat', {'matchId': matchId});
      developer.log('👋 [SocketService] Left match room: match:$matchId');
    }
  }

  void sendTyping(String matchId, bool isTyping) {
    if (_socket != null && _socket!.connected) {
      final event = isTyping ? 'typing_start' : 'typing_stop';
      _socket!.emit(event, {'matchId': matchId});
    }
  }

  void markMessagesRead(String matchId, List<String> messageIds) {
    if (_socket != null && _socket!.connected) {
      _socket!.emit('mark_messages_read', {
        'matchId': matchId,
        'messageIds': messageIds,
      });
    }
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    developer.log('🔌 [SocketService] Socket disposed');
  }
}
