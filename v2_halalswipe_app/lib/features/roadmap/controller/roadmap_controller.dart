import 'package:flutter/material.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/services/service_locator.dart';
import '../models/roadmap_model.dart';

class RoadmapActionResult {
  final bool success;
  final bool advancedToNextStage;
  final String message;

  const RoadmapActionResult({
    required this.success,
    this.advancedToNextStage = false,
    this.message = '',
  });
}

void showRoadmapResultSnackBar(BuildContext context, RoadmapActionResult result) {
  if (!context.mounted || result.message.isEmpty) return;
  final Color bgColor = !result.success
      ? const Color(0xFFDC2626)
      : result.advancedToNextStage
          ? const Color(0xFF059669)
          : const Color(0xFF8C1436);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(result.message),
      backgroundColor: bgColor,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

class RoadmapController extends ChangeNotifier {
  static final RoadmapController _instance = RoadmapController._internal();
  factory RoadmapController() => _instance;
  RoadmapController._internal() {
    _initSampleConnections();
  }

  // Active serious connections keyed by connectionId (or partnerId)
  final Map<String, SeriousConnection> _connections = {};
  final Map<String, PrivateUserReflection> _privateReflections = {};
  bool _isLoading = false;

  // Currently inspected connection
  String? _activeConnectionId;

  bool get isLoading => _isLoading;

  SeriousConnection? get activeConnection =>
      _activeConnectionId != null ? _connections[_activeConnectionId] : null;

  PrivateUserReflection get activePrivateReflection =>
      _activeConnectionId != null
          ? (_privateReflections[_activeConnectionId] ?? const PrivateUserReflection())
          : const PrivateUserReflection();

  SeriousConnection? getConnection(String id) => _connections[id];

  PrivateUserReflection getPrivateReflection(String id) =>
      _privateReflections[id] ?? const PrivateUserReflection();

  void setActiveConnection(String connectionId) {
    final hasChanged = _activeConnectionId != connectionId;
    _activeConnectionId = connectionId;
    if (hasChanged) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    }
    fetchRoadmapProgress(connectionId);
  }

  void _initSampleConnections() {
    // Initial sample connection for Amina (Stage 4 - Talk Seriously)
    final aminaConnection = SeriousConnection(
      connectionId: '1',
      partnerId: '1',
      partnerName: 'Amina',
      partnerPhoto:
          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500&auto=format&fit=crop&q=80',
      status: SeriousConnectionStatus.active,
      currentStage: RoadmapStage.talkSeriously,
      completedTopics: {
        Stage4Topic.deen,
        Stage4Topic.children,
        Stage4Topic.finances,
        Stage4Topic.family,
        Stage4Topic.livingArrangements,
      },
      hasRecheckedCompatibility: false,
      waliDetails: const WaliInvitationDetails(
        name: 'Dr. Tariq Rahman',
        relationship: 'Father',
        contactChannel: 'Direct Chaperone Chaperoned',
        isInvitationAccepted: true,
      ),
      startedAt: DateTime.now().subtract(const Duration(days: 14)),
      updatedAt: DateTime.now().subtract(const Duration(minutes: 10)),
    );

    // Initial sample connection for Huda (Stage 2 - Understand)
    final hudaConnection = SeriousConnection(
      connectionId: '2',
      partnerId: '2',
      partnerName: 'Huda',
      partnerPhoto:
          'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=500&auto=format&fit=crop&q=80',
      status: SeriousConnectionStatus.active,
      currentStage: RoadmapStage.understand,
      completedTopics: const {},
      startedAt: DateTime.now().subtract(const Duration(days: 4)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 3)),
    );

    // Initial sample connection for Samiya (Stage 1 - Match)
    final samiyaConnection = SeriousConnection(
      connectionId: '3',
      partnerId: '3',
      partnerName: 'Samiya',
      partnerPhoto:
          'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=500&auto=format&fit=crop&q=80',
      status: SeriousConnectionStatus.active,
      currentStage: RoadmapStage.match,
      completedTopics: const {},
      startedAt: DateTime.now().subtract(const Duration(days: 1)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
    );

    _connections['1'] = aminaConnection;
    _connections['2'] = hudaConnection;
    _connections['3'] = samiyaConnection;

    _privateReflections['1'] = const PrivateUserReflection(
      myTimeline: NikahTimeline.within6Months,
      myIntentAnswer: 'continue',
    );
  }

  /// Fetch roadmap live progress from backend
  Future<void> fetchRoadmapProgress(String matchId) async {
    try {
      _isLoading = true;
      final response = await ServiceLocator.networkCaller.getRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmap(matchId),
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!['data'] ?? response.data!;
        final currentStageNum = data['currentStageNumber'] as int? ?? 1;
        final rawTopics = (data['completedTopics'] as List<dynamic>?) ?? [];
        final rawTopicDetails = (data['topicDetails'] as List<dynamic>?) ?? [];
        final rawHistory = (data['stageHistory'] as List<dynamic>?) ?? [];

        final Set<Stage4Topic> completedTopics = rawTopics
            .map((t) => Stage4Topic.values.firstWhere(
                  (val) => val.name == t.toString(),
                  orElse: () => Stage4Topic.deen,
                ))
            .toSet();

        final Map<Stage4Topic, TopicAgreementDetail> topicDetailsMap = {};
        for (final item in rawTopicDetails) {
          final tKey = item['topicKey']?.toString() ?? '';
          final matchingTopic = Stage4Topic.values.firstWhere(
            (t) => t.name == tKey,
            orElse: () => Stage4Topic.deen,
          );
          final bool myAgreed = item['isMyAgreed'] == true;
          final bool partnerAgreed = item['isPartnerAgreed'] == true;
          if (myAgreed || (myAgreed && partnerAgreed)) {
            completedTopics.add(matchingTopic);
          }
          topicDetailsMap[matchingTopic] = TopicAgreementDetail(
            topic: matchingTopic,
            status: item['status']?.toString() ?? 'PENDING',
            isMyAgreed: myAgreed,
            isPartnerAgreed: partnerAgreed,
            notes: item['notes']?.toString(),
            lastDiscussedAt: item['lastDiscussedAt'] != null
                ? DateTime.tryParse(item['lastDiscussedAt'].toString())
                : null,
          );
        }

        final List<StageHistoryMilestone> stageHistory = [];
        for (final h in rawHistory) {
          final sNum = h['stageNumber'] as int? ?? 1;
          final mappedStage = RoadmapStage.values.firstWhere(
            (s) => s.stageNumber == sNum,
            orElse: () => RoadmapStage.match,
          );
          stageHistory.add(
            StageHistoryMilestone(
              stage: mappedStage,
              title: h['title']?.toString() ?? mappedStage.title,
              startedAt: h['startedAt'] != null
                  ? DateTime.tryParse(h['startedAt'].toString()) ?? DateTime.now()
                  : DateTime.now(),
              completedAt: h['completedAt'] != null
                  ? DateTime.tryParse(h['completedAt'].toString())
                  : null,
              daysSpent: h['daysSpent'] as int? ?? 1,
              isCompleted: h['isCompleted'] == true,
            ),
          );
        }

        final conn = _connections[matchId];
        if (conn != null) {
          final mappedStage = RoadmapStage.values.firstWhere(
            (s) => s.stageNumber == currentStageNum,
            orElse: () => conn.currentStage,
          );

          // Only an upcoming / live meeting counts; completed or cancelled ones are history.
          BarakahRoomMeeting? syncedMeeting;
          final List rawMeetings = data['meetings'] as List? ?? [];
          for (final raw in rawMeetings) {
            if (raw is! Map) continue;
            final m = Map<String, dynamic>.from(raw);
            if (m['isCompleted'] == true || m['isCancelled'] == true) continue;
            final parsedTime = DateTime.tryParse(m['scheduledAt']?.toString() ?? '');
            if (parsedTime == null) continue;
            syncedMeeting = BarakahRoomMeeting(
              meetingId: m['id']?.toString() ?? m['_id']?.toString(),
              scheduledAt: parsedTime.toLocal(),
              meetingTitle: 'Halal Family Introduction & Discussion',
              chaperoneName: m['waliName']?.toString() ?? 'Guardian',
              agendaNote: m['agendaNote']?.toString() ??
                  'Initial respectful family introduction and values conversation.',
              isConfirmed: true,
              isWaliAccepted: m['isInvitationAccepted'] == true,
              isWaliInvited: m['waliInvited'] == true,
            );
            break;
          }

          final Set<String> syncedNikahTasks =
              (data['completedNikahTasks'] as List?)
                      ?.map((e) => e.toString())
                      .toSet() ??
                  conn.completedNikahTasks;

          _connections[matchId] = conn.copyWith(
            currentStage: mappedStage,
            completedTopics: completedTopics,
            completedNikahTasks: syncedNikahTasks,
            topicDetails: topicDetailsMap,
            stageHistory: stageHistory,
            barakahMeeting: syncedMeeting,
            clearBarakahMeeting: syncedMeeting == null,
            daysInCurrentStage: data['daysInCurrentStage'] as int? ?? conn.daysInCurrentStage,
            totalJourneyDays: data['totalDaysInJourney'] as int? ?? conn.totalJourneyDays,
            isMyStageApproved: data['isMyStageApproved'] == true,
            isPartnerStageApproved: data['isPartnerStageApproved'] == true,
            partnerApprovalStatus: data['partnerApprovalStatus']?.toString() ?? 'NEITHER_APPROVED',
            status: data['status'] == 'completed'
                ? SeriousConnectionStatus.completed
                : data['status'] == 'paused'
                    ? SeriousConnectionStatus.paused
                    : SeriousConnectionStatus.active,
          );
        }
      }
    } catch (_) {
      // Keep offline/local state if network call fails
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Activate a new serious exploration connection (mutual agreement)
  SeriousConnection activateSeriousConnection({
    required String connectionId,
    required String partnerId,
    required String partnerName,
    required String partnerPhoto,
  }) {
    final existing = _connections[connectionId];
    if (existing != null) {
      _activeConnectionId = connectionId;
      notifyListeners();
      return existing;
    }

    final newConn = SeriousConnection(
      connectionId: connectionId,
      partnerId: partnerId,
      partnerName: partnerName,
      partnerPhoto: partnerPhoto,
      status: SeriousConnectionStatus.active,
      currentStage: RoadmapStage.match,
      startedAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    _connections[connectionId] = newConn;
    _activeConnectionId = connectionId;
    notifyListeners();
    return newConn;
  }

  /// Request to start the Nikah Roadmap (sends real-time invite to partner)
  Future<RoadmapActionResult> requestRoadmapStart(String matchId) async {
    try {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapRequestStart(matchId),
      );
      if (res.isSuccess && res.data != null) {
        final data = res.data!['data'] ?? res.data!;
        final status = data['roadmapStatus']?.toString() ?? 'PENDING_ACCEPTANCE';
        if (status == 'ACTIVE') {
          return const RoadmapActionResult(
            success: true,
            advancedToNextStage: true,
            message: 'Nikah Roadmap is now active!',
          );
        }
        return const RoadmapActionResult(
          success: true,
          advancedToNextStage: false,
          message: 'Invitation sent! Waiting for your match to accept.',
        );
      }
      return RoadmapActionResult(
        success: false,
        message: res.message ?? 'Could not send Nikah Roadmap request.',
      );
    } catch (_) {
      return const RoadmapActionResult(
        success: false,
        message: 'Could not reach server. Please try again.',
      );
    }
  }

  /// Respond to a partner's Nikah Roadmap start request ('ACCEPT' or 'DECLINE')
  Future<RoadmapActionResult> respondRoadmapStart(
    String matchId, {
    required bool accept,
  }) async {
    try {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapRespondStart(matchId),
        body: {'action': accept ? 'ACCEPT' : 'DECLINE'},
      );
      if (res.isSuccess && res.data != null) {
        if (accept) {
          return const RoadmapActionResult(
            success: true,
            advancedToNextStage: true,
            message: 'Nikah Roadmap started together!',
          );
        }
        return const RoadmapActionResult(
          success: true,
          advancedToNextStage: false,
          message: 'Response sent. You can start whenever you feel ready.',
        );
      }
      return RoadmapActionResult(
        success: false,
        message: res.message ?? 'Could not send response. Please try again.',
      );
    } catch (_) {
      return const RoadmapActionResult(
        success: false,
        message: 'Could not reach server. Please try again.',
      );
    }
  }

  /// Advance to a specific stage by approving the current stage on the server.
  /// Both partners must approve on the backend before `currentStage` advances.
  Future<RoadmapActionResult> advanceStage(String connectionId, RoadmapStage nextStage) async {
    final conn = _connections[connectionId];
    if (conn == null) {
      return const RoadmapActionResult(
        success: false,
        message: 'Connection not found. Please refresh and try again.',
      );
    }

    // nextStage is the target stage (e.g. Stage 2); approve the stage being completed (Stage 1)
    final stageToApprove = nextStage.stageNumber > 1
        ? RoadmapStage.values.firstWhere(
            (s) => s.stageNumber == nextStage.stageNumber - 1,
            orElse: () => conn.currentStage,
          )
        : conn.currentStage;

    try {
      final response = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapApprove(connectionId),
        body: {
          'stage': stageToApprove.name,
        },
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!['data'] ?? response.data!;
        final String? serverStageKey = data['currentStage']?.toString();
        final RoadmapStage serverStage = serverStageKey != null
            ? _mapBackendStage(serverStageKey)
            : conn.currentStage;
        final bool advanced = data['advancedToNextStage'] == true ||
            data['alreadyCompleted'] == true ||
            serverStage.stageNumber > conn.currentStage.stageNumber;

        final latest = _connections[connectionId] ?? conn;
        _connections[connectionId] = latest.copyWith(
          currentStage: serverStage,
          isMyStageApproved: advanced ? false : true,
          isPartnerStageApproved: advanced ? false : latest.isPartnerStageApproved,
          partnerApprovalStatus: advanced ? 'NEITHER_APPROVED' : 'WAITING_FOR_PARTNER',
          updatedAt: DateTime.now(),
          status: serverStage == RoadmapStage.moveTowardNikah
              ? SeriousConnectionStatus.completed
              : latest.status,
        );
        notifyListeners();

        // Refresh full roadmap details from server to keep stage history & flags in sync
        fetchRoadmapProgress(connectionId);

        if (advanced) {
          return RoadmapActionResult(
            success: true,
            advancedToNextStage: true,
            message: 'Both partners agreed! Moving to Stage ${serverStage.stageNumber}: ${serverStage.title}.',
          );
        }
        return RoadmapActionResult(
          success: true,
          advancedToNextStage: false,
          message: 'Your approval is saved! Waiting for ${conn.partnerName} to agree before advancing.',
        );
      }

      return RoadmapActionResult(
        success: false,
        message: response.message ?? 'Failed to save stage approval. Please try again.',
      );
    } catch (_) {
      return const RoadmapActionResult(
        success: false,
        message: 'Could not connect to server. Failed to save stage approval.',
      );
    }
  }

  RoadmapStage _mapBackendStage(String backendStage) {
    switch (backendStage) {
      case 'STAGE_1_INTRO':
      case 'match':
        return RoadmapStage.match;
      case 'STAGE_2_VALUES':
      case 'understand':
        return RoadmapStage.understand;
      case 'STAGE_3_LIFESTYLE':
      case 'confirmIntent':
        return RoadmapStage.confirmIntent;
      case 'STAGE_4_DEEP_TOPICS':
      case 'talkSeriously':
        return RoadmapStage.talkSeriously;
      case 'STAGE_5_WALI_INVOLVEMENT':
      case 'marriageCheckpoint':
        return RoadmapStage.marriageCheckpoint;
      case 'STAGE_6_FAMILY_MEETING':
      case 'involveFamily':
        return RoadmapStage.involveFamily;
      case 'STAGE_7_FINAL_COMMITMENT':
      case 'moveTowardNikah':
        return RoadmapStage.moveTowardNikah;
      default:
        return RoadmapStage.match;
    }
  }

  /// Toggle or set completion of Stage 4 topics
  Future<RoadmapActionResult> toggleTopicCompletion(String connectionId, Stage4Topic topic) async {
    final conn = _connections[connectionId];
    if (conn == null) {
      return const RoadmapActionResult(success: false, message: 'Connection not found.');
    }

    final updated = Set<Stage4Topic>.from(conn.completedTopics);
    if (updated.contains(topic)) {
      updated.remove(topic);
    } else {
      updated.add(topic);
    }

    _connections[connectionId] = conn.copyWith(
      completedTopics: updated,
      updatedAt: DateTime.now(),
    );
    notifyListeners();

    try {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapTopicToggle(connectionId),
        body: {
          'topic': topic.name,
        },
      );
      if (res.isSuccess) {
        fetchRoadmapProgress(connectionId);
        return const RoadmapActionResult(success: true);
      }
      _connections[connectionId] = conn;
      notifyListeners();
      return RoadmapActionResult(
        success: false,
        message: res.message ?? 'Failed to save topic status. Please try again.',
      );
    } catch (_) {
      _connections[connectionId] = conn;
      notifyListeners();
      return const RoadmapActionResult(
        success: false,
        message: 'Save failed. Please check your connection and try again.',
      );
    }
  }

  /// Run compatibility re-check on backend (unlocked after 8 topics completed)
  Future<RoadmapActionResult> recheckCompatibility(String connectionId) async {
    final conn = _connections[connectionId];
    if (conn == null) {
      return const RoadmapActionResult(success: false, message: 'Connection not found.');
    }

    try {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapRecalculate(connectionId),
      );
      if (res.isSuccess && res.data != null) {
        final data = res.data!['data'] ?? res.data!;
        final int prev = (data['previousScore'] as num?)?.toInt() ?? 80;
        final int next = (data['newScore'] as num?)?.toInt() ?? prev;
        final int delta = (data['delta'] as num?)?.toInt() ?? (next - prev);
        final List<String> explanations = (data['explanations'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            [];

        _connections[connectionId] = conn.copyWith(
          hasRecheckedCompatibility: true,
          previousCompatibilityScore: prev,
          compatibilityScore: next,
          compatibilityExplanations: explanations,
          updatedAt: DateTime.now(),
        );
        notifyListeners();

        final sign = delta >= 0 ? '+' : '';
        return RoadmapActionResult(
          success: true,
          message: 'Compatibility updated: $prev% → $next% ($sign$delta%)',
        );
      }
      return RoadmapActionResult(
        success: false,
        message: res.message ?? 'Could not recalculate compatibility.',
      );
    } catch (_) {
      return const RoadmapActionResult(
        success: false,
        message: 'Could not reach server to recalculate compatibility.',
      );
    }
  }

  /// Submit private intent reflection (Stage 3)
  Future<RoadmapActionResult> submitPrivateIntent(
    String connectionId, {
    required NikahTimeline timeline,
    required String intentAnswer,
  }) async {
    final current = _privateReflections[connectionId] ?? const PrivateUserReflection();
    _privateReflections[connectionId] = current.copyWith(
      myTimeline: timeline,
      myIntentAnswer: intentAnswer,
    );
    notifyListeners();

    try {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapReflection(connectionId),
        body: {
          'nikahTimeline': timeline.name,
          'intentAnswer': intentAnswer,
        },
      );
      if (res.isSuccess) {
        return const RoadmapActionResult(success: true);
      }
      _privateReflections[connectionId] = current;
      notifyListeners();
      return RoadmapActionResult(
        success: false,
        message: res.message ?? 'Failed to save your private reflection.',
      );
    } catch (_) {
      _privateReflections[connectionId] = current;
      notifyListeners();
      return const RoadmapActionResult(
        success: false,
        message: 'Save failed. Could not reach the server.',
      );
    }
  }

  /// Submit private Stage 5 marriage checkpoint readiness
  Future<RoadmapActionResult> submitPrivateCheckpoint(
    String connectionId, {
    required bool isReady,
    String? reflectionNote,
  }) async {
    final current = _privateReflections[connectionId] ?? const PrivateUserReflection();
    _privateReflections[connectionId] = current.copyWith(
      isReadyForFamilyInvolvement: isReady,
      privateNotes: reflectionNote,
    );
    notifyListeners();

    try {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapReflection(connectionId),
        body: {
          'isReadyForFamily': isReady,
          'notes': reflectionNote,
        },
      );
      if (res.isSuccess) {
        return const RoadmapActionResult(success: true);
      }
      _privateReflections[connectionId] = current;
      notifyListeners();
      return RoadmapActionResult(
        success: false,
        message: res.message ?? 'Failed to save your checkpoint readiness.',
      );
    } catch (_) {
      _privateReflections[connectionId] = current;
      notifyListeners();
      return const RoadmapActionResult(
        success: false,
        message: 'Save failed. Could not reach the server.',
      );
    }
  }

  /// Pause the Roadmap
  Future<RoadmapActionResult> pauseRoadmap(String connectionId, {String? reasonNote}) async {
    final conn = _connections[connectionId];
    if (conn == null) {
      return const RoadmapActionResult(success: false, message: 'Connection not found.');
    }

    _connections[connectionId] = conn.copyWith(
      status: SeriousConnectionStatus.paused,
      pausedAt: DateTime.now(),
      pauseNote: reasonNote ?? 'Taking a mindful pause to reflect.',
      updatedAt: DateTime.now(),
    );
    notifyListeners();

    try {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapPause(connectionId),
        body: {
          'reason': reasonNote,
        },
      );
      if (res.isSuccess) {
        return const RoadmapActionResult(success: true);
      }
      _connections[connectionId] = conn;
      notifyListeners();
      return RoadmapActionResult(
        success: false,
        message: res.message ?? 'Failed to pause roadmap.',
      );
    } catch (_) {
      _connections[connectionId] = conn;
      notifyListeners();
      return const RoadmapActionResult(
        success: false,
        message: 'Save failed. Could not pause roadmap.',
      );
    }
  }

  /// Resume the Roadmap after pause
  Future<RoadmapActionResult> resumeRoadmap(String connectionId) async {
    final conn = _connections[connectionId];
    if (conn == null) {
      return const RoadmapActionResult(success: false, message: 'Connection not found.');
    }

    _connections[connectionId] = conn.copyWith(
      status: SeriousConnectionStatus.active,
      pausedAt: null,
      pauseNote: null,
      updatedAt: DateTime.now(),
    );
    notifyListeners();

    try {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapPause(connectionId),
      );
      if (res.isSuccess) {
        return const RoadmapActionResult(success: true);
      }
      _connections[connectionId] = conn;
      notifyListeners();
      return RoadmapActionResult(
        success: false,
        message: res.message ?? 'Failed to resume roadmap.',
      );
    } catch (_) {
      _connections[connectionId] = conn;
      notifyListeners();
      return const RoadmapActionResult(
        success: false,
        message: 'Save failed. Could not resume roadmap.',
      );
    }
  }

  /// End connection with optional private reason (persisted via /matching/unmatch)
  Future<RoadmapActionResult> endConnection(
    String connectionId, {
    required String privateReason,
  }) async {
    final conn = _connections[connectionId];
    if (conn == null) {
      return const RoadmapActionResult(success: false, message: 'Connection not found.');
    }

    final current = _privateReflections[connectionId] ?? const PrivateUserReflection();
    _privateReflections[connectionId] = current.copyWith(
      privateEndReason: privateReason,
    );

    _connections[connectionId] = conn.copyWith(
      status: SeriousConnectionStatus.ended,
      updatedAt: DateTime.now(),
    );
    notifyListeners();

    try {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.unmatch,
        body: {
          'matchId': connectionId,
          if (privateReason.trim().isNotEmpty) 'reason': privateReason.trim(),
        },
      );
      if (res.isSuccess) {
        return const RoadmapActionResult(
          success: true,
          message: 'Connection ended respectfully.',
        );
      }
      _connections[connectionId] = conn;
      _privateReflections[connectionId] = current;
      notifyListeners();
      return RoadmapActionResult(
        success: false,
        message: res.message ?? 'Failed to end connection.',
      );
    } catch (_) {
      _connections[connectionId] = conn;
      _privateReflections[connectionId] = current;
      notifyListeners();
      return const RoadmapActionResult(
        success: false,
        message: 'Could not reach server to end connection.',
      );
    }
  }

  /// Invite Wali or Family Chaperone (can be done at ANY stage)
  void inviteWaliOrFamily(
    String connectionId, {
    required String name,
    required String relationship,
  }) {
    final conn = _connections[connectionId];
    if (conn == null) return;

    // Avoid duplicating if already present
    final waliDetails = WaliInvitationDetails(
      name: name,
      relationship: relationship,
      invitedAt: DateTime.now(),
      isInvitationAccepted: false,
    );

    _connections[connectionId] = conn.copyWith(
      waliDetails: waliDetails,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  /// Schedule Barakah Room meeting
  Future<RoadmapActionResult> scheduleBarakahMeeting(
    String connectionId, {
    required DateTime scheduledTime,
    required String chaperoneName,
    String? waliEmail,
    String? note,
  }) async {
    final conn = _connections[connectionId];
    if (conn == null) {
      return const RoadmapActionResult(success: false, message: 'Connection not found.');
    }

    final meeting = BarakahRoomMeeting(
      scheduledAt: scheduledTime,
      meetingTitle: 'Halal Family Introduction & Discussion',
      chaperoneName: chaperoneName,
      agendaNote: note ?? 'Initial respectful family introduction and values conversation.',
      isConfirmed: true,
    );

    _connections[connectionId] = conn.copyWith(
      barakahMeeting: meeting,
      updatedAt: DateTime.now(),
    );
    notifyListeners();

    try {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapBarakahSchedule,
        body: {
          'matchId': connectionId,
          'scheduledAt': scheduledTime.toIso8601String(),
          'waliName': chaperoneName,
          'waliRelationship': _normalizeRelationship(conn.waliDetails?.relationship),
          if (waliEmail != null && waliEmail.trim().isNotEmpty) 'waliEmail': waliEmail.trim(),
          if (note != null && note.trim().isNotEmpty) 'agendaNote': note.trim(),
        },
      );
      if (res.isSuccess && res.data != null) {
        final d = res.data!['data'] ?? res.data!;
        final String? savedMeetingId = d['meeting']?['_id']?.toString() ?? d['meeting']?['id']?.toString();
        if (savedMeetingId != null) {
          _connections[connectionId] = conn.copyWith(
            barakahMeeting: BarakahRoomMeeting(
              meetingId: savedMeetingId,
              scheduledAt: scheduledTime,
              meetingTitle: 'Halal Family Introduction & Discussion',
              chaperoneName: chaperoneName,
              agendaNote: note ?? 'Initial respectful family introduction and values conversation.',
              isConfirmed: true,
              isWaliInvited: waliEmail != null && waliEmail.trim().isNotEmpty,
            ),
            updatedAt: DateTime.now(),
          );
          notifyListeners();
        }
        return const RoadmapActionResult(
          success: true,
          message: 'Barakah Room meeting scheduled!',
        );
      }
      _connections[connectionId] = conn;
      notifyListeners();
      return RoadmapActionResult(
        success: false,
        message: res.message ?? 'Failed to schedule Barakah Room meeting.',
      );
    } catch (_) {
      _connections[connectionId] = conn;
      notifyListeners();
      return const RoadmapActionResult(
        success: false,
        message: 'Save failed. Could not schedule meeting.',
      );
    }
  }

  /// Server accepts only these relationship values.
  String _normalizeRelationship(String? rel) {
    const allowed = ['Father', 'Brother', 'Uncle', 'Guardian', 'Other'];
    final r = (rel ?? '').trim().toLowerCase();
    for (final a in allowed) {
      if (a.toLowerCase() == r) return a;
    }
    return r.isEmpty ? 'Father' : 'Other';
  }

  /// Cancel the upcoming Barakah Room meeting so a new time can be chosen.
  Future<RoadmapActionResult> cancelBarakahMeeting(String connectionId) async {
    final conn = _connections[connectionId];
    final meetingId = conn?.barakahMeeting?.meetingId;
    if (conn == null || meetingId == null || meetingId.isEmpty) {
      return const RoadmapActionResult(success: false, message: 'No meeting to cancel.');
    }
    try {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapBarakahCancel(meetingId),
      );
      if (res.isSuccess) {
        _connections[connectionId] = conn.copyWith(
          clearBarakahMeeting: true,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
        return const RoadmapActionResult(
          success: true,
          message: 'Meeting cancelled. You can pick a new time.',
        );
      }
      return RoadmapActionResult(
        success: false,
        message: res.message ?? 'Could not cancel the meeting.',
      );
    } catch (_) {
      return const RoadmapActionResult(
        success: false,
        message: 'Could not reach server to cancel the meeting.',
      );
    }
  }

  /// Fetch Agora join token & channelName for a scheduled Barakah Room meeting
  Future<Map<String, String>?> getBarakahRoomJoinToken(
    String matchId,
    String? meetingId,
  ) async {
    try {
      String? resolvedId = meetingId;
      if (resolvedId == null || resolvedId.isEmpty) {
        final progressRes = await ServiceLocator.networkCaller.getRequest<Map<String, dynamic>>(
          endpoint: ApiEndpoints.roadmap(matchId),
        );
        if (progressRes.isSuccess && progressRes.data != null) {
          final pData = progressRes.data!['data'] ?? progressRes.data!;
          final List meetings = pData['meetings'] as List? ?? [];
          for (final m in meetings) {
            if (m is! Map || m['isCompleted'] == true || m['isCancelled'] == true) continue;
            resolvedId = m['id']?.toString() ?? m['_id']?.toString();
            break;
          }
        }
      }

      if (resolvedId == null || resolvedId.isEmpty) {
        return null;
      }

      final res = await ServiceLocator.networkCaller.getRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapBarakahToken(resolvedId),
      );
      if (res.isSuccess && res.data != null) {
        final data = res.data!['data'] ?? res.data!;
        final channelName = data['channelName']?.toString() ?? '';
        final token = data['token']?.toString() ?? '';
        if (channelName.isNotEmpty && token.isNotEmpty) {
          return {'channelName': channelName, 'token': token};
        }
      }
    } catch (_) {}
    return null;
  }

  /// Toggle real world checklist tasks in Stage 7 (persisted on server)
  Future<RoadmapActionResult> toggleNikahTask(String connectionId, String taskId) async {
    final conn = _connections[connectionId];
    if (conn == null) {
      return const RoadmapActionResult(success: false, message: 'Connection not found.');
    }

    final updated = Set<String>.from(conn.completedNikahTasks);
    if (updated.contains(taskId)) {
      updated.remove(taskId);
    } else {
      updated.add(taskId);
    }

    _connections[connectionId] = conn.copyWith(
      completedNikahTasks: updated,
      updatedAt: DateTime.now(),
    );
    notifyListeners();

    try {
      final res = await ServiceLocator.networkCaller.postRequest<Map<String, dynamic>>(
        endpoint: ApiEndpoints.roadmapNikahTaskToggle(connectionId),
        body: {'taskId': taskId},
      );
      if (res.isSuccess) {
        return const RoadmapActionResult(success: true);
      }
      _connections[connectionId] = conn;
      notifyListeners();
      return RoadmapActionResult(
        success: false,
        message: res.message ?? 'Failed to save checklist item.',
      );
    } catch (_) {
      _connections[connectionId] = conn;
      notifyListeners();
      return const RoadmapActionResult(
        success: false,
        message: 'Save failed. Could not update checklist.',
      );
    }
  }
}

