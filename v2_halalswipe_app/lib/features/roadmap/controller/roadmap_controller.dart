import 'package:flutter/material.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/services/service_locator.dart';
import '../models/roadmap_model.dart';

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

        final completedTopics = rawTopics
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
          topicDetailsMap[matchingTopic] = TopicAgreementDetail(
            topic: matchingTopic,
            status: item['status']?.toString() ?? 'PENDING',
            isMyAgreed: item['isMyAgreed'] == true,
            isPartnerAgreed: item['isPartnerAgreed'] == true,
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

          _connections[matchId] = conn.copyWith(
            currentStage: mappedStage,
            completedTopics: completedTopics,
            topicDetails: topicDetailsMap,
            stageHistory: stageHistory,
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

  /// Advance to a specific stage
  Future<void> advanceStage(String connectionId, RoadmapStage nextStage) async {
    final conn = _connections[connectionId];
    if (conn == null) return;

    _connections[connectionId] = conn.copyWith(
      currentStage: nextStage,
      updatedAt: DateTime.now(),
      status: nextStage == RoadmapStage.moveTowardNikah
          ? SeriousConnectionStatus.completed
          : conn.status,
    );
    notifyListeners();

    // Async sync with backend
    try {
      await ServiceLocator.networkCaller.postRequest(
        endpoint: ApiEndpoints.roadmapApprove(connectionId),
        body: {
          'stage': nextStage.name,
        },
      );
    } catch (_) {}
  }

  /// Toggle or set completion of Stage 4 topics
  Future<void> toggleTopicCompletion(String connectionId, Stage4Topic topic) async {
    final conn = _connections[connectionId];
    if (conn == null) return;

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

    // Async sync with backend
    try {
      await ServiceLocator.networkCaller.postRequest(
        endpoint: ApiEndpoints.roadmapTopicToggle(connectionId),
        body: {
          'topic': topic.name,
        },
      );
    } catch (_) {}
  }

  /// Run compatibility re-check (unlocked after 8 topics completed)
  void recheckCompatibility(String connectionId) {
    final conn = _connections[connectionId];
    if (conn == null) return;

    _connections[connectionId] = conn.copyWith(
      hasRecheckedCompatibility: true,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  /// Submit private intent reflection (Stage 3)
  Future<void> submitPrivateIntent(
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

    // Async sync with backend
    try {
      await ServiceLocator.networkCaller.postRequest(
        endpoint: ApiEndpoints.roadmapReflection(connectionId),
        body: {
          'nikahTimeline': timeline.name,
          'intentAnswer': intentAnswer,
        },
      );
    } catch (_) {}
  }

  /// Submit private Stage 5 marriage checkpoint readiness
  Future<void> submitPrivateCheckpoint(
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

    // Async sync with backend
    try {
      await ServiceLocator.networkCaller.postRequest(
        endpoint: ApiEndpoints.roadmapReflection(connectionId),
        body: {
          'isReadyForFamily': isReady,
          'notes': reflectionNote,
        },
      );
    } catch (_) {}
  }

  /// Pause the Roadmap
  Future<void> pauseRoadmap(String connectionId, {String? reasonNote}) async {
    final conn = _connections[connectionId];
    if (conn == null) return;

    _connections[connectionId] = conn.copyWith(
      status: SeriousConnectionStatus.paused,
      pausedAt: DateTime.now(),
      pauseNote: reasonNote ?? 'Taking a mindful pause to reflect.',
      updatedAt: DateTime.now(),
    );
    notifyListeners();

    try {
      await ServiceLocator.networkCaller.postRequest(
        endpoint: ApiEndpoints.roadmapPause(connectionId),
        body: {
          'reason': reasonNote,
        },
      );
    } catch (_) {}
  }

  /// Resume the Roadmap after pause
  Future<void> resumeRoadmap(String connectionId) async {
    final conn = _connections[connectionId];
    if (conn == null) return;

    _connections[connectionId] = conn.copyWith(
      status: SeriousConnectionStatus.active,
      pausedAt: null,
      pauseNote: null,
      updatedAt: DateTime.now(),
    );
    notifyListeners();

    try {
      await ServiceLocator.networkCaller.postRequest(
        endpoint: ApiEndpoints.roadmapPause(connectionId),
      );
    } catch (_) {}
  }

  /// End connection with optional private reason
  void endConnection(String connectionId, {required String privateReason}) {
    final conn = _connections[connectionId];
    if (conn == null) return;

    final current = _privateReflections[connectionId] ?? const PrivateUserReflection();
    _privateReflections[connectionId] = current.copyWith(
      privateEndReason: privateReason,
    );

    _connections[connectionId] = conn.copyWith(
      status: SeriousConnectionStatus.ended,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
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
      isInvitationAccepted: true,
    );

    _connections[connectionId] = conn.copyWith(
      waliDetails: waliDetails,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  /// Schedule Barakah Room meeting
  Future<void> scheduleBarakahMeeting(
    String connectionId, {
    required DateTime scheduledTime,
    required String chaperoneName,
    String? note,
  }) async {
    final conn = _connections[connectionId];
    if (conn == null) return;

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

    // Async sync with backend
    try {
      await ServiceLocator.networkCaller.postRequest(
        endpoint: ApiEndpoints.roadmapBarakahSchedule,
        body: {
          'matchId': connectionId,
          'scheduledAt': scheduledTime.toIso8601String(),
          'waliName': chaperoneName,
          'agendaNote': note,
        },
      );
    } catch (_) {}
  }

  /// Toggle real world checklist tasks in Stage 7
  void toggleNikahTask(String connectionId, String taskId) {
    final conn = _connections[connectionId];
    if (conn == null) return;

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
  }
}

