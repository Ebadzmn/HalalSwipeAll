import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../../core/network/network_caller.dart';

class ChatMessageModel {
  final String id;
  final String matchId;
  final String senderId;
  final String receiverId;
  final String content;
  final String? mediaUrl;
  final bool isMe;
  final String time;
  final DateTime createdAt;
  final bool isRead;

  const ChatMessageModel({
    required this.id,
    required this.matchId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    this.mediaUrl,
    required this.isMe,
    required this.time,
    required this.createdAt,
    this.isRead = false,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json, String currentUserId) {
    final sender = json['senderId'];
    final String senderId = (sender is Map) ? (sender['_id'] ?? sender['id'] ?? '') : (sender?.toString() ?? '');
    final String receiverId = json['receiverId']?.toString() ?? '';
    final String content = json['content']?.toString() ?? '';
    final String? mediaUrl = json['mediaUrl']?.toString();
    final bool isMe = senderId == currentUserId;

    DateTime dt = DateTime.now();
    if (json['createdAt'] != null) {
      try {
        dt = DateTime.parse(json['createdAt'].toString()).toLocal();
      } catch (_) {}
    }

    final int hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final String minute = dt.minute.toString().padLeft(2, '0');
    final String ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final String timeStr = '$hour:$minute $ampm';

    return ChatMessageModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      matchId: json['matchId']?.toString() ?? '',
      senderId: senderId,
      receiverId: receiverId,
      content: content,
      mediaUrl: mediaUrl,
      isMe: isMe,
      time: timeStr,
      createdAt: dt,
      isRead: json['isRead'] == true,
    );
  }
}

class ChatRepository {
  final NetworkCaller _networkCaller;

  ChatRepository([NetworkCaller? networkCaller])
      : _networkCaller = networkCaller ?? NetworkCaller();

  // 1. Fetch Message History
  Future<ApiResponse<dynamic>> getMessages({
    required String matchId,
    int page = 1,
    int limit = 50,
  }) async {
    return await _networkCaller.getRequest<dynamic>(
      endpoint: '${ApiEndpoints.chat}/$matchId',
      queryParams: {
        'page': page,
        'limit': limit,
      },
    );
  }

  // 2. Send Message
  Future<ApiResponse<Map<String, dynamic>>> sendMessage({
    required String matchId,
    required String content,
    String? mediaUrl,
  }) async {
    return await _networkCaller.postRequest<Map<String, dynamic>>(
      endpoint: '${ApiEndpoints.chat}/send',
      body: {
        'matchId': matchId,
        'content': content,
        if (mediaUrl != null && mediaUrl.isNotEmpty) 'mediaUrl': mediaUrl,
      },
    );
  }

  // 3. Upload Media
  Future<ApiResponse<Map<String, dynamic>>> uploadImage({
    required String base64Data,
    String extension = 'jpg',
  }) async {
    return await _networkCaller.postRequest<Map<String, dynamic>>(
      endpoint: ApiEndpoints.uploadMedia,
      body: {
        'base64Data': base64Data,
        'extension': extension,
      },
    );
  }
}
