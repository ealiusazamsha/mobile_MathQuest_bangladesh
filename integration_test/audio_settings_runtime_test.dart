import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/test_env.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('audio settings and story journal reachable', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('aud1', 'Scout');
    await env.selectProfile('aud1');
    await env.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.settings));
    await tester.tap(find.byIcon(Icons.settings));
    await waitFor(tester, find.byKey(const Key('settings-music-enabled')));
    expect(find.byKey(const Key('settings-show-timer')), findsOneWidget);
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 400));
    // Prefer Material back if present
    final back = find.byIcon(Icons.arrow_back);
    if (back.evaluate().isNotEmpty) {
      await tester.tap(back.first);
      await tester.pump(const Duration(milliseconds: 400));
    }
    await waitFor(tester, find.byKey(const Key('home-story-journal')));
    await tester.ensureVisible(find.byKey(const Key('home-story-journal')));
    await tester.tap(find.byKey(const Key('home-story-journal')));
    await waitFor(tester, find.byKey(const Key('story-journal-screen')));
    await env.dispose(tester);
  });
}
