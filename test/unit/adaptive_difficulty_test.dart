import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/domain/services/adaptive_difficulty.dart';

void main() {
  const adaptive = AdaptiveDifficulty(expectedResponseTimeMs: 30000);

  RecentResult r(bool correct, {int hints = 0, int time = 10000}) =>
      RecentResult(isCorrect: correct, hintCount: hints, responseTimeMs: time);

  test('no change with fewer than 5 results', () {
    expect(adaptive.adjust(2, [r(true), r(true)]), 2);
  });

  test('increases after 4/5 correct with <=1 hint (SRS 14.3)', () {
    final results = [r(true), r(true), r(false), r(true), r(true)];
    expect(adaptive.adjust(1, results), 2);
    expect(adaptive.adjust(2, results), 3);
  });

  test('caps at difficulty 3', () {
    final results = List.generate(5, (_) => r(true));
    expect(adaptive.adjust(3, results), 3);
  });

  test('does not increase when hints were heavily used', () {
    final results = [
      r(true, hints: 2),
      r(true, hints: 1),
      r(true),
      r(true),
      r(true),
    ];
    expect(adaptive.adjust(1, results), 1);
  });

  test('does not increase when responses are slow', () {
    final results = List.generate(5, (_) => r(true, time: 60000));
    expect(adaptive.adjust(1, results), 1);
  });

  test('decreases after 3/5 incorrect', () {
    final results = [r(false), r(true), r(false), r(false), r(true)];
    expect(adaptive.adjust(2, results), 1);
  });

  test('decreases on fast wrong answers (guessing signal)', () {
    final results = [
      r(false, time: 500),
      r(false, time: 700),
      r(false, time: 300),
      r(true),
      r(true),
    ];
    expect(adaptive.adjust(3, results), 2);
  });

  test('floors at difficulty 1', () {
    final results = List.generate(5, (_) => r(false));
    expect(adaptive.adjust(1, results), 1);
  });
}
