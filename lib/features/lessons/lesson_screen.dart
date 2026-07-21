import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/providers.dart';
import '../../core/audio/audio_controller.dart';
import '../../core/audio/feedback_effects.dart';
import '../../core/theme/game_tokens.dart';
import '../../core/widgets/feedback_panel.dart';
import '../../core/widgets/game_button.dart';
import '../../core/widgets/hint_card.dart';
import '../../core/widgets/reward_chip.dart';
import '../../core/widgets/section_time_result_card.dart';
import '../../core/widgets/section_timer_bar.dart';
import '../../core/widgets/worked_solution_card.dart';
import '../../domain/entities/lesson.dart';
import '../../domain/services/section_timer.dart';
import '../../domain/services/section_timing_coordinator.dart';
import '../../domain/stories/story_models.dart';
import 'activities/activity_router.dart';
import 'lesson_session_controller.dart';

/// Runs one lesson: story -> concept -> questions -> results (SRS 12, 19.6,
/// 19.7).
class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key, required this.lesson});

  final Lesson lesson;

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  SectionTimer? _timer;
  SectionTimingCoordinator? _coord;
  String? _caption;
  bool _completionScheduled = false;
  bool _timerStarting = false;
  LessonPhase? _timerPhase;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _bootAudio();
    });
  }

  @override
  void dispose() {
    _coord = null;
    _timer = null;
    super.dispose();
  }

  Future<void> _bootAudio() async {
    if (!mounted) return;
    // Capture providers before any await — never use ref after dispose.
    final audio = ref.read(audioControllerProvider);
    final settings = ref.read(appSettingsProvider);
    final storyRepo = ref.read(storyProgressRepositoryProvider);
    final profile = ref.read(activeProfileProvider);
    final isGuardian = widget.lesson.id.endsWith('_09') ||
        widget.lesson.sequence >= 9 ||
        widget.lesson.id.contains('guardian');
    final lessonId = widget.lesson.id;
    try {
      await audio.setMusicContext(
          isGuardian ? MusicContext.guardian : MusicContext.lesson);
    } catch (_) {}
    if (!mounted || !settings.autoPlayStories) return;
    final lang = Localizations.localeOf(context).languageCode;
    try {
      final digits = lessonId.replaceAll(RegExp(r'[^0-9]'), '');
      final ch =
          digits.length >= 2 ? (int.tryParse(digits.substring(0, 2)) ?? 1) : 1;
      final story = await StoryCatalog.load(ch, lang);
      if (!mounted) return;
      final seg =
          story.byTrigger(isGuardian ? 'guardian_opened' : 'lesson_opened');
      if (seg == null) return;
      if (mounted) setState(() => _caption = seg.text);
      final asset = seg.audioAsset.replaceFirst('assets/', '');
      await audio.narrate(
        caption: seg.text,
        assetPath: asset,
        languageCode: lang,
      );
      if (!mounted || profile == null) return;
      await storyRepo.markHeard(
        studentId: profile.id,
        segmentId: seg.id,
        chapterId: 'chapter_${ch.toString().padLeft(2, '0')}',
        skipped: false,
      );
    } catch (_) {}
  }

  Future<void> _ensureTimer(LessonPhase phase) async {
    if (phase != LessonPhase.guided &&
        phase != LessonPhase.practice &&
        phase != LessonPhase.mastery) {
      return;
    }
    if (_timerStarting || (_timer != null && _timerPhase == phase)) return;
    if (!mounted) return;
    _timerStarting = true;
    final profile = ref.read(activeProfileProvider);
    final timingRepo = ref.read(timingRepositoryProvider);
    if (profile == null) {
      _timerStarting = false;
      return;
    }
    final loc = AppLocalizations.of(context);
    final sectionId = phase == LessonPhase.guided
        ? 'lesson_guided'
        : (phase == LessonPhase.practice
            ? 'lesson_practice'
            : 'lesson_mastery');
    final target = phase == LessonPhase.guided
        ? 180
        : (phase == LessonPhase.practice ? 300 : 240);
    final ch =
        widget.lesson.id.length >= 10 ? widget.lesson.id.substring(7, 9) : '01';
    final previous = _coord;
    if (previous != null && _timerPhase != null && _timerPhase != phase) {
      try {
        await previous.checkpoint();
      } catch (_) {}
    }
    final coord = SectionTimingCoordinator(
      repo: timingRepo,
      studentId: profile.id,
      chapterId: 'chapter_$ch',
      lessonId: widget.lesson.id,
      sectionId: sectionId,
      language: loc.locale.languageCode,
      targetSeconds: target,
      attemptId: '${widget.lesson.id}_${profile.id}_${phase.name}',
    );
    try {
      final t = await coord.start();
      if (!mounted) return;
      setState(() {
        _coord = coord;
        _timer = t;
        _timerPhase = phase;
      });
    } finally {
      _timerStarting = false;
    }
  }

  void _scheduleCompletion(LessonSessionState state) {
    if (_completionScheduled || _coord == null || _timer == null) return;
    _completionScheduled = true;
    final accuracy = state.totalQuestions == 0
        ? 0.0
        : state.correctCount / state.totalQuestions;
    final hints = state.totalHintsUsed;
    final coord = _coord;
    final audio = ref.read(audioControllerProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await coord?.complete(accuracy: accuracy, hintsUsed: hints);
      if (!mounted) return;
      try {
        await audio.setMusicContext(MusicContext.completion);
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final state = ref.watch(lessonSessionProvider(lesson));
    final controller = ref.read(lessonSessionProvider(lesson).notifier);
    final loc = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);

    if ((state.phase == LessonPhase.guided ||
            state.phase == LessonPhase.practice ||
            state.phase == LessonPhase.mastery) &&
        _timerPhase != state.phase &&
        !_timerStarting) {
      final phase = state.phase;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ensureTimer(phase);
      });
    }

    if (state.phase == LessonPhase.complete) {
      _scheduleCompletion(state);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title.forLanguage(loc.locale.languageCode)),
        backgroundColor: GameTokens.ocean.withValues(alpha: 0.08),
        actions: [
          if (state.phase != LessonPhase.story &&
              state.phase != LessonPhase.concept &&
              state.phase != LessonPhase.complete)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: GameTokens.spaceMd,
                    vertical: GameTokens.spaceXs,
                  ),
                  decoration: BoxDecoration(
                    color: GameTokens.cloud,
                    borderRadius: BorderRadius.circular(GameTokens.radiusPill),
                    boxShadow: GameTokens.cardShadow,
                  ),
                  child: Text(
                    '${state.questionIndex + 1} / ${state.totalQuestions}',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: GameTokens.ink,
                        ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: GameTokens.skyGradient),
        child: SafeArea(
          child: Column(
            children: [
              if (_caption != null)
                Padding(
                  padding: const EdgeInsets.all(GameTokens.spaceSm),
                  child: Container(
                    key: const Key('lesson-narration-caption'),
                    width: double.infinity,
                    padding: const EdgeInsets.all(GameTokens.spaceMd),
                    decoration: BoxDecoration(
                      color: GameTokens.cloud,
                      borderRadius: BorderRadius.circular(GameTokens.radiusMd),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_caption!),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () => ref
                                  .read(audioControllerProvider)
                                  .skipNarration(),
                              child: Text(loc.t('story.skip')),
                            ),
                            TextButton(
                              onPressed: () => ref
                                  .read(audioControllerProvider)
                                  .replayNarration(),
                              child: Text(loc.t('story.replay')),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              if (_timer != null &&
                  (state.phase == LessonPhase.guided ||
                      state.phase == LessonPhase.practice ||
                      state.phase == LessonPhase.mastery))
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: GameTokens.spaceMd),
                  child: SectionTimerBar(
                    timer: _timer!,
                    onTick: () {
                      if (_timer!.activeElapsedSeconds % 15 == 0) {
                        _coord?.checkpoint();
                      }
                    },
                  ),
                ),
              Expanded(
                child: _body(
                  context,
                  ref,
                  state,
                  controller,
                  loc,
                  settings.banglaDigits,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    LessonSessionState state,
    LessonSessionController controller,
    AppLocalizations loc,
    bool banglaDigits,
  ) {
    final lang = loc.locale.languageCode;
    switch (state.phase) {
      case LessonPhase.story:
        return _StoryView(
          text: widget.lesson.story.forLanguage(lang),
          buttonLabel: loc.t('lesson.next'),
          icon: Icons.auto_stories,
          onNext: () {
            ref.read(audioControllerProvider).skipNarration();
            controller.showConcept();
          },
        );
      case LessonPhase.concept:
        return _StoryView(
          text: widget.lesson.concept.forLanguage(lang),
          buttonLabel: loc.t('onboarding.start'),
          icon: Icons.lightbulb_outline,
          onNext: () {
            setState(() => _caption = null);
            ref.read(audioControllerProvider).skipNarration();
            controller.beginQuestions();
          },
        );
      case LessonPhase.guided:
      case LessonPhase.practice:
      case LessonPhase.mastery:
        return _QuestionView(
          state: state,
          controller: controller,
          banglaDigits: banglaDigits,
        );
      case LessonPhase.complete:
        return Column(
          children: [
            if (_timer != null)
              Padding(
                padding: const EdgeInsets.all(GameTokens.spaceMd),
                child: SectionTimeResultCard(
                  sectionName: widget.lesson.title.forLanguage(lang),
                  targetSeconds: _timer!.targetSeconds,
                  activeSeconds: _timer!.activeElapsedSeconds,
                  overtimeSeconds: _timer!.overtimeSeconds,
                  questionsCompleted: state.totalQuestions,
                  accuracyPercent: state.totalQuestions == 0
                      ? 0
                      : (100 * state.correctCount / state.totalQuestions)
                          .round(),
                  hintsUsed: state.totalHintsUsed,
                  stars: state.stars,
                  coins: state.coinsEarned,
                  xp: state.xpEarned,
                  banglaDigits: banglaDigits,
                ),
              ),
            Expanded(child: _ResultsView(state: state)),
          ],
        );
    }
  }
}

class _StoryView extends StatelessWidget {
  const _StoryView({
    required this.text,
    required this.buttonLabel,
    required this.icon,
    required this.onNext,
  });

  final String text;
  final String buttonLabel;
  final IconData icon;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(GameTokens.spaceLg),
        child: Column(
          children: [
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(GameTokens.spaceLg),
              decoration: BoxDecoration(
                color: GameTokens.cloud,
                shape: BoxShape.circle,
                boxShadow: GameTokens.cardShadow,
              ),
              child: Icon(icon, size: 64, color: GameTokens.ocean),
            ),
            const SizedBox(height: GameTokens.spaceLg),
            Container(
              padding: const EdgeInsets.all(GameTokens.spaceLg),
              decoration: BoxDecoration(
                color: GameTokens.cloud,
                borderRadius: BorderRadius.circular(GameTokens.radiusLg),
                boxShadow: GameTokens.cardShadow,
              ),
              child: Text(
                text,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: GameTokens.ink,
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
            const Spacer(),
            // Keep ElevatedButton for integration-test finders.
            SizedBox(
              width: double.infinity,
              height: GameTokens.touchMin,
              child: ElevatedButton(
                onPressed: onNext,
                child: Text(buttonLabel),
              ),
            ),
          ],
        ),
      );
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.state,
    required this.controller,
    required this.banglaDigits,
  });

  final LessonSessionState state;
  final LessonSessionController controller;
  final bool banglaDigits;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final lang = loc.locale.languageCode;
    final question = state.currentQuestion!;
    final feedbackShowing = state.lastAnswerCorrect != null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(GameTokens.spaceMd),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(GameTokens.spaceMd),
            decoration: BoxDecoration(
              color: GameTokens.cloud,
              borderRadius: BorderRadius.circular(GameTokens.radiusMd),
              boxShadow: GameTokens.cardShadow,
            ),
            child: Text(
              question.prompt.forLanguage(lang),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: GameTokens.ink,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        for (var i = 0; i < state.visibleHints; i++)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GameTokens.spaceMd,
              vertical: GameTokens.spaceXs,
            ),
            child: HintCard(
              title: loc.t('lesson.hint'),
              body: question.hints[i].forLanguage(lang),
            ),
          ),
        Expanded(
          child: feedbackShowing
              ? _FeedbackView(state: state, controller: controller)
              : buildActivity(
                  question: question,
                  banglaDigits: banglaDigits,
                  onSubmit: controller.submitAnswer,
                ),
        ),
        if (!feedbackShowing && state.visibleHints < question.hints.length)
          TextButton.icon(
            onPressed: controller.revealHint,
            icon: const Icon(Icons.help_outline),
            label: Text(loc.t('lesson.hint')),
          ),
        const SizedBox(height: GameTokens.spaceSm),
      ],
    );
  }
}

/// Positive-failure feedback (SRS 7.3): warm colours, explanation, no
/// harsh red/green-only signalling (SRS 22).
class _FeedbackView extends ConsumerStatefulWidget {
  const _FeedbackView({required this.state, required this.controller});

  final LessonSessionState state;
  final LessonSessionController controller;

  @override
  ConsumerState<_FeedbackView> createState() => _FeedbackViewState();
}

class _FeedbackViewState extends ConsumerState<_FeedbackView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final volume = ref.read(appSettingsProvider).effectsVolume;
      if (widget.state.lastAnswerCorrect == true) {
        FeedbackEffects.correct(effectsVolume: volume);
      } else {
        FeedbackEffects.incorrect(effectsVolume: volume);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final lang = loc.locale.languageCode;
    final correct = widget.state.lastAnswerCorrect!;
    final question = widget.state.currentQuestion!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(GameTokens.spaceLg),
      child: Column(
        children: [
          FeedbackPanel(
            success: correct,
            title: correct ? loc.t('lesson.correct') : loc.t('lesson.tryAgain'),
            message: question.explanation.forLanguage(lang),
            action: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: widget.controller.continueAfterFeedback,
                child: Text(loc.t('lesson.next')),
              ),
            ),
          ),
          if (!correct) ...[
            const SizedBox(height: GameTokens.spaceMd),
            WorkedSolutionCard(
              title: loc.t('lesson.showMe'),
              steps: [question.explanation.forLanguage(lang)],
            ),
          ],
        ],
      ),
    );
  }
}

class _ResultsView extends ConsumerWidget {
  const _ResultsView({required this.state});

  final LessonSessionState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    if (state.saving) {
      return const Center(child: CircularProgressIndicator());
    }
    return Padding(
      padding: const EdgeInsets.all(GameTokens.spaceLg),
      child: Column(
        children: [
          const Spacer(),
          Text(
            loc.t('results.title'),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: GameTokens.ink,
                ),
          ),
          const SizedBox(height: GameTokens.spaceMd),
          Semantics(
            label: '${state.stars}/3',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => _AnimatedStar(
                  earned: i < state.stars,
                  delayMs: 300 * i,
                ),
              ),
            ),
          ),
          const SizedBox(height: GameTokens.spaceLg),
          Wrap(
            spacing: GameTokens.spaceSm,
            runSpacing: GameTokens.spaceSm,
            alignment: WrapAlignment.center,
            children: [
              RewardChip(
                kind: RewardChipKind.star,
                value: state.stars,
              ),
              RewardChip(
                kind: RewardChipKind.coin,
                value: state.coinsEarned,
              ),
            ],
          ),
          const SizedBox(height: GameTokens.spaceSm),
          Text(
            '${loc.t('results.correctAnswers')}: '
            '${state.correctCount} / ${state.totalQuestions}',
          ),
          Text('${loc.t('results.coinsEarned')}: ${state.coinsEarned}'),
          const Spacer(),
          if (state.answered.any((a) => !a.isCorrect))
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => context.push('/mistakes'),
                child: Text(loc.t('results.reviewMistakes')),
              ),
            ),
          const SizedBox(height: GameTokens.spaceSm),
          GameButton(
            label: loc.t('results.continue'),
            icon: Icons.home_rounded,
            onPressed: () => context.go('/home'),
          ),
          // Keep an ElevatedButton for tests that look for it on results.
          const SizedBox.shrink(),
        ],
      ),
    );
  }
}

class _AnimatedStar extends ConsumerStatefulWidget {
  const _AnimatedStar({required this.earned, required this.delayMs});

  final bool earned;
  final int delayMs;

  @override
  ConsumerState<_AnimatedStar> createState() => _AnimatedStarState();
}

class _AnimatedStarState extends ConsumerState<_AnimatedStar> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduced = ref.watch(appSettingsProvider).reducedMotion ||
        MediaQuery.disableAnimationsOf(context);
    final icon = Icon(
      widget.earned ? Icons.star_rounded : Icons.star_outline_rounded,
      size: 48,
      color: GameTokens.sun,
    );
    if (reduced) return icon;
    return AnimatedScale(
      scale: _visible ? 1 : 0.2,
      duration: GameTokens.question,
      curve: Curves.elasticOut,
      child: AnimatedOpacity(
        opacity: _visible ? 1 : 0,
        duration: GameTokens.quick,
        child: icon,
      ),
    );
  }
}
