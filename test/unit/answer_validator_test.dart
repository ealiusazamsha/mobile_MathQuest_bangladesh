import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/core/utilities/bangla_digits.dart';
import 'package:mathquest_bangladesh/domain/entities/generated_question.dart';
import 'package:mathquest_bangladesh/domain/entities/localized_text.dart';
import 'package:mathquest_bangladesh/domain/services/answer_validator.dart';

GeneratedQuestion _question(String type, String answer) => GeneratedQuestion(
      generatorId: 'g',
      skillId: 's',
      questionType: type,
      difficulty: 1,
      seed: 1,
      prompt: const LocalizedText(en: 'p', bn: 'p'),
      correctAnswer: answer,
      choices: const [],
      hints: const [],
      explanation: const LocalizedText(en: 'e', bn: 'e'),
      presentation: const {},
    );

void main() {
  const validator = AnswerValidator();

  test('accepts exact numeric answer', () {
    expect(validator.isCorrect(_question('complete_sequence', '250'), '250'),
        isTrue);
  });

  test('rejects wrong numeric answer', () {
    expect(validator.isCorrect(_question('complete_sequence', '250'), '260'),
        isFalse);
  });

  test('accepts Bangla-digit input', () {
    expect(validator.isCorrect(_question('complete_sequence', '250'), '২৫০'),
        isTrue);
  });

  test('ignores whitespace and thousands separators', () {
    expect(
        validator.isCorrect(_question('complete_sequence', '4527'), ' 4,527 '),
        isTrue);
  });

  test('expanded form is order-independent', () {
    final q = _question('build_expanded_form', '7+20+500+4000');
    expect(validator.isCorrect(q, '4000+500+20+7'), isTrue);
    expect(validator.isCorrect(q, '20+4000+7+500'), isTrue);
    expect(validator.isCorrect(q, '4000+500+20'), isFalse);
    expect(validator.isCorrect(q, '4000+500+20+7+1'), isFalse);
  });

  group('BanglaDigits', () {
    test('round trip', () {
      expect(BanglaDigits.toBangla('0123456789'), '০১২৩৪৫৬৭৮৯');
      expect(BanglaDigits.toInternational('০১২৩৪৫৬৭৮৯'), '0123456789');
      expect(BanglaDigits.toInternational(BanglaDigits.toBangla('45,270')),
          '45,270');
    });

    test('leaves non-digits untouched', () {
      expect(BanglaDigits.toBangla('abc-12'), 'abc-১২');
    });
  });
}
