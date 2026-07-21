/// Deterministic pseudo-random generator (xorshift32).
///
/// Used by all question generators so that a stored seed always reproduces
/// the exact same question on every platform (SRS 13.1 rule 10).
class SeededRandom {
  SeededRandom(int seed) : _state = seed == 0 ? 0x9e3779b9 : seed & 0xFFFFFFFF;

  int _state;

  int _next() {
    var x = _state;
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    _state = x & 0xFFFFFFFF;
    return _state;
  }

  /// Random integer in [min, max] inclusive.
  int nextInt(int min, int max) {
    assert(max >= min);
    return min + _next() % (max - min + 1);
  }

  /// Random element of [items].
  T pick<T>(List<T> items) => items[nextInt(0, items.length - 1)];

  /// Random bool.
  bool nextBool() => _next() % 2 == 0;

  /// Returns a new shuffled copy of [items].
  List<T> shuffled<T>(List<T> items) {
    final copy = List<T>.of(items);
    for (var i = copy.length - 1; i > 0; i--) {
      final j = nextInt(0, i);
      final tmp = copy[i];
      copy[i] = copy[j];
      copy[j] = tmp;
    }
    return copy;
  }
}
