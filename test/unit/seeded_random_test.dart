import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/core/utilities/seeded_random.dart';

void main() {
  test('same seed -> same stream', () {
    final a = SeededRandom(42);
    final b = SeededRandom(42);
    for (var i = 0; i < 1000; i++) {
      expect(a.nextInt(0, 1000000), b.nextInt(0, 1000000));
    }
  });

  test('different seeds -> different streams', () {
    final a = SeededRandom(1);
    final b = SeededRandom(2);
    final va = List.generate(50, (_) => a.nextInt(0, 1000000));
    final vb = List.generate(50, (_) => b.nextInt(0, 1000000));
    expect(va, isNot(vb));
  });

  test('nextInt stays in range, including single-value range', () {
    final rng = SeededRandom(7);
    for (var i = 0; i < 5000; i++) {
      expect(rng.nextInt(10, 20), inInclusiveRange(10, 20));
    }
    expect(rng.nextInt(5, 5), 5);
  });

  test('shuffled preserves elements', () {
    final rng = SeededRandom(9);
    final original = [1, 2, 3, 4, 5, 6, 7];
    final shuffled = rng.shuffled(original);
    expect(shuffled.toSet(), original.toSet());
    expect(original, [1, 2, 3, 4, 5, 6, 7], reason: 'input not mutated');
  });

  test('seed 0 does not degenerate', () {
    final rng = SeededRandom(0);
    final values = List.generate(20, (_) => rng.nextInt(0, 9)).toSet();
    expect(values.length, greaterThan(1));
  });
}
