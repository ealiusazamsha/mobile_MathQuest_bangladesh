import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/test_env.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('story unlock state stays profile-isolated', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('s1', 'Scout');
    await env.seedProfile('s2', 'Rina');
    await env.selectProfile('s1');
    await env.db.db.insert('story_progress', {
      'student_id': 's1',
      'segment_id': 'chapter-01-opening',
      'chapter_id': 'chapter_01',
      'heard': 1,
      'skipped': 0,
      'heard_at': DateTime(2026).millisecondsSinceEpoch,
    });
    await env.pumpApp(tester);
    await waitFor(tester, find.byKey(const Key('home-story-journal')));
    await tester.ensureVisible(find.byKey(const Key('home-story-journal')));
    await tester.tap(find.byKey(const Key('home-story-journal')),
        warnIfMissed: false);
    await waitFor(tester, find.byKey(const Key('story-journal-screen')));
    await waitFor(tester, find.textContaining('Chapter 1'), maxPumps: 200);
    await env.dispose(tester);

    final env2 = await TestEnv.relaunch();
    await env2.selectProfile('s2');
    await env2.pumpApp(tester);
    await waitFor(tester, find.byKey(const Key('home-story-journal')));
    await tester.ensureVisible(find.byKey(const Key('home-story-journal')));
    await tester.tap(find.byKey(const Key('home-story-journal')),
        warnIfMissed: false);
    await waitFor(tester, find.byKey(const Key('story-journal-screen')));
    expect(find.byKey(const Key('story-journal-screen')), findsOneWidget);
    await env2.dispose(tester);
  });
}
