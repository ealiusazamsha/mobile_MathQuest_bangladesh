import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';

/// Adventure shell with sky gradient, [SafeArea], and optional header row.
class GameScaffold extends StatelessWidget {
  const GameScaffold({
    super.key,
    this.title,
    this.actions = const [],
    required this.body,
    this.padding = const EdgeInsets.all(GameTokens.spaceLg),
  });

  final String? title;
  final List<Widget> actions;
  final Widget body;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: GameTokens.skyGradient),
        child: SafeArea(
          child: Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null || actions.isNotEmpty)
                  Row(
                    children: [
                      if (title != null)
                        Expanded(
                          child: Text(
                            title!,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: GameTokens.ink,
                                ),
                          ),
                        )
                      else
                        const Spacer(),
                      ...actions,
                    ],
                  ),
                if (title != null || actions.isNotEmpty)
                  const SizedBox(height: GameTokens.spaceMd),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
