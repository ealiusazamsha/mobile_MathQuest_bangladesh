import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/domain/entities/generated_question.dart';
import 'package:mathquest_bangladesh/domain/generators/generator_registry_factory.dart';
import 'package:mathquest_bangladesh/domain/services/answer_validator.dart';

/// Property tests: >=1,000 generated cases per generator (SRS 34.2).
void main() {
  final registry = buildGeneratorRegistry();
  const validator = AnswerValidator();
  const casesPerDifficulty = 400; // 3 difficulties -> 1,200 per generator

  for (final generatorId in registry.ids) {
    final generator = registry.byId(generatorId)!;
    group(generatorId, () {
      test('is reproducible from its seed', () {
        for (var seed = 0; seed < 200; seed++) {
          final a = generator.generate(difficulty: 2, seed: seed);
          final b = generator.generate(difficulty: 2, seed: seed);
          expect(a.correctAnswer, b.correctAnswer);
          expect(a.prompt.en, b.prompt.en);
          expect(a.prompt.bn, b.prompt.bn);
        }
      });

      test('always produces a valid, self-consistent question', () {
        for (var difficulty = 1; difficulty <= 3; difficulty++) {
          for (var seed = 0; seed < casesPerDifficulty; seed++) {
            final q = generator.generate(difficulty: difficulty, seed: seed);
            _validateCommon(q);
            expect(validator.isCorrect(q, q.correctAnswer), isTrue,
                reason: 'correct answer must validate ($generatorId '
                    'd$difficulty s$seed)');
            _validateSpecific(q);
          }
        }
      });
    });
  }
}

void _validateCommon(GeneratedQuestion q) {
  expect(q.correctAnswer, isNotEmpty);
  expect(q.prompt.en, isNotEmpty);
  expect(q.prompt.bn, isNotEmpty);
  expect(q.hints.length, 3, reason: 'three-stage hints (SRS 15)');
  for (final hint in q.hints) {
    expect(hint.en, isNotEmpty);
    expect(hint.bn, isNotEmpty);
  }
  expect(q.explanation.en, isNotEmpty);
  expect(q.explanation.bn, isNotEmpty);
  expect(q.difficulty, inInclusiveRange(1, 3));
}

void _validateSpecific(GeneratedQuestion q) {
  switch (q.questionType) {
    case 'drag_place_value':
      final number = q.presentation['number'] as String;
      expect(number, q.correctAnswer);
      final digits = (q.presentation['digits'] as List).cast<String>();
      final sortedA = List<String>.of(digits)..sort();
      final sortedB = number.split('')..sort();
      expect(sortedA, sortedB,
          reason: 'draggable digits must be a permutation of the number');
      final value = int.parse(number);
      expect(value, greaterThanOrEqualTo(100));
      expect(value, lessThanOrEqualTo(99999));
    case 'choose_comparison':
      expect(q.choices, ['<', '>', '=']);
      if (q.presentation.containsKey('n1')) {
        // Fraction compare (FRAC.COMPARE): a/b are display strings.
        final n1 = q.presentation['n1'] as int;
        final d1 = q.presentation['d1'] as int;
        final n2 = q.presentation['n2'] as int;
        final d2 = q.presentation['d2'] as int;
        final left = n1 / d1;
        final right = n2 / d2;
        final expected = left < right ? '<' : (left > right ? '>' : '=');
        expect(q.correctAnswer, expected);
      } else {
        final a = q.presentation['a'] as int;
        final b = q.presentation['b'] as int;
        final expected = a < b ? '<' : (a > b ? '>' : '=');
        expect(q.correctAnswer, expected);
      }
    case 'build_expanded_form':
      final number = q.presentation['number'] as int;
      final tiles = (q.presentation['tiles'] as List).cast<int>();
      expect(tiles.toSet().length, tiles.length,
          reason: 'tiles must be distinct');
      final answerParts = q.correctAnswer.split('+').map(int.parse).toList();
      expect(answerParts.fold<int>(0, (s, p) => s + p), number,
          reason: 'answer parts must sum to the number');
      for (final part in answerParts) {
        expect(tiles, contains(part));
      }
      // Exactly one subset of tiles sums to the number (SRS 13.1 rule 1).
      var matches = 0;
      final n = tiles.length;
      for (var mask = 1; mask < (1 << n); mask++) {
        var sum = 0;
        for (var i = 0; i < n; i++) {
          if (mask & (1 << i) != 0) sum += tiles[i];
        }
        if (sum == number) matches++;
      }
      expect(matches, 1);
    case 'complete_sequence':
      final terms = (q.presentation['terms'] as List).cast<int>();
      final missingIndex = q.presentation['missingIndex'] as int;
      final step = q.presentation['step'] as int;
      expect(terms.length, 5);
      for (var i = 1; i < terms.length; i++) {
        expect(terms[i] - terms[i - 1], step,
            reason: 'sequence must be arithmetic');
      }
      for (final t in terms) {
        expect(t, greaterThanOrEqualTo(0),
            reason: 'no negative terms (SRS 13.1 rule 3)');
      }
      expect(q.correctAnswer, terms[missingIndex].toString());
      // Contract: any position except the first (index 0). Index 4 = the
      // "find the next term" form and is valid; see generator doc comment.
      expect(missingIndex, inInclusiveRange(1, 4));
    case 'choose_answer':
    case 'fraction_model':
      final values = (q.presentation['choiceValues'] as List)
          .map((v) => v.toString())
          .toList();
      expect(values, contains(q.correctAnswer),
          reason: 'correct answer must be among the choices');
      expect(values.toSet().length, values.length,
          reason: 'choices must be distinct');
      expect(values.length, inInclusiveRange(2, 4));
      if (q.questionType == 'fraction_model') {
        final denom = q.presentation['denominator'] as int;
        final num = q.presentation['numerator'] as int;
        expect(denom, greaterThanOrEqualTo(2));
        expect(num, inInclusiveRange(0, denom));
        expect(q.presentation['shape'], isIn(['bar', 'circle']));
      }
      if (q.localizedChoices != null) {
        expect(q.localizedChoices!.length, values.length,
            reason: 'localized labels must align with choice values');
        for (final c in q.localizedChoices!) {
          expect(c.en, isNotEmpty);
          expect(c.bn, isNotEmpty);
        }
        // Labels must be pairwise distinct in both languages.
        final ens = q.localizedChoices!.map((c) => c.en).toSet();
        final bns = q.localizedChoices!.map((c) => c.bn).toSet();
        expect(ens.length, values.length);
        expect(bns.length, values.length);
      }
    case 'order_numbers':
      final numbers = (q.presentation['numbers'] as List).cast<int>();
      final ascending = q.presentation['ascending'] as bool;
      expect(numbers.toSet().length, numbers.length,
          reason: 'numbers to order must be distinct');
      final expected = List<int>.of(numbers)..sort();
      final answer =
          ascending ? expected.join(',') : expected.reversed.join(',');
      expect(q.correctAnswer, answer);
    case 'numeric_entry':
      final answer = int.parse(q.correctAnswer);
      expect(answer, greaterThanOrEqualTo(0),
          reason: 'no negative answers (SRS 13.1 rule 3)');
      if (q.presentation.containsKey('reference')) {
        // Predecessor/successor contract.
        final reference = int.parse(q.presentation['reference'] as String);
        final direction = q.presentation['direction'] as String;
        expect(direction == 'after' ? reference + 1 : reference - 1, answer);
        expect(answer, greaterThan(0));
      } else if (q.presentation.containsKey('op')) {
        // Arithmetic contract: answer must match the stored operands.
        final a = q.presentation['a'] as int;
        final b = q.presentation['b'] as int;
        final op = q.presentation['op'] as String;
        final expected = switch (op) {
          '+' => a + b,
          '-' => a - b,
          '*' => a * b,
          _ => a ~/ b,
        };
        expect(answer, expected, reason: 'answer must equal $a $op $b');
        if (op == '/') {
          expect(a % b, 0, reason: 'plain numeric division must be exact');
        }
        if (op == '-') {
          expect(expected, greaterThanOrEqualTo(0));
        }
      }
    case 'vertical_operation':
      final operands = (q.presentation['operands'] as List).cast<int>();
      final operator = q.presentation['operator'] as String;
      final answer = int.parse(q.correctAnswer);
      final expected = switch (operator) {
        '+' => operands[0] + operands[1],
        '-' || '−' => operands[0] - operands[1],
        '×' => operands[0] * operands[1],
        _ => operands[0] ~/ operands[1],
      };
      expect(answer, expected,
          reason: 'answer must equal ${operands[0]} $operator ${operands[1]}');
      expect(answer, greaterThanOrEqualTo(0));
      if (operator == '÷') {
        expect(operands[0] % operands[1], 0,
            reason: 'DIV.LONG must divide exactly');
      }
  }
}
