import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';

/// Aspirational overlay for locked chapters on the world map.
class LockedChapterOverlay extends StatelessWidget {
  const LockedChapterOverlay({
    super.key,
    required this.title,
    required this.message,
    this.requirement,
  });

  final String title;
  final String message;
  final String? requirement;

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: const Key('chapter-locked-state'),
      child: Container(
        padding: const EdgeInsets.all(GameTokens.spaceLg),
        decoration: BoxDecoration(
          color: GameTokens.cloud.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(GameTokens.radiusLg),
          border: Border.all(color: GameTokens.locked.withValues(alpha: 0.4)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.lock_rounded,
              color: GameTokens.locked,
              size: GameTokens.iconLg,
            ),
            const SizedBox(height: GameTokens.spaceMd),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: GameTokens.ink,
                  ),
            ),
            const SizedBox(height: GameTokens.spaceSm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: GameTokens.locked,
                  ),
            ),
            if (requirement != null) ...[
              const SizedBox(height: GameTokens.spaceMd),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: GameTokens.spaceMd,
                  vertical: GameTokens.spaceSm,
                ),
                decoration: BoxDecoration(
                  color: GameTokens.mist,
                  borderRadius: BorderRadius.circular(GameTokens.radiusPill),
                ),
                child: Text(
                  requirement!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: GameTokens.ocean,
                      ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
