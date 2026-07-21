import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/entities/generated_question.dart';
import '../../domain/entities/lesson.dart';
import '../../domain/entities/lesson_progress.dart';
import '../../domain/entities/question_attempt.dart';
import '../../domain/entities/reward_transaction.dart';
import '../../domain/services/achievement_evaluator.dart';
import '../../domain/services/adaptive_difficulty.dart';

/// Phase of the lesson teaching sequence (SRS 12).
enum LessonPhase { story, concept, guided, practice, mastery, complete }

class AnsweredQuestion {
  const AnsweredQuestion({
    required this.question,
    required this.submitted,
    required this.isCorrect,
    required this.hintsUsed,
  });

  final GeneratedQuestion question;
  final String submitted;
  final bool isCorrect;
  final int hintsUsed;
}

class LessonSessionState {
  const LessonSessionState({
    required this.lesson,
    required this.phase,
    required this.questionIndex,
    required this.totalQuestions,
    this.currentQuestion,
    this.visibleHints = 0,
    this.lastAnswerCorrect,
    this.answered = const [],
    this.stars = 0,
    this.coinsEarned = 0,
    this.xpEarned = 0,
    this.saving = false,
  });

  final Lesson lesson;
  final LessonPhase phase;
  final int questionIndex;
  final int totalQuestions;
  final GeneratedQuestion? currentQuestion;

  /// How many hints are currently revealed for the current question (0-3).
  final int visibleHints;

  /// null = awaiting answer; true/false = feedback showing.
  final bool? lastAnswerCorrect;
  final List<AnsweredQuestion> answered;
  final int stars;
  final int coinsEarned;
  final int xpEarned;
  final bool saving;

  int get correctCount => answered.where((a) => a.isCorrect).length;
  int get totalHintsUsed =>
      answered.fold(0, (s, a) => s + a.hintsUsed) + visibleHints;

  LessonSessionState copyWith({
    LessonPhase? phase,
    int? questionIndex,
    GeneratedQuestion? currentQuestion,
    int? visibleHints,
    bool? lastAnswerCorrect,
    bool clearFeedback = false,
    List<AnsweredQuestion>? answered,
    int? stars,
    int? coinsEarned,
    int? xpEarned,
    bool? saving,
  }) =>
      LessonSessionState(
        lesson: lesson,
        phase: phase ?? this.phase,
        questionIndex: questionIndex ?? this.questionIndex,
        totalQuestions: totalQuestions,
        currentQuestion: currentQuestion ?? this.currentQuestion,
        visibleHints: visibleHints ?? this.visibleHints,
        lastAnswerCorrect: clearFeedback
            ? null
            : (lastAnswerCorrect ?? this.lastAnswerCorrect),
        answered: answered ?? this.answered,
        stars: stars ?? this.stars,
        coinsEarned: coinsEarned ?? this.coinsEarned,
        xpEarned: xpEarned ?? this.xpEarned,
        saving: saving ?? this.saving,
      );
}

/// Drives one lesson session: story -> concept -> guided -> practice ->
/// mastery -> results. Persists every attempt (FR-012, SRS 28: save after
/// every completed interaction).
class LessonSessionController extends StateNotifier<LessonSessionState> {
  LessonSessionController(this._ref, Lesson lesson, this._baseSeed)
      : super(LessonSessionState(
          lesson: lesson,
          phase: LessonPhase.story,
          questionIndex: 0,
          totalQuestions: lesson.totalQuestions,
        ));

  final Ref _ref;
  final int _baseSeed;
  DateTime _questionShownAt = DateTime.now();
  int _difficulty = 1;

  Future<void> start() async {
    final profile = _ref.read(activeProfileProvider);
    if (profile != null) {
      final progress = await _ref
          .read(progressRepositoryProvider)
          .getSkillProgress(profile.id, state.lesson.skillIds.first);
      _difficulty = progress.difficultyLevel;
    }
  }

  void showConcept() => state = state.copyWith(phase: LessonPhase.concept);

  void beginQuestions() {
    state = state.copyWith(phase: LessonPhase.guided);
    _nextQuestion();
  }

  void _nextQuestion() {
    final index = state.answered.length;
    if (index >= state.totalQuestions) {
      _finish();
      return;
    }
    final phase = index < state.lesson.guidedCount
        ? LessonPhase.guided
        : (index < state.lesson.guidedCount + state.lesson.practiceCount
            ? LessonPhase.practice
            : LessonPhase.mastery);
    final registry = _ref.read(generatorRegistryProvider);
    final generator = registry.byId(state.lesson.generatorId);
    if (generator == null) {
      _finish();
      return;
    }
    final question = generator.generate(
      difficulty: _difficulty,
      seed: _baseSeed + index * 101,
    );
    _questionShownAt = DateTime.now();
    state = state.copyWith(
      phase: phase,
      questionIndex: index,
      currentQuestion: question,
      visibleHints: phase == LessonPhase.guided ? 1 : 0,
      clearFeedback: true,
    );
  }

  void revealHint() {
    if (state.visibleHints < (state.currentQuestion?.hints.length ?? 0)) {
      state = state.copyWith(visibleHints: state.visibleHints + 1);
    }
  }

  Future<void> submitAnswer(String submitted) async {
    final question = state.currentQuestion;
    if (question == null || state.lastAnswerCorrect != null) return;
    final validator = _ref.read(answerValidatorProvider);
    final isCorrect = validator.isCorrect(question, submitted);
    final responseTime =
        DateTime.now().difference(_questionShownAt).inMilliseconds;

    final answered = [
      ...state.answered,
      AnsweredQuestion(
        question: question,
        submitted: submitted,
        isCorrect: isCorrect,
        hintsUsed: state.visibleHints,
      ),
    ];
    state = state.copyWith(answered: answered, lastAnswerCorrect: isCorrect);

    await _recordAttempt(question, submitted, isCorrect, responseTime);
  }

  void continueAfterFeedback() => _nextQuestion();

  Future<void> _recordAttempt(GeneratedQuestion question, String submitted,
      bool isCorrect, int responseTimeMs) async {
    final profile = _ref.read(activeProfileProvider);
    if (profile == null) return;
    final repo = _ref.read(progressRepositoryProvider);
    final now = DateTime.now();

    await repo.insertAttempt(QuestionAttempt(
      id: '${profile.id}_${now.microsecondsSinceEpoch}',
      studentId: profile.id,
      lessonId: state.lesson.id,
      skillId: question.skillId,
      difficulty: question.difficulty,
      questionSeed: question.seed,
      generatorId: question.generatorId,
      submittedAnswer: submitted,
      correctAnswer: question.correctAnswer,
      isCorrect: isCorrect,
      hintCount: state.visibleHints,
      responseTimeMs: responseTimeMs,
      attemptedAt: now,
    ));

    // Update skill progress + mastery + adaptive difficulty.
    var progress = await repo.getSkillProgress(profile.id, question.skillId);
    final attempts = progress.attemptCount + 1;
    progress = progress.copyWith(
      attemptCount: attempts,
      correctCount: progress.correctCount + (isCorrect ? 1 : 0),
      firstAttemptCorrectCount: progress.firstAttemptCorrectCount +
          (isCorrect && state.visibleHints == 0 ? 1 : 0),
      hintCount: progress.hintCount + (state.visibleHints > 0 ? 1 : 0),
      averageResponseTimeMs:
          ((progress.averageResponseTimeMs * (attempts - 1)) +
                  responseTimeMs) ~/
              attempts,
      consecutiveCorrect: isCorrect ? progress.consecutiveCorrect + 1 : 0,
      consecutiveIncorrect: isCorrect ? 0 : progress.consecutiveIncorrect + 1,
      lastPractisedAt: now,
    );
    final mastery = _ref.read(masteryCalculatorProvider).calculate(progress);

    final recent =
        await repo.getRecentAttempts(profile.id, question.skillId, 5);
    final results = recent.reversed
        .map((a) => RecentResult(
              isCorrect: a.isCorrect,
              hintCount: a.hintCount,
              responseTimeMs: a.responseTimeMs,
            ))
        .toList();
    final newDifficulty = _ref
        .read(adaptiveDifficultyProvider)
        .adjust(progress.difficultyLevel, results);
    _difficulty = newDifficulty;

    await repo.upsertSkillProgress(progress.copyWith(
      masteryScore: mastery,
      difficultyLevel: newDifficulty,
    ));
  }

  Future<void> _finish() async {
    state = state.copyWith(phase: LessonPhase.complete, saving: true);
    final profile = _ref.read(activeProfileProvider);
    if (profile == null) {
      state = state.copyWith(saving: false);
      return;
    }
    final repo = _ref.read(progressRepositoryProvider);
    final rewards = _ref.read(rewardCalculatorProvider);
    final correct = state.correctCount;
    final total = state.totalQuestions;
    final hintsUsed = state.answered.fold<int>(0, (s, a) => s + a.hintsUsed);

    final stars =
        rewards.stars(correct: correct, total: total, hintsUsed: hintsUsed);

    final existing = await repo.getLessonProgress(profile.id, state.lesson.id);
    final firstCompletion = existing == null || !existing.completed;
    final coins = rewards.coins(
        correct: correct,
        baseCoinsPerQuestion: 10,
        firstCompletion: firstCompletion);
    final xp = rewards.xp(correct: correct, baseXpPerQuestion: 20);
    final now = DateTime.now();

    await repo.upsertLessonProgress(LessonProgress(
      studentId: profile.id,
      lessonId: state.lesson.id,
      completed: true,
      bestStars:
          stars > (existing?.bestStars ?? 0) ? stars : existing?.bestStars ?? 0,
      bestScore: correct > (existing?.bestScore ?? 0)
          ? correct
          : existing?.bestScore ?? 0,
      attemptCount: (existing?.attemptCount ?? 0) + 1,
      completedAt: now,
    ));
    for (final entry in {'coins': coins, 'xp': xp}.entries) {
      if (entry.value > 0) {
        await repo.insertReward(RewardTransaction(
          id: '${profile.id}_${entry.key}_${now.microsecondsSinceEpoch}',
          studentId: profile.id,
          rewardType: entry.key,
          amount: entry.value,
          reason: 'lesson_completed',
          sourceId: state.lesson.id,
          createdAt: now,
        ));
      }
    }
    await _ref.read(profileRepositoryProvider).update(profile.copyWith(
          totalCoins: profile.totalCoins + coins,
          totalXp: profile.totalXp + xp,
          lastActiveAt: now,
        ));

    // One-time final-game crystal badge (idempotent ledger row; no coin grant).
    final chapters =
        await _ref.read(curriculumRepositoryProvider).loadChapters();
    final allLessons = await repo.getAllLessonProgress(profile.id);
    final completed =
        allLessons.where((l) => l.completed).map((l) => l.lessonId).toSet();
    final allDone = chapters.isNotEmpty &&
        chapters.every((c) =>
            c.lessonIds.isNotEmpty && c.lessonIds.every(completed.contains));
    final existingRewards = await repo.getRewards(profile.id, 500);
    final already = existingRewards.any((r) =>
        r.id == AchievementEvaluator.crystalRewardId(profile.id) ||
        r.sourceId == AchievementEvaluator.crystalAwardSourceId);
    final crystal = const AchievementEvaluator().buildCrystalAward(
      studentId: profile.id,
      allChaptersDone: allDone,
      alreadyAwarded: already,
      now: now,
    );
    if (crystal != null) {
      await repo.insertReward(crystal);
    }

    await _ref.read(activeProfileProvider.notifier).refresh();

    state = state.copyWith(
        stars: stars, coinsEarned: coins, xpEarned: xp, saving: false);
  }
}

final lessonSessionProvider = StateNotifierProvider.autoDispose
    .family<LessonSessionController, LessonSessionState, Lesson>(
  (ref, lesson) {
    final controller = LessonSessionController(
        ref, lesson, DateTime.now().millisecondsSinceEpoch & 0x7FFFFFFF);
    controller.start();
    return controller;
  },
);
