import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/providers.dart';
import '../../core/theme/game_tokens.dart';
import '../../core/widgets/lesson_card.dart';
import '../../core/widgets/locked_chapter_overlay.dart';
import '../../core/widgets/region_style.dart';
import '../../domain/entities/lesson.dart';
import '../../domain/entities/lesson_progress.dart';

/// Chapter screen: lesson nodes with completion state (SRS 19.5).
/// Future held in state — created once, refreshed only on return from a
/// lesson — preventing rebuild/refetch loops.
class ChapterScreen extends ConsumerStatefulWidget {
  const ChapterScreen({super.key, required this.chapterId});

  final String chapterId;

  @override
  ConsumerState<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends ConsumerState<ChapterScreen> {
  late Future<(List<Lesson>, List<LessonProgress>, bool, Color)> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<(List<Lesson>, List<LessonProgress>, bool, Color)> _load() async {
    final profile = ref.read(activeProfileProvider);
    final lessons = await ref
        .read(curriculumRepositoryProvider)
        .loadLessons(widget.chapterId);
    final progress = profile == null
        ? <LessonProgress>[]
        : await ref
            .read(progressRepositoryProvider)
            .getAllLessonProgress(profile.id);
    // Route guard (not UI-only): recompute the prerequisite rule here so a
    // direct /chapter/<id> navigation cannot bypass world-map locking.
    final chapters =
        await ref.read(curriculumRepositoryProvider).loadChapters();
    final matches = chapters.where((c) => c.id == widget.chapterId).toList();
    final chapter = matches.isEmpty ? null : matches.first;
    var unlocked = chapter != null;
    if (chapter != null) {
      final completed =
          progress.where((p) => p.completed).map((p) => p.lessonId).toSet();
      for (final prereqId in chapter.prerequisiteChapterIds) {
        final prereq = chapters.firstWhere((c) => c.id == prereqId);
        if (prereq.lessonIds.isEmpty ||
            !prereq.lessonIds.every(completed.contains)) {
          unlocked = false;
          break;
        }
      }
    }
    final accent = RegionStyle.of(chapter?.regionTheme ?? '').color;
    return (lessons, progress, unlocked, accent);
  }

  void _refresh() {
    final next = _load();
    setState(() {
      _future = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(loc.t('region.${widget.chapterId}'))),
      body: FutureBuilder<(List<Lesson>, List<LessonProgress>, bool, Color)>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
                child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('${snapshot.error}'),
            ));
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final (lessons, progress, unlocked, accent) = snapshot.data!;
          if (!unlocked || lessons.isEmpty) {
            return DecoratedBox(
              decoration: BoxDecoration(gradient: GameTokens.skyGradient),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(GameTokens.spaceXl),
                  child: LockedChapterOverlay(
                    title: loc.t('map.locked'),
                    message: loc.t('map.completeToUnlock', {
                      'chapter': loc.t('region.${widget.chapterId}'),
                    }),
                  ),
                ),
              ),
            );
          }
          final byLesson = {for (final p in progress) p.lessonId: p};
          final lang = loc.locale.languageCode;
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  accent.withValues(alpha: 0.16),
                  GameTokens.mist,
                  const Color(0xFFCCFBF1),
                ],
              ),
            ),
            child: ListView.builder(
              key: const Key('chapter-lesson-list'),
              padding: const EdgeInsets.all(GameTokens.spaceMd),
              itemCount: lessons.length,
              itemBuilder: (context, i) {
                final lesson = lessons[i];
                final lp = byLesson[lesson.id];
                final isGuardian = lesson.generatorId.endsWith('.GUARDIAN');
                // Sequential unlock inside the chapter (FR-005).
                final lessonUnlocked =
                    i == 0 || (byLesson[lessons[i - 1].id]?.completed ?? false);
                final completed = lp?.completed ?? false;
                final LessonCardState state;
                if (!lessonUnlocked) {
                  state = LessonCardState.locked;
                } else if (isGuardian) {
                  state = LessonCardState.guardian;
                } else if (completed) {
                  state = LessonCardState.completed;
                } else {
                  state = LessonCardState.available;
                }
                final title = isGuardian
                    ? loc.t('chapter.guardian')
                    : lesson.title.forLanguage(lang);
                // Keep lesson title findable for guardian (subtitle via stars row).
                return Padding(
                  padding: const EdgeInsets.only(bottom: GameTokens.spaceSm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LessonCard(
                        title: title,
                        sequence: lesson.sequence,
                        stars: lp?.bestStars ?? 0,
                        state: state,
                        guardianIconLabel: loc.t('chapter.guardian'),
                        onTap: lessonUnlocked
                            ? () async {
                                await context.push('/lesson', extra: lesson);
                                _refresh();
                              }
                            : null,
                      ),
                      if (isGuardian)
                        Padding(
                          padding: const EdgeInsets.only(
                            left: GameTokens.spaceMd,
                            top: GameTokens.spaceXs,
                          ),
                          child: Text(
                            lesson.title.forLanguage(lang),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: GameTokens.locked),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
