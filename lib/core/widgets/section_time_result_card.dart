import 'package:flutter/material.dart';

import '../../app/localization/app_localizations.dart';
import '../../core/theme/game_tokens.dart';
import '../../domain/services/section_timer.dart';

/// Friendly end-of-section timing summary (never shaming).
class SectionTimeResultCard extends StatelessWidget {
  const SectionTimeResultCard({
    super.key,
    required this.sectionName,
    required this.targetSeconds,
    required this.activeSeconds,
    required this.overtimeSeconds,
    required this.questionsCompleted,
    required this.accuracyPercent,
    required this.hintsUsed,
    required this.stars,
    required this.coins,
    required this.xp,
    this.banglaDigits = false,
  });

  final String sectionName;
  final int targetSeconds;
  final int activeSeconds;
  final int overtimeSeconds;
  final int questionsCompleted;
  final int accuracyPercent;
  final int hintsUsed;
  final int stars;
  final int coins;
  final int xp;
  final bool banglaDigits;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final activeLabel = loc.isBangla
        ? TimeFormat.bn(activeSeconds)
        : TimeFormat.en(activeSeconds);
    return Container(
      key: const Key('section-time-result'),
      padding: const EdgeInsets.all(GameTokens.spaceMd),
      decoration: BoxDecoration(
        color: GameTokens.cloud,
        borderRadius: BorderRadius.circular(GameTokens.radiusMd),
        boxShadow: GameTokens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(sectionName,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text(loc.t('timer.completedIn', {'time': activeLabel})),
          Text(
              '${loc.t('timer.target')}: ${TimeFormat.mmss(targetSeconds, banglaDigits: banglaDigits && loc.isBangla)}'),
          if (overtimeSeconds > 0)
            Text(
                '${loc.t('timer.extraTime')}: ${TimeFormat.mmss(overtimeSeconds, banglaDigits: banglaDigits && loc.isBangla)}'),
          Text('${loc.t('timer.questions')}: $questionsCompleted'),
          Text('${loc.t('parent.accuracy')}: $accuracyPercent%'),
          Text('${loc.t('parent.hintUsage')}: $hintsUsed'),
          Text(
              '${loc.t('timer.stars')}: $stars · XP $xp · ${loc.t('timer.coins')} $coins'),
          const SizedBox(height: 8),
          Text(loc.t('timer.encourage'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: GameTokens.ocean,
                  )),
        ],
      ),
    );
  }
}
