import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Localization-key validation (SRS 34.1): bn and en must define exactly the
/// same keys, and no value may be empty.
void main() {
  Map<String, dynamic> load(String code) =>
      jsonDecode(File('assets/i18n/$code.json').readAsStringSync())
          as Map<String, dynamic>;

  test('bn and en define identical keys', () {
    final en = load('en');
    final bn = load('bn');
    expect(en.keys.toSet(), bn.keys.toSet());
  });

  test('no empty translations', () {
    for (final code in ['en', 'bn']) {
      final map = load(code);
      map.forEach((key, value) {
        expect(value.toString().trim(), isNotEmpty,
            reason: '$code:$key is empty');
      });
    }
  });

  test('every skill id used by chapters 1-14 has a label in both languages',
      () {
    const skillIds = [
      // Chapter 1
      'NUM.PLACE_VALUE', 'NUM.READ_WRITE', 'NUM.FACE_VALUE', 'NUM.EXPANDED',
      'NUM.COMPARE', 'NUM.ORDER', 'NUM.PRED_SUCC', 'NUM.SEQUENCE',
      'NUM.GUARDIAN',
      // Chapter 2
      'ADD.VERTICAL', 'ADD.CARRYING', 'SUB.VERTICAL', 'SUB.BORROWING',
      'AS.WORD_PROBLEMS', 'ADD.GUARDIAN',
      // Chapter 3
      'MUL.FACTS', 'MUL.EQUAL_GROUPS', 'MUL.ARRAYS', 'MUL.MULTI_DIGIT',
      'MUL.WORD_PROBLEMS', 'MUL.GUARDIAN',
      // Chapter 4
      'DIV.SHARING', 'DIV.GROUPING', 'DIV.REMAINDER', 'DIV.LONG',
      'DIV.WORD_PROBLEMS', 'DIV.GUARDIAN',
      // Chapter 5
      'OPS.SELECT_OPERATION', 'OPS.ONE_STEP', 'OPS.MULTI_STEP',
      'OPS.REASONABLENESS', 'OPS.GUARDIAN',
      // Chapter 6
      'SYM.OPERATIONS', 'SYM.COMPARISON', 'SYM.BRACKETS', 'SYM.SENTENCES',
      'SYM.GUARDIAN',
      // Chapter 7
      'FAC.MULTIPLES', 'FAC.FACTORS', 'FAC.FACTOR_PAIRS', 'FAC.COMMON',
      'FAC.GUARDIAN',
      // Chapter 8
      'FRAC.EQUAL_PARTS', 'FRAC.REPRESENT', 'FRAC.COMPARE', 'FRAC.EQUIVALENT',
      'FRAC.ADD_SUB', 'FRAC.GUARDIAN',
      // Chapter 9
      'DEC.NOTATION', 'DEC.TENTHS_HUNDREDTHS', 'DEC.COMPARE', 'DEC.ADD_SUB',
      'DEC.MONEY', 'DEC.GUARDIAN',
      // Chapter 10
      'MEA.LENGTH', 'MEA.MASS', 'MEA.CAPACITY', 'MEA.CONVERSION',
      'MEA.WORD_PROBLEMS', 'MEA.GUARDIAN',
      // Chapter 11
      'TIME.READ_CLOCK', 'TIME.AM_PM', 'TIME.DURATION', 'TIME.CALENDAR',
      'TIME.WORD_PROBLEMS', 'TIME.GUARDIAN',
      // Chapter 12
      'DATA.COLLECT', 'DATA.TALLY', 'DATA.TABLES', 'DATA.INTERPRET',
      'DATA.GUARDIAN',
      // Chapter 13
      'GEO.LINES', 'GEO.RAYS_SEGMENTS', 'GEO.ANGLE_IDENTIFY', 'GEO.ANGLE_TYPES',
      'GEO.GUARDIAN',
      // Chapter 14
      'TRI.IDENTIFY', 'TRI.SIDES_VERTICES', 'TRI.CLASSIFY', 'TRI.CONSTRUCT',
      'TRI.GUARDIAN',
    ];
    final en = load('en');
    final bn = load('bn');
    for (final id in skillIds) {
      expect(en['skill.$id'], isNotNull, reason: 'en missing skill.$id');
      expect(bn['skill.$id'], isNotNull, reason: 'bn missing skill.$id');
    }
  });

  test('region and chapter title keys exist for all 14 chapters', () {
    final en = load('en');
    final bn = load('bn');
    for (var i = 1; i <= 14; i++) {
      final id = 'chapter_${i.toString().padLeft(2, '0')}';
      for (final map in [en, bn]) {
        expect(map['region.$id'], isNotNull, reason: 'missing region.$id');
        expect(map['chapterTitle.$id'], isNotNull,
            reason: 'missing chapterTitle.$id');
      }
    }
  });
}
