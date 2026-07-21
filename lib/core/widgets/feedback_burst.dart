import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';

/// Short success/retry burst used around answer feedback.
/// Skips motion when [MediaQuery.disableAnimations] is true.
class FeedbackBurst extends StatelessWidget {
  const FeedbackBurst({
    super.key,
    required this.correct,
    required this.child,
  });

  final bool correct;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.88, end: 1),
      duration: GameTokens.quick,
      curve: GameTokens.bounceOut,
      builder: (_, scale, c) => Transform.scale(scale: scale, child: c),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: (correct ? GameTokens.success : GameTokens.retry)
              .withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(GameTokens.radiusMd),
          border: Border.all(
            color: correct ? GameTokens.success : GameTokens.retry,
            width: 2,
          ),
        ),
        child: child,
      ),
    );
  }
}
