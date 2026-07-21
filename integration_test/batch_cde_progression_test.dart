import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/test_env.dart';

int _lessonCount(int chapter) {
  if (chapter == 1) return 9;
  if (chapter <= 4) return 6;
  if (chapter <= 7) return 5;
  if (chapter <= 11) return 6;
  return 5;
}

Future<void> _seedThrough(TestEnv env, String id, int throughChapter) async {
  for (var ch = 1; ch <= throughChapter; ch++) {
    await env.seedChapterComplete(id, ch, lessons: _lessonCount(ch));
  }
}

Future<void> _openMapRegion(WidgetTester tester, String chapterId) async {
  await waitFor(tester, find.byIcon(Icons.play_arrow));
  await tester.tap(find.byIcon(Icons.map));
  await waitFor(tester, find.byKey(const Key('region-chapter_01')));
  await scrollUntilFound(tester, find.byKey(Key('region-$chapterId')));
  await tester.tap(find.byKey(Key('region-$chapterId')));
}

/// Batch C–E on-device: chapters 8–14 unlock chain and new activities.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'chapters 1–7 complete unlocks chapter 8; fraction activity loads',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('itC', 'Champa');
    await env.selectProfile('itC');
    await _seedThrough(env, 'itC', 7);
    await env.pumpApp(tester);

    await _openMapRegion(tester, 'chapter_08');
    await waitFor(tester, find.byKey(const Key('chapter-lesson-list')));

    await tester.ensureVisible(find.text('Equal Slices of the Island'));
    await tester.tap(find.text('Equal Slices of the Island'));
    await waitFor(tester, find.byType(ElevatedButton));
    await tester.ensureVisible(find.byType(ElevatedButton).last);
    await tester.tap(find.byType(ElevatedButton).last);
    await tester.pump(const Duration(milliseconds: 400));
    await waitFor(tester, find.byType(ElevatedButton));
    await tester.ensureVisible(find.byType(ElevatedButton).last);
    await tester.tap(find.byType(ElevatedButton).last);
    await waitFor(tester, find.byKey(const Key('activity-fraction')),
        because: 'FRAC.EQUAL_PARTS must render fraction_model activity');

    await env.dispose(tester);
  });

  testWidgets('chapter 9 stays locked until chapter 8 is complete',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('itC', 'Champa');
    await env.selectProfile('itC');
    await _seedThrough(env, 'itC', 7);
    await env.pumpApp(tester);

    await _openMapRegion(tester, 'chapter_09');
    // Locked regions have a null onTap — stay on the map.
    await expectNever(tester, find.byKey(const Key('chapter-lesson-list')));
    expect(find.textContaining('Locked'), findsWidgets);

    await env.dispose(tester);
  });

  testWidgets('chapter 11 clock activity loads after chapters 1–10',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('itD', 'Dipto');
    await env.selectProfile('itD');
    await _seedThrough(env, 'itD', 10);
    await env.pumpApp(tester);

    await _openMapRegion(tester, 'chapter_11');
    await waitFor(tester, find.byKey(const Key('chapter-lesson-list')));

    await tester.ensureVisible(find.text('City Clocks'));
    await tester.tap(find.text('City Clocks'));
    await waitFor(tester, find.byType(ElevatedButton));
    await tester.ensureVisible(find.byType(ElevatedButton).last);
    await tester.tap(find.byType(ElevatedButton).last);
    await tester.pump(const Duration(milliseconds: 400));
    await waitFor(tester, find.byType(ElevatedButton));
    await tester.ensureVisible(find.byType(ElevatedButton).last);
    await tester.tap(find.byType(ElevatedButton).last);
    await waitFor(tester, find.byKey(const Key('activity-clock')),
        because: 'TIME.READ_CLOCK must render clock_face activity');

    await env.dispose(tester);
  });

  testWidgets('chapter 14 unlocks after chapters 1–13 and shows lessons',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('itE', 'Esha');
    await env.selectProfile('itE');
    await _seedThrough(env, 'itE', 13);
    await env.pumpApp(tester);

    await _openMapRegion(tester, 'chapter_14');
    await waitFor(tester, find.byKey(const Key('chapter-lesson-list')));
    expect(find.byKey(const Key('chapter-locked-state')), findsNothing);

    await env.dispose(tester);
  });
}
