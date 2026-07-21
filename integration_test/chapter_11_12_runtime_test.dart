import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/chapter_runtime.dart';
import 'helpers/test_env.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final ch in [11, 12]) {
    testWidgets('chapter $ch opens every lesson to an activity',
        (tester) async {
      final env = await TestEnv.fresh();
      await env.seedProfile('r1112', 'Rumi');
      await env.selectProfile('r1112');
      await seedThrough(env, 'r1112', ch - 1);
      await env.seedChapterComplete('r1112', ch, lessons: lessonCountFor(ch));
      await env.pumpApp(tester);
      await openChapterRegion(tester, ch);
      await openEveryLessonToActivity(
        tester,
        expectedLessons: lessonCountFor(ch),
        chapter: ch,
      );
      await env.dispose(tester);
    });
  }

  testWidgets('chapter 11 clock activity renders', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('r1112', 'Rumi');
    await env.selectProfile('r1112');
    await seedThrough(env, 'r1112', 10);
    await env.pumpApp(tester);
    await openChapterRegion(tester, 11);
    await openLessonByTitle(
      tester,
      expectedTitle: 'City Clocks',
      chapter: 11,
      localeLabel: 'en',
    );
    await waitFor(tester, find.byKey(const Key('activity-clock')));
    await env.dispose(tester);
  });
}
