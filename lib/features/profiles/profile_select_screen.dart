import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/providers.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/game_tokens.dart';
import '../../core/widgets/quest_card.dart';
import '../../domain/entities/student_profile.dart';

/// Profile selector (FR-002): pick a student, or add a new one (max 5).
class ProfileSelectScreen extends ConsumerStatefulWidget {
  const ProfileSelectScreen({super.key});

  @override
  ConsumerState<ProfileSelectScreen> createState() =>
      _ProfileSelectScreenState();
}

class _ProfileSelectScreenState extends ConsumerState<ProfileSelectScreen> {
  late Future<List<StudentProfile>> _future;

  static const _avatars = [
    Icons.face,
    Icons.face_2,
    Icons.face_3,
    Icons.face_4,
    Icons.face_5,
    Icons.face_6,
  ];

  static const _accents = [
    GameTokens.ocean,
    GameTokens.coral,
    GameTokens.leaf,
    GameTokens.sun,
    GameTokens.sky,
  ];

  @override
  void initState() {
    super.initState();
    _future = ref.read(profileRepositoryProvider).getAll();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(loc.t('profiles.whoIsLearning'))),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: GameTokens.skyGradient),
        child: FutureBuilder<List<StudentProfile>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final profiles = snapshot.data ?? const <StudentProfile>[];
            return ListView(
              padding: const EdgeInsets.all(GameTokens.spaceMd),
              children: [
                for (var i = 0; i < profiles.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: GameTokens.spaceSm),
                    child: QuestCard(
                      title: profiles[i].nickname,
                      subtitle: '${loc.t('home.level')} ${profiles[i].level} · '
                          '${profiles[i].totalCoins}',
                      accentColor: _accents[i % _accents.length],
                      trailing: CircleAvatar(
                        radius: 26,
                        backgroundColor: GameTokens.mist,
                        child: Icon(
                          _avatars[profiles[i].avatarIndex % _avatars.length],
                          size: 32,
                          color: GameTokens.ink,
                        ),
                      ),
                      onTap: () async {
                        await ref
                            .read(activeProfileProvider.notifier)
                            .select(profiles[i]);
                        if (context.mounted) context.go('/home');
                      },
                    ),
                  ),
                if (profiles.length < AppConstants.maxProfilesPerDevice)
                  QuestCard(
                    title: loc.t('profiles.addNew'),
                    accentColor: GameTokens.leaf,
                    trailing: const CircleAvatar(
                      radius: 26,
                      backgroundColor: GameTokens.mist,
                      child: Icon(Icons.add, color: GameTokens.ink),
                    ),
                    onTap: () => context.push('/onboarding'),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
