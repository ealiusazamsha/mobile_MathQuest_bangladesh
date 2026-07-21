import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/test_env.dart';

/// Batch A progression on a real device: unlock chain, lesson interactivity,
/// guardian assessment — driven through the production UI against seeded
/// persisted progress.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'seeded chapter 1 completion unlocks chapter 2; a chapter 2 '
      'lesson is genuinely interactive', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('itA', 'Anika');
    await env.selectProfile('itA');
    await env.seedChapterComplete('itA', 1);
    await env.pumpApp(tester);

    // Home -> world map.
    await waitFor(tester, find.byIcon(Icons.play_arrow),
        because: 'returning user must land on home');
    await tester.tap(find.byIcon(Icons.map));
    await waitFor(tester, find.byKey(const Key('region-chapter_02')));

    // Chapter 2 must be tappable and show its lesson list.
    await tester.tap(find.byKey(const Key('region-chapter_02')));
    await waitFor(tester, find.byKey(const Key('chapter-lesson-list')));

    // Open the first lesson: story -> concept -> first question.
    await tester.tap(find.text('The Village Bridge'));
    await waitFor(tester, find.byType(ElevatedButton));
    await tester.tap(find.byType(ElevatedButton)); // story -> concept
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byType(ElevatedButton)); // concept -> questions
    await waitFor(tester, find.byKey(const Key('activity-vertical-operation')),
        because: 'ADD.VERTICAL lesson must render the column activity');

    // Interactivity: type a deliberate wrong answer, submit, get feedback.
    await tester.enterText(find.byType(TextField), '1');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await waitFor(tester, find.text('Next'),
        because: 'feedback with explanation must follow submission');
    await tester.tap(find.text('Next'));
    await waitFor(tester, find.byKey(const Key('activity-vertical-operation')),
        because: 'second question must appear after feedback');

    await env.dispose(tester);
  });

  testWidgets('chapter 3 stays locked when only chapter 1 is complete',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('itA', 'Anika');
    await env.selectProfile('itA');
    await env.seedChapterComplete('itA', 1);
    await env.pumpApp(tester);

    await waitFor(tester, find.byIcon(Icons.play_arrow));
    await tester.tap(find.byIcon(Icons.map));
    await waitFor(tester, find.byKey(const Key('region-chapter_03')));

    // Tapping the locked card must not navigate anywhere.
    await tester.tap(find.byKey(const Key('region-chapter_03')));
    await expectNever(tester, find.byKey(const Key('chapter-lesson-list')));

    await env.dispose(tester);
  });

  testWidgets('guardian assessment opens with a mixed real activity',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('itA', 'Anika');
    await env.selectProfile('itA');
    await env.seedChapterComplete('itA', 1);
    // Lessons 1-5 of chapter 2 done -> guardian (lesson 6) unlocked.
    await env.seedChapterComplete('itA', 2, lessons: 5);
    await env.pumpApp(tester);

    await waitFor(tester, find.byIcon(Icons.play_arrow));
    await tester.tap(find.byIcon(Icons.map));
    await waitFor(tester, find.byKey(const Key('region-chapter_02')));
    await tester.tap(find.byKey(const Key('region-chapter_02')));
    await waitFor(tester, find.byKey(const Key('chapter-lesson-list')));

    await tester.tap(find.text('Guardian Challenge'));
    await waitFor(tester, find.byType(ElevatedButton));
    await tester.tap(find.byType(ElevatedButton)); // story
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byType(ElevatedButton)); // concept

    // The guardian's first question renders one of the chapter's real
    // activity types (delegated by seed — any of these is valid).
    const candidates = [
      Key('activity-vertical-operation'),
      Key('activity-numeric-entry'),
    ];
    var found = false;
    for (var i = 0; i < 150 && !found; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      found = candidates.any((k) => find.byKey(k).evaluate().isNotEmpty);
    }
    expect(found, isTrue,
        reason: 'guardian must render a real delegated activity');

    await env.dispose(tester);
  });
}
