import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/providers.dart';
import '../../core/theme/game_tokens.dart';
import '../../core/widgets/achievement_card.dart';
import '../../domain/entities/lesson_progress.dart';
import '../../domain/entities/reward_transaction.dart';
import '../../domain/entities/skill_progress.dart';
import '../../domain/services/achievement_evaluator.dart';

IconData _iconFor(String name) => switch (name) {
      'flag' => Icons.flag_rounded,
      'school' => Icons.school_rounded,
      'star' => Icons.star_rounded,
      'shield' => Icons.shield_rounded,
      'bolt' => Icons.bolt_rounded,
      'coin' => Icons.monetization_on_rounded,
      'xp' => Icons.auto_awesome,
      'streak' => Icons.local_fire_department_rounded,
      'crystal' => Icons.diamond_rounded,
      'chapter' => Icons.map_rounded,
      _ => Icons.emoji_events_rounded,
    };

/// Student achievements — derived from persisted progress (no second engine).
class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  Future<
      (
        List<LessonProgress>,
        List<SkillProgress>,
        List<RewardTransaction>,
      )>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final profile = ref.read(activeProfileProvider);
    if (profile != null && _future == null) {
      _future = _load(profile.id);
    }
  }

  Future<
      (
        List<LessonProgress>,
        List<SkillProgress>,
        List<RewardTransaction>,
      )> _load(String studentId) async {
    final progress = ref.read(progressRepositoryProvider);
    final lessons = await progress.getAllLessonProgress(studentId);
    final skills = await progress.getAllSkillProgress(studentId);
    final rewards = await progress.getRewards(studentId, 500);
    return (lessons, skills, rewards);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final chaptersAsync = ref.watch(chaptersProvider);

    return Scaffold(
      appBar: AppBar(title: Text(loc.t('achievements.title'))),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: GameTokens.skyGradient),
        child: profile == null
            ? const Center(child: CircularProgressIndicator())
            : chaptersAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('$e')),
                data: (chapters) {
                  _future ??= _load(profile.id);
                  return FutureBuilder<
                      (
                        List<LessonProgress>,
                        List<SkillProgress>,
                        List<RewardTransaction>
                      )>(
                    future: _future,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(child: Text('${snapshot.error}'));
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final (lessons, skills, rewards) = snapshot.data!;
                      const evaluator = AchievementEvaluator();
                      final statuses = evaluator.evaluate(
                        profile: profile,
                        chapters: chapters,
                        lessons: lessons,
                        skills: skills,
                        rewards: rewards,
                      );
                      final unlocked = statuses.where((s) => s.unlocked).length;
                      return ListView(
                        key: const Key('achievements-list'),
                        padding: const EdgeInsets.all(GameTokens.spaceMd),
                        children: [
                          Text(
                            loc.t('achievements.progress', {
                              'unlocked': '$unlocked',
                              'total': '${statuses.length}',
                            }),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: GameTokens.ink,
                                ),
                          ),
                          const SizedBox(height: GameTokens.spaceMd),
                          for (final status in statuses)
                            Padding(
                              padding: const EdgeInsets.only(
                                  bottom: GameTokens.spaceSm),
                              child: Semantics(
                                label:
                                    '${_title(loc, status)} · ${status.unlocked ? loc.t('achievements.unlocked') : loc.t('achievements.locked')}',
                                child: AchievementCard(
                                  key: Key('achievement-${status.def.id}'),
                                  title: _title(loc, status),
                                  description: status.unlocked
                                      ? _body(loc, status)
                                      : '${loc.t('achievements.lockedPreview')} ${_body(loc, status)}',
                                  icon: _iconFor(status.def.iconName),
                                  unlocked: status.unlocked,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  );
                },
              ),
      ),
    );
  }

  String _title(AppLocalizations loc, AchievementStatus status) {
    final id = status.def.id;
    if (id.startsWith('chapter_') && id.endsWith('_clear')) {
      final n = id.substring(8, 10);
      return loc.t(status.def.titleKey, {'n': n});
    }
    if (id.startsWith('guardian_ch')) {
      final n = id.substring(11);
      return loc.t(status.def.titleKey, {'n': n});
    }
    return loc.t(status.def.titleKey);
  }

  String _body(AppLocalizations loc, AchievementStatus status) {
    final id = status.def.id;
    if (id.startsWith('chapter_') && id.endsWith('_clear')) {
      final n = id.substring(8, 10);
      return loc.t(status.def.bodyKey, {'n': n});
    }
    if (id.startsWith('guardian_ch')) {
      final n = id.substring(11);
      return loc.t(status.def.bodyKey, {'n': n});
    }
    return loc.t(status.def.bodyKey);
  }
}
