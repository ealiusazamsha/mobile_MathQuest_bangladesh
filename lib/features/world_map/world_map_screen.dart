import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/providers.dart';
import '../../core/branding/resilient_solutions.dart';
import '../../core/theme/game_tokens.dart';
import '../../core/widgets/region_style.dart';
import '../../domain/entities/chapter.dart';
import '../../domain/entities/lesson_progress.dart';
import '../../domain/services/achievement_evaluator.dart';

/// World map: 14 regions, lock state, stars (SRS 19.4, FR-004/005).
///
/// The lesson-progress future is created once in [initState] — never inside
/// build — to avoid the FutureBuilder rebuild/refetch loop.
class WorldMapScreen extends ConsumerStatefulWidget {
  const WorldMapScreen({super.key});

  @override
  ConsumerState<WorldMapScreen> createState() => _WorldMapScreenState();
}

class _WorldMapScreenState extends ConsumerState<WorldMapScreen> {
  late Future<List<LessonProgress>> _progressFuture;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(activeProfileProvider);
    _progressFuture = profile == null
        ? Future.value(const [])
        : ref.read(progressRepositoryProvider).getAllLessonProgress(profile.id);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final chapters = ref.watch(chaptersProvider);

    return Scaffold(
      appBar: AppBar(title: Text(loc.t('map.title'))),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: GameTokens.skyGradient),
        child: chapters.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _ErrorState(message: '$e'),
          data: (list) => FutureBuilder<List<LessonProgress>>(
            future: _progressFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final progress = snapshot.data ?? const <LessonProgress>[];
              final completedLessonIds = progress
                  .where((p) => p.completed)
                  .map((p) => p.lessonId)
                  .toSet();
              final allDone = list.isNotEmpty &&
                  list.every((c) =>
                      c.lessonIds.isNotEmpty &&
                      c.lessonIds.every(completedLessonIds.contains));
              return ListView.builder(
                key: const Key('world-map-list'),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                itemCount: list.length + (allDone ? 1 : 0),
                itemBuilder: (context, i) {
                  if (allDone && i == 0) {
                    return _FinalCrystalBanner(
                      onShown: () =>
                          _ensureCrystalAward(list, completedLessonIds),
                    );
                  }
                  final chapter = list[allDone ? i - 1 : i];
                  final unlocked =
                      _isUnlocked(chapter, list, completedLessonIds);
                  final stars = progress
                      .where((p) => chapter.lessonIds.contains(p.lessonId))
                      .fold<int>(0, (s, p) => s + p.bestStars);
                  final done = chapter.lessonIds.isNotEmpty &&
                      chapter.lessonIds.every(completedLessonIds.contains);
                  final mastered = done &&
                      stars >= (chapter.lessonIds.length * 3 * 0.8).round();
                  return _RegionCard(
                    index: allDone ? i - 1 : i,
                    chapter: chapter,
                    unlocked: unlocked,
                    stars: stars,
                    completed: done,
                    mastered: mastered,
                    onTap: unlocked && chapter.playable
                        ? () => context.push('/chapter/${chapter.id}')
                        : null,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  /// Chapter 1 always unlocked; others unlock when the prerequisite
  /// chapter's lessons are all complete (FR-005).
  bool _isUnlocked(
      Chapter chapter, List<Chapter> all, Set<String> completedLessonIds) {
    if (chapter.prerequisiteChapterIds.isEmpty) return true;
    for (final prereqId in chapter.prerequisiteChapterIds) {
      final prereq = all.firstWhere((c) => c.id == prereqId);
      if (prereq.lessonIds.isEmpty) return false;
      if (!prereq.lessonIds.every(completedLessonIds.contains)) return false;
    }
    return true;
  }

  Future<void> _ensureCrystalAward(
      List<Chapter> chapters, Set<String> completed) async {
    final profile = ref.read(activeProfileProvider);
    if (profile == null) return;
    final allDone = chapters.isNotEmpty &&
        chapters.every((c) =>
            c.lessonIds.isNotEmpty && c.lessonIds.every(completed.contains));
    if (!allDone) return;
    final repo = ref.read(progressRepositoryProvider);
    final rewards = await repo.getRewards(profile.id, 500);
    final already = rewards.any((r) =>
        r.id == AchievementEvaluator.crystalRewardId(profile.id) ||
        r.sourceId == AchievementEvaluator.crystalAwardSourceId);
    final award = const AchievementEvaluator().buildCrystalAward(
      studentId: profile.id,
      allChaptersDone: true,
      alreadyAwarded: already,
    );
    if (award != null) {
      await repo.insertReward(award);
    }
  }
}

class _FinalCrystalBanner extends StatefulWidget {
  const _FinalCrystalBanner({this.onShown});

  final Future<void> Function()? onShown;

  @override
  State<_FinalCrystalBanner> createState() => _FinalCrystalBannerState();
}

class _FinalCrystalBannerState extends State<_FinalCrystalBanner> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onShown?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Container(
      key: const Key('final-game-complete'),
      margin: const EdgeInsets.only(bottom: GameTokens.spaceMd),
      padding: const EdgeInsets.all(GameTokens.spaceLg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            GameTokens.sun.withValues(alpha: 0.35),
            GameTokens.ocean.withValues(alpha: 0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(GameTokens.radiusLg),
        boxShadow: GameTokens.cardShadow,
      ),
      child: Column(
        children: [
          const Icon(Icons.auto_awesome, size: 48, color: GameTokens.sun),
          const SizedBox(height: GameTokens.spaceSm),
          Text(
            loc.t('map.crystalRestored'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: GameTokens.ink,
                ),
          ),
          const SizedBox(height: GameTokens.spaceXs),
          Text(
            loc.t('map.crystalRestoredBody'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: GameTokens.spaceSm),
          Text(
            loc.isBangla
                ? ResilientSolutions.copyrightBn
                : ResilientSolutions.copyrightEn,
            key: const Key('copyright-notice'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: GameTokens.locked,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _RegionCard extends StatelessWidget {
  const _RegionCard({
    required this.index,
    required this.chapter,
    required this.unlocked,
    required this.stars,
    required this.completed,
    required this.mastered,
    this.onTap,
  });

  final int index;
  final Chapter chapter;
  final bool unlocked;
  final int stars;
  final bool completed;
  final bool mastered;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final style = RegionStyle.of(chapter.regionTheme);
    final maxStars = chapter.lessonIds.length * 3;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduceMotion ? 0 : 24, end: 0),
      duration: reduceMotion
          ? Duration.zero
          : Duration(milliseconds: 220 + (index % 5) * 40),
      curve: GameTokens.softIn,
      builder: (_, dy, child) =>
          Transform.translate(offset: Offset(0, dy), child: child),
      child: Container(
        key: Key('region-${chapter.id}'),
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: unlocked
              ? GameTokens.cloud
              : GameTokens.cloud.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(GameTokens.radiusMd),
          boxShadow: unlocked ? GameTokens.cardShadow : null,
          border: Border.all(
            color: mastered
                ? GameTokens.sun
                : completed
                    ? GameTokens.leaf
                    : unlocked
                        ? style.color.withValues(alpha: 0.35)
                        : GameTokens.locked.withValues(alpha: 0.35),
            width: mastered || completed ? 2.5 : 1.5,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(GameTokens.radiusMd),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(GameTokens.spaceMd),
              child: Row(
                children: [
                  Semantics(
                    label: loc.t(chapter.regionKey),
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor:
                          unlocked ? style.color : GameTokens.locked,
                      child: Icon(
                        unlocked
                            ? (mastered
                                ? Icons.emoji_events_rounded
                                : completed
                                    ? Icons.check_rounded
                                    : style.icon)
                            : Icons.lock_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                  const SizedBox(width: GameTokens.spaceMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.t(chapter.regionKey),
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          unlocked
                              ? loc.t(chapter.titleKey)
                              : loc.t('map.locked'),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (unlocked && maxStars > 0) ...[
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              minHeight: 8,
                              value: stars / maxStars,
                              backgroundColor:
                                  style.color.withValues(alpha: 0.15),
                              color: style.color,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (stars > 0) ...[
                    const Icon(Icons.star_rounded, color: GameTokens.sun),
                    Text('$stars',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off, size: 56),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
}
