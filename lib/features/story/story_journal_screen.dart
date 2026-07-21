import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/providers.dart';
import '../../core/audio/audio_controller.dart';
import '../../core/theme/game_tokens.dart';
import '../../domain/stories/story_models.dart';

/// Student Story Journal — unlocked segments only, profile-isolated.
class StoryJournalScreen extends ConsumerStatefulWidget {
  const StoryJournalScreen({super.key});

  @override
  ConsumerState<StoryJournalScreen> createState() => _StoryJournalScreenState();
}

class _StoryJournalScreenState extends ConsumerState<StoryJournalScreen> {
  List<ChapterStory>? _stories;
  Set<String> _heard = {};
  String? _caption;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(audioControllerProvider).setMusicContext(MusicContext.home);
      _load();
    });
  }

  Future<void> _load() async {
    if (!mounted) return;
    final loc = AppLocalizations.of(context);
    final profile = ref.read(activeProfileProvider);
    final storyRepo = ref.read(storyProgressRepositoryProvider);
    final lang = loc.locale.languageCode;
    try {
      final stories = await StoryCatalog.loadAll(lang);
      Set<String> heard = {};
      if (profile != null) {
        heard = await storyRepo.heardSegments(profile.id);
      }
      if (!mounted) return;
      setState(() {
        _stories = stories;
        _heard = heard;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _stories = const [];
        _heard = {};
      });
    }
  }

  Future<void> _play(StorySegment segment, int chapterId) async {
    if (!mounted) return;
    final profile = ref.read(activeProfileProvider);
    final loc = AppLocalizations.of(context);
    final audio = ref.read(audioControllerProvider);
    final storyRepo = ref.read(storyProgressRepositoryProvider);
    setState(() => _caption = segment.text);
    final asset = segment.audioAsset.replaceFirst('assets/', '');
    await audio.narrate(
      caption: segment.text,
      assetPath: asset.isEmpty ? null : asset,
      languageCode: loc.locale.languageCode,
    );
    if (!mounted || profile == null) return;
    await storyRepo.markHeard(
      studentId: profile.id,
      segmentId: segment.id,
      chapterId: 'chapter_${chapterId.toString().padLeft(2, '0')}',
      skipped: false,
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('story.journal')),
        key: const Key('story-journal-screen'),
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: GameTokens.skyGradient),
        child: _stories == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(GameTokens.spaceMd),
                children: [
                  Text(
                    '${loc.t('story.guide')}: ${loc.isBangla ? GuideCharacter.banglaName : GuideCharacter.englishName}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  if (_caption != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      key: const Key('story-caption-panel'),
                      padding: const EdgeInsets.all(GameTokens.spaceMd),
                      decoration: BoxDecoration(
                        color: GameTokens.cloud,
                        borderRadius:
                            BorderRadius.circular(GameTokens.radiusMd),
                      ),
                      child: Text(_caption!),
                    ),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () => ref
                              .read(audioControllerProvider)
                              .replayNarration(),
                          child: Text(loc.t('story.replay')),
                        ),
                        TextButton(
                          onPressed: () =>
                              ref.read(audioControllerProvider).skipNarration(),
                          child: Text(loc.t('story.skip')),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  for (final story in _stories!) ...[
                    Text(
                      loc.isBangla
                          ? 'অধ্যায় ${story.chapterId}'
                          : 'Chapter ${story.chapterId}',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    for (final seg in story.segments)
                      ListTile(
                        key: Key('story-segment-${seg.id}'),
                        leading: Icon(
                          _heard.contains(seg.id)
                              ? Icons.menu_book
                              : Icons.lock_outline,
                        ),
                        title: Text(seg.trigger),
                        subtitle: Text(
                          _heard.contains(seg.id)
                              ? seg.text
                              : loc.t('story.locked'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: _heard.contains(seg.id) ||
                                seg.trigger == 'chapter_opened'
                            ? () => _play(seg, story.chapterId)
                            : null,
                      ),
                    const Divider(),
                  ],
                ],
              ),
      ),
    );
  }
}
