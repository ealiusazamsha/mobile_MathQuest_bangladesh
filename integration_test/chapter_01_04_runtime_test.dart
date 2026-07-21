import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/chapter_runtime.dart';
import 'helpers/test_env.dart';

Future<void> _openFirstAndGuardian(
  WidgetTester tester,
  TestEnv env,
  String studentId,
  int chapter,
  String firstLessonTitle,
) async {
  if (chapter > 1) await seedThrough(env, studentId, chapter - 1);
  final total = lessonCountFor(chapter);
  await env.seedChapterComplete(studentId, chapter, lessons: total - 1);
  await env.pumpApp(tester);
  await openChapterRegion(tester, chapter);
  await openLessonByTitle(
    tester,
    expectedTitle: firstLessonTitle,
    chapter: chapter,
    localeLabel: 'en',
  );
  await backToChapter(tester);
  await tester.ensureVisible(find.byKey(Key('lesson-card-$total')));
  await tester.tap(find.byKey(Key('lesson-card-$total')));
  await advanceIntro(tester);
  await waitForActivity(tester);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('chapter 2 locked until chapter 1 complete', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('r14', 'Rina');
    await env.selectProfile('r14');
    await env.pumpApp(tester);
    await expectChapterLockedOnMap(tester, 2);
    await env.dispose(tester);
  });

  testWidgets('chapter 1 first lesson + guardian activities', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('r14', 'Rina');
    await env.selectProfile('r14');
    await _openFirstAndGuardian(tester, env, 'r14', 1, 'The Number Towers');
    await env.dispose(tester);
  });

  testWidgets('chapter 2 first lesson + guardian activities', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('r14', 'Rina');
    await env.selectProfile('r14');
    await _openFirstAndGuardian(tester, env, 'r14', 2, 'The Village Bridge');
    await env.dispose(tester);
  });

  testWidgets('chapter 3 first lesson activity', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('r14', 'Rina');
    await env.selectProfile('r14');
    await seedThrough(env, 'r14', 2);
    await env.pumpApp(tester);
    await openChapterRegion(tester, 3);
    await openLessonByTitle(
      tester,
      expectedTitle: 'The Forest Drumbeats',
      chapter: 3,
      localeLabel: 'en',
    );
    await env.dispose(tester);
  });

  testWidgets('chapter 4 first lesson activity', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('r14', 'Rina');
    await env.selectProfile('r14');
    await seedThrough(env, 'r14', 3);
    await env.pumpApp(tester);
    await openChapterRegion(tester, 4);
    await openLessonByTitle(
      tester,
      expectedTitle: 'Fair Shares at the Harbour',
      chapter: 4,
      localeLabel: 'en',
    );
    await env.dispose(tester);
  });
}
