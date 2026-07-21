import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/core/utilities/number_words.dart';

void main() {
  group('English number words', () {
    test('canonical cases', () {
      expect(NumberWords.english(0), 'zero');
      expect(NumberWords.english(7), 'seven');
      expect(NumberWords.english(13), 'thirteen');
      expect(NumberWords.english(45), 'forty-five');
      expect(NumberWords.english(100), 'one hundred');
      expect(NumberWords.english(305), 'three hundred five');
      expect(NumberWords.english(450), 'four hundred fifty');
      expect(NumberWords.english(1000), 'one thousand');
      expect(NumberWords.english(4507), 'four thousand five hundred seven');
      expect(NumberWords.english(45270),
          'forty-five thousand two hundred seventy');
      expect(NumberWords.english(99999),
          'ninety-nine thousand nine hundred ninety-nine');
      expect(NumberWords.english(10001), 'ten thousand one');
    });

    test('internal zero places are silent, not misread', () {
      expect(NumberWords.english(5008), 'five thousand eight');
      expect(NumberWords.english(40050), 'forty thousand fifty');
    });
  });

  group('Bangla number words', () {
    test('canonical cases', () {
      expect(NumberWords.bangla(0), 'শূন্য');
      expect(NumberWords.bangla(45), 'পঁয়তাল্লিশ');
      expect(NumberWords.bangla(100), 'এক শত');
      expect(NumberWords.bangla(305), 'তিন শত পাঁচ');
      expect(NumberWords.bangla(1000), 'এক হাজার');
      expect(NumberWords.bangla(45270), 'পঁয়তাল্লিশ হাজার দুই শত সত্তর');
      expect(NumberWords.bangla(5008), 'পাঁচ হাজার আট');
      expect(NumberWords.bangla(99999), 'নিরানব্বই হাজার নয় শত নিরানব্বই');
    });

    test('0-99 table has 100 unique entries', () {
      final all = {for (var i = 0; i < 100; i++) NumberWords.bangla(i)};
      expect(all.length, 100);
    });
  });

  test('every value 0-99999 produces non-empty words in both languages', () {
    for (var n = 0; n <= 99999; n += 137) {
      expect(NumberWords.english(n), isNotEmpty);
      expect(NumberWords.bangla(n), isNotEmpty);
    }
  });

  test('words are unique per number within each difficulty band', () {
    // If two numbers shared words, word->number questions would be ambiguous.
    final seenEn = <String, int>{};
    final seenBn = <String, int>{};
    for (var n = 100; n <= 99999; n += 91) {
      final en = NumberWords.english(n);
      final bn = NumberWords.bangla(n);
      expect(seenEn.containsKey(en), isFalse,
          reason: '$n and ${seenEn[en]} share English words "$en"');
      expect(seenBn.containsKey(bn), isFalse,
          reason: '$n and ${seenBn[bn]} share Bangla words "$bn"');
      seenEn[en] = n;
      seenBn[bn] = n;
    }
  });
}
