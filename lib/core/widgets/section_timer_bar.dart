import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/providers.dart';
import '../../core/audio/audio_controller.dart';
import '../../core/theme/game_tokens.dart';
import '../../domain/services/section_timer.dart';

/// Friendly countdown / overtime display. Hiding it does not stop measurement.
class SectionTimerBar extends ConsumerStatefulWidget {
  const SectionTimerBar({
    super.key,
    required this.timer,
    required this.onTick,
    this.onTargetReached,
  });

  final SectionTimer timer;
  final VoidCallback onTick;
  final VoidCallback? onTargetReached;

  @override
  ConsumerState<SectionTimerBar> createState() => _SectionTimerBarState();
}

class _SectionTimerBarState extends ConsumerState<SectionTimerBar>
    with WidgetsBindingObserver {
  Timer? _ticker;
  bool _announcedHalf = false;
  bool _announcedMinute = false;
  bool _announcedThirty = false;
  bool _announcedTarget = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      widget.timer.tick();
      widget.onTick();
      _reminders();
      setState(() {});
    });
  }

  void _reminders() {
    final t = widget.timer;
    final settings = ref.read(appSettingsProvider);
    final audio = ref.read(audioControllerProvider);
    if (!settings.timerReminderSounds) return;
    final remain = t.remainingSeconds;
    if (!_announcedHalf &&
        t.activeElapsedSeconds >= (t.targetSeconds / 2).floor()) {
      _announcedHalf = true;
      unawaited(audio.playTimerSoft());
    }
    if (!_announcedMinute && remain == 60 && !t.isOvertime) {
      _announcedMinute = true;
      unawaited(audio.playTimerSoft());
    }
    if (!_announcedThirty && remain == 30 && !t.isOvertime) {
      _announcedThirty = true;
      unawaited(audio.playTimerSoft());
    }
    if (!_announcedTarget && t.targetReached) {
      _announcedTarget = true;
      unawaited(audio.playTimerSoft());
      widget.onTargetReached?.call();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      widget.timer.pause();
    } else if (state == AppLifecycleState.resumed) {
      widget.timer.resume();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    if (!settings.showTimer) {
      return const Text(
        'timer-hidden',
        key: Key('section-timer-hidden'),
      );
    }
    final loc = AppLocalizations.of(context);
    final t = widget.timer;
    final reduce = settings.reducedMotion;
    final label =
        t.isOvertime ? loc.t('timer.extraTime') : loc.t('timer.remaining');
    final value = t.isOvertime
        ? TimeFormat.mmss(t.overtimeSeconds,
            banglaDigits: settings.banglaDigits && loc.isBangla)
        : TimeFormat.mmss(t.remainingSeconds,
            banglaDigits: settings.banglaDigits && loc.isBangla);
    final progress = t.targetSeconds == 0
        ? 1.0
        : (t.activeElapsedSeconds / t.targetSeconds).clamp(0.0, 1.0);

    return Semantics(
      key: const Key('section-timer-bar'),
      label: '$label $value',
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: GameTokens.spaceMd, vertical: GameTokens.spaceSm),
        decoration: BoxDecoration(
          color: GameTokens.cloud,
          borderRadius: BorderRadius.circular(GameTokens.radiusMd),
          border: Border.all(
            color: t.isOvertime
                ? GameTokens.sun
                : GameTokens.ocean.withValues(alpha: 0.35),
            width: t.isOvertime ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  t.isPaused
                      ? Icons.pause_circle_outline
                      : (t.isOvertime
                          ? Icons.hourglass_bottom
                          : Icons.timer_outlined),
                  color: GameTokens.ink,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: GameTokens.ink,
                        ),
                  ),
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: GameTokens.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                IconButton(
                  key: const Key('section-timer-pause'),
                  tooltip:
                      t.isPaused ? loc.t('timer.resume') : loc.t('timer.pause'),
                  onPressed: () {
                    setState(() {
                      if (t.isPaused) {
                        t.resume();
                      } else {
                        t.pause();
                      }
                    });
                  },
                  icon: Icon(t.isPaused ? Icons.play_arrow : Icons.pause),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: reduce ? (t.isOvertime ? 1 : progress) : progress,
                minHeight: 8,
                backgroundColor: GameTokens.mist,
                color: t.isOvertime ? GameTokens.sun : GameTokens.ocean,
              ),
            ),
            if (t.isOvertime) ...[
              const SizedBox(height: 6),
              Text(
                loc.t('timer.overtimeMessage'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
