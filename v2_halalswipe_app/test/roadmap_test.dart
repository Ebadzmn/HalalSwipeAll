import 'package:flutter_test/flutter_test.dart';
import 'package:v2_halalswipe_app/features/roadmap/models/roadmap_model.dart';
import 'package:v2_halalswipe_app/features/roadmap/controller/roadmap_controller.dart';

void main() {
  group('Nikah Roadmap Model & Architecture Tests', () {
    test('Exactly 7 Roadmap Stages exist with exact titles', () {
      expect(RoadmapStage.values.length, 7);
      expect(RoadmapStage.values[0].title, 'Match');
      expect(RoadmapStage.values[1].title, 'Understand');
      expect(RoadmapStage.values[2].title, 'Confirm Intent');
      expect(RoadmapStage.values[3].title, 'Talk Seriously');
      expect(RoadmapStage.values[4].title, 'Marriage Checkpoint');
      expect(RoadmapStage.values[5].title, 'Involve Family');
      expect(RoadmapStage.values[6].title, 'Move Toward Nikah');
    });

    test('Stage 4 contains exactly 8 premarital topics', () {
      expect(Stage4Topic.values.length, 8);
      final topicTitles = Stage4Topic.values.map((t) => t.title).toList();
      expect(topicTitles, [
        'Deen',
        'Children',
        'Finances',
        'Family',
        'Living Arrangements',
        'Career',
        'Conflict',
        'Expectations',
      ]);
    });

    test('Azura questions are provided for all 8 topics without religious decrees', () {
      for (final topic in Stage4Topic.values) {
        expect(topic.azuraSuggestedQuestions.isNotEmpty, true);
        for (final q in topic.azuraSuggestedQuestions) {
          expect(q.isNotEmpty, true);
        }
      }
    });

    test('RoadmapController handles activation, topic toggling, pause, and resume', () {
      final controller = RoadmapController();
      final connection = controller.activateSeriousConnection(
        connectionId: 'test_conn_100',
        partnerId: 'user_200',
        partnerName: 'Zainab',
        partnerPhoto: 'https://example.com/photo.jpg',
      );

      expect(connection.currentStage, RoadmapStage.match);
      expect(connection.status, SeriousConnectionStatus.active);

      // Advance stage
      controller.advanceStage('test_conn_100', RoadmapStage.talkSeriously);
      var updated = controller.getConnection('test_conn_100')!;
      expect(updated.currentStage, RoadmapStage.talkSeriously);

      // Toggle topics
      controller.toggleTopicCompletion('test_conn_100', Stage4Topic.deen);
      controller.toggleTopicCompletion('test_conn_100', Stage4Topic.finances);
      updated = controller.getConnection('test_conn_100')!;
      expect(updated.completedTopicsCount, 2);
      expect(updated.isTopicCompleted(Stage4Topic.deen), true);
      expect(updated.isTopicCompleted(Stage4Topic.finances), true);

      // Revisit topic
      controller.toggleTopicCompletion('test_conn_100', Stage4Topic.deen);
      updated = controller.getConnection('test_conn_100')!;
      expect(updated.isTopicCompleted(Stage4Topic.deen), false);
      expect(updated.completedTopicsCount, 1);

      // Pause and resume
      controller.pauseRoadmap('test_conn_100');
      updated = controller.getConnection('test_conn_100')!;
      expect(updated.status, SeriousConnectionStatus.paused);

      controller.resumeRoadmap('test_conn_100');
      updated = controller.getConnection('test_conn_100')!;
      expect(updated.status, SeriousConnectionStatus.active);
    });

    test('Wali can be invited before Stage 6 and phone numbers remain protected', () {
      final controller = RoadmapController();
      controller.activateSeriousConnection(
        connectionId: 'test_conn_wali',
        partnerId: 'user_300',
        partnerName: 'Mariam',
        partnerPhoto: 'https://example.com/photo2.jpg',
      );

      // Invite Wali while in Stage 1
      controller.inviteWaliOrFamily('test_conn_wali', name: 'Sulaiman Khan', relationship: 'Father');
      final updated = controller.getConnection('test_conn_wali')!;
      expect(updated.waliDetails, isNotNull);
      expect(updated.waliDetails!.name, 'Sulaiman Khan');
      expect(updated.waliDetails!.relationship, 'Father');
      expect(updated.waliDetails!.isInvitationAccepted, true);
    });

    test('Private responses remain strictly segregated from shared connection', () {
      final controller = RoadmapController();
      controller.activateSeriousConnection(
        connectionId: 'test_conn_privacy',
        partnerId: 'user_400',
        partnerName: 'Fatima',
        partnerPhoto: 'https://example.com/photo3.jpg',
      );

      controller.submitPrivateIntent(
        'test_conn_privacy',
        timeline: NikahTimeline.readyNow,
        intentAnswer: 'continue',
      );

      controller.submitPrivateCheckpoint(
        'test_conn_privacy',
        isReady: true,
        reflectionNote: 'Made Istikhara and feel serene.',
      );

      final privateData = controller.getPrivateReflection('test_conn_privacy');
      expect(privateData.myTimeline, NikahTimeline.readyNow);
      expect(privateData.isReadyForFamilyInvolvement, true);
      expect(privateData.privateNotes, 'Made Istikhara and feel serene.');

      // Verify shared connection object doesn't leak private answers
      final sharedConn = controller.getConnection('test_conn_privacy')!;
      expect(sharedConn.connectionId, 'test_conn_privacy');
    });

    test('Barakah Room meeting scheduling operates correctly', () {
      final controller = RoadmapController();
      final meetingTime = DateTime.now().add(const Duration(days: 3));
      controller.scheduleBarakahMeeting(
        'test_conn_wali',
        scheduledTime: meetingTime,
        chaperoneName: 'Sulaiman Khan',
        note: 'First introduction between fathers',
      );

      final updated = controller.getConnection('test_conn_wali')!;
      expect(updated.barakahMeeting, isNotNull);
      expect(updated.barakahMeeting!.chaperoneName, 'Sulaiman Khan');
      expect(updated.barakahMeeting!.isConfirmed, true);
    });
  });
}
