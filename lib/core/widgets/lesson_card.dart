import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';

enum LessonCardState { available, completed, locked, guardian }

/// Lesson node on the world map with sequence badge and star rating.
class LessonCard extends StatelessWidget {
  LessonCard({
    Key? key,
    required this.title,
    required this.stars,
    this.sequence,
    this.state = LessonCardState.available,
    this.onTap,
    this.guardianIconLabel,
  }) : super(
          key: sequence != null ? Key('lesson-card-$sequence') : key,
        );

  final String title;
  final int stars;
  final int? sequence;
  final LessonCardState state;
  final VoidCallback? onTap;
  final String? guardianIconLabel;

  @override
  Widget build(BuildContext context) {
    final locked = state == LessonCardState.locked;
    final completed = state == LessonCardState.completed;
    final guardian = state == LessonCardState.guardian;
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
                  if (sequence != null)
                    Container(
                      width: GameTokens.touchMin,
                      height: GameTokens.touchMin,
                      decoration: BoxDecoration(
                        color: guardian
                            ? GameTokens.coral
                            : completed
                                ? GameTokens.leaf
                                : GameTokens.ocean,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: guardian
                            ? Icon(
                                Icons.shield_rounded,
                                color: GameTokens.cloud,
                                size: GameTokens.iconMd,
                                semanticLabel: guardianIconLabel,
                              )
                            : Text(
                                '$sequence',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: GameTokens.cloud,
                                    ),
                              ),
                      ),
                    ),
                  if (sequence != null)
                    const SizedBox(width: GameTokens.spaceMd),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: locked ? GameTokens.locked : GameTokens.ink,
                          ),
                    ),
                  ),
                  _StarRow(stars: stars, dimmed: locked),
                ],
              ),
            ),
            if (locked)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: GameTokens.cloud.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(GameTokens.radiusMd),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.lock_rounded,
                      color: GameTokens.locked,
                      size: GameTokens.iconMd,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.stars, this.dimmed = false});

  final int stars;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        final filled = i < stars;
        return Icon(
          filled ? Icons.star_rounded : Icons.star_outline_rounded,
          size: 20,
          color: dimmed
              ? GameTokens.locked
              : filled
                  ? GameTokens.sun
                  : GameTokens.locked.withValues(alpha: 0.5),
        );
      }),
    );
  }
}
