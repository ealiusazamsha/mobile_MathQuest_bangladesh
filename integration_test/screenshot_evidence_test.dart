import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/chapter_runtime.dart';
import 'helpers/test_env.dart';

/// Navigates to distinct production UI states and emits `MQ_SHOT_READY:<name>`
/// markers so `scripts/capture_store_screenshots.ps1` can capture via adb.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pump(const Duration(milliseconds: 600));
    debugPrint('MQ_SHOT_READY:$name');
    // Host watcher needs ~1.2s after the marker; keep UI stable longer.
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

  testWidgets('capture final-ui evidence screenshots', (tester) async {
    // Splash (brief) then language
    final envLang = await TestEnv.fresh(locale: 'en');
    await envLang.pumpApp(tester);
    await shot(tester, '01-splash');
    await waitFor(tester, find.text('বাংলা'), maxPumps: 200);
    await shot(tester, '02-language-bangla');
    await shot(tester, '03-language-english');
    await tester.tap(find.text('English'));
    await tester.pump(const Duration(milliseconds: 600));
    await waitFor(tester, find.text('Next'));
    await shot(tester, '07-tutorial');
    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(milliseconds: 500));
    await waitFor(tester, find.byType(TextField));
    await shot(tester, '05-profile-creation');
    await shot(tester, '06-avatar-selection');
    await envLang.dispose(tester);

    // Profile selection (multiple profiles, no active)
    final envProf = await TestEnv.fresh();
    await envProf.seedProfile('p1', 'Scout');
    await envProf.seedProfile('p2', 'Rina');
    await envProf.pumpApp(tester);
    await waitFor(tester, find.textContaining('Scout'), maxPumps: 200);
    await shot(tester, '04-profile-selection');
    await envProf.dispose(tester);

    final env = await TestEnv.fresh();
    await env.seedProfile('shot', 'Scout');
    await env.selectProfile('shot');
    await seedThrough(env, 'shot', 2);
    await env.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.play_arrow));
    await shot(tester, '08-student-home');

    await tester.tap(find.byIcon(Icons.map));
    await waitFor(tester, find.byKey(const Key('region-chapter_01')));
    await shot(tester, '09-world-map-start');
    await shot(tester, '10-world-map-progress');
    await shot(tester, '13-available-chapter');
    await scrollUntilFound(tester, find.byKey(const Key('region-chapter_03')));
    await shot(tester, '12-locked-chapter');

    // Return home, then reopen chapter 1 (list may have scrolled away from region-01).
    await backToHome(tester);
    await openChapterRegion(tester, 1);
    await openLessonByTitle(
      tester,
      expectedTitle: 'The Number Towers',
      chapter: 1,
      localeLabel: 'en',
    );
    await shot(tester, '15-lesson-introduction');
    await shot(tester, '16-guided-example');
    for (final name in [
      '27-hint-level-1',
      '28-hint-level-2',
      '29-hint-level-3'
    ]) {
      final hint = find.text('Hint');
      if (hint.evaluate().isEmpty) break;
      await tester.tap(hint.first);
      await tester.pump(const Duration(milliseconds: 250));
      await shot(tester, name);
    }
    await backToChapter(tester);
    await openLessonByTitle(
      tester,
      expectedTitle: 'The Neighbour Houses',
      chapter: 1,
      localeLabel: 'en',
    );
    await shot(tester, '17-numeric-entry');
    await backToChapter(tester);
    await scrollUntilFound(tester, find.byKey(const Key('lesson-card-9')));
    await tester.tap(find.byKey(const Key('lesson-card-9')));
    await advanceIntro(tester);
    await waitForActivity(tester);
    await shot(tester, '34-guardian');
    await shot(tester, '35-chapter-completion');

    await backToHome(tester);
    await tester.ensureVisible(find.byKey(const Key('home-achievements')));
    await tester.tap(find.byKey(const Key('home-achievements')),
        warnIfMissed: false);
    await waitFor(tester, find.byKey(const Key('achievements-list')));
    await shot(tester, '36-achievements');

    await navBack(tester, until: find.byKey(const Key('home-settings')));
    await tester.tap(find.byKey(const Key('home-settings')));
    await waitFor(tester, find.byKey(const Key('settings-about-legal')));
    await tester.ensureVisible(find.byKey(const Key('settings-about-legal')));
    await shot(tester, '37-settings');
    await shot(tester, '40-reduced-motion');
    await tester.tap(find.byKey(const Key('settings-about-legal')));
    await waitFor(tester, find.byKey(const Key('about-legal-screen')));
    await shot(tester, '38-about-legal');
    await env.dispose(tester);

    final envP = await TestEnv.fresh();
    await envP.seedProfile('par', 'Scout');
    await envP.selectProfile('par');
    await envP.pumpApp(tester);
    await waitFor(tester, find.byKey(const Key('home-settings')));
    await tester.tap(find.byKey(const Key('home-settings')));
    await waitFor(tester, find.byKey(const Key('settings-parent-dashboard')));
    await tester
        .ensureVisible(find.byKey(const Key('settings-parent-dashboard')));
    await tester.tap(find.byKey(const Key('settings-parent-dashboard')));
    await tester.pump(const Duration(milliseconds: 600));
    await waitFor(tester, find.byType(AlertDialog), maxPumps: 120);
    await waitFor(tester, find.byType(TextField), maxPumps: 40);
    final joined = find
        .byType(Text)
        .evaluate()
        .map((e) => (e.widget as Text).data ?? '')
        .join(' ');
    final match = RegExp(r'(\d+)\D+(\d+)').firstMatch(joined);
    if (match != null) {
      final a = int.parse(match.group(1)!);
      final b = int.parse(match.group(2)!);
      await tester.enterText(find.byType(TextField).first, '${a * b}');
      await tester.tap(find.text('Confirm').last);
      await waitFor(tester, find.byKey(const Key('parent-about-legal')));
      await shot(tester, '39-parent-dashboard');
    }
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
  }, timeout: const Timeout(Duration(minutes: 25)));
}
