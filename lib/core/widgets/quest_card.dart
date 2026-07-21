import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';

/// Tappable quest tile with accent stripe and optional locked overlay.
class QuestCard extends StatelessWidget {
  const QuestCard({
    super.key,
    required this.title,
    required this.accentColor,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.locked = false,
    this.lockedLabel,
  });

  final String title;
  final String? subtitle;
  final Color accentColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool locked;
  final String? lockedLabel;

  @override
  Widget build(BuildContext context) {
    final enabled = !locked && onTap != null;
    return Material(
      color: GameTokens.cloud,
      borderRadius: BorderRadius.circular(GameTokens.radiusMd),
      elevation: enabled ? 2 : 0,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(GameTokens.radiusMd),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(GameTokens.spaceMd),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 48,
                    decoration: BoxDecoration(
                      color: locked ? GameTokens.locked : accentColor,
                      borderRadius: BorderRadius.circular(GameTokens.radiusSm),
                    ),
                  ),
                  const SizedBox(width: GameTokens.spaceMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color:
                                    locked ? GameTokens.locked : GameTokens.ink,
                              ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: GameTokens.spaceXs),
                          Text(
                            subtitle!,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: GameTokens.locked),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: GameTokens.spaceSm),
                    trailing!,
                  ],
                ],
              ),
            ),
            if (locked)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: GameTokens.cloud.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(GameTokens.radiusMd),
                  ),
                  child: lockedLabel != null
                      ? Center(
                          child: Icon(
                            Icons.lock_rounded,
                            color: GameTokens.locked,
                            size: GameTokens.iconMd,
                            semanticLabel: lockedLabel,
                          ),
                        )
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
