import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/domain/generators/guardian_generator.dart';
import 'package:mathquest_bangladesh/domain/generators/number_sequence_generator.dart';

/// Regression for the first property-test failure found on real hardware
/// (2026-07-19): difficulty 1, seed 0 produces missingIndex 4 (last term).
/// That is a valid "find the next term" question, not a defect; the old
/// test contract (1..3) was wrong and has been corrected to 1..4.
void main() {
  test('difficulty 1 seed 0: last-term question is valid and stable', () {
    const generator = NumberSequenceGenerator();
    final q = generator.generate(difficulty: 1, seed: 0);
    final terms = (q.presentation['terms'] as List).cast<int>();
    final missingIndex = q.presentation['missingIndex'] as int;

    expect(terms, [415, 417, 419, 421, 423]);
    expect(missingIndex, 4);
    expect(q.correctAnswer, '423');
    // Explanation references the term before the blank (421) and the answer.
    expect(q.explanation.en, contains('421'));
    expect(q.explanation.en, contains('423'));
    // Reproducibility of the exact failing seed.
    final again = generator.generate(difficulty: 1, seed: 0);
    expect(again.correctAnswer, q.correctAnswer);
    expect(again.presentation['missingIndex'], 4);
  });

  test('guardian delegation preserves the delegated sequence contract', () {
    const guardian = GuardianGenerator();
    // Seeds 3, 11, 19... delegate to NumberSequenceGenerator (index 3 of 8).
    for (final seed in [3, 11, 19, 27, 35]) {
      final q = guardian.generate(difficulty: 1, seed: seed);
      expect(q.generatorId, 'NUM.SEQUENCE');
      final terms = (q.presentation['terms'] as List).cast<int>();
      final missingIndex = q.presentation['missingIndex'] as int;
      expect(missingIndex, inInclusiveRange(1, 4));
      expect(q.correctAnswer, terms[missingIndex].toString());
    }
  });
}
