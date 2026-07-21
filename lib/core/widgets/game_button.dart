import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/game_tokens.dart';

/// Large, animated primary/secondary action button for student UI.
class GameButton extends StatefulWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = true,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool primary;
  final bool enabled;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled && widget.onPressed != null;
    final bg = widget.primary ? GameTokens.ocean : GameTokens.cloud;
    final fg = widget.primary ? GameTokens.cloud : GameTokens.ink;
    return AnimatedScale(
      scale: _pressed ? 0.96 : 1,
      duration: GameTokens.tap,
      child: Material(
        color: enabled ? bg : GameTokens.locked,
        borderRadius: BorderRadius.circular(GameTokens.radiusMd),
        elevation: enabled ? 2 : 0,
        child: InkWell(
          borderRadius: BorderRadius.circular(GameTokens.radiusMd),
          onTap: !enabled
              ? null
              : () {
                  HapticFeedback.lightImpact();
                  widget.onPressed!();
                },
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: GameTokens.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: GameTokens.spaceLg, vertical: GameTokens.spaceMd),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, color: fg, size: GameTokens.iconMd),
                    const SizedBox(width: GameTokens.spaceSm),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
