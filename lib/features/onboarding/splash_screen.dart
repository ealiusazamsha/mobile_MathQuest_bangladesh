import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/providers.dart';
import '../../core/theme/game_tokens.dart';
import '../../core/widgets/copyright_footer.dart';

/// Splash: loads profiles + settings, routes to onboarding or home
/// (SRS 19.1).
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: GameTokens.reward,
    );
    _scale = CurvedAnimation(parent: _controller, curve: GameTokens.bounceOut);
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    final reduce = WidgetsBinding
        .instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    if (reduce) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _boot() async {
    if (ref.read(databaseProvider).recoveredFromCorruption && mounted) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(AppLocalizations.of(context).t('db.recovered')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppLocalizations.of(context).t('common.close')),
            ),
          ],
        ),
      );
      if (!mounted) return;
    }
    final restored =
        await ref.read(activeProfileProvider.notifier).restoreLast();
    if (!mounted) return;
    if (restored) {
      context.go('/home');
      return;
    }
    final profiles = await ref.read(profileRepositoryProvider).getAll();
    if (!mounted) return;
    if (profiles.isEmpty) {
      context.go('/onboarding');
    } else if (profiles.length == 1) {
      await ref.read(activeProfileProvider.notifier).select(profiles.first);
      if (mounted) context.go('/home');
    } else {
      context.go('/profiles');
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: GameTokens.skyGradient),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: FadeTransition(
                    opacity: _fade,
                    child: ScaleTransition(
                      scale: _scale,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(GameTokens.spaceLg),
                            decoration: BoxDecoration(
                              color: GameTokens.cloud,
                              shape: BoxShape.circle,
                              boxShadow: GameTokens.cardShadow,
                            ),
                            child: const Icon(Icons.castle_rounded,
                                size: 88, color: GameTokens.ocean),
                          ),
                          const SizedBox(height: GameTokens.spaceLg),
                          Text(
                            loc.t('app.title'),
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: GameTokens.ink,
                                ),
                          ),
                          const SizedBox(height: GameTokens.spaceXl),
                          const SizedBox(
                            width: 36,
                            height: 36,
                            child: CircularProgressIndicator(strokeWidth: 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              CopyrightFooter(bangla: loc.isBangla),
            ],
          ),
        ),
      ),
    );
  }
}
