import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';

enum ChoiceButtonState { neutral, selected, correct, incorrect }

/// Large selectable answer button for lesson questions.
class ChoiceButton extends StatelessWidget {
  const ChoiceButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.state = ChoiceButtonState.neutral,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final ChoiceButtonState state;
  final bool enabled;

  Color _background() => switch (state) {
        ChoiceButtonState.correct => GameTokens.success.withValues(alpha: 0.15),
        ChoiceButtonState.incorrect => GameTokens.retry.withValues(alpha: 0.15),
        ChoiceButtonState.selected => GameTokens.ocean.withValues(alpha: 0.12),
        ChoiceButtonState.neutral => GameTokens.cloud,
      };

  Color _border() => switch (state) {
        ChoiceButtonState.correct => GameTokens.success,
        ChoiceButtonState.incorrect => GameTokens.retry,
        ChoiceButtonState.selected => GameTokens.ocean,
        ChoiceButtonState.neutral => GameTokens.locked.withValues(alpha: 0.35),
      };

  @override
  Widget build(BuildContext context) {
    final active = enabled && onPressed != null;
    return Material(
      color: active ? _background() : GameTokens.locked.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(GameTokens.radiusMd),
      child: InkWell(
        onTap: active ? onPressed : null,
        borderRadius: BorderRadius.circular(GameTokens.radiusMd),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(GameTokens.radiusMd),
            border: Border.all(color: active ? _border() : GameTokens.locked),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: GameTokens.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: GameTokens.spaceLg,
                vertical: GameTokens.spaceMd,
              ),
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: active ? GameTokens.ink : GameTokens.locked,
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
