/// Digit conversion between international (0-9) and Bangla (০-৯) numerals
/// (SRS 20.3).
class BanglaDigits {
  static const _bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

  /// Converts every 0-9 digit in [input] to Bangla numerals.
  static String toBangla(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x30 && rune <= 0x39) {
        buffer.write(_bn[rune - 0x30]);
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  /// Converts every Bangla numeral in [input] to 0-9 digits.
  static String toInternational(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x09E6 && rune <= 0x09EF) {
        buffer.writeCharCode(0x30 + (rune - 0x09E6));
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }
}
