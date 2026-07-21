import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/providers.dart';
import '../../core/theme/game_tokens.dart';
import '../../core/widgets/copyright_footer.dart';
import '../parent_dashboard/parent_gate.dart';

/// Settings (SRS 19.9): language, audio, accessibility, parent access.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final locale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(title: Text(loc.t('settings.title'))),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: GameTokens.skyGradient),
        child: ListView(
          children: [
            ListTile(
              title: Text(loc.t('settings.language')),
              trailing: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'bn', label: Text('বাংলা')),
                  ButtonSegment(value: 'en', label: Text('English')),
                ],
                selected: {locale.languageCode},
                onSelectionChanged: (sel) =>
                    ref.read(localeProvider.notifier).set(sel.first),
              ),
            ),
            const Divider(),
            ListTile(
              key: const Key('settings-about-legal'),
              leading: const Icon(Icons.info_outline),
              title: Text(loc.t('settings.aboutLegal')),
              onTap: () => context.push('/about-legal'),
            ),
            ListTile(
              key: const Key('settings-parent-dashboard'),
              leading: const Icon(Icons.family_restroom),
              title: Text(loc.t('settings.parentDashboard')),
              onTap: () async {
                final ok = await ParentGateDialog.show(context);
                if (ok && context.mounted) context.push('/parent-verified');
              },
            ),
            const Divider(),
            SwitchListTile(
              key: const Key('settings-music-enabled'),
              title: Text(loc.t('settings.musicEnabled')),
              value: settings.musicEnabled,
              onChanged: (v) =>
                  notifier.update(settings.copyWith(musicEnabled: v)),
            ),
            _slider(loc.t('settings.music'), settings.musicVolume,
                (v) => notifier.update(settings.copyWith(musicVolume: v))),
            SwitchListTile(
              key: const Key('settings-effects-enabled'),
              title: Text(loc.t('settings.effectsEnabled')),
              value: settings.effectsEnabled,
              onChanged: (v) =>
                  notifier.update(settings.copyWith(effectsEnabled: v)),
            ),
            _slider(loc.t('settings.effects'), settings.effectsVolume,
                (v) => notifier.update(settings.copyWith(effectsVolume: v))),
            SwitchListTile(
              title: Text(loc.t('settings.narrationEnabled')),
              value: settings.narrationEnabled,
              onChanged: (v) =>
                  notifier.update(settings.copyWith(narrationEnabled: v)),
            ),
            _slider(loc.t('settings.narration'), settings.narrationVolume,
                (v) => notifier.update(settings.copyWith(narrationVolume: v))),
            SwitchListTile(
              title: Text(loc.t('settings.hapticsEnabled')),
              value: settings.hapticsEnabled,
              onChanged: (v) =>
                  notifier.update(settings.copyWith(hapticsEnabled: v)),
            ),
            SwitchListTile(
              key: const Key('settings-autoplay-stories'),
              title: Text(loc.t('settings.autoPlayStories')),
              value: settings.autoPlayStories,
              onChanged: (v) =>
                  notifier.update(settings.copyWith(autoPlayStories: v)),
            ),
            SwitchListTile(
              key: const Key('settings-show-timer'),
              title: Text(loc.t('settings.showTimer')),
              value: settings.showTimer,
              onChanged: (v) =>
                  notifier.update(settings.copyWith(showTimer: v)),
            ),
            SwitchListTile(
              title: Text(loc.t('settings.timerReminderSounds')),
              value: settings.timerReminderSounds,
              onChanged: (v) =>
                  notifier.update(settings.copyWith(timerReminderSounds: v)),
            ),
            SwitchListTile(
              key: const Key('settings-reduced-motion'),
              title: Text(loc.t('settings.reducedMotion')),
              value: settings.reducedMotion,
              onChanged: (v) =>
                  notifier.update(settings.copyWith(reducedMotion: v)),
            ),
            SwitchListTile(
              title: Text(loc.t('settings.highContrast')),
              value: settings.highContrast,
              onChanged: (v) =>
                  notifier.update(settings.copyWith(highContrast: v)),
            ),
            SwitchListTile(
              title: Text(loc.t('settings.largerText')),
              value: settings.largerText,
              onChanged: (v) =>
                  notifier.update(settings.copyWith(largerText: v)),
            ),
            SwitchListTile(
              title: Text(loc.t('settings.banglaDigits')),
              value: settings.banglaDigits,
              onChanged: (v) =>
                  notifier.update(settings.copyWith(banglaDigits: v)),
            ),
            CopyrightFooter(bangla: loc.isBangla),
          ],
        ),
      ),
    );
  }

  Widget _slider(String label, double value, ValueChanged<double> onChanged) =>
      ListTile(
        title: Text(label),
        subtitle: Slider(value: value, onChanged: onChanged),
      );
}
