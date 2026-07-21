import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/chapter_runtime.dart';
import 'helpers/test_env.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('chapter 8 locked until chapter 7 complete', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('r810', 'Rupa');
    await env.selectProfile('r810');
    await seedThrough(env, 'r810', 6);
    await env.pumpApp(tester);
    await expectChapterLockedOnMap(tester, 8);
    await env.dispose(tester);
  });

  for (final ch in [8, 9, 10]) {
    testWidgets('chapter $ch opens every lesson to an activity',
        (tester) async {
      final env = await TestEnv.fresh();
      await env.seedProfile('r810', 'Rupa');
      await env.selectProfile('r810');
      await seedThrough(env, 'r810', ch - 1);
      await env.seedChapterComplete('r810', ch, lessons: lessonCountFor(ch));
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

  testWidgets('chapter 8 fraction activity accepts interaction',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('r810', 'Rupa');
    await env.selectProfile('r810');
    await seedThrough(env, 'r810', 7);
    await env.pumpApp(tester);
    await openChapterRegion(tester, 8);
    await openLessonByTitle(
      tester,
      expectedTitle: 'Equal Slices of the Island',
      chapter: 8,
      localeLabel: 'en',
    );
    await waitFor(tester, find.byKey(const Key('activity-fraction')));
    await submitChoiceAndExpectFeedback(tester);
    await env.dispose(tester);
  });
}
