import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/providers.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/game_tokens.dart';
import '../../core/widgets/game_button.dart';
import '../../domain/entities/student_profile.dart';

/// Onboarding: language -> story -> nickname + avatar (SRS 19.2).
/// Collects no sensitive personal data (SRS 17).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  final _nicknameController = TextEditingController();
  int _avatarIndex = 0;

  static const _avatars = [
    Icons.face,
    Icons.face_2,
    Icons.face_3,
    Icons.face_4,
    Icons.face_5,
    Icons.face_6,
  ];

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  Future<void> _createProfile() async {
    final existing = await ref.read(profileRepositoryProvider).getAll();
    if (existing.length >= AppConstants.maxProfilesPerDevice) {
      if (mounted) context.go('/profiles');
      return;
    }
    final now = DateTime.now();
    final profile = StudentProfile(
      id: 'student_${now.microsecondsSinceEpoch}',
      nickname: _nicknameController.text.trim(),
      avatarIndex: _avatarIndex,
      preferredLanguage: ref.read(localeProvider).languageCode,
      createdAt: now,
      lastActiveAt: now,
    );
    await ref.read(profileRepositoryProvider).create(profile);
    final created =
        await ref.read(profileRepositoryProvider).getById(profile.id);
    await ref.read(activeProfileProvider.notifier).select(created ?? profile);
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: GameTokens.skyGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(GameTokens.spaceLg),
            child: switch (_step) {
              0 => _languageStep(loc),
              1 => _storyStep(loc),
              _ => _profileStep(loc),
            },
          ),
        ),
      ),
    );
  }

  Widget _languageStep(AppLocalizations loc) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.public, size: 72, color: GameTokens.ocean),
          const SizedBox(height: GameTokens.spaceLg),
          Text(
            loc.t('onboarding.chooseLanguage'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: GameTokens.ink,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: GameTokens.spaceXl),
          GameButton(
            label: 'বাংলা',
            onPressed: () async {
              await ref.read(localeProvider.notifier).set('bn');
              setState(() => _step = 1);
            },
          ),
          const SizedBox(height: GameTokens.spaceMd),
          GameButton(
            label: 'English',
            primary: false,
            onPressed: () async {
              await ref.read(localeProvider.notifier).set('en');
              setState(() => _step = 1);
            },
          ),
        ],
      );

  Widget _storyStep(AppLocalizations loc) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(GameTokens.spaceLg),
            decoration: BoxDecoration(
              color: GameTokens.cloud,
              shape: BoxShape.circle,
              boxShadow: GameTokens.cardShadow,
            ),
            child:
                const Icon(Icons.auto_awesome, size: 64, color: GameTokens.sun),
          ),
          const SizedBox(height: GameTokens.spaceLg),
          Text(
            loc.t('onboarding.welcome'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: GameTokens.ink,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: GameTokens.spaceMd),
          Container(
            padding: const EdgeInsets.all(GameTokens.spaceLg),
            decoration: BoxDecoration(
              color: GameTokens.cloud,
              borderRadius: BorderRadius.circular(GameTokens.radiusLg),
              boxShadow: GameTokens.cardShadow,
            ),
            child: Text(
              loc.t('onboarding.story'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: GameTokens.spaceXl),
          // ElevatedButton retained for integration/widget finders.
          SizedBox(
            width: double.infinity,
            height: GameTokens.touchMin,
            child: ElevatedButton(
              onPressed: () => setState(() => _step = 2),
              child: Text(loc.t('lesson.next')),
            ),
          ),
        ],
      );

  Widget _profileStep(AppLocalizations loc) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            loc.t('onboarding.createProfile'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: GameTokens.ink,
                ),
          ),
          const SizedBox(height: GameTokens.spaceLg),
          TextField(
            controller: _nicknameController,
            maxLength: 24,
            decoration: InputDecoration(
              labelText: loc.t('onboarding.nickname'),
              hintText: loc.t('onboarding.nicknameHint'),
              filled: true,
              fillColor: GameTokens.cloud,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(GameTokens.radiusMd),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: GameTokens.spaceMd),
          Text(loc.t('onboarding.pickAvatar')),
          const SizedBox(height: GameTokens.spaceSm),
          Wrap(
            spacing: 12,
            children: [
              for (var i = 0; i < _avatars.length; i++)
                GestureDetector(
                  onTap: () => setState(() => _avatarIndex = i),
                  child: AnimatedContainer(
                    duration: GameTokens.tap,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: i == _avatarIndex
                            ? GameTokens.ocean
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: i == _avatarIndex
                          ? GameTokens.ocean.withValues(alpha: 0.15)
                          : GameTokens.mist,
                      child: Icon(_avatars[i], size: 32, color: GameTokens.ink),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: GameTokens.spaceXl),
          SizedBox(
            width: double.infinity,
            height: GameTokens.touchMin,
            child: ElevatedButton(
              onPressed: _nicknameController.text.trim().isEmpty
                  ? null
                  : _createProfile,
              child: Text(loc.t('onboarding.start')),
            ),
          ),
        ],
      );
}
