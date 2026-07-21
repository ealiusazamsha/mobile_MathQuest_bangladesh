import '../../core/utilities/bangla_digits.dart';
import '../entities/generated_question.dart';

/// Validates submitted answers locally and deterministically (FR-008).
/// Never uses AI or network (SRS master prompt rule 15).
class AnswerValidator {
  const AnswerValidator();

  /// Normalizes an answer string: Bangla digits -> international, trims
  /// whitespace, removes thousands separators.
  static String normalize(String raw) => BanglaDigits.toInternational(raw)
      .replaceAll(',', '')
      .replaceAll(' ', '')
      .trim();

  bool isCorrect(GeneratedQuestion question, String submitted) {
    final normalized = normalize(submitted);
    final expected = normalize(question.correctAnswer);
    if (question.questionType == 'build_expanded_form') {
      // Order-independent: "4000+500+7" == "500+4000+7".
      return _asSortedParts(normalized) == _asSortedParts(expected);
    }
    return normalized == expected;
  }

  String _asSortedParts(String plusSeparated) {
    final parts = plusSeparated
        .split('+')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList()
      ..sort((a, b) {
        final ia = int.tryParse(a) ?? 0;
        final ib = int.tryParse(b) ?? 0;
        return ia.compareTo(ib);
      });
    return parts.join('+');
  }
}
