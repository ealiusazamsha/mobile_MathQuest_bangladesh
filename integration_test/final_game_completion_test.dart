import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mathquest_bangladesh/domain/services/achievement_evaluator.dart';

import 'helpers/chapter_runtime.dart';
import 'helpers/test_env.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'final crystal banner + idempotent badge after chapters 1–14 complete',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('finalA', 'Farah');
    await env.seedProfile('finalB', 'Bakul');
    await env.selectProfile('finalA');
    await seedThrough(env, 'finalA', 14);

    await env.pumpApp(tester);
    await openWorldMap(tester);
    await waitFor(tester, find.byKey(const Key('final-game-complete')));
    expect(find.textContaining('Crystal'), findsWidgets);

    // Allow post-frame award.
    await tester.pump(const Duration(milliseconds: 500));
    var rewards = await env.progress.getRewards('finalA', 50);
    final crystal = rewards.where((r) =>
        r.sourceId == AchievementEvaluator.crystalAwardSourceId ||
        r.id == AchievementEvaluator.crystalRewardId('finalA'));
    expect(crystal.length, 1);

    // Rapid re-entry must not duplicate.
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byIcon(Icons.map));
    await waitFor(tester, find.byKey(const Key('final-game-complete')));
    await tester.pump(const Duration(milliseconds: 500));
    rewards = await env.progress.getRewards('finalA', 50);
    expect(
      rewards
          .where((r) =>
              r.sourceId == AchievementEvaluator.crystalAwardSourceId ||
              r.id == AchievementEvaluator.crystalRewardId('finalA'))
          .length,
      1,
    );

    // Achievements screen shows crystal unlocked.
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 400));
    await waitFor(tester, find.byKey(const Key('home-achievements')));
    await tester.ensureVisible(find.byKey(const Key('home-achievements')));
    await tester.tap(find.byKey(const Key('home-achievements')));
    await waitFor(tester, find.byKey(const Key('achievements-list')));
    await tester.scrollUntilVisible(
      find.byKey(const Key('achievement-crystal_restored')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
        find.byKey(const Key('achievement-crystal_restored')), findsOneWidget);

    // Profile B remains incomplete.
    await env.dispose(tester);
    final env2 = await TestEnv.relaunch();
    await env2.selectProfile('finalB');
    await env2.pumpApp(tester);
    await openWorldMap(tester);
    expect(find.byKey(const Key('final-game-complete')), findsNothing);
    final bRewards = await env2.progress.getRewards('finalB', 50);
    expect(
      bRewards
          .any((r) => r.sourceId == AchievementEvaluator.crystalAwardSourceId),
      isFalse,
    );
    await env2.dispose(tester);
  });

  testWidgets('chapters 1–13 complete unlocks chapter 14 region',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('finalC', 'Cira');
    await env.selectProfile('finalC');
    await seedThrough(env, 'finalC', 13);
    await env.pumpApp(tester);
    await openChapterRegion(tester, 14);
    await waitFor(tester, find.byKey(const Key('chapter-lesson-list')));
    await env.dispose(tester);
  });
}
