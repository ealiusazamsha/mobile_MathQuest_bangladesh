import 'package:flutter/material.dart';

import '../theme/game_tokens.dart';

/// Skippable short celebration overlay with stars or check mark.
class CelebrationOverlay extends StatefulWidget {
  const CelebrationOverlay({
    super.key,
    required this.onComplete,
    this.showStars = true,
    this.skipLabel,
  });

  final VoidCallback onComplete;
  final bool showStars;
  final String? skipLabel;

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  void _start() {
    if (!mounted) return;
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      Future<void>.delayed(GameTokens.celebrate, _finish);
      return;
    }
    _controller = AnimationController(
      vsync: this,
      duration: GameTokens.celebrate,
    )..forward().whenComplete(_finish);
  }

  void _finish() {
    if (_completed || !mounted) return;
    _completed = true;
    widget.onComplete();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Material(
      color: GameTokens.ink.withValues(alpha: 0.45),
      child: GestureDetector(
        onTap: _finish,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: reduce
              ? _StaticCelebration(showStars: widget.showStars)
              : AnimatedBuilder(
                  animation: _controller!,
                  builder: (_, __) => _AnimatedCelebration(
                    progress: _controller!.value,
                    showStars: widget.showStars,
                  ),
                ),
        ),
      ),
    );
  }
}

class _StaticCelebration extends StatelessWidget {
  const _StaticCelebration({required this.showStars});

  final bool showStars;

  @override
  Widget build(BuildContext context) {
    return _CelebrationContent(
      scale: 1,
      showStars: showStars,
    );
  }
}

class _AnimatedCelebration extends StatelessWidget {
  const _AnimatedCelebration({
    required this.progress,
    required this.showStars,
  });

  final double progress;
  final bool showStars;

  @override
  Widget build(BuildContext context) {
    final scale = Curves.elasticOut.transform(progress.clamp(0.0, 1.0));
    return _CelebrationContent(scale: scale, showStars: showStars);
  }
}

class _CelebrationContent extends StatelessWidget {
  const _CelebrationContent({
    required this.scale,
    required this.showStars,
  });

  final double scale;
  final bool showStars;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: scale,
      child: Container(
        padding: const EdgeInsets.all(GameTokens.spaceXl),
        decoration: BoxDecoration(
          color: GameTokens.cloud,
          borderRadius: BorderRadius.circular(GameTokens.radiusLg),
          boxShadow: GameTokens.cardShadow,
        ),
        child: showStars
            ? const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, color: GameTokens.sun, size: 48),
                  SizedBox(width: GameTokens.spaceSm),
                  Icon(Icons.star_rounded, color: GameTokens.sun, size: 56),
                  SizedBox(width: GameTokens.spaceSm),
                  Icon(Icons.star_rounded, color: GameTokens.sun, size: 48),
                ],
              )
            : const Icon(
                Icons.check_circle_rounded,
                color: GameTokens.success,
                size: 72,
              ),
      ),
    );
  }
}
