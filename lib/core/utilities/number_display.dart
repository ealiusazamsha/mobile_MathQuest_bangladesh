import 'bangla_digits.dart';

/// Formats digits for display: Bangla numerals when the UI is Bangla and the
/// student has Bangla digits enabled (SRS 20.3).
String displayNumber(String value,
    {required bool isBangla, required bool banglaDigits}) {
  if (isBangla && banglaDigits) return BanglaDigits.toBangla(value);
  return value;
}
