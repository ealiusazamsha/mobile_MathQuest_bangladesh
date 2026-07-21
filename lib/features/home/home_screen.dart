import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/providers.dart';
import '../../core/theme/game_tokens.dart';
import '../../core/widgets/coin_xp_bar.dart';
import '../../core/widgets/game_button.dart';
import '../parent_dashboard/parent_gate.dart';

/// Student home — adventure-first (SRS 19.3).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _avatars = [
    Icons.face,
    Icons.face_2,
    Icons.face_3,
    Icons.face_4,
    Icons.face_5,
    Icons.face_6,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: GameTokens.skyGradient),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(GameTokens.spaceLg),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            loc.t('app.title'),
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: GameTokens.ink,
                                ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.switch_account),
                          tooltip: loc.t('profiles.whoIsLearning'),
                          onPressed: () => context.go('/profiles'),
                        ),
                        IconButton(
                          key: const Key('home-settings'),
                          icon: const Icon(Icons.settings),
                          tooltip: loc.t('settings.title'),
                          onPressed: () => context.push('/settings'),
                        ),
                      ],
                    ),
                    const SizedBox(height: GameTokens.spaceMd),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: reduceMotion ? 1 : 0.92, end: 1),
                      duration:
                          reduceMotion ? Duration.zero : GameTokens.question,
                      curve: GameTokens.bounceOut,
                      builder: (_, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                      child: Container(
                        padding: const EdgeInsets.all(GameTokens.spaceLg),
                        decoration: BoxDecoration(
                          color: GameTokens.cloud,
                          borderRadius:
                              BorderRadius.circular(GameTokens.radiusLg),
                          boxShadow: GameTokens.cardShadow,
                        ),
                        child: Row(
                          children: [
                            Semantics(
                              label: profile.nickname,
                              child: CircleAvatar(
                                radius: 36,
                                backgroundColor:
                                    GameTokens.ocean.withValues(alpha: 0.15),
                                child: Icon(
                                  _avatars[
                                      profile.avatarIndex % _avatars.length],
                                  size: 40,
                                  color: GameTokens.ocean,
                                ),
                              ),
                            ),
                            const SizedBox(width: GameTokens.spaceMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    loc.t('home.greeting',
                                        {'name': profile.nickname}),
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  Text(
                                    '${loc.t('home.level')} ${profile.level}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(color: GameTokens.ocean),
                                  ),
                                  const SizedBox(height: GameTokens.spaceSm),
                                  CoinXpBar(
                                    coins: profile.totalCoins,
                                    xp: profile.totalXp,
                                    animate: !reduceMotion,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: GameTokens.spaceXl),
                    GameButton(
                      key: const Key('home-continue'),
                      icon: Icons.play_arrow,
                      label: loc.t('home.continueLearning'),
                      onPressed: () =>
                          context.push('/chapter/${profile.currentChapterId}'),
                    ),
                    const SizedBox(height: GameTokens.spaceMd),
                    GameButton(
                      icon: Icons.map,
                      label: loc.t('home.worldMap'),
                      primary: false,
                      onPressed: () => context.push('/map'),
                    ),
                    const SizedBox(height: GameTokens.spaceMd),
                    GameButton(
                      key: const Key('home-achievements'),
                      icon: Icons.emoji_events_rounded,
                      label: loc.t('achievements.title'),
                      primary: false,
                      onPressed: () => context.push('/achievements'),
                    ),
                    const SizedBox(height: GameTokens.spaceMd),
                    GameButton(
                      key: const Key('home-story-journal'),
                      icon: Icons.menu_book_rounded,
                      label: loc.t('home.storyJournal'),
                      primary: false,
                      onPressed: () => context.push('/story-journal'),
                    ),
                    const SizedBox(height: GameTokens.spaceMd),
                    TextButton.icon(
                      icon: const Icon(Icons.family_restroom),
                      label: Text(loc.t('parent.title')),
                      onPressed: () async {
                        final ok = await ParentGateDialog.show(context);
                        if (ok && context.mounted) {
                          context.push('/parent-verified');
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
