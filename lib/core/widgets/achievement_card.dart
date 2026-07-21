import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';

/// Achievement badge with title and description.
class AchievementCard extends StatelessWidget {
  const AchievementCard({
    super.key,
    required this.title,
    required this.description,
    this.icon = Icons.emoji_events_rounded,
    this.unlocked = true,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final accent = unlocked ? GameTokens.sun : GameTokens.locked;
    return Container(
      padding: const EdgeInsets.all(GameTokens.spaceMd),
      decoration: BoxDecoration(
        color: GameTokens.cloud,
        borderRadius: BorderRadius.circular(GameTokens.radiusMd),
        boxShadow: unlocked ? GameTokens.cardShadow : null,
        border: Border.all(
          color: unlocked
              ? GameTokens.sun.withValues(alpha: 0.4)
              : GameTokens.locked.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: GameTokens.iconLg + GameTokens.spaceSm,
            height: GameTokens.iconLg + GameTokens.spaceSm,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: accent, size: GameTokens.iconMd),
          ),
          const SizedBox(width: GameTokens.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: unlocked ? GameTokens.ink : GameTokens.locked,
                      ),
                ),
                const SizedBox(height: GameTokens.spaceXs),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: GameTokens.locked,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
