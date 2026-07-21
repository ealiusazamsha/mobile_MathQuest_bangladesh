import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/test_env.dart';

/// Batch B on-device: chapters 5–7 unlock chain and interactivity.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'chapters 1–4 complete unlocks chapter 5; OPS lesson is interactive',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('itB', 'Badhon');
    await env.selectProfile('itB');
    for (var ch = 1; ch <= 4; ch++) {
      await env.seedChapterComplete('itB', ch, lessons: ch == 1 ? 9 : 6);
    }
    await env.pumpApp(tester);

    await waitFor(tester, find.byIcon(Icons.play_arrow));
    await tester.tap(find.byIcon(Icons.map));
    await waitFor(tester, find.byKey(const Key('region-chapter_05')));
    await tester.tap(find.byKey(const Key('region-chapter_05')));
    await waitFor(tester, find.byKey(const Key('chapter-lesson-list')));

    await tester.tap(find.text('Choosing the Right Tool'));
    await waitFor(tester, find.byType(ElevatedButton));
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byType(ElevatedButton));
    await waitFor(tester, find.byKey(const Key('activity-choice')),
        because: 'OPS.SELECT_OPERATION must render choice activity');

    await tester.tap(find.byType(InkWell).first);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Check'));
    await waitFor(tester, find.text('Next'),
        because: 'feedback must follow a submitted choice');

    await env.dispose(tester);
  });

  testWidgets('chapter 6 stays locked until chapter 5 is complete',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('itB', 'Badhon');
    await env.selectProfile('itB');
    for (var ch = 1; ch <= 4; ch++) {
      await env.seedChapterComplete('itB', ch, lessons: ch == 1 ? 9 : 6);
    }
    await env.pumpApp(tester);

    await waitFor(tester, find.byIcon(Icons.play_arrow));
    await tester.tap(find.byIcon(Icons.map));
    await waitFor(tester, find.byKey(const Key('region-chapter_06')));
    await tester.tap(find.byKey(const Key('region-chapter_06')));
    await expectNever(tester, find.byKey(const Key('chapter-lesson-list')));

    await env.dispose(tester);
  });

  testWidgets('chapter 5 complete unlocks chapter 6 SYM lesson',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('itB', 'Badhon');
    await env.selectProfile('itB');
    for (var ch = 1; ch <= 5; ch++) {
      final lessons = ch == 1 ? 9 : (ch <= 4 ? 6 : 5);
      await env.seedChapterComplete('itB', ch, lessons: lessons);
    }
    await env.pumpApp(tester);

    await waitFor(tester, find.byIcon(Icons.play_arrow));
    await tester.tap(find.byIcon(Icons.map));
    await waitFor(tester, find.byKey(const Key('region-chapter_06')));
    await tester.tap(find.byKey(const Key('region-chapter_06')));
    await waitFor(tester, find.byKey(const Key('chapter-lesson-list')));

    await tester.tap(find.text('The Missing Symbol'));
    await waitFor(tester, find.byType(ElevatedButton));
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byType(ElevatedButton));
    await waitFor(tester, find.byKey(const Key('activity-choice')),
        because: 'SYM.OPERATIONS must render choice activity');

    await env.dispose(tester);
  });

  testWidgets('chapter 6 complete unlocks chapter 7 FAC lesson',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('itB', 'Badhon');
    await env.selectProfile('itB');
    for (var ch = 1; ch <= 6; ch++) {
      final lessons = ch == 1 ? 9 : (ch <= 4 ? 6 : 5);
      await env.seedChapterComplete('itB', ch, lessons: lessons);
    }
    await env.pumpApp(tester);

    await waitFor(tester, find.byIcon(Icons.play_arrow));
    await tester.tap(find.byIcon(Icons.map));
    await waitFor(tester, find.byKey(const Key('region-chapter_07')));
    await tester.tap(find.byKey(const Key('region-chapter_07')));
    await waitFor(tester, find.byKey(const Key('chapter-lesson-list')),
        because: 'chapter 7 must unlock after chapter 6');
    await tester.tap(find.text('The Multiple Hammer'));
    await waitFor(tester, find.byType(ElevatedButton));
    await tester.ensureVisible(find.byType(ElevatedButton).last);
    await tester.tap(find.byType(ElevatedButton).last);
    await tester.pump(const Duration(milliseconds: 400));
    await waitFor(tester, find.byType(ElevatedButton));
    await tester.ensureVisible(find.byType(ElevatedButton).last);
    await tester.tap(find.byType(ElevatedButton).last);
    await waitFor(tester, find.byKey(const Key('activity-choice')),
        because: 'FAC.MULTIPLES must render choice activity');

    await env.dispose(tester);
  });
}
