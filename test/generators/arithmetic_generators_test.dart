import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/core/utilities/bangla_digits.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter2_generators.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter3_generators.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter4_generators.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter5_generators.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter6_generators.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter7_generators.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter8_generators.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter9_generators.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter10_generators.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter11_generators.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter12_generators.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter13_generators.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter14_generators.dart';

/// Batch A/B/C/D/E curriculum-specific property tests (Chapters 2-14).
/// 300 seeds × 3 difficulties = 900 cases per generator here, on top of the
/// generic 1,200-case sweep in generator_property_test.dart.
void main() {
  const seedsPerDifficulty = 300;

  List<int> digitsOf(int n) =>
      n.toString().split('').map(int.parse).toList().reversed.toList();

  bool columnCarry(int a, int b) {
    final da = digitsOf(a);
    final db = digitsOf(b);
    final width = da.length > db.length ? da.length : db.length;
    var carry = 0;
    var found = false;
    for (var i = 0; i < width; i++) {
      final sum =
          (i < da.length ? da[i] : 0) + (i < db.length ? db[i] : 0) + carry;
      if (sum >= 10) {
        found = true;
        carry = 1;
      } else {
        carry = 0;
      }
    }
    return found;
  }

  bool columnBorrow(int a, int b) {
    final da = digitsOf(a);
    final db = digitsOf(b);
    for (var i = 0; i < db.length; i++) {
      if (da[i] < db[i]) return true;
    }
    return false;
  }

  group('ADD.VERTICAL', () {
    const g = AddVerticalGenerator();
    test('never requires carrying; sums are correct', () {
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final ops = (q.presentation['operands'] as List).cast<int>();
          expect(columnCarry(ops[0], ops[1]), isFalse,
              reason: 'd$d s$seed: ${ops[0]}+${ops[1]} must not carry');
          expect(int.parse(q.correctAnswer), ops[0] + ops[1]);
        }
      }
    });
  });

  group('ADD.CARRYING', () {
    const g = AddCarryingGenerator();
    test('always requires at least one carry; sums are correct', () {
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final ops = (q.presentation['operands'] as List).cast<int>();
          expect(columnCarry(ops[0], ops[1]), isTrue,
              reason: 'd$d s$seed: ${ops[0]}+${ops[1]} must carry');
          expect(int.parse(q.correctAnswer), ops[0] + ops[1]);
        }
      }
    });
  });

  group('SUB.VERTICAL', () {
    const g = SubVerticalGenerator();
    test('never requires borrowing; differences are positive and correct', () {
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final ops = (q.presentation['operands'] as List).cast<int>();
          expect(ops[0], greaterThan(ops[1]));
          expect(columnBorrow(ops[0], ops[1]), isFalse,
              reason: 'd$d s$seed: ${ops[0]}-${ops[1]} must not borrow');
          expect(int.parse(q.correctAnswer), ops[0] - ops[1]);
        }
      }
    });
  });

  group('SUB.BORROWING', () {
    const g = SubBorrowingGenerator();
    test('always requires a borrow; differences stay positive', () {
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final ops = (q.presentation['operands'] as List).cast<int>();
          expect(ops[0], greaterThan(ops[1]));
          expect(columnBorrow(ops[0], ops[1]), isTrue,
              reason: 'd$d s$seed: ${ops[0]}-${ops[1]} must borrow');
          expect(int.parse(q.correctAnswer), ops[0] - ops[1]);
        }
      }
    });
  });

  group('AS.WORD_PROBLEMS', () {
    const g = AddSubWordProblemGenerator();
    test('story math matches, subtraction never negative, languages agree', () {
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final a = q.presentation['a'] as int;
          final b = q.presentation['b'] as int;
          final op = q.presentation['op'] as String;
          final answer = int.parse(q.correctAnswer);
          expect(answer, op == '+' ? a + b : a - b);
          expect(answer, greaterThanOrEqualTo(0));
          // Both languages must carry the same operands.
          expect(q.prompt.en, contains('$a'));
          expect(q.prompt.en, contains('$b'));
          expect(q.prompt.bn, contains(BanglaDigits.toBangla('$a')));
          expect(q.prompt.bn, contains(BanglaDigits.toBangla('$b')));
        }
      }
    });
  });

  group('MUL generators', () {
    test('MUL.FACTS products and ranges', () {
      const g = MulFactsGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final a = q.presentation['a'] as int;
          final b = q.presentation['b'] as int;
          expect(int.parse(q.correctAnswer), a * b);
          if (d == 1) expect(a, inInclusiveRange(2, 5));
          if (d == 2) expect(a, inInclusiveRange(6, 10));
          if (d == 3) expect(a, inInclusiveRange(11, 19));
        }
      }
    });

    test('MUL.EQUAL_GROUPS and MUL.ARRAYS totals', () {
      for (final g in const [EqualGroupsGenerator(), ArraysGenerator()]) {
        for (var d = 1; d <= 3; d++) {
          for (var seed = 0; seed < seedsPerDifficulty; seed++) {
            final q = g.generate(difficulty: d, seed: seed);
            final a = q.presentation['a'] as int;
            final b = q.presentation['b'] as int;
            expect(int.parse(q.correctAnswer), a * b);
            expect(a, greaterThanOrEqualTo(2));
            expect(b, greaterThanOrEqualTo(2));
          }
        }
      }
    });

    test('MUL.ARRAYS exposes the visual array metadata', () {
      const g = ArraysGenerator();
      final q = g.generate(difficulty: 2, seed: 7);
      expect(q.presentation['arrayRows'], q.presentation['a']);
      expect(q.presentation['arrayCols'], q.presentation['b']);
    });

    test('MUL.MULTI_DIGIT products are correct at every level', () {
      const g = MulMultiDigitGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final ops = (q.presentation['operands'] as List).cast<int>();
          expect(int.parse(q.correctAnswer), ops[0] * ops[1]);
        }
      }
    });
  });

  group('DIV generators', () {
    test('sharing/grouping/word problems divide exactly', () {
      for (final g in const [
        DivSharingGenerator(),
        DivGroupingGenerator(),
        DivWordProblemGenerator(),
      ]) {
        for (var d = 1; d <= 3; d++) {
          for (var seed = 0; seed < seedsPerDifficulty; seed++) {
            final q = g.generate(difficulty: d, seed: seed);
            final a = q.presentation['a'] as int;
            final b = q.presentation['b'] as int;
            expect(a % b, 0, reason: '${g.id} must divide exactly');
            expect(int.parse(q.correctAnswer), a ~/ b);
          }
        }
      }
    });

    test('DIV.REMAINDER: remainder in 1..divisor-1, options unique', () {
      const g = DivRemainderGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final divisor = q.presentation['divisor'] as int;
          final quotient = q.presentation['quotient'] as int;
          final remainder = q.presentation['remainder'] as int;
          final dividend = q.presentation['dividend'] as int;
          expect(remainder, greaterThanOrEqualTo(1));
          expect(remainder, lessThan(divisor));
          expect(divisor * quotient + remainder, dividend);
          expect(q.correctAnswer, '${quotient}r$remainder');
          final values = (q.presentation['choiceValues'] as List)
              .map((v) => v.toString())
              .toList();
          expect(values.toSet().length, values.length);
          expect(values, contains(q.correctAnswer));
        }
      }
    });

    test('DIV.LONG divides exactly with single-digit divisor', () {
      const g = DivLongGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final ops = (q.presentation['operands'] as List).cast<int>();
          expect(ops[1], inInclusiveRange(2, 9));
          expect(ops[0] % ops[1], 0);
          expect(int.parse(q.correctAnswer), ops[0] ~/ ops[1]);
        }
      }
    });
  });

  group('OPS generators', () {
    test('OPS.SELECT_OPERATION choices are the four operations', () {
      const g = OpsSelectOperationGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final values = (q.presentation['choiceValues'] as List)
              .map((v) => v.toString())
              .toSet();
          expect(values, {'ADD', 'SUB', 'MUL', 'DIV'});
          expect(values, contains(q.correctAnswer));
          expect(q.localizedChoices, isNotNull);
          expect(q.localizedChoices!.length, 4);
        }
      }
    });

    test('OPS.ONE_STEP answers match presented arithmetic', () {
      const g = OpsOneStepGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final a = q.presentation['a'] as int;
          final b = q.presentation['b'] as int;
          final op = q.presentation['op'] as String;
          final expected = switch (op) {
            '+' => a + b,
            '-' => a - b,
            '*' => a * b,
            '/' => a ~/ b,
            _ => throw StateError('unexpected op $op'),
          };
          expect(int.parse(q.correctAnswer), expected,
              reason: 'd$d s$seed $a$op$b');
          if (op == '-') expect(a, greaterThanOrEqualTo(b));
          if (op == '/') expect(a % b, 0);
        }
      }
    });

    test('OPS.MULTI_STEP step chain matches the final answer', () {
      const g = OpsMultiStepGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final steps = (q.presentation['steps'] as List).cast<Map>();
          expect(steps.length, 2);
          final running = steps.first['result'] as int;
          final firstOp = steps.first['op'] as String;
          final a0 = steps.first['a'] as int;
          final b0 = steps.first['b'] as int;
          final firstExpected = switch (firstOp) {
            '+' => a0 + b0,
            '-' => a0 - b0,
            '*' => a0 * b0,
            '/' => a0 ~/ b0,
            _ => throw StateError(firstOp),
          };
          expect(running, firstExpected);
          final a1 = steps[1]['a'] as int;
          final b1 = steps[1]['b'] as int;
          final op1 = steps[1]['op'] as String;
          expect(a1, running);
          final second = switch (op1) {
            '+' => a1 + b1,
            '-' => a1 - b1,
            '*' => a1 * b1,
            '/' => a1 ~/ b1,
            _ => throw StateError(op1),
          };
          expect(steps[1]['result'], second);
          expect(int.parse(q.correctAnswer), second);
        }
      }
    });

    test('OPS.REASONABLENESS options unique and contain exact answer', () {
      const g = OpsReasonablenessGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final values = (q.presentation['choiceValues'] as List)
              .map((v) => v.toString())
              .toList();
          expect(values.toSet().length, values.length);
          expect(values, contains(q.correctAnswer));
          final a = q.presentation['a'] as int;
          final b = q.presentation['b'] as int;
          final op = q.presentation['op'] as String;
          final exact = switch (op) {
            '+' => a + b,
            '-' => a - b,
            '×' => a * b,
            _ => throw StateError(op),
          };
          expect(int.parse(q.correctAnswer), exact);
        }
      }
    });
  });

  group('SYM generators', () {
    test('SYM.OPERATIONS symbol makes the equation true', () {
      const g = SymOperationsGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final a = q.presentation['a'] as int;
          final b = q.presentation['b'] as int;
          final result = q.presentation['result'] as int;
          final op = q.correctAnswer;
          final value = switch (op) {
            '+' => a + b,
            '-' => a - b,
            '×' => a * b,
            '÷' => a ~/ b,
            _ => throw StateError(op),
          };
          expect(value, result, reason: 'd$d s$seed');
          expect(q.choices.toSet().length, q.choices.length);
        }
      }
    });

    test('SYM.COMPARISON matches evaluated sides', () {
      const g = SymComparisonGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final left = q.presentation['a'] as int;
          final right = q.presentation['b'] as int;
          final expected = left < right ? '<' : (left > right ? '>' : '=');
          expect(q.correctAnswer, expected);
        }
      }
    });

    test('SYM.BRACKETS answers match presented arithmetic', () {
      const g = SymBracketsGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final a = q.presentation['a'] as int;
          final b = q.presentation['b'] as int;
          final op = q.presentation['op'] as String;
          final expected = switch (op) {
            '+' => a + b,
            '-' => a - b,
            '*' => a * b,
            '/' => a ~/ b,
            _ => throw StateError(op),
          };
          expect(int.parse(q.correctAnswer), expected);
        }
      }
    });

    test('SYM.SENTENCES choices unique and contain the correct sentence', () {
      const g = SymSentencesGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final values = (q.presentation['choiceValues'] as List)
              .map((v) => v.toString())
              .toList();
          expect(values.toSet().length, values.length);
          expect(values, contains(q.correctAnswer));
        }
      }
    });
  });

  group('FAC generators', () {
    test('FAC.MULTIPLES correct choice is divisible by base', () {
      const g = FacMultiplesGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final base = q.presentation['base'] as int;
          final multiple = int.parse(q.correctAnswer);
          expect(multiple % base, 0);
          expect(multiple, q.presentation['multiple']);
          final values = (q.presentation['choiceValues'] as List)
              .map((v) => v.toString())
              .toList();
          expect(values.toSet().length, values.length);
        }
      }
    });

    test('FAC.FACTORS correct choice divides n exactly', () {
      const g = FacFactorsGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final n = q.presentation['n'] as int;
          final factor = int.parse(q.correctAnswer);
          expect(n % factor, 0);
        }
      }
    });

    test('FAC.FACTOR_PAIRS partner multiplies to n', () {
      const g = FacFactorPairsGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final n = q.presentation['a'] as int;
          final known = q.presentation['pairA'] as int;
          final partner = int.parse(q.correctAnswer);
          expect(known * partner, n);
        }
      }
    });

    test('FAC.COMMON answers are shared by both numbers', () {
      const g = FacCommonGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final a = q.presentation['a'] as int;
          final b = q.presentation['b'] as int;
          final common = int.parse(q.correctAnswer);
          final mode = q.presentation['mode'] as String;
          if (mode == 'multiple') {
            expect(common % a, 0);
            expect(common % b, 0);
          } else {
            expect(a % common, 0);
            expect(b % common, 0);
          }
        }
      }
    });
  });

  group('FRAC generators', () {
    test('FRAC.EQUAL_PARTS answer is the denominator of the model', () {
      const g = FracEqualPartsGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final denom = q.presentation['denominator'] as int;
          final num = q.presentation['numerator'] as int;
          expect(denom, inInclusiveRange(2, 12));
          expect(num, inInclusiveRange(1, denom - 1));
          expect(q.correctAnswer, denom.toString());
          expect(q.hints.length, 3);
          expect(q.questionType, 'fraction_model');
        }
      }
    });

    test('FRAC.REPRESENT answer matches shaded/total', () {
      const g = FracRepresentGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final num = q.presentation['numerator'] as int;
          final denom = q.presentation['denominator'] as int;
          expect(q.correctAnswer, '$num/$denom');
          final values = (q.presentation['choiceValues'] as List)
              .map((v) => v.toString())
              .toList();
          expect(values.toSet().length, values.length);
          expect(values, contains(q.correctAnswer));
        }
      }
    });

    test('FRAC.COMPARE matches evaluated fraction order', () {
      const g = FracCompareGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final n1 = q.presentation['n1'] as int;
          final d1 = q.presentation['d1'] as int;
          final n2 = q.presentation['n2'] as int;
          final d2 = q.presentation['d2'] as int;
          final left = n1 / d1;
          final right = n2 / d2;
          final expected = left < right ? '<' : (left > right ? '>' : '=');
          expect(q.correctAnswer, expected);
          expect(q.choices, ['<', '>', '=']);
        }
      }
    });

    test('FRAC.EQUIVALENT scales by the stated factor', () {
      const g = FracEquivalentGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final givenN = q.presentation['givenN'] as int;
          final givenD = q.presentation['givenD'] as int;
          final k = q.presentation['factor'] as int;
          final num = q.presentation['numerator'] as int;
          final denom = q.presentation['denominator'] as int;
          expect(num, givenN * k);
          expect(denom, givenD * k);
          expect(q.correctAnswer, '$num/$denom');
          expect(givenN * denom, givenD * num);
        }
      }
    });

    test('FRAC.ADD_SUB keeps denominator and updates numerator', () {
      const g = FracAddSubGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final n1 = q.presentation['n1'] as int;
          final n2 = q.presentation['n2'] as int;
          final denom = q.presentation['denominator'] as int;
          final op = q.presentation['op'] as String;
          final resultN = q.presentation['resultN'] as int;
          final expected = op == '+' ? n1 + n2 : n1 - n2;
          expect(resultN, expected);
          expect(resultN, greaterThan(0));
          expect(resultN, lessThanOrEqualTo(denom));
          expect(q.correctAnswer, '$resultN/$denom');
        }
      }
    });
  });

  group('DEC generators', () {
    test('DEC.NOTATION choices unique and contain the correct form', () {
      const g = DecNotationGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final values = (q.presentation['choiceValues'] as List)
              .map((v) => v.toString())
              .toList();
          expect(values.toSet().length, values.length);
          expect(values, contains(q.correctAnswer));
          expect(q.presentation['valueHundredths'], isA<int>());
          expect(q.hints.length, 3);
        }
      }
    });

    test('DEC.TENTHS_HUNDREDTHS digit matches the stated place', () {
      const g = DecTenthsHundredthsGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final value = q.presentation['valueHundredths'] as int;
          final place = q.presentation['place'] as String;
          final digit = int.parse(q.correctAnswer);
          final tenths = (value ~/ 10) % 10;
          final hundredths = value % 10;
          expect(digit, place == 'tenths' ? tenths : hundredths);
          expect(digit, q.presentation['digit']);
        }
      }
    });

    test('DEC.COMPARE matches hundredths ordering', () {
      const g = DecCompareGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final a = q.presentation['a'] as int;
          final b = q.presentation['b'] as int;
          final expected = a < b ? '<' : (a > b ? '>' : '=');
          expect(q.correctAnswer, expected);
          expect(q.choices, ['<', '>', '=']);
        }
      }
    });

    test('DEC.ADD_SUB result matches hundredths arithmetic', () {
      const g = DecAddSubGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final x = q.presentation['xHundredths'] as int;
          final y = q.presentation['yHundredths'] as int;
          final op = q.presentation['op'] as String;
          final result = q.presentation['resultHundredths'] as int;
          expect(result, op == '+' ? x + y : x - y);
          expect(result, greaterThanOrEqualTo(0));
          final values = (q.presentation['choiceValues'] as List)
              .map((v) => v.toString())
              .toList();
          expect(values, contains(q.correctAnswer));
        }
      }
    });

    test('DEC.MONEY answers are non-negative poisha totals', () {
      const g = DecMoneyGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final answer = int.parse(q.correctAnswer);
          expect(answer, greaterThanOrEqualTo(0));
          final mode = q.presentation['mode'] as String;
          if (mode == 'to_poisha') {
            final taka = q.presentation['taka'] as int;
            final poisha = q.presentation['poisha'] as int;
            expect(answer, taka * 100 + poisha);
          } else if (mode == 'add_poisha') {
            expect(
              answer,
              (q.presentation['aPoisha'] as int) +
                  (q.presentation['bPoisha'] as int),
            );
          } else {
            expect(
              answer,
              (q.presentation['paidPoisha'] as int) -
                  (q.presentation['pricePoisha'] as int),
            );
          }
        }
      }
    });
  });

  group('MEA generators', () {
    test('MEA.LENGTH answers match presented lengths', () {
      const g = MeaLengthGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final mode = q.presentation['mode'] as String;
          final answer = int.parse(q.correctAnswer);
          if (mode == 'm_to_cm') {
            expect(answer, (q.presentation['metres'] as int) * 100);
          } else if (mode == 'add_cm') {
            expect(
              answer,
              (q.presentation['a'] as int) + (q.presentation['b'] as int),
            );
          } else {
            expect(
              answer,
              (q.presentation['a'] as int) - (q.presentation['b'] as int),
            );
            expect(answer, greaterThan(0));
          }
        }
      }
    });

    test('MEA.MASS answers match kg/g arithmetic', () {
      const g = MeaMassGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final mode = q.presentation['mode'] as String;
          final answer = int.parse(q.correctAnswer);
          if (mode == 'kg_to_g') {
            expect(answer, (q.presentation['kg'] as int) * 1000);
          } else {
            expect(
              answer,
              (q.presentation['a'] as int) + (q.presentation['b'] as int),
            );
          }
        }
      }
    });

    test('MEA.CAPACITY answers match l/ml arithmetic', () {
      const g = MeaCapacityGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final mode = q.presentation['mode'] as String;
          final answer = int.parse(q.correctAnswer);
          if (mode == 'l_to_ml') {
            expect(answer, (q.presentation['litres'] as int) * 1000);
          } else {
            expect(
              answer,
              (q.presentation['cupMl'] as int) *
                  (q.presentation['cups'] as int),
            );
          }
        }
      }
    });

    test('MEA.CONVERSION multiplies by the unit factor', () {
      const g = MeaConversionGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final from = q.presentation['from'] as int;
          final factor = q.presentation['factor'] as int;
          final correctNum = q.presentation['correctNum'] as int;
          expect(correctNum, from * factor);
          expect(q.correctAnswer, contains(correctNum.toString()));
          final values = (q.presentation['choiceValues'] as List)
              .map((v) => v.toString())
              .toList();
          expect(values.toSet().length, values.length);
          expect(values, contains(q.correctAnswer));
        }
      }
    });

    test('MEA.WORD_PROBLEMS answers match story arithmetic', () {
      const g = MeaWordProblemsGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final mode = q.presentation['mode'] as String;
          final answer = int.parse(q.correctAnswer);
          expect(answer, q.presentation['answer']);
          if (mode == 'ribbon') {
            expect(
              answer,
              (q.presentation['pieces'] as int) *
                  (q.presentation['eachCm'] as int),
            );
          } else if (mode == 'bag_mass') {
            expect(
              answer,
              (q.presentation['kg'] as int) * 1000 +
                  (q.presentation['extraG'] as int),
            );
          } else {
            expect(
              answer,
              (q.presentation['totalMl'] as int) ~/
                  (q.presentation['friends'] as int),
            );
          }
        }
      }
    });
  });

  group('TIME generators', () {
    test('TIME.READ_CLOCK choices contain the shown time', () {
      const g = TimeReadClockGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final hour = q.presentation['hour'] as int;
          final minute = q.presentation['minute'] as int;
          expect(hour, inInclusiveRange(1, 12));
          expect(minute, inInclusiveRange(0, 59));
          expect(q.correctAnswer, '$hour:${minute.toString().padLeft(2, '0')}');
          expect(q.questionType, 'clock_face');
          expect(q.hints.length, 3);
          final values = (q.presentation['choiceValues'] as List)
              .map((v) => v.toString())
              .toList();
          expect(values.toSet().length, values.length);
          expect(values, contains(q.correctAnswer));
        }
      }
    });

    test('TIME.AM_PM answers are a.m. or p.m.', () {
      const g = TimeAmPmGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          expect(['a.m.', 'p.m.'], contains(q.correctAnswer));
          expect(q.presentation['period'], q.correctAnswer);
          expect(q.hints.length, 3);
        }
      }
    });

    test('TIME.DURATION matches start/end minute difference', () {
      const g = TimeDurationGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final startH = q.presentation['startHour'] as int;
          final startM = q.presentation['startMinute'] as int;
          final endH = q.presentation['endHour'] as int;
          final endM = q.presentation['endMinute'] as int;
          final duration = q.presentation['durationMinutes'] as int;
          final start = (startH % 12) * 60 + startM;
          final end = (endH % 12) * 60 + endM;
          expect(end - start, duration);
          expect(int.parse(q.correctAnswer), duration);
          expect(duration, greaterThan(0));
        }
      }
    });

    test('TIME.CALENDAR modes keep consistent answers', () {
      const g = TimeCalendarGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final mode = q.presentation['mode'] as String;
          final values = (q.presentation['choiceValues'] as List)
              .map((v) => v.toString())
              .toList();
          expect(values, contains(q.correctAnswer));
          if (mode == 'weekday_gap') {
            expect(int.parse(q.correctAnswer), q.presentation['daysAhead']);
          } else if (mode == 'weeks_to_days') {
            expect(
              int.parse(q.correctAnswer),
              (q.presentation['weeks'] as int) * 7,
            );
          } else {
            expect(int.parse(q.correctAnswer), q.presentation['days']);
            expect([30, 31], contains(q.presentation['days']));
          }
        }
      }
    });

    test('TIME.WORD_PROBLEMS answers match story arithmetic', () {
      const g = TimeWordProblemsGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final mode = q.presentation['mode'] as String;
          final answer = int.parse(q.correctAnswer);
          if (mode == 'hours_to_minutes') {
            expect(answer, (q.presentation['hours'] as int) * 60);
          } else if (mode == 'add_minutes') {
            expect(
              answer,
              (q.presentation['a'] as int) + (q.presentation['b'] as int),
            );
          } else {
            expect(answer, q.presentation['endHour']);
            expect(answer, inInclusiveRange(1, 12));
          }
        }
      }
    });
  });

  group('DATA generators', () {
    test('DATA.COLLECT count matches listed items', () {
      const g = DataCollectGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final target = q.presentation['target'] as String;
          final items = (q.presentation['items'] as List).cast<String>();
          final expected = items.where((e) => e == target).length;
          expect(int.parse(q.correctAnswer), expected);
          expect(expected, q.presentation['count']);
          expect(expected, greaterThan(0));
        }
      }
    });

    test('DATA.TALLY value matches presentation', () {
      const g = DataTallyGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          expect(int.parse(q.correctAnswer), q.presentation['value']);
          final values = (q.presentation['choiceValues'] as List)
              .map((v) => v.toString())
              .toList();
          expect(values.toSet().length, values.length);
          expect(values, contains(q.correctAnswer));
        }
      }
    });

    test('DATA.TABLES answer matches asked cell', () {
      const g = DataTablesGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final counts = (q.presentation['counts'] as List).cast<int>();
          final ask = q.presentation['askIndex'] as int;
          expect(int.parse(q.correctAnswer), counts[ask]);
          expect(q.correctAnswer, q.presentation['answer'].toString());
        }
      }
    });

    test('DATA.INTERPRET most/least/total match the table', () {
      const g = DataInterpretGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final mode = q.presentation['mode'] as String;
          final labels = (q.presentation['labels'] as List).cast<String>();
          final counts = (q.presentation['counts'] as List).cast<int>();
          if (mode == 'total') {
            expect(
              int.parse(q.correctAnswer),
              counts.fold<int>(0, (a, b) => a + b),
            );
          } else if (mode == 'most') {
            final max = counts.reduce((a, b) => a > b ? a : b);
            expect(q.correctAnswer, labels[counts.indexOf(max)]);
          } else {
            final min = counts.reduce((a, b) => a < b ? a : b);
            expect(q.correctAnswer, labels[counts.indexOf(min)]);
          }
        }
      }
    });
  });

  group('GEO generators', () {
    test('GEO.LINES choices unique and contain answer', () {
      const g = GeoLinesGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final values = (q.presentation['choiceValues'] as List)
              .map((v) => v.toString())
              .toList();
          expect(values.toSet().length, values.length);
          expect(values, contains(q.correctAnswer));
          expect(q.hints.length, 3);
        }
      }
    });

    test('GEO.RAYS_SEGMENTS answers are ray/segment/line', () {
      const g = GeoRaysSegmentsGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          expect(['ray', 'line segment', 'line'], contains(q.correctAnswer));
          expect(q.choices.toSet().length, q.choices.length);
        }
      }
    });

    test('GEO.ANGLE_IDENTIFY keeps vertex in the middle for named angles', () {
      const g = GeoAngleIdentifyGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final mode = q.presentation['mode'] as String;
          if (mode == 'name') {
            final vertex = q.presentation['vertex'] as String;
            expect(q.correctAnswer.contains(vertex), isTrue);
            expect(q.correctAnswer[2], vertex);
          } else if (mode == 'arms') {
            expect(q.correctAnswer, '2');
          } else {
            expect(q.correctAnswer, 'vertex');
          }
        }
      }
    });

    test('GEO.ANGLE_TYPES matches degree bands', () {
      const g = GeoAngleTypesGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final deg = q.presentation['degrees'] as int;
          final type = q.correctAnswer;
          if (deg < 90) {
            expect(type, 'acute');
          } else if (deg == 90) {
            expect(type, 'right');
          } else if (deg < 180) {
            expect(type, 'obtuse');
          } else {
            expect(type, 'straight');
          }
          expect(q.presentation['type'], type);
        }
      }
    });
  });

  group('TRI generators', () {
    test('TRI.IDENTIFY answers describe a triangle', () {
      const g = TriIdentifyGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final mode = q.presentation['mode'] as String;
          if (mode == 'name_shape') {
            expect(q.correctAnswer, 'triangle');
          } else {
            expect(q.correctAnswer, '3');
          }
        }
      }
    });

    test('TRI.SIDES_VERTICES always answers 3', () {
      const g = TriSidesVerticesGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          expect(int.parse(q.correctAnswer), 3);
          expect(
            ['sides', 'vertices', 'angles'],
            contains(q.presentation['ask']),
          );
        }
      }
    });

    test('TRI.CLASSIFY matches side equality pattern', () {
      const g = TriClassifyGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final sides = (q.presentation['sides'] as List).cast<int>();
          final a = sides[0];
          final b = sides[1];
          final c = sides[2];
          final equalCount = {a, b, c}.length;
          final expected = equalCount == 1
              ? 'equilateral'
              : (equalCount == 2 ? 'isosceles' : 'scalene');
          expect(q.correctAnswer, expected);
          expect(q.presentation['type'], expected);
        }
      }
    });

    test('TRI.CONSTRUCT answers satisfy construction rules', () {
      const g = TriConstructGenerator();
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < seedsPerDifficulty; seed++) {
          final q = g.generate(difficulty: d, seed: seed);
          final mode = q.presentation['mode'] as String;
          if (mode == 'isosceles_side') {
            expect(
              int.parse(q.correctAnswer),
              q.presentation['equal'],
            );
          } else {
            final sides = (q.presentation['sides'] as List).cast<int>();
            expect(sides[0] + sides[1], greaterThan(sides[2]));
            expect(sides[0] + sides[2], greaterThan(sides[1]));
            expect(sides[1] + sides[2], greaterThan(sides[0]));
            expect(q.correctAnswer, '${sides[0]}, ${sides[1]}, ${sides[2]}');
          }
        }
      }
    });
  });

  group('Guardians preserve delegated contracts', () {
    test('each guardian returns questions from its own chapter skills', () {
      const guardians = [
        (Chapter2GuardianGenerator(), ['ADD.', 'SUB.', 'AS.']),
        (Chapter3GuardianGenerator(), ['MUL.']),
        (Chapter4GuardianGenerator(), ['DIV.']),
        (Chapter5GuardianGenerator(), ['OPS.']),
        (Chapter6GuardianGenerator(), ['SYM.']),
        (Chapter7GuardianGenerator(), ['FAC.']),
        (Chapter8GuardianGenerator(), ['FRAC.']),
        (Chapter9GuardianGenerator(), ['DEC.']),
        (Chapter10GuardianGenerator(), ['MEA.']),
        (Chapter11GuardianGenerator(), ['TIME.']),
        (Chapter12GuardianGenerator(), ['DATA.']),
        (Chapter13GuardianGenerator(), ['GEO.']),
        (Chapter14GuardianGenerator(), ['TRI.']),
      ];
      for (final (guardian, prefixes) in guardians) {
        for (var seed = 0; seed < 40; seed++) {
          final q = guardian.generate(difficulty: 2, seed: seed);
          expect(prefixes.any(q.skillId.startsWith), isTrue,
              reason: '${guardian.id} delegated outside its chapter: '
                  '${q.skillId}');
          // Reproducible through the guardian, too.
          final again = guardian.generate(difficulty: 2, seed: seed);
          expect(again.correctAnswer, q.correctAnswer);
        }
      }
    });
  });
}
