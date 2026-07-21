import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';
import 'animated_number_counter.dart';

/// Star icon paired with an animated count.
class StarCounter extends StatelessWidget {
  const StarCounter({
    super.key,
    required this.count,
    this.iconSize = 22,
    this.color,
    this.animate = true,
  });

  final int count;
  final double iconSize;
  final Color? color;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final starColor = color ?? GameTokens.sun;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, color: starColor, size: iconSize),
        const SizedBox(width: GameTokens.spaceXs),
        if (animate)
          AnimatedNumberCounter(value: count)
        else
          Text(
            '$count',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: GameTokens.ink,
                ),
          ),
      ],
    );
  }
}
