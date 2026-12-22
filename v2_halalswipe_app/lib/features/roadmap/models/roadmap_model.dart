import 'package:flutter/material.dart';

/// Exactly 7 Roadmap Stages
enum RoadmapStage {
  match(
    stageNumber: 1,
    title: 'Match',
    shortDescription: 'Start the serious journey with useful context and compatibility alignment.',
  ),
  understand(
    stageNumber: 2,
    title: 'Understand',
    shortDescription: 'Explore major alignment strengths and areas worth discussing further in a calm, neutral space.',
  ),
  confirmIntent(
    stageNumber: 3,
    title: 'Confirm Intent',
    shortDescription: 'Confirm that both people are aligned and seriously exploring marriage.',
  ),
  talkSeriously(
    stageNumber: 4,
    title: 'Talk Seriously',
    shortDescription: 'Explore the 8 fundamental premarital pillars at your own pace.',
  ),
  marriageCheckpoint(
    stageNumber: 5,
    title: 'Marriage Checkpoint',
    shortDescription: 'Calm reflection and compatibility re-check before family involvement.',
  ),
  involveFamily(
    stageNumber: 6,
    title: 'Involve Family',
    shortDescription: 'Structured Wali and family introduction through the Barakah Room.',
  ),
  moveTowardNikah(
    stageNumber: 7,
    title: 'Move Toward Nikah',
    shortDescription: 'Complete in-app Roadmap and prepare for real-world legal and religious steps.',
  );

  final int stageNumber;
  final String title;
  final String shortDescription;

  const RoadmapStage({
    required this.stageNumber,
    required this.title,
    required this.shortDescription,
  });
}

/// Exactly 8 Topics for Stage 4
enum Stage4Topic {
  deen(
    title: 'Deen',
    icon: Icons.mosque_rounded,
    description: 'Obligatory prayers, personal spiritual aspirations, Islamic schooling for children, and living a Sunnah-centered lifestyle.',
    azuraSuggestedQuestions: [
      'How does daily Salah and Quran recitation fit into your regular schedule?',
      'What are your spiritual goals for the next 3-5 years, and how can we support each other?',
      'What role do you envision Islamic scholarly guidance playing in our household decisions?',
    ],
  ),
  children(
    title: 'Children',
    icon: Icons.child_care_rounded,
    description: 'Timeline for having children, parenting styles, Islamic upbringing, discipline, and education priorities.',
    azuraSuggestedQuestions: [
      'InshaAllah, what timeline do you envision for starting a family after marriage?',
      'How would you approach Islamic moral education and school choices for our children?',
      'How do you feel about roles and division of caregiving during early infancy and beyond?',
    ],
  ),
  finances(
    title: 'Finances',
    icon: Icons.account_balance_wallet_rounded,
    description: 'Mahr, financial responsibilities, joint or separate budgeting, debt management, savings goals, and spending habits.',
    azuraSuggestedQuestions: [
      'How do you envision managing household expenses, savings, and financial obligations together?',
      'What are your current financial priorities and perspectives on maintaining an emergency fund?',
      'How do you prefer to handle financial transparency, investments, and supporting extended family if needed?',
    ],
  ),
  family(
    title: 'Family',
    icon: Icons.family_restroom_rounded,
    description: 'Relationship with parents and in-laws, family boundaries, visiting traditions, and caring for elderly relatives.',
    azuraSuggestedQuestions: [
      'How often do you usually spend time with your parents and extended family?',
      'What expectations do your family have regarding visits, holidays, and regular gatherings?',
      'How do you plan to balance honoring both sets of parents while maintaining healthy marital privacy?',
    ],
  ),
  livingArrangements(
    title: 'Living Arrangements',
    icon: Icons.home_rounded,
    description: 'City/location preference, living independently vs. with extended family, housing type, and relocation readiness.',
    azuraSuggestedQuestions: [
      'What is your ideal living setup immediately after marriage (independent accommodation vs. with family)?',
      'Which city or area do you feel is best for your career and family stability long term?',
      'What are the non-negotiables for you regarding home peace, guest hosting, and personal space?',
    ],
  ),
  career(
    title: 'Career',
    icon: Icons.work_rounded,
    description: 'Work-life balance, career ambitions, work hours, travel commitments, and continuing education.',
    azuraSuggestedQuestions: [
      'What are your career ambitions over the next few years, and how do they balance with family life?',
      'How do you handle work-related stress or demanding deadlines without affecting your home environment?',
      'What are your thoughts on both partners working, or one partner pausing work for child-rearing?',
    ],
  ),
  conflict(
    title: 'Conflict',
    icon: Icons.handshake_rounded,
    description: 'Communication under pressure, cooling-off periods, resolving disagreements with respect, and seeking mediation.',
    azuraSuggestedQuestions: [
      'When you feel upset or overwhelmed, do you prefer immediate discussion or time to cool off and reflect?',
      'How were disagreements typically handled in your family growing up, and what would you improve?',
      'Are you open to seeking trusted family or knowledgeable marital counsel if a stalemate ever occurs?',
    ],
  ),
  expectations(
    title: 'Expectations',
    icon: Icons.favorite_rounded,
    description: 'Daily household routines, emotional support, quality time, leisure, and expectations of marriage companionship.',
    azuraSuggestedQuestions: [
      'What does a peaceful, comforting weekday evening look like to you in marriage?',
      'What love languages or forms of emotional reassurance matter most to you?',
      'What expectations do you have regarding personal hobbies, friendships, and shared couple time?',
    ],
  );

  final String title;
  final IconData icon;
  final String description;
  final List<String> azuraSuggestedQuestions;

  const Stage4Topic({
    required this.title,
    required this.icon,
    required this.description,
    required this.azuraSuggestedQuestions,
  });
}

/// Status of the Roadmap connection
enum SeriousConnectionStatus {
  active,
  paused,
  ended,
  completed,
}

/// Timeline for readiness for Nikah (Stage 3)
enum NikahTimeline {
  readyNow('Ready Now', 'Prepared to proceed without unnecessary delay once alignment is clear.'),
  within6Months('Within 6 Months', 'Aiming to finalize engagement and Nikah within 3 to 6 months.'),
  within1Year('Within 1 Year', 'Planning for Nikah within the coming 12 months.'),
  stillFiguringItOut('Still Figuring It Out', 'Seriously exploring, while clarifying timing details with family.');

  final String title;
  final String description;
  const NikahTimeline(this.title, this.description);
}

/// Category matching breakdown for Stage 1
class MatchingCategoryScore {
  final String name;
  final String alignmentScore;
  final String note;
  final IconData icon;

  const MatchingCategoryScore({
    required this.name,
    required this.alignmentScore,
    required this.note,
    required this.icon,
  });
}

/// Wali / Family details
class WaliInvitationDetails {
  final String name;
  final String relationship; // Father, Brother, Uncle, Guardian
  final String contactChannel; // e.g. "Direct Barakah Chaperone Link" (phone kept private)
  final bool isInvitationAccepted;
  final DateTime? invitedAt;

  const WaliInvitationDetails({
    required this.name,
    required this.relationship,
    this.contactChannel = 'In-App Secure Chaperone Invite',
    this.isInvitationAccepted = true,
    this.invitedAt,
  });
}

/// Scheduled Barakah Room meeting info
class BarakahRoomMeeting {
  final String? meetingId;
  final DateTime scheduledAt;
  final String meetingTitle;
  final String chaperoneName;
  final bool isConfirmed;
  final String agendaNote;
  /// True only after the invited Wali verified the email OTP.
  final bool isWaliAccepted;
  final bool isWaliInvited;

  const BarakahRoomMeeting({
    this.meetingId,
    required this.scheduledAt,
    required this.meetingTitle,
    required this.chaperoneName,
    this.isConfirmed = true,
    this.isWaliAccepted = false,
    this.isWaliInvited = false,
    this.agendaNote = 'Initial respectful family introduction and values conversation.',
  });
}

/// Private user reflection and answers (kept private per user)
class PrivateUserReflection {
  final NikahTimeline? myTimeline;
  final String? myIntentAnswer; // 'continue', 'need_more_time', 'not_aligned'
  final bool? isReadyForFamilyInvolvement; // Stage 5 private checkpoint
  final String? privateNotes;
  final String? privateEndReason;

  const PrivateUserReflection({
    this.myTimeline,
    this.myIntentAnswer,
    this.isReadyForFamilyInvolvement,
    this.privateNotes,
    this.privateEndReason,
  });

  PrivateUserReflection copyWith({
    NikahTimeline? myTimeline,
    String? myIntentAnswer,
    bool? isReadyForFamilyInvolvement,
    String? privateNotes,
    String? privateEndReason,
  }) {
    return PrivateUserReflection(
      myTimeline: myTimeline ?? this.myTimeline,
      myIntentAnswer: myIntentAnswer ?? this.myIntentAnswer,
      isReadyForFamilyInvolvement:
          isReadyForFamilyInvolvement ?? this.isReadyForFamilyInvolvement,
      privateNotes: privateNotes ?? this.privateNotes,
      privateEndReason: privateEndReason ?? this.privateEndReason,
    );
  }
}

/// Topic Agreement Detail for Stage 4
class TopicAgreementDetail {
  final Stage4Topic topic;
  final String status; // 'PENDING', 'DISCUSSING', 'AGREED'
  final bool isMyAgreed;
  final bool isPartnerAgreed;
  final String? notes;
  final DateTime? lastDiscussedAt;

  const TopicAgreementDetail({
    required this.topic,
    this.status = 'PENDING',
    this.isMyAgreed = false,
    this.isPartnerAgreed = false,
    this.notes,
    this.lastDiscussedAt,
  });

  bool get isMutuallyAgreed => isMyAgreed && isPartnerAgreed;
}

/// Stage History Milestone
class StageHistoryMilestone {
  final RoadmapStage stage;
  final String title;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int daysSpent;
  final bool isCompleted;

  const StageHistoryMilestone({
    required this.stage,
    required this.title,
    required this.startedAt,
    this.completedAt,
    this.daysSpent = 1,
    this.isCompleted = false,
  });
}

/// The central Serious Connection model
class SeriousConnection {
  final String connectionId;
  final String partnerId;
  final String partnerName;
  final String partnerPhoto;
  final SeriousConnectionStatus status;
  final RoadmapStage currentStage;
  final Set<Stage4Topic> completedTopics;
  final Map<Stage4Topic, TopicAgreementDetail> topicDetails;
  final bool hasRecheckedCompatibility;
  final int? previousCompatibilityScore;
  final int? compatibilityScore;
  final List<String> compatibilityExplanations;
  final WaliInvitationDetails? waliDetails;
  final BarakahRoomMeeting? barakahMeeting;
  final DateTime startedAt;
  final DateTime updatedAt;
  final DateTime? pausedAt;
  final String? pauseNote;

  // Real-world Multi-Day & Dual-Consent Progress Tracking
  final int daysInCurrentStage;
  final int totalJourneyDays;
  final bool isMyStageApproved;
  final bool isPartnerStageApproved;
  final String partnerApprovalStatus; // 'NEITHER_APPROVED', 'WAITING_FOR_PARTNER', 'PARTNER_APPROVED', 'MUTUALLY_CONFIRMED'
  final List<StageHistoryMilestone> stageHistory;

  // Real-world checklist progress for Stage 7
  final Set<String> completedNikahTasks;

  const SeriousConnection({
    required this.connectionId,
    required this.partnerId,
    required this.partnerName,
    required this.partnerPhoto,
    this.status = SeriousConnectionStatus.active,
    this.currentStage = RoadmapStage.match,
    this.completedTopics = const {},
    this.topicDetails = const {},
    this.hasRecheckedCompatibility = false,
    this.previousCompatibilityScore,
    this.compatibilityScore,
    this.compatibilityExplanations = const [],
    this.waliDetails,
    this.barakahMeeting,
    required this.startedAt,
    required this.updatedAt,
    this.pausedAt,
    this.pauseNote,
    this.daysInCurrentStage = 1,
    this.totalJourneyDays = 1,
    this.isMyStageApproved = false,
    this.isPartnerStageApproved = false,
    this.partnerApprovalStatus = 'NEITHER_APPROVED',
    this.stageHistory = const [],
    this.completedNikahTasks = const {},
  });

  bool isTopicCompleted(Stage4Topic topic) => completedTopics.contains(topic);

  int get completedTopicsCount => completedTopics.length;

  bool get areAll8TopicsCompleted => completedTopics.length == Stage4Topic.values.length;

  /// Progress fraction from 0.0 to 1.0 based on stage & topics
  double get overallProgress {
    if (status == SeriousConnectionStatus.completed) return 1.0;
    final stageIndex = currentStage.stageNumber - 1;
    if (currentStage == RoadmapStage.talkSeriously) {
      final topicFraction = completedTopicsCount / 8.0;
      return (stageIndex + (topicFraction * 0.9)) / 7.0;
    }
    return stageIndex / 7.0;
  }

  /// Single primary meaningful next action
  String get nextMeaningfulAction {
    if (status == SeriousConnectionStatus.paused) {
      return 'Resume Serious Connection';
    }
    if (status == SeriousConnectionStatus.ended) {
      return 'Connection Concluded';
    }
    switch (currentStage) {
      case RoadmapStage.match:
        return 'Begin Roadmap Journey';
      case RoadmapStage.understand:
        return 'Review Values Alignment';
      case RoadmapStage.confirmIntent:
        if (isMyStageApproved && !isPartnerStageApproved) {
          return 'Waiting for $partnerName';
        }
        if (!isMyStageApproved && isPartnerStageApproved) {
          return '$partnerName Ready • Confirm Intent';
        }
        return 'Confirm Marriage Intent';
      case RoadmapStage.talkSeriously:
        if (!areAll8TopicsCompleted) {
          final nextTopic = Stage4Topic.values.firstWhere(
            (t) => !completedTopics.contains(t),
            orElse: () => Stage4Topic.deen,
          );
          return 'Discuss ${nextTopic.title}';
        }
        if (!hasRecheckedCompatibility) {
          return 'Run Compatibility Re-Check';
        }
        return 'Review Marriage Checkpoint';
      case RoadmapStage.marriageCheckpoint:
        return 'Complete Checkpoint & Review';
      case RoadmapStage.involveFamily:
        if (waliDetails == null) {
          return 'Invite Wali or Family Chaperone';
        }
        if (barakahMeeting == null) {
          return 'Schedule Barakah Room Call';
        }
        return 'Join Barakah Room Video Call';
      case RoadmapStage.moveTowardNikah:
        return 'Organize Real-World Nikah Steps';
    }
  }

  SeriousConnection copyWith({
    String? connectionId,
    String? partnerId,
    String? partnerName,
    String? partnerPhoto,
    SeriousConnectionStatus? status,
    RoadmapStage? currentStage,
    Set<Stage4Topic>? completedTopics,
    Map<Stage4Topic, TopicAgreementDetail>? topicDetails,
    bool? hasRecheckedCompatibility,
    int? previousCompatibilityScore,
    int? compatibilityScore,
    List<String>? compatibilityExplanations,
    WaliInvitationDetails? waliDetails,
    BarakahRoomMeeting? barakahMeeting,
    bool clearBarakahMeeting = false,
    DateTime? startedAt,
    DateTime? updatedAt,
    DateTime? pausedAt,
    String? pauseNote,
    int? daysInCurrentStage,
    int? totalJourneyDays,
    bool? isMyStageApproved,
    bool? isPartnerStageApproved,
    String? partnerApprovalStatus,
    List<StageHistoryMilestone>? stageHistory,
    Set<String>? completedNikahTasks,
  }) {
    return SeriousConnection(
      connectionId: connectionId ?? this.connectionId,
      partnerId: partnerId ?? this.partnerId,
      partnerName: partnerName ?? this.partnerName,
      partnerPhoto: partnerPhoto ?? this.partnerPhoto,
      status: status ?? this.status,
      currentStage: currentStage ?? this.currentStage,
      completedTopics: completedTopics ?? this.completedTopics,
      topicDetails: topicDetails ?? this.topicDetails,
      hasRecheckedCompatibility:
          hasRecheckedCompatibility ?? this.hasRecheckedCompatibility,
      previousCompatibilityScore:
          previousCompatibilityScore ?? this.previousCompatibilityScore,
      compatibilityScore: compatibilityScore ?? this.compatibilityScore,
      compatibilityExplanations:
          compatibilityExplanations ?? this.compatibilityExplanations,
      waliDetails: waliDetails ?? this.waliDetails,
      barakahMeeting: clearBarakahMeeting ? null : (barakahMeeting ?? this.barakahMeeting),
      startedAt: startedAt ?? this.startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      pausedAt: pausedAt ?? this.pausedAt,
      pauseNote: pauseNote ?? this.pauseNote,
      daysInCurrentStage: daysInCurrentStage ?? this.daysInCurrentStage,
      totalJourneyDays: totalJourneyDays ?? this.totalJourneyDays,
      isMyStageApproved: isMyStageApproved ?? this.isMyStageApproved,
      isPartnerStageApproved: isPartnerStageApproved ?? this.isPartnerStageApproved,
      partnerApprovalStatus: partnerApprovalStatus ?? this.partnerApprovalStatus,
      stageHistory: stageHistory ?? this.stageHistory,
      completedNikahTasks: completedNikahTasks ?? this.completedNikahTasks,
    );
  }
}
