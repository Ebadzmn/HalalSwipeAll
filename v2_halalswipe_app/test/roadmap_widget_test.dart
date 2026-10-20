import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:v2_halalswipe_app/features/roadmap/page/roadmap_journey_page.dart';
import 'package:v2_halalswipe_app/features/roadmap/controller/roadmap_controller.dart';
import 'package:v2_halalswipe_app/features/roadmap/models/roadmap_model.dart';
import 'package:v2_halalswipe_app/features/roadmap/widgets/stage4_talk_seriously_view.dart';
import 'package:v2_halalswipe_app/features/roadmap/widgets/stage7_nikah_view.dart';

void main() {
  group('Nikah Roadmap UI & Widget Tests', () {
    testWidgets('Renders full 7-stage vertical journey with accurate stage titles', (WidgetTester tester) async {
      final controller = RoadmapController();
      controller.activateSeriousConnection(
        connectionId: 'ui_test_1',
        partnerId: 'partner_1',
        partnerName: 'Amina',
        partnerPhoto: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: RoadmapJourneyPage(connectionId: 'ui_test_1'),
        ),
      );
      await tester.pumpAndSettle();

      // Check header
      expect(find.text('Nikah Roadmap'), findsOneWidget);
      expect(find.text('Journey with Amina'), findsOneWidget);

      // Check stages are rendered (or rendered offstage in ListView)
      expect(find.text('Match'), findsOneWidget);
      expect(find.text('Understand'), findsOneWidget);
      expect(find.text('Confirm Intent'), findsOneWidget);
      expect(find.text('Talk Seriously', skipOffstage: false), findsOneWidget);

      // Scroll to reveal later stages in the list
      await tester.scrollUntilVisible(
        find.text('Move Toward Nikah'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Marriage Checkpoint'), findsOneWidget);
      expect(find.text('Involve Family'), findsOneWidget);
      expect(find.text('Move Toward Nikah'), findsOneWidget);
    });

    testWidgets('Stage 4 Talk Seriously displays all 8 premarital topics', (WidgetTester tester) async {
      final controller = RoadmapController();
      final conn = controller.activateSeriousConnection(
        connectionId: 'ui_test_2',
        partnerId: 'partner_2',
        partnerName: 'Huda',
        partnerPhoto: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=500',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stage4TalkSeriouslyView(
              connection: conn,
              controller: controller,
              onContinue: () {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('8 Premarital Conversations'), findsOneWidget);
      expect(find.text('Deen'), findsOneWidget);
      expect(find.text('Children'), findsOneWidget);
      expect(find.text('Finances'), findsOneWidget);
      expect(find.text('Family'), findsOneWidget);
      expect(find.text('Living Arrangements'), findsOneWidget);
      expect(find.text('Career'), findsOneWidget);
      expect(find.text('Conflict'), findsOneWidget);
      expect(find.text('Expectations'), findsOneWidget);
    });

    testWidgets('Stage 7 clearly shows the mandatory religious disclaimer', (WidgetTester tester) async {
      final controller = RoadmapController();
      final conn = controller.activateSeriousConnection(
        connectionId: 'ui_test_3',
        partnerId: 'partner_3',
        partnerName: 'Samiya',
        partnerPhoto: 'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=500',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stage7NikahView(
              connection: conn,
              controller: controller,
              onContinue: () {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Roadmap Completed'), findsOneWidget);
      expect(find.text('Important Notice Regarding Nikah'), findsOneWidget);
      expect(find.textContaining('HalalSwipe does NOT perform the Nikah'), findsOneWidget);
    });
  });
}
