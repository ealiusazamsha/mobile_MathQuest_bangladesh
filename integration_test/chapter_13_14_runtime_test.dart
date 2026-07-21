import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/chapter_runtime.dart';
import 'helpers/test_env.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('chapter 13 opens first lesson + guardian to activities',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('r1314', 'Rony');
    await env.selectProfile('r1314');
    await seedThrough(env, 'r1314', 12);
    final total = lessonCountFor(13);
    // Unlock guardian while keeping lesson 1 available to open.
    await env.seedChapterComplete('r1314', 13, lessons: total - 1);

    await env.pumpApp(tester);
    await openChapterRegion(tester, 13);
    await waitFor(tester, find.byKey(const Key('chapter-lesson-list')));

    await tester.ensureVisible(find.text('Rails and Roads'));
    await tester.tap(find.text('Rails and Roads'));
    await advanceIntro(tester);
    await waitForActivity(tester);
    await backToChapter(tester);

    await tester.ensureVisible(find.byKey(Key('lesson-card-$total')));
    await tester.tap(find.byKey(Key('lesson-card-$total')));
    await advanceIntro(tester);
    await waitForActivity(tester);
    await env.dispose(tester);
  });

  testWidgets('chapter 14 opens first lesson to an activity', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('r1314', 'Rony');
    await env.selectProfile('r1314');
    await seedThrough(env, 'r1314', 13);
    await env.pumpApp(tester);
    await openChapterRegion(tester, 14);
    await waitFor(tester, find.byKey(const Key('chapter-lesson-list')));
    await tester.ensureVisible(find.byKey(const Key('lesson-card-1')));
    await tester.tap(find.byKey(const Key('lesson-card-1')));
    await advanceIntro(tester);
    await waitForActivity(tester);
    await env.dispose(tester);
  });

  testWidgets('chapter 14 unlocks only after chapter 13', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('r1314', 'Rony');
    await env.selectProfile('r1314');
    await seedThrough(env, 'r1314', 12);
    await env.pumpApp(tester);
    await expectChapterLockedOnMap(tester, 14);
    await env.dispose(tester);
  });
}
