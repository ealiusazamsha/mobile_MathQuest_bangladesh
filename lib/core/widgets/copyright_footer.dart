import 'package:flutter/material.dart';

import '../branding/resilient_solutions.dart';
import '../theme/game_tokens.dart';

/// Unobtrusive copyright footer for non-gameplay screens.
class CopyrightFooter extends StatelessWidget {
  const CopyrightFooter({super.key, this.bangla = false});

  final bool bangla;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: GameTokens.spaceMd,
        vertical: GameTokens.spaceSm,
      ),
      child: Text(
        key: const Key('copyright-notice'),
        bangla
            ? ResilientSolutions.copyrightBn
            : ResilientSolutions.copyrightEn,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: GameTokens.locked,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
