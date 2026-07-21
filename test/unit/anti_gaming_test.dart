import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/domain/entities/skill_progress.dart';
import 'package:mathquest_bangladesh/domain/services/adaptive_difficulty.dart';
import 'package:mathquest_bangladesh/domain/services/mastery_calculator.dart';

/// Proves the adaptive system cannot be gamed (verification step 8):
/// one lucky answer or fast guessing must never produce mastery.
void main() {
  const calc = MasteryCalculator();
  final now = DateTime(2026, 7, 18);

  test('a single correct answer cannot create mastery', () {
    final p = SkillProgress(
        studentId: 's',
        skillId: 'NUM.COMPARE',
        attemptCount: 1,
        correctCount: 1,
        firstAttemptCorrectCount: 1,
        consecutiveCorrect: 1,
        lastPractisedAt: now);
    final score = calc.calculate(p, now: now);
    expect(calc.classify(score, p.attemptCount), isNot(MasteryStatus.mastered));
  });

  test('guessing on a 3-choice question cannot sustain mastery', () {
    // Expected long-run accuracy of pure guessing on comparison: ~1/3.
    final p = SkillProgress(
        studentId: 's',
        skillId: 'NUM.COMPARE',
        attemptCount: 30,
        correctCount: 10,
        firstAttemptCorrectCount: 10,
        consecutiveCorrect: 1,
        lastPractisedAt: now);
    expect(calc.calculate(p, now: now), lessThan(60),
        reason: 'guessing accuracy must stay below proficient');
  });

  test('hint dependence lowers mastery as specified (SRS 14.2)', () {
    final independent = SkillProgress(
        studentId: 's',
        skillId: 'x',
        attemptCount: 10,
        correctCount: 9,
        firstAttemptCorrectCount: 9,
        hintCount: 0,
        consecutiveCorrect: 5,
        lastPractisedAt: now);
    final dependent = SkillProgress(
        studentId: 's',
        skillId: 'x',
        attemptCount: 10,
        correctCount: 9,
        firstAttemptCorrectCount: 9,
        hintCount: 10,
        consecutiveCorrect: 5,
        lastPractisedAt: now);
    expect(calc.calculate(dependent, now: now),
        lessThan(calc.calculate(independent, now: now)));
  });

  test('fast wrong answers trigger difficulty decrease, never increase', () {
    const adaptive = AdaptiveDifficulty();
    final guessing = List.generate(
        5,
        (_) => const RecentResult(
            isCorrect: false, hintCount: 0, responseTimeMs: 400));
    expect(adaptive.adjust(2, guessing), 1);
  });

  test('difficulty rises only with the full SRS 14.3 gate', () {
    const adaptive = AdaptiveDifficulty();
    // 4/5 correct but every answer needed two hints -> no increase.
    final hinted = List.generate(
        5,
        (i) => RecentResult(
            isCorrect: i != 0, hintCount: 2, responseTimeMs: 8000));
    expect(adaptive.adjust(1, hinted), 1);
  });
}
