import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';

/// Compact coin + XP counters for home / map headers.
class CoinXpBar extends StatelessWidget {
  const CoinXpBar({
    super.key,
    required this.coins,
    required this.xp,
    this.animate = true,
  });

  final int coins;
  final int xp;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Chip(
          icon: Icons.monetization_on_rounded,
          color: GameTokens.sun,
          value: coins,
          animate: animate,
        ),
        const SizedBox(width: GameTokens.spaceSm),
        _Chip(
          icon: Icons.bolt_rounded,
          color: GameTokens.coral,
          value: xp,
          suffix: ' XP',
          animate: animate,
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.icon,
    required this.color,
    required this.value,
    this.suffix = '',
    this.animate = true,
  });

  final IconData icon;
  final Color color;
  final int value;
  final String suffix;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final label = '$value$suffix';
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: GameTokens.spaceMd, vertical: GameTokens.spaceSm),
      decoration: BoxDecoration(
        color: GameTokens.cloud,
        borderRadius: BorderRadius.circular(GameTokens.radiusPill),
        boxShadow: GameTokens.cardShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 6),
          if (animate)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value.toDouble()),
              duration: GameTokens.quick,
              curve: GameTokens.softIn,
              builder: (_, v, __) => Text(
                '${v.round()}$suffix',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: GameTokens.ink,
                    ),
              ),
            )
          else
            Text(
              label,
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
