import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';
import 'animated_number_counter.dart';

enum RewardChipKind { coin, xp, star }

/// Compact reward pill for coins, XP, or stars.
class RewardChip extends StatelessWidget {
  const RewardChip({
    super.key,
    required this.kind,
    required this.value,
    this.suffix,
    this.animate = true,
  });

  final RewardChipKind kind;
  final int value;
  final String? suffix;
  final bool animate;

  IconData get _icon => switch (kind) {
        RewardChipKind.coin => Icons.monetization_on_rounded,
        RewardChipKind.xp => Icons.bolt_rounded,
        RewardChipKind.star => Icons.star_rounded,
      };

  Color get _color => switch (kind) {
        RewardChipKind.coin => GameTokens.sun,
        RewardChipKind.xp => GameTokens.coral,
        RewardChipKind.star => GameTokens.sun,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: GameTokens.spaceMd,
        vertical: GameTokens.spaceSm,
      ),
      decoration: BoxDecoration(
        color: GameTokens.cloud,
        borderRadius: BorderRadius.circular(GameTokens.radiusPill),
        boxShadow: GameTokens.cardShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, color: _color, size: 22),
          const SizedBox(width: GameTokens.spaceXs),
          if (animate)
            AnimatedNumberCounter(value: value, suffix: suffix ?? '')
          else
            Text(
              '$value${suffix ?? ''}',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: GameTokens.ink,
                  ),
            ),
        ],
      ),
    );
  }
}
