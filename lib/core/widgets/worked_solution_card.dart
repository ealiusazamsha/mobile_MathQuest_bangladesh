import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';

/// Step-by-step worked solution explanation card.
class WorkedSolutionCard extends StatelessWidget {
  const WorkedSolutionCard({
    super.key,
    required this.title,
    required this.steps,
  });

  final String title;
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GameTokens.spaceMd),
      decoration: BoxDecoration(
        color: GameTokens.cloud,
        borderRadius: BorderRadius.circular(GameTokens.radiusMd),
        boxShadow: GameTokens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.menu_book_rounded,
                color: GameTokens.ocean,
                size: GameTokens.iconMd,
              ),
              const SizedBox(width: GameTokens.spaceSm),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: GameTokens.ink,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: GameTokens.spaceMd),
          ...List.generate(steps.length, (i) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: i < steps.length - 1 ? GameTokens.spaceSm : 0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: GameTokens.ocean,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: GameTokens.cloud,
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(width: GameTokens.spaceSm),
                  Expanded(
                    child: Text(
                      steps[i],
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: GameTokens.ink,
                          ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
