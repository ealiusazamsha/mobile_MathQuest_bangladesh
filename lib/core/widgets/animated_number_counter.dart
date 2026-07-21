import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';

/// Tweened integer display that respects reduced-motion settings.
class AnimatedNumberCounter extends StatelessWidget {
  const AnimatedNumberCounter({
    super.key,
    required this.value,
    this.style,
    this.duration = GameTokens.quick,
    this.suffix = '',
  });

  final int value;
  final TextStyle? style;
  final Duration duration;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final textStyle = style ??
        Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: GameTokens.ink,
            );

    if (reduce) {
      return Text('$value$suffix', style: textStyle);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: GameTokens.softIn,
      builder: (_, v, __) => Text('${v.round()}$suffix', style: textStyle),
    );
  }
}
