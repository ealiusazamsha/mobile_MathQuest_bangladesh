import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/providers.dart';
import '../../core/theme/game_tokens.dart';
import '../../core/widgets/copyright_footer.dart';
import '../../core/widgets/mastery_meter.dart';
import '../../domain/entities/skill_progress.dart';
import '../../domain/services/mastery_calculator.dart';
import '../../domain/services/section_timer.dart';
import '../../domain/services/section_timing_coordinator.dart';

/// Parent dashboard (SRS 18, FR-015). Reached only through the parent gate.
class ParentDashboardScreen extends ConsumerWidget {
  const ParentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);

    return Scaffold(
      appBar: AppBar(title: Text(loc.t('parent.title'))),
      body: profile == null
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<List<SkillProgress>>(
              future: ref
                  .read(progressRepositoryProvider)
                  .getAllSkillProgress(profile.id),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final skills = snapshot.data!;
                const calc = MasteryCalculator();
                final mastered = skills
                    .where((s) =>
                        calc.classify(s.masteryScore, s.attemptCount) ==
                        MasteryStatus.mastered)
                    .toList();
                final needsSupport = skills
                    .where((s) =>
                        s.attemptCount > 0 &&
                        calc.classify(s.masteryScore, s.attemptCount) ==
                            MasteryStatus.needsSupport)
                    .toList();
                final totalAttempts =
                    skills.fold<int>(0, (s, p) => s + p.attemptCount);
                final totalCorrect =
                    skills.fold<int>(0, (s, p) => s + p.correctCount);
                final totalHints =
                    skills.fold<int>(0, (s, p) => s + p.hintCount);

                return ListView(
                  padding: const EdgeInsets.all(GameTokens.spaceMd),
                  children: [
                    ListTile(
                      key: const Key('parent-about-legal'),
                      leading: const Icon(Icons.info_outline),
                      title: Text(loc.t('parent.aboutLegal')),
                      onTap: () => context.push('/about-legal'),
                    ),
                    const Divider(),
                    _statCard(context, loc.t('parent.skillsMastered'),
                        '${mastered.length}'),
                    _statCard(context, loc.t('parent.needsSupport'),
                        '${needsSupport.length}'),
                    _statCard(
                        context,
                        loc.t('parent.accuracy'),
                        totalAttempts == 0
                            ? '—'
                            : '${(100 * totalCorrect / totalAttempts).round()}%'),
                    _statCard(
                        context, loc.t('parent.hintUsage'), '$totalHints'),
                    const SizedBox(height: GameTokens.spaceMd),
                    FutureBuilder(
                      future: ref
                          .read(timingRepositoryProvider)
                          .completedForStudent(profile.id),
                      builder: (context, timingSnap) {
                        final sessions = timingSnap.data ?? const [];
                        final total = TimeAnalytics.totalActive(sessions);
                        final avg = TimeAnalytics.averageActive(sessions);
                        final ot = TimeAnalytics.overtimeCount(sessions);
                        final g = TimeAnalytics.guardianActive(sessions);
                        return Column(
                          key: const Key('parent-time-analytics'),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              loc.t('parent.timeAnalytics'),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 8),
                            Text(loc.t('parent.timeNote')),
                            const SizedBox(height: 8),
                            _statCard(
                                context,
                                loc.t('parent.totalActiveTime'),
                                loc.isBangla
                                    ? TimeFormat.bn(total)
                                    : TimeFormat.en(total)),
                            _statCard(
                                context,
                                loc.t('parent.avgSectionTime'),
                                loc.isBangla
                                    ? TimeFormat.bn(avg.round())
                                    : TimeFormat.en(avg.round())),
                            _statCard(context,
                                loc.t('parent.overtimeFrequency'), '$ot'),
                            _statCard(
                                context,
                                loc.t('parent.guardianTime'),
                                loc.isBangla
                                    ? TimeFormat.bn(g)
                                    : TimeFormat.en(g)),
                            _statCard(
                                context,
                                loc.t('parent.sectionsCompleted'),
                                '${sessions.length}'),
                            if (sessions.length >= 10) ...[
                              const SizedBox(height: 8),
                              Text(loc.t('parent.finalTimeReport'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: GameTokens.spaceMd),
                    Text(
                      loc.t('parent.recentActivity'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: GameTokens.ink,
                          ),
                    ),
                    const SizedBox(height: GameTokens.spaceSm),
                    for (final s in skills.where((s) => s.attemptCount > 0))
                      Padding(
                        padding:
                            const EdgeInsets.only(bottom: GameTokens.spaceSm),
                        child: MasteryMeter(
                          label:
                              '${loc.t('skill.${s.skillId}')} · ${_statusLabel(loc, calc.classify(s.masteryScore, s.attemptCount))}',
                          percent: s.masteryScore,
                        ),
                      ),
                    const SizedBox(height: 24),
                    CopyrightFooter(bangla: loc.isBangla),
                    const SizedBox(height: GameTokens.spaceMd),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.error),
                      onPressed: () => _confirmReset(context, ref, profile.id),
                      child: Text(loc.t('parent.resetAll')),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _statCard(BuildContext context, String label, String value) =>
      Container(
        margin: const EdgeInsets.only(bottom: GameTokens.spaceSm),
        padding: const EdgeInsets.all(GameTokens.spaceMd),
        decoration: BoxDecoration(
          color: GameTokens.cloud,
          borderRadius: BorderRadius.circular(GameTokens.radiusMd),
          border: Border.all(color: GameTokens.locked.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: GameTokens.ink,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: GameTokens.ocean,
                  ),
            ),
          ],
        ),
      );

  String _statusLabel(AppLocalizations loc, MasteryStatus status) =>
      switch (status) {
        MasteryStatus.needsSupport => loc.t('mastery.needsSupport'),
        MasteryStatus.developing => loc.t('mastery.developing'),
        MasteryStatus.proficient => loc.t('mastery.proficient'),
        MasteryStatus.mastered => loc.t('mastery.mastered'),
      };

  Future<void> _confirmReset(
      BuildContext context, WidgetRef ref, String studentId) async {
    final loc = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(loc.t('parent.resetConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(loc.t('common.cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(loc.t('common.confirm')),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(progressRepositoryProvider).resetStudent(studentId);
      final profile = ref.read(activeProfileProvider);
      if (profile != null) {
        await ref
            .read(profileRepositoryProvider)
            .update(profile.copyWith(totalCoins: 0, totalXp: 0));
        await ref.read(activeProfileProvider.notifier).refresh();
      }
    }
  }
}
