import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';

/// Profile-style header with avatar circle, title, and optional subtitle.
class AdventureHeader extends StatelessWidget {
  const AdventureHeader({
    super.key,
    required this.avatar,
    required this.title,
    this.subtitle,
    this.avatarColor,
    this.trailing,
  });

  final Widget avatar;
  final String title;
  final String? subtitle;
  final Color? avatarColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: GameTokens.iconLg + GameTokens.spaceMd,
          height: GameTokens.iconLg + GameTokens.spaceMd,
          decoration: BoxDecoration(
            color: avatarColor ?? GameTokens.ocean,
            shape: BoxShape.circle,
            boxShadow: GameTokens.cardShadow,
          ),
          child: Center(child: avatar),
        ),
        const SizedBox(width: GameTokens.spaceMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: GameTokens.ink,
                    ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: GameTokens.spaceXs),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: GameTokens.locked,
                      ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
