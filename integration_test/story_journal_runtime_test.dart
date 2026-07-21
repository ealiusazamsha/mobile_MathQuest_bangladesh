import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/test_env.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('story journal opens and shows chapter segments', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('sj', 'Scout');
    await env.selectProfile('sj');
    await env.pumpApp(tester);
    await waitFor(tester, find.byKey(const Key('home-story-journal')));
    await tester.ensureVisible(find.byKey(const Key('home-story-journal')));
    await tester.tap(find.byKey(const Key('home-story-journal')),
        warnIfMissed: false);
    await waitFor(tester, find.byKey(const Key('story-journal-screen')));
    await waitFor(tester, find.textContaining('Chapter 1'), maxPumps: 200);
    expect(find.byKey(const Key('story-segment-chapter-01-opening')),
        findsOneWidget);
    await env.dispose(tester);
  });
}
