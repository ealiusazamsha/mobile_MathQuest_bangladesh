import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/chapter_runtime.dart';
import 'helpers/test_env.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'reduced motion preference enables, persists, and keeps flows usable',
      (tester) async {
    final env = await TestEnv.fresh(reducedMotion: true);
    await env.seedProfile('rm1', 'Rina');
    await env.selectProfile('rm1');
    expect(env.prefs.getBool('reducedMotion'), isTrue);

    await env.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.play_arrow));
    // Prefs already seed reduced motion; confirm Settings loads and toggle exists.
    await waitFor(tester, find.byKey(const Key('home-settings')));
    await tester.tap(find.byKey(const Key('home-settings')));
    await tester.pump(const Duration(milliseconds: 500));
    await waitFor(tester, find.byKey(const Key('settings-about-legal')),
        maxPumps: 200);
    // Prefer key; fall back to title text for older builds.
    final reducedKey = find.byKey(const Key('settings-reduced-motion'));
    final reducedText = find.text('Reduced motion');
    if (reducedKey.evaluate().isEmpty && reducedText.evaluate().isEmpty) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(
      reducedKey.evaluate().isNotEmpty || reducedText.evaluate().isNotEmpty,
      isTrue,
      reason: 'Reduced motion control should appear in Settings',
    );
    expect(env.prefs.getBool('reducedMotion'), isTrue);
    await navBack(tester, until: find.byIcon(Icons.map));

    await openChapterRegion(tester, 1);
    await openLessonByTitle(
      tester,
      expectedTitle: 'The Number Towers',
      chapter: 1,
      localeLabel: 'en',
    );
    await waitForActivity(tester);
    await backToChapter(tester);
    await env.dispose(tester);

    final env2 = await TestEnv.relaunch();
    expect(env2.prefs.getBool('reducedMotion'), isTrue);
    await env2.selectProfile('rm1');
    await env2.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.map));
    await openWorldMap(tester);
    expect(find.byKey(const Key('region-chapter_01')), findsOneWidget);
    await env2.dispose(tester);
  });

  testWidgets('reduced motion: achievements and final-game remain usable',
      (tester) async {
    final env = await TestEnv.fresh(reducedMotion: true);
    await env.seedProfile('rm3', 'Rina', coins: 100);
    await env.selectProfile('rm3');
    await seedThrough(env, 'rm3', 14);
    await env.pumpApp(tester);

    await openWorldMap(tester);
    await waitFor(tester, find.byKey(const Key('final-game-complete')));
    expect(find.textContaining('Crystal'), findsWidgets);

    await backToHome(tester);
    await waitFor(tester, find.byKey(const Key('home-achievements')));
    await tester.ensureVisible(find.byKey(const Key('home-achievements')));
    await tester.tap(find.byKey(const Key('home-achievements')),
        warnIfMissed: false);
    await waitFor(tester, find.byKey(const Key('achievements-list')));
    await tester.scrollUntilVisible(
      find.byKey(const Key('achievement-crystal_restored')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
        find.byKey(const Key('achievement-crystal_restored')), findsOneWidget);
    await env.dispose(tester);
  });

  testWidgets('reduced motion: guardian flow still reaches activity',
      (tester) async {
    final env = await TestEnv.fresh(reducedMotion: true);
    await env.seedProfile('rm4', 'Rina');
    await env.selectProfile('rm4');
    await env.seedChapterComplete('rm4', 1, lessons: 8);
    await env.pumpApp(tester);
    await openChapterRegion(tester, 1);
    await scrollUntilFound(tester, find.byKey(const Key('lesson-card-9')));
    await tester.tap(find.byKey(const Key('lesson-card-9')));
    await advanceIntro(tester);
    await waitForActivity(tester);
    await env.dispose(tester);
  });
}
