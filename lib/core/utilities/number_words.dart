/// Number-to-words for 0–99,999 in English and Bangla (SRS 11.1: reading
/// and writing large numbers).
///
/// Bangla words follow the common NCTB primary-textbook naming
/// ("পঁয়তাল্লিশ হাজার দুই শত সত্তর" for 45270). The 0-99 table below and the
/// হাজার/শত composition pattern MUST be confirmed by the academic reviewer
/// before content freeze (SRS 41).
class NumberWords {
  NumberWords._();

  static const _enOnes = [
    'zero',
    'one',
    'two',
    'three',
    'four',
    'five',
    'six',
    'seven',
    'eight',
    'nine',
    'ten',
    'eleven',
    'twelve',
    'thirteen',
    'fourteen',
    'fifteen',
    'sixteen',
    'seventeen',
    'eighteen',
    'nineteen',
  ];
  static const _enTens = [
    '',
    '',
    'twenty',
    'thirty',
    'forty',
    'fifty',
    'sixty',
    'seventy',
    'eighty',
    'ninety',
  ];

  static const _bn0to99 = [
    'শূন্য',
    'এক',
    'দুই',
    'তিন',
    'চার',
    'পাঁচ',
    'ছয়',
    'সাত',
    'আট',
    'নয়',
    'দশ',
    'এগারো',
    'বারো',
    'তেরো',
    'চৌদ্দ',
    'পনেরো',
    'ষোলো',
    'সতেরো',
    'আঠারো',
    'উনিশ',
    'বিশ',
    'একুশ',
    'বাইশ',
    'তেইশ',
    'চব্বিশ',
    'পঁচিশ',
    'ছাব্বিশ',
    'সাতাশ',
    'আটাশ',
    'ঊনত্রিশ',
    'ত্রিশ',
    'একত্রিশ',
    'বত্রিশ',
    'তেত্রিশ',
    'চৌত্রিশ',
    'পঁয়ত্রিশ',
    'ছত্রিশ',
    'সাঁইত্রিশ',
    'আটত্রিশ',
    'ঊনচল্লিশ',
    'চল্লিশ',
    'একচল্লিশ',
    'বিয়াল্লিশ',
    'তেতাল্লিশ',
    'চুয়াল্লিশ',
    'পঁয়তাল্লিশ',
    'ছেচল্লিশ',
    'সাতচল্লিশ',
    'আটচল্লিশ',
    'ঊনপঞ্চাশ',
    'পঞ্চাশ',
    'একান্ন',
    'বায়ান্ন',
    'তিপ্পান্ন',
    'চুয়ান্ন',
    'পঞ্চান্ন',
    'ছাপ্পান্ন',
    'সাতান্ন',
    'আটান্ন',
    'ঊনষাট',
    'ষাট',
    'একষট্টি',
    'বাষট্টি',
    'তেষট্টি',
    'চৌষট্টি',
    'পঁয়ষট্টি',
    'ছেষট্টি',
    'সাতষট্টি',
    'আটষট্টি',
    'ঊনসত্তর',
    'সত্তর',
    'একাত্তর',
    'বাহাত্তর',
    'তিয়াত্তর',
    'চুয়াত্তর',
    'পঁচাত্তর',
    'ছিয়াত্তর',
    'সাতাত্তর',
    'আটাত্তর',
    'ঊনআশি',
    'আশি',
    'একাশি',
    'বিরাশি',
    'তিরাশি',
    'চুরাশি',
    'পঁচাশি',
    'ছিয়াশি',
    'সাতাশি',
    'আটাশি',
    'ঊননব্বই',
    'নব্বই',
    'একানব্বই',
    'বিরানব্বই',
    'তিরানব্বই',
    'চুরানব্বই',
    'পঁচানব্বই',
    'ছিয়ানব্বই',
    'সাতানব্বই',
    'আটানব্বই',
    'নিরানব্বই',
  ];

  static String _enUnder100(int n) {
    assert(n >= 0 && n < 100);
    if (n < 20) return _enOnes[n];
    final tens = _enTens[n ~/ 10];
    final ones = n % 10;
    return ones == 0 ? tens : '$tens-${_enOnes[ones]}';
  }

  /// English words for 0-99999, e.g. 45270 ->
  /// "forty-five thousand two hundred seventy".
  static String english(int n) {
    assert(n >= 0 && n <= 99999, 'out of supported range');
    if (n < 100) return _enUnder100(n);
    final parts = <String>[];
    final thousands = n ~/ 1000;
    final hundreds = (n % 1000) ~/ 100;
    final rest = n % 100;
    if (thousands > 0) parts.add('${_enUnder100(thousands)} thousand');
    if (hundreds > 0) parts.add('${_enOnes[hundreds]} hundred');
    if (rest > 0) parts.add(_enUnder100(rest));
    return parts.join(' ');
  }

  /// Bangla words for 0-99999, e.g. 45270 ->
  /// "পঁয়তাল্লিশ হাজার দুই শত সত্তর".
  static String bangla(int n) {
    assert(n >= 0 && n <= 99999, 'out of supported range');
    if (n < 100) return _bn0to99[n];
    final parts = <String>[];
    final thousands = n ~/ 1000;
    final hundreds = (n % 1000) ~/ 100;
    final rest = n % 100;
    if (thousands > 0) parts.add('${_bn0to99[thousands]} হাজার');
    if (hundreds > 0) parts.add('${_bn0to99[hundreds]} শত');
    if (rest > 0) parts.add(_bn0to99[rest]);
    return parts.join(' ');
  }
}
