import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';

/// Labeled linear mastery bar (0–100).
class MasteryMeter extends StatelessWidget {
  const MasteryMeter({
    super.key,
    required this.label,
    required this.percent,
    this.color,
  });

  final String label;
  final int percent;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final clamped = percent.clamp(0, 100);
    final fill = color ?? GameTokens.leaf;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: GameTokens.ink,
                  ),
            ),
            Text(
              '$clamped%',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: fill,
                  ),
            ),
          ],
        ),
        const SizedBox(height: GameTokens.spaceSm),
        ClipRRect(
          borderRadius: BorderRadius.circular(GameTokens.radiusPill),
          child: LinearProgressIndicator(
            value: clamped / 100,
            minHeight: GameTokens.spaceSm,
            backgroundColor: GameTokens.locked.withValues(alpha: 0.25),
            color: fill,
          ),
        ),
      ],
    );
  }
}
