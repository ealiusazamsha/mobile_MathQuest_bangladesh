import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';

/// Shield-themed guardian challenge callout.
class GuardianCard extends StatelessWidget {
  const GuardianCard({
    super.key,
    required this.title,
    required this.message,
    this.action,
    this.iconLabel,
  });

  final String title;
  final String message;
  final Widget? action;
  final String? iconLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GameTokens.spaceLg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            GameTokens.coral.withValues(alpha: 0.15),
            GameTokens.ocean.withValues(alpha: 0.12),
          ],
        ),
        borderRadius: BorderRadius.circular(GameTokens.radiusLg),
        border: Border.all(color: GameTokens.coral.withValues(alpha: 0.45)),
        boxShadow: GameTokens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(GameTokens.spaceSm),
                decoration: const BoxDecoration(
                  color: GameTokens.coral,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.shield_rounded,
                  color: GameTokens.cloud,
                  size: GameTokens.iconMd,
                  semanticLabel: iconLabel,
                ),
              ),
              const SizedBox(width: GameTokens.spaceMd),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: GameTokens.ink,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: GameTokens.spaceMd),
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
    );
  }
}
