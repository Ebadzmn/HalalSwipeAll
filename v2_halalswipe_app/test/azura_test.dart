import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:v2_halalswipe_app/core/network/network_caller.dart';
import 'package:v2_halalswipe_app/features/azura/controller/azura_controller.dart';
import 'package:v2_halalswipe_app/features/azura/page/azura_advisor_page.dart';
import 'package:v2_halalswipe_app/features/azura/widgets/azura_markdown.dart';

/// In-memory server, so these tests never touch the live API.
class _FakeServer implements HttpClientAdapter {
  bool consented;
  int askStatus;
  int remaining = 20;
  final List<String> calls = [];

  _FakeServer({this.consented = true, this.askStatus = 200});

  Map<String, dynamic> get _usage =>
      {'limit': 20, 'remaining': remaining, 'resetsAt': DateTime.now().add(const Duration(hours: 1)).toIso8601String()};

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? body, Future<void>? cancel) async {
    calls.add('${o.method} ${o.path}');
    var status = 200;
    dynamic data;
    dynamic errors;
    if (o.path == '/azura/settings') {
      final sent = o.data is Map ? o.data as Map : const {};
      if (sent['consent'] is bool) consented = sent['consent'] as bool;
      data = {'hasConsented': consented, 'shareMyProfile': true, 'shareMatchProfile': true, 'usage': _usage};
    } else if (o.path == '/azura/ask') {
      status = askStatus;
      if (status == 429) {
        remaining = 0;
        errors = _usage;
      } else {
        remaining--;
      }
      data = {'sessionId': 's1', 'response': 'AI reply', 'actionSuggestions': [], 'isFallback': false, 'usage': _usage};
    }
    return ResponseBody.fromString(
      jsonEncode({'success': status == 200, 'message': 'msg', 'data': status == 200 ? data : null, 'errors': errors}),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}

  AzuraController controller() => AzuraController(
        network: NetworkCaller(dio: Dio(BaseOptions(baseUrl: 'http://fake.test'))..httpClientAdapter = this),
      );
}

void main() {
  group('Azura controller', () {
    test('starts with a neutral welcome message', () {
      final c = _FakeServer().controller();
      expect(c.messages.first.text, contains('never make decisions for you'));
    });

    test('sends nothing without consent', () async {
      final server = _FakeServer(consented: false);
      final c = server.controller();
      await c.sendMessage('Hello'); // settings not loaded yet
      await c.loadSettings();
      await c.sendMessage('Hello');
      expect(server.calls, isNot(contains('POST /azura/ask')));
      expect(c.messages.length, 1);
    });

    test('replies and updates remaining messages', () async {
      final c = _FakeServer().controller();
      await c.loadSettings();
      await c.sendMessage('Hello');
      expect(c.messages.last.text, 'AI reply');
      expect(c.usage!.remaining, 19);
    });

    test('daily limit shows a notice and blocks further messages', () async {
      final server = _FakeServer(askStatus: 429);
      final c = server.controller();
      await c.loadSettings();
      await c.sendMessage('Hello');
      expect(c.isLimitReached, isTrue);
      expect(c.messages.last.text, contains('used all your Azura messages'));
      await c.sendMessage('Again');
      expect(server.calls.where((x) => x == 'POST /azura/ask').length, 1);
    });

    test('server failure gives clearly labelled general guidance', () async {
      final c = _FakeServer(askStatus: 500).controller();
      await c.loadSettings();
      await c.sendMessage('How should I involve her Wali?');
      expect(c.messages.last.text, contains('AI coach is unavailable'));
      expect(c.messages.last.text, contains('Barakah Room'));
    });

    test('clearing the chat deletes it on the server', () async {
      final server = _FakeServer();
      final c = server.controller();
      await c.loadSettings();
      await c.sendMessage('Hello');
      expect(await c.clearChat(), isNull);
      expect(server.calls.last, 'DELETE /azura/sessions/s1');
      expect(c.messages.length, 1);
    });
  });

  test('markdown marks are rendered, not shown', () {
    expect(
      azuraMarkdown('* **Deen**: *"with ease"*\n- one\n2 * 3 * 4').toPlainText(),
      '• Deen: "with ease"\n• one\n2 * 3 * 4',
    );
  });

  group('Azura page', () {
    testWidgets('header fits a phone-width screen', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final appBar in [true, false]) {
        await tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: AzuraAdvisorPage(key: ValueKey(appBar), showAppBar: appBar, controller: _FakeServer().controller()),
          ),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });

    Future<void> pump(WidgetTester tester, _FakeServer server) async {
      await tester.pumpWidget(MaterialApp(home: AzuraAdvisorPage(showAppBar: true, controller: server.controller())));
      await tester.pumpAndSettle();
    }

    testWidgets('asks for consent, then opens the chat', (tester) async {
      await pump(tester, _FakeServer(consented: false));
      expect(find.text('Before you chat with Azura'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      await tester.ensureVisible(find.text('I agree, start chatting'));
      await tester.tap(find.text('I agree, start chatting'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('20 of 20 messages left today'), findsOneWidget);
    });

    testWidgets('renders chat, and privacy sheet can withdraw consent', (tester) async {
      await pump(tester, _FakeServer());
      expect(find.text('Azura AI'), findsOneWidget);
      expect(find.text('Halal Guard'), findsOneWidget);
      expect(find.text('Analyze with a Specific Match:'), findsOneWidget);
      expect(find.text('Analyze Match Fit'), findsWidgets);

      await tester.tap(find.byTooltip('Azura Privacy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Withdraw consent'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Withdraw'));
      await tester.pumpAndSettle();
      expect(find.text('Before you chat with Azura'), findsOneWidget);
    });
  });
}
