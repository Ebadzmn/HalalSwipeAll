import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/services/service_locator.dart';
import '../../../core/services/socket_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/safe_image.dart';
import '../../../routes/app_routes.dart';
import '../../profile/data/user_repository.dart';
import '../../profile_setup/controller/profile_setup_controller.dart';
import '../../roadmap/controller/roadmap_controller.dart';
import '../../roadmap/models/roadmap_model.dart';
import '../../roadmap/widgets/report_block_dialog.dart';
import '../../roadmap/widgets/serious_connection_activation_dialog.dart';
import '../data/chat_repository.dart';
import '../data/matching_repository.dart';
import 'audio_call_page.dart';
import 'video_call_page.dart';

class NewMatchItem {
  final String matchId;
  final String userId;
  final String name;
  final String avatarUrl;
  final int compatibilityScore;

  const NewMatchItem({
    required this.matchId,
    required this.userId,
    required this.name,
    required this.avatarUrl,
    required this.compatibilityScore,
  });
}

class ConversationItem {
  final String id;
  final String? partnerUserId;
  final String name;
  final String avatarUrl;
  final String lastMessage;
  final String time;
  final bool isOnline;
  final int unreadCount;
  final String? stageTag;
  final String? nextAction;
  final Color? stageBgColor;
  final Color? stageTextColor;
  final Color? stageDotColor;

  const ConversationItem({
    required this.id,
    this.partnerUserId,
    required this.name,
    required this.avatarUrl,
    required this.lastMessage,
    required this.time,
    this.isOnline = false,
    this.unreadCount = 0,
    this.stageTag,
    this.nextAction,
    this.stageBgColor,
    this.stageTextColor,
    this.stageDotColor,
  });
}

class MessagesPage extends StatefulWidget {
  final bool showAppBar;
  const MessagesPage({super.key, this.showAppBar = false});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  final TextEditingController _searchController = TextEditingController();
  final MatchingRepository _matchingRepo = MatchingRepository(ServiceLocator.networkCaller);

  bool _isLoading = true;
  List<NewMatchItem> _newMatches = [];
  List<ConversationItem> _conversations = [];

  @override
  void initState() {
    super.initState();
    _fetchMatches();
    SocketService().connect();
    SocketService().onNotificationNewMessage = _handleIncomingNotification;
  }

  void _handleIncomingNotification(dynamic data) {
    if (!mounted || data is! Map) return;
    final String matchId = data['matchId']?.toString() ?? '';
    final String senderId = data['senderId']?.toString() ?? '';
    final String content = data['content']?.toString().trim() ?? '';
    final String? mediaUrl = data['mediaUrl']?.toString();
    final String preview = content.isNotEmpty
        ? content
        : (mediaUrl != null && mediaUrl.isNotEmpty ? '📷 Photo' : '');
    if (preview.isEmpty) return;

    final idx = _conversations.indexWhere(
      (c) => c.id == matchId || (senderId.isNotEmpty && c.partnerUserId == senderId),
    );
    if (idx >= 0) {
      setState(() {
        final existing = _conversations[idx];
        final updated = ConversationItem(
          id: existing.id,
          partnerUserId: existing.partnerUserId,
          name: existing.name,
          avatarUrl: existing.avatarUrl,
          lastMessage: preview,
          time: 'Just now',
          isOnline: true,
          unreadCount: existing.unreadCount + 1,
          stageTag: existing.stageTag,
        );
        _conversations.removeAt(idx);
        _conversations.insert(0, updated);
      });
    } else {
      _fetchMatches(silent: true);
    }
  }

  Future<void> _fetchMatches({bool silent = false}) async {
    if (!silent) {
      setState(() => _isLoading = true);
    }
    try {
      await ProfileSetupController().ensureProfileLoaded();
      final res = await _matchingRepo.getMatchesAndConversations();
      if (res.isSuccess && res.data != null) {
        final data = res.data!['data'] ?? res.data!;
        
        final List rawNew = data['newMatches'] ?? [];
        final List rawConv = data['conversations'] ?? [];

        final setupGender = ProfileSetupController().gender.toUpperCase();
        final myGender = (setupGender == 'BROTHER' || setupGender == 'MALE') ? 'MALE' : 'FEMALE';
        bool isOppositeGender(Map partner) {
          final pg = partner['gender']?.toString().toUpperCase() ?? '';
          if (pg.isEmpty) return true;
          final normalizedPg = (pg == 'BROTHER' || pg == 'MALE') ? 'MALE' : 'FEMALE';
          return normalizedPg != myGender;
        }

        final newMatchesList = rawNew
            .where((m) => isOppositeGender(Map<String, dynamic>.from(m['partner'] ?? {})))
            .map((m) {
          final partner = m['partner'] ?? {};
          return NewMatchItem(
            matchId: m['matchId'] ?? '',
            userId: partner['id'] ?? '',
            name: partner['name'] ?? 'Sister',
            avatarUrl: partner['avatarUrl'] ?? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500',
            compatibilityScore: m['compatibilityScore'] ?? 85,
          );
        }).toList();

        final convList = rawConv
            .where((c) => isOppositeGender(Map<String, dynamic>.from(c['partner'] ?? {})))
            .map((c) {
          final partner = c['partner'] ?? {};
          final lastMsg = c['lastMessage'] ?? {};
          return ConversationItem(
            id: c['matchId'] ?? '',
            partnerUserId: partner['id']?.toString(),
            name: partner['name'] ?? 'Partner',
            avatarUrl: partner['avatarUrl'] ?? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500',
            lastMessage: lastMsg['text'] ?? 'As salaamu alaykum',
            time: 'Recently',
            isOnline: partner['isOnline'] == true,
            unreadCount: c['unreadCount'] ?? 0,
            stageTag: 'Nikah Roadmap',
          );
        }).toList();

        final existingMatchIds = convList.map((c) => c.id).toSet();
        for (final m in newMatchesList) {
          if (!existingMatchIds.contains(m.matchId)) {
            convList.insert(
              0,
              ConversationItem(
                id: m.matchId,
                partnerUserId: m.userId,
                name: m.name,
                avatarUrl: m.avatarUrl,
                lastMessage: '✨ New Match! Tap to say As-salamu alaykum',
                time: 'Just now',
                isOnline: true,
                stageTag: 'Stage 1 — Match',
              ),
            );
          }
        }

        if (!mounted) return;
        setState(() {
          _newMatches = newMatchesList;
          _conversations = convList;
          _isLoading = false;
        });
        return;
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _newMatches = [];
      _conversations = [];
      _isLoading = false;
    });
  }

  String _searchQuery = '';

  @override
  void dispose() {
    if (SocketService().onNotificationNewMessage == _handleIncomingNotification) {
      SocketService().onNotificationNewMessage = null;
    }
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: RoadmapController(),
      builder: (context, _) {
        final roadmap = RoadmapController();

        // Build list dynamically checking serious connections from RoadmapController
        final conversations = _conversations.map((c) {
          final conn = roadmap.getConnection(c.id);
          if (conn != null && conn.status != SeriousConnectionStatus.ended) {
            String stageTag = 'Stage ${conn.currentStage.stageNumber} — ${conn.currentStage.title}';
            Color bgColor = const Color(0xFFFDE8EF);
            Color textColor = const Color(0xFF6E0D2A);
            Color dotColor = const Color(0xFF6E0D2A);

            if (conn.currentStage == RoadmapStage.understand) {
              bgColor = const Color(0xFFFEF6E9);
              textColor = const Color(0xFFB45309);
              dotColor = const Color(0xFFD97706);
            } else if (conn.currentStage == RoadmapStage.confirmIntent) {
              bgColor = const Color(0xFFEFF6FF);
              textColor = const Color(0xFF1D4ED8);
              dotColor = const Color(0xFF2563EB);
            } else if (conn.currentStage == RoadmapStage.talkSeriously) {
              bgColor = const Color(0xFFFDE8EF);
              textColor = const Color(0xFF6E0D2A);
              dotColor = const Color(0xFF6E0D2A);
            } else if (conn.currentStage == RoadmapStage.marriageCheckpoint) {
              bgColor = const Color(0xFFF3E8FF);
              textColor = const Color(0xFF7E22CE);
              dotColor = const Color(0xFF9333EA);
            } else if (conn.currentStage == RoadmapStage.involveFamily) {
              bgColor = const Color(0xFFE0F2FE);
              textColor = const Color(0xFF0284C7);
              dotColor = const Color(0xFF0EA5E9);
            } else if (conn.currentStage == RoadmapStage.moveTowardNikah) {
              bgColor = const Color(0xFFECFDF5);
              textColor = const Color(0xFF047857);
              dotColor = const Color(0xFF10B981);
            }

            return ConversationItem(
              id: c.id,
              partnerUserId: c.partnerUserId,
              name: c.name,
              avatarUrl: c.avatarUrl,
              lastMessage: c.lastMessage,
              time: c.time,
              isOnline: c.isOnline,
              unreadCount: c.unreadCount,
              stageTag: stageTag,
              nextAction: conn.nextMeaningfulAction,
              stageBgColor: bgColor,
              stageTextColor: textColor,
              stageDotColor: dotColor,
            );
          }
          return c;
        }).toList();

        final filteredConversations = conversations.where((c) {
          if (_searchQuery.isEmpty) return true;
          return c.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              c.lastMessage.toLowerCase().contains(_searchQuery.toLowerCase());
        }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: widget.showAppBar
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF2C141C)),
                onPressed: () => Navigator.of(context).pop(),
              ),
            )
          : null,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // 2. Large Title "Messages"
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                'Messages',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF5E0B25),
                  letterSpacing: -0.5,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4ECEF),
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF9E8B92),
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          setState(() {
                            _searchQuery = val;
                          });
                        },
                        style: GoogleFonts.inter(
                          fontSize: 14.5,
                          color: const Color(0xFF2C141C),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search conversations...',
                          hintStyle: GoogleFonts.inter(
                            fontSize: 14.5,
                            color: const Color(0xFF9E8B92),
                            fontWeight: FontWeight.w400,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    if (_searchQuery.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                        child: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: Color(0xFF9E8B92),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // 4. New Matches Story Bar
            if (_newMatches.isNotEmpty) ...[
              _buildNewMatchesSection(),
              const SizedBox(height: 14),
            ],

            // 5. Active Conversations Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 4),
              child: Text(
                'Conversations',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2C141C),
                ),
              ),
            ),

            // 6. Conversations List with RefreshIndicator
            Expanded(
              child: RefreshIndicator(
                color: const Color(0xFF6E0D2A),
                backgroundColor: Colors.white,
                onRefresh: _fetchMatches,
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF6E0D2A),
                        ),
                      )
                    : filteredConversations.isEmpty
                        ? LayoutBuilder(
                            builder: (context, constraints) => SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.forum_outlined, size: 48, color: Color(0xFFD4C5CA)),
                                      const SizedBox(height: 12),
                                      Text(
                                        'No conversations yet',
                                        style: GoogleFonts.inter(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF6E5E64),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Match with someone on Discovery to start chatting!',
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          color: const Color(0xFF9E8B92),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )
                        : ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8.0),
                            itemCount: filteredConversations.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 6),
                            itemBuilder: (context, index) {
                              final item = filteredConversations[index];
                              return _buildConversationTile(context, item);
                            },
                          ),
              ),
            ),
          ],
        ),
      ),
    );
      },
    );
  }

  Widget _buildNewMatchesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'New Matches',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2C141C),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDE8EF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${_newMatches.length} new',
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF6E0D2A),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 100,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _newMatches.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final match = _newMatches[index];
              return GestureDetector(
                onTap: () {
                  _openChatDetail(
                    context,
                    ConversationItem(
                      id: match.matchId,
                      partnerUserId: match.userId,
                      name: match.name,
                      avatarUrl: match.avatarUrl,
                      lastMessage: 'Say As salaamu alaykum to start!',
                      time: 'Just now',
                      isOnline: true,
                    ),
                  );
                },
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFE83D6D),
                              width: 2.2,
                            ),
                          ),
                          child: ClipOval(
                            child: SafeImage.networkOrFile(
                              match.avatarUrl,
                              fit: BoxFit.cover,
                              fallbackWidget: Container(
                                color: const Color(0xFFF2E7EA),
                                child: const Icon(Icons.person, color: Color(0xFF6E0D2A)),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6E0D2A),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${match.compatibilityScore}%',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: 64,
                      child: Text(
                        match.name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C141C),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildConversationTile(BuildContext context, ConversationItem item) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          _openChatDetail(context, item);
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 12.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. Avatar with Online Badge
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFF7DDE4),
                        width: 2.0,
                      ),
                    ),
                    child: ClipOval(
                      child: SafeImage.networkOrFile(
                        item.avatarUrl,
                        fit: BoxFit.cover,
                        fallbackWidget: Container(
                          color: const Color(0xFFF2E7EA),
                          child: const Icon(
                            Icons.person_rounded,
                            color: Color(0xFF6E0D2A),
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (item.isOnline)
                    Positioned(
                      bottom: 1,
                      right: 1,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981), // Emerald Green
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 2.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),

              // 2. Center Column: Name, Tag, Message
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name & Timestamp Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.name,
                          style: GoogleFonts.inter(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2C141C),
                          ),
                        ),
                        Text(
                          item.time,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: item.unreadCount > 0
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: item.unreadCount > 0
                                ? const Color(0xFF2C141C)
                                : const Color(0xFF9E8B92),
                          ),
                        ),
                      ],
                    ),

                    // Roadmap / Stage Tag & Single Next Action
                    if (item.stageTag != null) ...[
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: item.stageBgColor ?? const Color(0xFFFDE8EF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: item.stageDotColor ?? const Color(0xFF6E0D2A),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  item.stageTag!,
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: item.stageTextColor ?? const Color(0xFF6E0D2A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (item.nextAction != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.arrow_forward_rounded, size: 10, color: Color(0xFF64748B)),
                                  const SizedBox(width: 4),
                                  Text(
                                    item.nextAction!,
                                    style: GoogleFonts.inter(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF475569),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 4),

                    // Last Message & Unread Count Badge
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.lastMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: item.unreadCount > 0
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: item.unreadCount > 0
                                  ? const Color(0xFF2C141C)
                                  : const Color(0xFF6E5E64),
                            ),
                          ),
                        ),
                        if (item.unreadCount > 0)
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Color(0xFF5E0B25), // Dark Burgundy
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${item.unreadCount}',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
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

  Future<void> _openChatDetail(BuildContext context, ConversationItem item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ChatDetailPage(item: item),
      ),
    );
    if (mounted) {
      _fetchMatches(silent: true);
    }
  }
}

class ChatDetailPage extends StatefulWidget {
  final ConversationItem item;

  const ChatDetailPage({super.key, required this.item});

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> with TickerProviderStateMixin {
  final TextEditingController _msgInputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ChatRepository _chatRepo = ChatRepository(ServiceLocator.networkCaller);

  final List<ChatMessageModel> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  String _currentUserId = '';
  bool _isPartnerTyping = false;
  Timer? _typingTimer;
  Timer? _partnerTypingDebounce;
  XFile? _selectedImage;

  void _removeSelectedImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  @override
  void initState() {
    super.initState();
    _initChat();
    _setupSocket();
  }

  void _setupSocket() {
    ServiceLocator.socketService.connect();
    ServiceLocator.socketService.joinMatchChat(widget.item.id);

    // Real-time message listener
    ServiceLocator.socketService.onNewMessage = (data) {
      if (data != null && mounted) {
        try {
          final msgMap = Map<String, dynamic>.from(data is Map ? data : {});
          final matchId = msgMap['matchId']?.toString() ?? '';
          if (matchId == widget.item.id) {
            final newMsg = ChatMessageModel.fromJson(msgMap, _currentUserId);
            final existingIndex = _messages.indexWhere((m) =>
                m.id == newMsg.id ||
                (m.isMe &&
                    m.id.startsWith('local_') &&
                    (m.content == newMsg.content || (m.mediaUrl != null && newMsg.mediaUrl != null))));

            setState(() {
              _isPartnerTyping = false;
              if (existingIndex >= 0) {
                _messages[existingIndex] = newMsg;
              } else {
                _messages.add(newMsg);
              }
            });
            _scrollToBottom();
          }
        } catch (err) {
          debugPrint('❌ [Socket] Error handling new_message: $err');
        }
      }
    };

    // Real-time typing listener
    ServiceLocator.socketService.onUserTyping = (data) {
      if (data != null && mounted) {
        try {
          final map = Map<String, dynamic>.from(data is Map ? data : {});
          final matchId = map['matchId']?.toString() ?? '';
          final isTyping = map['isTyping'] == true;
          final senderUserId = map['userId']?.toString() ?? '';

          if (matchId == widget.item.id && senderUserId != _currentUserId) {
            _partnerTypingDebounce?.cancel();
            setState(() {
              _isPartnerTyping = isTyping;
            });
            if (isTyping) {
              _scrollToBottom();
              _partnerTypingDebounce = Timer(const Duration(seconds: 4), () {
                if (mounted) setState(() => _isPartnerTyping = false);
              });
            }
          }
        } catch (_) {}
      }
    };
  }

  Future<void> _initChat() async {
    _currentUserId = StorageService().getUserId() ?? '';
    try {
      if (_currentUserId.isEmpty) {
        final profileRes = await UserRepository(ServiceLocator.networkCaller).getProfile();
        if (profileRes.isSuccess && profileRes.data != null) {
          final data = profileRes.data!['data'] ?? profileRes.data!;
          final String? uId = data['userId']?.toString() ??
              (data['user'] is Map ? data['user']['_id']?.toString() ?? data['user']['id']?.toString() : null) ??
              data['_id']?.toString() ??
              data['id']?.toString();
          if (uId != null && uId.isNotEmpty) {
            _currentUserId = uId;
            StorageService().saveUserId(uId);
          }
        }
      }
    } catch (_) {}
    await _loadMessages();
  }

  Future<void> _loadMessages() async {
    try {
      final res = await _chatRepo.getMessages(matchId: widget.item.id);
      if (res.isSuccess && res.data != null) {
        dynamic raw = res.data;
        if (raw is Map && raw.containsKey('data')) {
          raw = raw['data'];
        }
        final List rawList = raw is List ? raw : [];
        final parsed = rawList
            .map((m) => ChatMessageModel.fromJson(
                Map<String, dynamic>.from(m is Map ? m : {}), _currentUserId))
            .toList();

        if (mounted) {
          setState(() {
            _messages.clear();
            _messages.addAll(parsed);
            _isLoading = false;
          });
          _scrollToBottom();
          return;
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        if (_messages.isEmpty && widget.item.lastMessage.isNotEmpty) {
          _messages.add(
            ChatMessageModel(
              id: 'initial',
              matchId: widget.item.id,
              senderId: 'partner',
              receiverId: _currentUserId,
              content: widget.item.lastMessage,
              isMe: false,
              time: widget.item.time,
              createdAt: DateTime.now(),
            ),
          );
        }
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _onTextChanged(String text) {
    if (text.trim().isNotEmpty) {
      if (_typingTimer == null || !_typingTimer!.isActive) {
        ServiceLocator.socketService.sendTyping(widget.item.id, true);
      }
      _typingTimer?.cancel();
      _typingTimer = Timer(const Duration(seconds: 2), () {
        ServiceLocator.socketService.sendTyping(widget.item.id, false);
      });
    } else {
      _typingTimer?.cancel();
      ServiceLocator.socketService.sendTyping(widget.item.id, false);
    }
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _partnerTypingDebounce?.cancel();
    ServiceLocator.socketService.sendTyping(widget.item.id, false);
    ServiceLocator.socketService.leaveMatchChat(widget.item.id);
    ServiceLocator.socketService.onNewMessage = null;
    ServiceLocator.socketService.onUserTyping = null;
    _msgInputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickMedia(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (image == null) return;

      setState(() {
        _selectedImage = image;
      });
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not select photo: $e')),
        );
      }
    }
  }

  void _showMediaOptionsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Send Halal Media',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2C141C),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Photos are sent with modesty & respectful intentions',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF9E8B92),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDE8EF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.photo_library_rounded, color: Color(0xFF6E0D2A)),
                ),
                title: Text('Gallery', style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14.5)),
                subtitle: Text('Choose a photo from device', style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF9E8B92))),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickMedia(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDE8EF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF6E0D2A)),
                ),
                title: Text('Camera', style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14.5)),
                subtitle: Text('Take a live modest photo', style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF9E8B92))),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickMedia(ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendMessage() async {
    final text = _msgInputController.text.trim();
    final imageToSend = _selectedImage;

    if ((text.isEmpty && imageToSend == null) || _isSending) return;

    _msgInputController.clear();
    setState(() {
      _selectedImage = null;
    });

    final now = DateTime.now();
    final int hour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final String minute = now.minute.toString().padLeft(2, '0');
    final String ampm = now.hour >= 12 ? 'PM' : 'AM';

    final tempLocalId = 'local_${DateTime.now().millisecondsSinceEpoch}';
    final contentText = text.isNotEmpty ? text : (imageToSend != null ? '📷 Photo' : '');

    // Optimistic local add
    final tempMsg = ChatMessageModel(
      id: tempLocalId,
      matchId: widget.item.id,
      senderId: _currentUserId,
      receiverId: '',
      content: contentText,
      mediaUrl: imageToSend?.path,
      isMe: true,
      time: '$hour:$minute $ampm',
      createdAt: now,
    );

    setState(() {
      _messages.add(tempMsg);
      _isSending = true;
    });
    _scrollToBottom();

    try {
      String? finalMediaUrl;

      // 1. Upload media if attached
      if (imageToSend != null) {
        try {
          final bytes = await File(imageToSend.path).readAsBytes();
          final base64String = base64Encode(bytes);
          final extension = imageToSend.path.split('.').last.toLowerCase();

          debugPrint('📤 [MediaUpload] Starting upload of ${bytes.length} bytes (ext: $extension)...');

          final uploadRes = await _chatRepo.uploadImage(
            base64Data: base64String,
            extension: extension.isNotEmpty ? extension : 'jpg',
          );

          debugPrint('📥 [MediaUpload] Response success: ${uploadRes.isSuccess}, data: ${uploadRes.data}');

          if (uploadRes.isSuccess && uploadRes.data != null) {
            final data = uploadRes.data!['data'] ?? uploadRes.data!;
            final serverUrl = data['url']?.toString();
            if (serverUrl != null && serverUrl.isNotEmpty) {
              finalMediaUrl = serverUrl;
              debugPrint('✅ [MediaUpload] Final media URL: $finalMediaUrl');
            }
          }
        } catch (uploadErr) {
          debugPrint('❌ [MediaUpload] Error uploading image: $uploadErr');
        }
      }

      // 2. Send message
      debugPrint('📨 [ChatMessage] Sending message with mediaUrl: $finalMediaUrl');
      final res = await _chatRepo.sendMessage(
        matchId: widget.item.id,
        content: contentText,
        mediaUrl: finalMediaUrl,
      );
      debugPrint('📩 [ChatMessage] Send message result success: ${res.isSuccess}');

      if (res.isSuccess && res.data != null && mounted) {
        final raw = res.data!['data'] ?? res.data!;
        final serverMsg = ChatMessageModel.fromJson(
            Map<String, dynamic>.from(raw is Map ? raw : {}), _currentUserId);
        setState(() {
          final idx = _messages.indexWhere((m) => m.id == tempLocalId);
          if (idx >= 0) {
            _messages[idx] = serverMsg;
          }
        });
      } else if (!res.isSuccess && mounted) {
        // Not delivered: drop the optimistic bubble so it does not look sent.
        setState(() => _messages.removeWhere((m) => m.id == tempLocalId));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res.message ?? 'Could not send message. Please retry.'),
            backgroundColor: const Color(0xFF6E0D2A),
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ [ChatMessage] Error sending message: $e');
      if (mounted) {
        setState(() => _messages.removeWhere((m) => m.id == tempLocalId));
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  void _showPartnerQuickProfile(BuildContext context) {
    final roadmap = RoadmapController();
    final connection = roadmap.getConnection(widget.item.id);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Color(0x336E0D2A),
                blurRadius: 20,
                offset: Offset(0, -4),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle
              Container(
                width: 40,
                height: 4.5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5D5DA),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              // Partner Avatar with Golden Rose Ring
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFD4AF37), Color(0xFF8C1436), Color(0xFFF3A683)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF8C1436).withValues(alpha: 0.22),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(3),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(2.5),
                      child: ClipOval(
                        child: SafeImage.networkOrFile(
                          widget.item.avatarUrl,
                          fit: BoxFit.cover,
                          fallbackWidget: const Icon(Icons.person, size: 40, color: Color(0xFF8C1436)),
                        ),
                      ),
                    ),
                  ),
                  if (widget.item.isOnline)
                    Positioned(
                      bottom: 2,
                      right: 2,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF10B981).withValues(alpha: 0.6),
                              blurRadius: 5,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              // Name + Verification
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.item.name,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 19.5,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF230E16),
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.verified_rounded, color: Color(0xFFD97706), size: 18),
                ],
              ),
              const SizedBox(height: 6),
              // Status Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: widget.item.isOnline
                      ? const Color(0xFF10B981).withValues(alpha: 0.1)
                      : const Color(0xFF8C1436).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6.5,
                      height: 6.5,
                      decoration: BoxDecoration(
                        color: widget.item.isOnline ? const Color(0xFF10B981) : const Color(0xFF8C1436),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      widget.item.isOnline ? 'Active Now' : 'Wali Supervised Connection',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: widget.item.isOnline ? const Color(0xFF059669) : const Color(0xFF8C1436),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Quick Actions Row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _quickActionPill(
                    icon: Icons.call_rounded,
                    label: 'Audio Call',
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => AudioCallPage(item: widget.item)));
                    },
                  ),
                  const SizedBox(width: 12),
                  _quickActionPill(
                    icon: Icons.videocam_rounded,
                    label: 'Video Call',
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => VideoCallPage(item: widget.item)));
                    },
                  ),
                  const SizedBox(width: 12),
                  _quickActionPill(
                    icon: Icons.favorite_rounded,
                    label: 'Roadmap',
                    color: const Color(0xFFD4AF37),
                    textColor: const Color(0xFF6E0D2A),
                    onTap: () {
                      Navigator.pop(ctx);
                      if (connection != null && connection.status != SeriousConnectionStatus.ended) {
                        Navigator.of(context).pushNamed(AppRoutes.roadmap, arguments: connection.connectionId);
                      } else {
                        SeriousConnectionActivationDialog.show(
                          context,
                          partnerName: widget.item.name,
                          partnerPhoto: widget.item.avatarUrl,
                          onConfirmStart: () async {
                            final res = await roadmap.requestRoadmapStart(widget.item.id);
                            if (!context.mounted) return;
                            showRoadmapResultSnackBar(context, res);
                            if (res.success && res.advancedToNextStage) {
                              final newConn = roadmap.activateSeriousConnection(
                                connectionId: widget.item.id,
                                partnerId: widget.item.partnerUserId ?? widget.item.id,
                                partnerName: widget.item.name,
                                partnerPhoto: widget.item.avatarUrl,
                              );
                              Navigator.of(context).pushNamed(AppRoutes.roadmap, arguments: newConn.connectionId);
                            }
                          },
                        );
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Safety Info Banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF2F5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF0D5DE)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined, color: Color(0xFF8C1436), size: 19),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Halal Matrimony: Conversations are respectful and monitored under Islamic etiquette.',
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          color: const Color(0xFF6E0D2A),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _quickActionPill({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
    Color? textColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          decoration: BoxDecoration(
            color: color?.withValues(alpha: 0.12) ?? const Color(0xFFFAF2F5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color?.withValues(alpha: 0.4) ?? const Color(0xFFF2DFE5),
              width: 1.2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: textColor ?? const Color(0xFF8C1436), size: 19),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: textColor ?? const Color(0xFF8C1436),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF8F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.2),
          child: Container(
            height: 1.2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Color(0xFFF0D5DE),
                  Color(0xFFD4AF37),
                  Color(0xFFF0D5DE),
                  Colors.transparent,
                ],
                stops: [0.0, 0.2, 0.5, 0.8, 1.0],
              ),
            ),
          ),
        ),
        leadingWidth: 50,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFFFFF), Color(0xFFFAF2F5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFF2DFE5), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6E0D2A).withValues(alpha: 0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF6E0D2A), size: 15),
                  ),
                ),
              ),
            ),
          ),
        ),
        titleSpacing: 2,
        title: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _showPartnerQuickProfile(context),
            borderRadius: BorderRadius.circular(12),
            splashColor: const Color(0xFF8C1436).withValues(alpha: 0.08),
            highlightColor: const Color(0xFF8C1436).withValues(alpha: 0.04),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  // Luxury Dual-Ring Avatar
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2.2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFFD4AF37), Color(0xFF8C1436), Color(0xFFF3A683)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF6E0D2A).withValues(alpha: 0.14),
                              blurRadius: 7,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(1.5),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 18.5,
                            backgroundColor: const Color(0xFFFDE8EF),
                            backgroundImage: SafeImage.provider(widget.item.avatarUrl),
                          ),
                        ),
                      ),
                      if (widget.item.isOnline)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.7),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                widget.item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF230E16),
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.verified_rounded, color: Color(0xFFD97706), size: 14.5),
                          ],
                        ),
                        const SizedBox(height: 1.5),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          layoutBuilder: (currentChild, previousChildren) => Stack(
                            alignment: Alignment.centerLeft,
                            children: <Widget>[
                              ...previousChildren,
                              if (currentChild != null) currentChild,
                            ],
                          ),
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.25),
                                end: Offset.zero,
                              ).animate(anim),
                              child: child,
                            ),
                          ),
                          child: _isPartnerTyping
                              ? Container(
                                  key: const ValueKey('typing'),
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF8C1436).withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'typing',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF8C1436),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      _MiniHeaderTypingDots(),
                                    ],
                                  ),
                                )
                              : Row(
                                  key: const ValueKey('status'),
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (widget.item.isOnline) ...[
                                      Container(
                                        margin: const EdgeInsets.only(right: 5),
                                        width: 7,
                                        height: 7,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF10B981),
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF10B981).withValues(alpha: 0.6),
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Flexible(
                                        child: Text(
                                          'Active now',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.5,
                                            color: const Color(0xFF059669),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ] else ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF6E0D2A).withValues(alpha: 0.06),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.verified_user_rounded, size: 10, color: Color(0xFF8C1436)),
                                            const SizedBox(width: 3),
                                            Flexible(
                                              child: Text(
                                                'Wali Monitored',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 10.5,
                                                  color: const Color(0xFF8C1436),
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          // Audio Call Button
          Container(
            width: 37,
            height: 37,
            margin: const EdgeInsets.only(right: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFFFFF), Color(0xFFFAF2F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFF2DFE5), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6E0D2A).withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 37, minHeight: 37),
              icon: const Icon(Icons.call_rounded, color: Color(0xFF6E0D2A), size: 17),
              tooltip: 'Audio Call',
              onPressed: () async {
                final result = await Navigator.of(context).push<String>(
                  MaterialPageRoute(
                    builder: (context) => AudioCallPage(item: widget.item),
                  ),
                );
                if (result != null) {
                  setState(() {
                    _messages.add(
                      ChatMessageModel(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        matchId: widget.item.id,
                        senderId: _currentUserId,
                        receiverId: '',
                        content: '📞 $result',
                        isMe: true,
                        time: 'Just now',
                        createdAt: DateTime.now(),
                      ),
                    );
                  });
                  _scrollToBottom();
                }
              },
            ),
          ),
          // Video Call Button
          Container(
            width: 37,
            height: 37,
            margin: const EdgeInsets.only(right: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFFFFF), Color(0xFFFAF2F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFF2DFE5), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6E0D2A).withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 37, minHeight: 37),
              icon: const Icon(Icons.videocam_rounded, color: Color(0xFF6E0D2A), size: 18),
              tooltip: 'Video Call',
              onPressed: () async {
                final result = await Navigator.of(context).push<String>(
                  MaterialPageRoute(
                    builder: (context) => VideoCallPage(item: widget.item),
                  ),
                );
                if (result != null) {
                  setState(() {
                    _messages.add(
                      ChatMessageModel(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        matchId: widget.item.id,
                        senderId: _currentUserId,
                        receiverId: '',
                        content: '📹 $result',
                        isMe: true,
                        time: 'Just now',
                        createdAt: DateTime.now(),
                      ),
                    );
                  });
                  _scrollToBottom();
                }
              },
            ),
          ),
          // Safety Actions & Menu
          Container(
            width: 37,
            height: 37,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFFFFF), Color(0xFFFAF2F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFF2DFE5), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6E0D2A).withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 37, minHeight: 37),
              icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF6E0D2A), size: 19),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              onSelected: (val) {
                if (val == 'roadmap') {
                  final roadmap = RoadmapController();
                  final connection = roadmap.getConnection(widget.item.id);
                  if (connection != null && connection.status != SeriousConnectionStatus.ended) {
                    Navigator.of(context).pushNamed(AppRoutes.roadmap, arguments: connection.connectionId);
                  } else {
                    SeriousConnectionActivationDialog.show(
                      context,
                      partnerName: widget.item.name,
                      partnerPhoto: widget.item.avatarUrl,
                      onConfirmStart: () async {
                        final res = await roadmap.requestRoadmapStart(widget.item.id);
                        if (!context.mounted) return;
                        showRoadmapResultSnackBar(context, res);
                        if (res.success && res.advancedToNextStage) {
                          final newConn = roadmap.activateSeriousConnection(
                            connectionId: widget.item.id,
                            partnerId: widget.item.partnerUserId ?? widget.item.id,
                            partnerName: widget.item.name,
                            partnerPhoto: widget.item.avatarUrl,
                          );
                          Navigator.of(context).pushNamed(AppRoutes.roadmap, arguments: newConn.connectionId);
                        }
                      },
                    );
                  }
                } else if (val == 'wali') {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Wali chaperone mode active & conversations are halal monitored.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } else if (val == 'safety') {
                  ReportBlockDialog.show(
                    context,
                    userName: widget.item.name,
                    onReport: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Report received for ${widget.item.name}. Moderation will investigate.')),
                      );
                    },
                    onBlock: () {
                      RoadmapController().endConnection(widget.item.id, privateReason: 'Blocked');
                      Navigator.of(context).pop();
                    },
                  );
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'roadmap',
                  child: Row(
                    children: [
                      Icon(Icons.favorite_rounded, color: Color(0xFF6E0D2A), size: 18),
                      SizedBox(width: 8),
                      Text('Nikah Roadmap', style: TextStyle(fontSize: 13.5)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'wali',
                  child: Row(
                    children: [
                      Icon(Icons.shield_outlined, color: Color(0xFF10B981), size: 18),
                      SizedBox(width: 8),
                      Text('Wali Chaperone Info', style: TextStyle(fontSize: 13.5)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'safety',
                  child: Row(
                    children: [
                      Icon(Icons.security_rounded, color: Color(0xFFDC2626), size: 18),
                      SizedBox(width: 8),
                      Text('Safety (Report / Block)', style: TextStyle(fontSize: 13.5, color: Color(0xFFDC2626))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: RoadmapController(),
        builder: (context, _) {
          final roadmap = RoadmapController();
          final connection = roadmap.getConnection(widget.item.id);

          return Column(
            children: [
              if (connection != null && connection.status != SeriousConnectionStatus.ended)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.of(context).pushNamed(AppRoutes.roadmap, arguments: connection.connectionId);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF380616), Color(0xFF5C0C25), Color(0xFF7A1233)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFD4AF37).withValues(alpha: 0.4),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF380616).withValues(alpha: 0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                // Glowing gold/rose badge
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFFFFF0D4), Color(0xFFFFDF9E)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFD4AF37).withValues(alpha: 0.45),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Center(
                                    child: Icon(Icons.favorite_rounded, color: Color(0xFF6E0D2A), size: 18),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 1.5),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFD4AF37).withValues(alpha: 0.25),
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(
                                                color: const Color(0xFFD4AF37).withValues(alpha: 0.65),
                                                width: 0.8,
                                              ),
                                            ),
                                            child: Text(
                                              'STAGE ${connection.currentStage.stageNumber}/7',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w800,
                                                color: const Color(0xFFFDE68A),
                                                letterSpacing: 0.6,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              connection.currentStage.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        connection.currentStage == RoadmapStage.talkSeriously
                                            ? '${connection.completedTopicsCount} of 8 topics completed • Tap to continue'
                                            : '${connection.nextMeaningfulAction} • Tap to view',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.inter(
                                          fontSize: 11.0,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFFFDE8EF),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 0.8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'View',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 9),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Micro progress bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: LinearProgressIndicator(
                                value: connection.currentStage.stageNumber / 7.0,
                                backgroundColor: Colors.white.withValues(alpha: 0.16),
                                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFDE68A)),
                                minHeight: 3.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              else
                // Start Nikah Roadmap Banner when connection is not yet started or ended
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        SeriousConnectionActivationDialog.show(
                          context,
                          partnerName: widget.item.name,
                          partnerPhoto: widget.item.avatarUrl,
                          onConfirmStart: () async {
                            final res = await roadmap.requestRoadmapStart(widget.item.id);
                            if (!context.mounted) return;
                            showRoadmapResultSnackBar(context, res);
                            if (res.success && res.advancedToNextStage) {
                              final newConn = roadmap.activateSeriousConnection(
                                connectionId: widget.item.id,
                                partnerId: widget.item.partnerUserId ?? widget.item.id,
                                partnerName: widget.item.name,
                                partnerPhoto: widget.item.avatarUrl,
                              );
                              Navigator.of(context).pushNamed(AppRoutes.roadmap, arguments: newConn.connectionId);
                            }
                          },
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFF7F9), Color(0xFFFDF0F4)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFF0D5DE),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF6E0D2A).withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [Color(0xFFFDE8EF), Color(0xFFF9D1DC)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: const Center(
                                child: Icon(Icons.stars_rounded, color: Color(0xFF6E0D2A), size: 19),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Start Nikah Roadmap',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF2C141C),
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    'Begin 7-stage marriage journey with ${widget.item.name}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: const Color(0xFF8B3A54),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF6E0D2A), Color(0xFF90183E)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF6E0D2A).withValues(alpha: 0.25),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Begin',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 12),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF6E0D2A),
                          strokeWidth: 2.5,
                        ),
                      )
                    : Container(
                        decoration: const BoxDecoration(
                          color: Color(0xFFFAF6F7),
                        ),
                        child: RefreshIndicator(
                          color: const Color(0xFF6E0D2A),
                          backgroundColor: Colors.white,
                          onRefresh: _loadMessages,
                          child: ListView.builder(
                            controller: _scrollController,
                            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            itemCount: _messages.length + (_isPartnerTyping ? 1 : 0),
                          itemBuilder: (context, index) {
                            // Premium Typing Indicator Bubble at bottom
                            if (_isPartnerTyping && index == _messages.length) {
                              return _PremiumTypingBubble(
                                partnerName: widget.item.name,
                                partnerAvatarUrl: widget.item.avatarUrl,
                              );
                            }

                            final msg = _messages[index];
                            final isMe = msg.isMe;

                            return TweenAnimationBuilder<double>(
                              duration: const Duration(milliseconds: 280),
                              tween: Tween(begin: 0.0, end: 1.0),
                              curve: Curves.easeOutQuart,
                              builder: (context, val, child) {
                                return Opacity(
                                  opacity: val,
                                  child: Transform.translate(
                                    offset: Offset(0, (1 - val) * 14),
                                    child: child,
                                  ),
                                );
                              },
                              child: Align(
                                alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  constraints: BoxConstraints(
                                    maxWidth: MediaQuery.of(context).size.width * 0.78,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: isMe
                                        ? const LinearGradient(
                                            colors: [Color(0xFF6E0D2A), Color(0xFF90183E)],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          )
                                        : null,
                                    color: isMe ? null : Colors.white,
                                    borderRadius: BorderRadius.only(
                                      topLeft: const Radius.circular(20),
                                      topRight: const Radius.circular(20),
                                      bottomLeft: Radius.circular(isMe ? 20 : 4),
                                      bottomRight: Radius.circular(isMe ? 4 : 20),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: isMe
                                            ? const Color(0xFF6E0D2A).withValues(alpha: 0.16)
                                            : Colors.black.withValues(alpha: 0.04),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.only(
                                      topLeft: const Radius.circular(20),
                                      topRight: const Radius.circular(20),
                                      bottomLeft: Radius.circular(isMe ? 20 : 4),
                                      bottomRight: Radius.circular(isMe ? 4 : 20),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                      children: [
                                        // Clean Full-Width Photo Preview
                                        if (msg.mediaUrl != null && msg.mediaUrl!.isNotEmpty) ...[
                                          GestureDetector(
                                            onTap: () => _showFullScreenImage(context, msg.mediaUrl!),
                                            child: Hero(
                                              tag: 'photo_${msg.id}',
                                              child: SafeImage.networkOrFile(
                                                msg.mediaUrl,
                                                width: double.infinity,
                                                height: 230,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                        ],
                                        if (msg.content.isNotEmpty && msg.content != '📷 Photo') ...[
                                          () {
                                            final isCallLog = msg.content.startsWith('📹') || msg.content.startsWith('📞');
                                            final isMissed = msg.content.toLowerCase().contains('missed');
                                            final isVideo = msg.content.startsWith('📹');

                                            if (isCallLog) {
                                              return Container(
                                                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                decoration: BoxDecoration(
                                                  color: isMe
                                                      ? Colors.white.withValues(alpha: 0.15)
                                                      : (isMissed ? const Color(0xFFFEE2E2) : const Color(0xFFF3E8FF)),
                                                  borderRadius: BorderRadius.circular(14),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Container(
                                                      width: 32,
                                                      height: 32,
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        color: isMe
                                                            ? Colors.white.withValues(alpha: 0.25)
                                                            : (isMissed ? const Color(0xFFEF4444) : const Color(0xFF8C1436)),
                                                      ),
                                                      child: Icon(
                                                        isVideo ? Icons.videocam_rounded : Icons.call_rounded,
                                                        color: Colors.white,
                                                        size: 16,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Flexible(
                                                      child: Text(
                                                        msg.content,
                                                        style: GoogleFonts.plusJakartaSans(
                                                          fontSize: 13.5,
                                                          height: 1.3,
                                                          fontWeight: FontWeight.w600,
                                                          color: isMe
                                                              ? Colors.white
                                                              : (isMissed ? const Color(0xFFB91C1C) : const Color(0xFF6E0D2A)),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }

                                            return Padding(
                                              padding: (msg.mediaUrl != null && msg.mediaUrl!.isNotEmpty)
                                                  ? const EdgeInsets.fromLTRB(16, 10, 16, 2)
                                                  : const EdgeInsets.fromLTRB(16, 12, 16, 4),
                                              child: Text(
                                                msg.content,
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 15.0,
                                                  height: 1.42,
                                                  fontWeight: isMe ? FontWeight.w500 : FontWeight.w400,
                                                  color: isMe ? Colors.white : const Color(0xFF1E0E14),
                                                  letterSpacing: -0.15,
                                                ),
                                              ),
                                            );
                                          }(),
                                        ],
                                        Padding(
                                          padding: (msg.mediaUrl != null && msg.mediaUrl!.isNotEmpty && msg.content.isEmpty)
                                              ? const EdgeInsets.fromLTRB(10, 4, 12, 6)
                                              : const EdgeInsets.fromLTRB(16, 0, 14, 8),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                msg.time,
                                                style: GoogleFonts.inter(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w500,
                                                  color: isMe
                                                      ? Colors.white.withValues(alpha: 0.72)
                                                      : const Color(0xFFA09096),
                                                ),
                                              ),
                                              if (isMe) ...[
                                                const SizedBox(width: 4),
                                                Icon(
                                                  msg.isRead ? Icons.done_all_rounded : Icons.done_rounded,
                                                  size: 13.5,
                                                  color: msg.isRead ? const Color(0xFF67E8F9) : Colors.white70,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
            ),
          // Premium Bottom Input Bar with Attached Image Preview
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6E0D2A).withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. Attached Image Thumbnail Preview before sending
                  if (_selectedImage != null)
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                      alignment: Alignment.centerLeft,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFF6E0D2A).withValues(alpha: 0.2), width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                File(_selectedImage!.path),
                                width: 72,
                                height: 72,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            top: -6,
                            right: -6,
                            child: GestureDetector(
                              onTap: _removeSelectedImage,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF2C141C),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close_rounded, color: Colors.white, size: 14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // 2. Input Row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        // Attachment / Media Action Button
                        Container(
                          decoration: BoxDecoration(
                            color: _selectedImage != null ? const Color(0xFF6E0D2A) : const Color(0xFFFDF2F5),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.add_photo_alternate_rounded,
                              color: _selectedImage != null ? Colors.white : const Color(0xFF6E0D2A),
                              size: 21,
                            ),
                            tooltip: 'Select Photo',
                            onPressed: _showMediaOptionsSheet,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7EFF2),
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(color: const Color(0xFFEEDFE4), width: 1),
                            ),
                            child: TextField(
                              controller: _msgInputController,
                              onChanged: _onTextChanged,
                              style: GoogleFonts.inter(fontSize: 14.5, color: const Color(0xFF2C141C)),
                              decoration: InputDecoration(
                                hintText: _selectedImage != null ? 'Add a caption or send photo...' : 'Type a halal message...',
                                hintStyle: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: const Color(0xFF9E8B92),
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6E0D2A), Color(0xFF8B1A3C)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6E0D2A).withValues(alpha: 0.35),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.send_rounded, color: Colors.white, size: 19),
                            onPressed: _sendMessage,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
        },
      ),
    );
  }

  void _showFullScreenImage(BuildContext context, String imageUrl) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: Center(
            child: InteractiveViewer(
              child: Hero(
                tag: 'photo_$imageUrl',
                child: SafeImage.networkOrFile(imageUrl, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ================= PREMIUM TYPING INDICATORS =================

class _MiniHeaderTypingDots extends StatefulWidget {
  @override
  State<_MiniHeaderTypingDots> createState() => _MiniHeaderTypingDotsState();
}

class _MiniHeaderTypingDotsState extends State<_MiniHeaderTypingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final t = (_controller.value - (i * 0.18)) % 1.0;
            final bounce = (t > 0 && t < 0.6) ? -math.sin(t * (math.pi / 0.6)) * 2.8 : 0.0;
            final opacity = (t > 0 && t < 0.6) ? 1.0 : 0.35;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 1.2),
              transform: Matrix4.translationValues(0, bounce, 0),
              child: Opacity(
                opacity: opacity,
                child: Container(
                  width: 3.5,
                  height: 3.5,
                  decoration: const BoxDecoration(
                    color: Color(0xFF8C1436),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _PremiumTypingBubble extends StatefulWidget {
  final String partnerName;
  final String? partnerAvatarUrl;

  const _PremiumTypingBubble({
    required this.partnerName,
    this.partnerAvatarUrl,
  });

  @override
  State<_PremiumTypingBubble> createState() => _PremiumTypingBubbleState();
}

class _PremiumTypingBubbleState extends State<_PremiumTypingBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 320),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, val, child) {
        return Opacity(
          opacity: val,
          child: Transform.translate(
            offset: Offset(0, (1 - val) * 10),
            child: child,
          ),
        );
      },
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12, top: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // 1. Partner miniature avatar with verified glowing online ring
              if (widget.partnerAvatarUrl != null && widget.partnerAvatarUrl!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 8, bottom: 2),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(1.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6E0D2A), Color(0xFFD97706)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 13,
                          backgroundColor: const Color(0xFFFDE8EF),
                          backgroundImage: SafeImage.provider(widget.partnerAvatarUrl),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // 2. Premium frosted pill bubble
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                    bottomLeft: Radius.circular(4),
                  ),
                  border: Border.all(
                    color: const Color(0xFFF3E2E8),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6E0D2A).withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Animated subtle pencil icon badge
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDF2F5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        size: 11,
                        color: Color(0xFF6E0D2A),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${widget.partnerName} is typing',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF38121C),
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(width: 8),

                    // 3 animated bouncing dots with smooth sine wave motion & glowing drop shadow
                    AnimatedBuilder(
                      animation: _animController,
                      builder: (context, _) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(3, (i) {
                            final delay = i * 0.18;
                            final t = (_animController.value - delay) % 1.0;
                            final active = t > 0.0 && t < 0.7;
                            final bounce = active ? -math.sin(t * (math.pi / 0.7)) * 4.0 : 0.0;
                            final opacity = active ? 1.0 : 0.4;

                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              transform: Matrix4.translationValues(0, bounce, 0),
                              child: Opacity(
                                opacity: opacity,
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF6E0D2A), Color(0xFF90183E)],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      if (active)
                                        BoxShadow(
                                          color: const Color(0xFF6E0D2A).withValues(alpha: 0.35),
                                          blurRadius: 3,
                                          offset: const Offset(0, 1),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        );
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
}
