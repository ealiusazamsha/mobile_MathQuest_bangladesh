import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';

/// Supportive hint panel for guided practice.
class HintCard extends StatelessWidget {
  const HintCard({
    super.key,
    required this.title,
    required this.body,
    this.icon = Icons.lightbulb_outline_rounded,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GameTokens.spaceMd),
      decoration: BoxDecoration(
        color: GameTokens.sun.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(GameTokens.radiusMd),
        border: Border.all(color: GameTokens.sun.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: GameTokens.sun, size: GameTokens.iconMd),
          const SizedBox(width: GameTokens.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: GameTokens.ink,
                      ),
                ),
                const SizedBox(height: GameTokens.spaceXs),
                Text(
                  body,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: GameTokens.ink,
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
