import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:v2_halalswipe_app/features/azura/controller/azura_controller.dart';
import 'package:v2_halalswipe_app/features/azura/page/azura_advisor_page.dart';

void main() {
  group('Azura AI Advisor Unit & Controller Tests', () {
    test('Azura starts with welcome message containing neutral reflection', () {
      final controller = AzuraController();
      expect(controller.messages.isNotEmpty, isTrue);
      expect(controller.messages.first.text.contains('Azura'), isTrue);
      expect(controller.messages.first.text.contains('never make decisions for you'), isTrue);
    });

    test('Azura sends message and receives contextual Islamic guidance response', () async {
      final controller = AzuraController();
      await controller.sendMessage('Can you give me respectful icebreakers?');
      expect(controller.messages.length, greaterThanOrEqualTo(3));
      final lastMsg = controller.messages.last;
      expect(lastMsg.text.contains('Conversation Starters'), isTrue);
    });

    test('Azura provides guidance on Wali involvement with high adab', () async {
      final controller = AzuraController();
      await controller.sendMessage('How should I involve her Wali?');
      final lastMsg = controller.messages.last;
      expect(lastMsg.text.contains('Wali'), isTrue);
      expect(lastMsg.text.contains('Barakah Room'), isTrue);
    });
  });

  group('Azura AI Advisor Widget Tests', () {
    testWidgets('Renders AzuraAdvisorPage with title, suggestions, and input bar', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AzuraAdvisorPage(showAppBar: true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Azura AI'), findsOneWidget);
      expect(find.text('Halal Guard'), findsOneWidget);
      expect(find.text('Analyze with a Specific Match:'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Analyze Match Fit'), findsWidgets);
    });
  });
}
