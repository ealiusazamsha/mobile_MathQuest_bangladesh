import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/domain/entities/skill_progress.dart';
import 'package:mathquest_bangladesh/domain/services/mastery_calculator.dart';

/// Regression suite for the correctness-gated mastery formula
/// (2026-07-19: all-wrong performance previously scored 20/100).
void main() {
  const calc = MasteryCalculator();
  final now = DateTime(2026, 7, 19);

  SkillProgress p({
    int attempts = 0,
    int correct = 0,
    int first = 0,
    int hints = 0,
    int streak = 0,
    DateTime? last,
  }) =>
      SkillProgress(
        studentId: 's',
        skillId: 'NUM.PLACE_VALUE',
        attemptCount: attempts,
        correctCount: correct,
        firstAttemptCorrectCount: first,
        hintCount: hints,
        consecutiveCorrect: streak,
        lastPractisedAt: last,
      );

  test('all wrong, no hints -> 0 (was 20 before gating)', () {
    expect(calc.calculate(p(attempts: 10, last: now), now: now), 0);
  });

  test('all wrong, many hints -> 0', () {
    expect(calc.calculate(p(attempts: 10, hints: 10, last: now), now: now), 0);
  });

  test('one correct attempt scores high but is never mastered', () {
    final progress = p(attempts: 1, correct: 1, first: 1, streak: 1, last: now);
    final score = calc.calculate(progress, now: now);
    expect(score, inInclusiveRange(0, 100));
    expect(calc.classify(score, 1), isNot(MasteryStatus.mastered));
  });

  test('mixed performance lands mid-range', () {
    final score = calc.calculate(
        p(attempts: 10, correct: 6, first: 5, hints: 3, streak: 2, last: now),
        now: now);
    expect(score, inInclusiveRange(40, 79));
  });

  test('perfect sustained performance reaches 100', () {
    expect(
        calc.calculate(
            p(attempts: 10, correct: 10, first: 10, streak: 10, last: now),
            now: now),
        100);
  });

  test('inactive previously mastered skill decays only retention share', () {
    final fresh =
        p(attempts: 20, correct: 19, first: 18, streak: 10, last: now);
    final stale = p(
        attempts: 20,
        correct: 19,
        first: 18,
        streak: 10,
        last: now.subtract(const Duration(days: 40)));
    final freshScore = calc.calculate(fresh, now: now);
    final staleScore = calc.calculate(stale, now: now);
    expect(staleScore, lessThan(freshScore));
    expect(freshScore - staleScore, lessThanOrEqualTo(5),
        reason: 'retention is worth at most 5 points');
    expect(staleScore, greaterThanOrEqualTo(80),
        reason: 'demonstrated learning is not erased by inactivity');
  });
}
