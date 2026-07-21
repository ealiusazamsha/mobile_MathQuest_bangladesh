import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/domain/services/reward_calculator.dart';

void main() {
  const rewards = RewardCalculator();

  group('stars (SRS 16.3)', () {
    test('3 stars: >=90% accuracy, <=1 hint', () {
      expect(rewards.stars(correct: 10, total: 11, hintsUsed: 1), 3);
    });
    test('2 stars: >=70% accuracy', () {
      expect(rewards.stars(correct: 8, total: 11, hintsUsed: 5), 2);
    });
    test('1 star: completed', () {
      expect(rewards.stars(correct: 2, total: 11, hintsUsed: 0), 1);
    });
    test('high accuracy but many hints -> 2 stars', () {
      expect(rewards.stars(correct: 11, total: 11, hintsUsed: 4), 2);
    });
    test('zero total -> 0 stars', () {
      expect(rewards.stars(correct: 0, total: 0, hintsUsed: 0), 0);
    });
  });

  test('replays earn reduced coins', () {
    final first = rewards.coins(
        correct: 8, baseCoinsPerQuestion: 10, firstCompletion: true);
    final replay = rewards.coins(
        correct: 8, baseCoinsPerQuestion: 10, firstCompletion: false);
    expect(first, greaterThan(replay));
    expect(replay, greaterThan(0));
  });
}
