import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/domain/entities/skill_progress.dart';
import 'package:mathquest_bangladesh/domain/services/mastery_calculator.dart';

void main() {
  const calc = MasteryCalculator();
  final now = DateTime(2026, 7, 18);

  SkillProgress progress({
    int attempts = 0,
    int correct = 0,
    int firstAttempt = 0,
    int hints = 0,
    int streak = 0,
    DateTime? last,
  }) =>
      SkillProgress(
        studentId: 's1',
        skillId: 'NUM.PLACE_VALUE',
        attemptCount: attempts,
        correctCount: correct,
        firstAttemptCorrectCount: firstAttempt,
        hintCount: hints,
        consecutiveCorrect: streak,
        lastPractisedAt: last,
      );

  test('zero attempts -> score 0', () {
    expect(calc.calculate(progress(), now: now), 0);
  });

  test('perfect performance -> score 100', () {
    final p = progress(
        attempts: 10,
        correct: 10,
        firstAttempt: 10,
        hints: 0,
        streak: 10,
        last: now);
    expect(calc.calculate(p, now: now), 100);
  });

  test('all wrong -> low score', () {
    final p = progress(attempts: 10, correct: 0, last: now);
    expect(calc.calculate(p, now: now), lessThan(20));
  });

  test('score is bounded 0-100', () {
    final p = progress(
        attempts: 1, correct: 1, firstAttempt: 1, streak: 50, last: now);
    final score = calc.calculate(p, now: now);
    expect(score, inInclusiveRange(0, 100));
  });

  test('retention decays after inactivity', () {
    final fresh = progress(
        attempts: 10, correct: 8, firstAttempt: 8, streak: 3, last: now);
    final stale = progress(
        attempts: 10,
        correct: 8,
        firstAttempt: 8,
        streak: 3,
        last: now.subtract(const Duration(days: 30)));
    expect(calc.calculate(stale, now: now),
        lessThan(calc.calculate(fresh, now: now)));
  });

  group('classification (SRS 14.4)', () {
    test('boundaries', () {
      expect(calc.classify(0, 10), MasteryStatus.needsSupport);
      expect(calc.classify(39, 10), MasteryStatus.needsSupport);
      expect(calc.classify(40, 10), MasteryStatus.developing);
      expect(calc.classify(59, 10), MasteryStatus.developing);
      expect(calc.classify(60, 10), MasteryStatus.proficient);
      expect(calc.classify(79, 10), MasteryStatus.proficient);
      expect(calc.classify(80, 10), MasteryStatus.mastered);
      expect(calc.classify(100, 10), MasteryStatus.mastered);
    });

    test('never mastered from few attempts', () {
      expect(calc.classify(95, 1), isNot(MasteryStatus.mastered));
      expect(calc.classify(95, 4), isNot(MasteryStatus.mastered));
      expect(calc.classify(95, 5), MasteryStatus.mastered);
    });
  });
}
