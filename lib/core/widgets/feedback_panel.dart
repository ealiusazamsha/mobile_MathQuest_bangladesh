import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';
import 'feedback_burst.dart';

/// Success or retry panel wrapping lesson feedback content.
class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel({
    super.key,
    required this.success,
    required this.title,
    required this.message,
    this.action,
  });

  final bool success;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final accent = success ? GameTokens.success : GameTokens.retry;
    return FeedbackBurst(
      correct: success,
      child: Padding(
        padding: const EdgeInsets.all(GameTokens.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  success ? Icons.check_circle_rounded : Icons.refresh_rounded,
                  color: accent,
                  size: GameTokens.iconMd,
                ),
                const SizedBox(width: GameTokens.spaceSm),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: GameTokens.spaceSm),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: GameTokens.ink,
                  ),
            ),
            if (action != null) ...[
              const SizedBox(height: GameTokens.spaceMd),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
