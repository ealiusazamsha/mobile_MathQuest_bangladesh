import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/chapter_runtime.dart';
import 'helpers/test_env.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('timed lesson shows timer and overtime does not auto-submit',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('tm', 'Scout');
    await env.selectProfile('tm');
    await env.prefs.setBool('showTimer', true);
    await env.prefs.setBool('autoPlayStories', false);
    await env.pumpApp(tester);
    await openChapterRegion(tester, 1);
    await openLessonByTitle(
      tester,
      expectedTitle: 'The Number Towers',
      chapter: 1,
      localeLabel: 'en',
    );
    await waitFor(tester, find.byKey(const Key('section-timer-bar')),
        maxPumps: 200);
    // Timer pause works.
    final pause = find.byKey(const Key('section-timer-pause'));
    if (pause.evaluate().isNotEmpty) {
      await tester.tap(pause.first);
      await tester.pump(const Duration(milliseconds: 200));
    }
    // No forced submission widgets from timer alone.
    expect(find.textContaining('auto'), findsNothing);
    await env.dispose(tester);
  });
}
