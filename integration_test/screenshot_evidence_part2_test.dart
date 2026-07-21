import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/chapter_runtime.dart';
import 'helpers/test_env.dart';

/// Remaining store frames after part 1 (skips parent if flaky — uses home CTA).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pump(const Duration(milliseconds: 600));
    debugPrint('MQ_SHOT_READY:$name');
    await Future<void>.delayed(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> activityShot(
    WidgetTester tester, {
    required String profile,
    required int through,
    required int chapter,
    required String title,
    required String name,
  }) async {
    final e = await TestEnv.fresh();
    await e.seedProfile(profile, 'Scout');
    await e.selectProfile(profile);
    if (through > 0) await seedThrough(e, profile, through);
    await e.pumpApp(tester);
    await openChapterRegion(tester, chapter);
    await openLessonByTitle(
      tester,
      expectedTitle: title,
      chapter: chapter,
      localeLabel: 'en',
    );
    await shot(tester, name);
    await e.dispose(tester);
  }

  testWidgets('capture remaining final-ui screenshots', (tester) async {
    final envP = await TestEnv.fresh();
    await envP.seedProfile('par', 'Scout');
    await envP.selectProfile('par');
    await envP.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.play_arrow));
    await tester.ensureVisible(find.text('Parent Dashboard'));
    await tester.tap(find.text('Parent Dashboard'));
    await waitFor(tester, find.textContaining('×'),
        because: 'parent gate math prompt');
    final promptWidget =
        tester.widget<Text>(find.textContaining('To continue, solve').first);
    final match = RegExp(r'(\d+)\s*×\s*(\d+)').firstMatch(promptWidget.data!)!;
    final product = int.parse(match.group(1)!) * int.parse(match.group(2)!);
    await tester.enterText(find.byType(TextField).last, '$product');
    await tester.tap(find.text('Confirm'));
    await waitFor(tester, find.text('Skills mastered'));
    await shot(tester, '39-parent-dashboard');
    await envP.dispose(tester);

    final env3 = await TestEnv.fresh(reducedMotion: true);
    await env3.seedProfile('shotf', 'Scout');
    await env3.selectProfile('shotf');
    await seedThrough(env3, 'shotf', 14);
    await env3.pumpApp(tester);
    await openWorldMap(tester);
    await waitFor(tester, find.byKey(const Key('final-game-complete')));
    await shot(tester, '11-world-map-completed');
    await shot(tester, '14-mastered-chapter');
    await shot(tester, '41-final-game-completion');
    await env3.dispose(tester);

    final envMc = await TestEnv.fresh();
    await envMc.seedProfile('mc2', 'Scout');
    await envMc.selectProfile('mc2');
    await envMc.seedChapterComplete('mc2', 1, lessons: 1);
    await envMc.pumpApp(tester);
    await openChapterRegion(tester, 1);
    await openLessonByTitle(
      tester,
      expectedTitle: 'The Talking Stones',
      chapter: 1,
      localeLabel: 'en',
    );
    await shot(tester, '18-multiple-choice');
    await envMc.dispose(tester);

    await activityShot(
      tester,
      profile: 'vert',
      through: 1,
      chapter: 2,
      title: 'The Village Bridge',
      name: '19-vertical-operation',
    );
    await activityShot(
      tester,
      profile: 'arr',
      through: 2,
      chapter: 3,
      title: 'The Forest Drumbeats',
      name: '20-array-activity',
    );
    await activityShot(
      tester,
      profile: 'div',
      through: 3,
      chapter: 4,
      title: 'Fair Shares at the Harbour',
      name: '21-division-activity',
    );
    await activityShot(
      tester,
      profile: 'frac',
      through: 7,
      chapter: 8,
      title: 'Equal Slices of the Island',
      name: '22-fraction-activity',
    );
    await activityShot(
      tester,
      profile: 'clk',
      through: 10,
      chapter: 11,
      title: 'City Clocks',
      name: '23-clock-activity',
    );
    await activityShot(
      tester,
      profile: 'meas',
      through: 9,
      chapter: 10,
      title: 'Ropes and Sticks',
      name: '24-measurement-activity',
    );
    await activityShot(
      tester,
      profile: 'geo',
      through: 12,
      chapter: 13,
      title: 'Rails and Roads',
      name: '25-geometry-activity',
    );
    await activityShot(
      tester,
      profile: 'data',
      through: 11,
      chapter: 12,
      title: 'Garden Collecting',
      name: '26-data-activity',
    );

    debugPrint('MQ_SHOT_DONE');
  }, timeout: const Timeout(Duration(minutes: 20)));
}
