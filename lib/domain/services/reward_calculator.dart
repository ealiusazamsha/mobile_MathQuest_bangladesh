/// Star / coin / XP rules (SRS 16). Rewards recognise learning, not speed,
/// and are never deducted.
class RewardCalculator {
  const RewardCalculator();

  /// Stars for a completed level (SRS 16.3):
  /// 1 = completed, 2 = >=70% accuracy, 3 = >=90% accuracy with <=1 hint.
  int stars({
    required int correct,
    required int total,
    required int hintsUsed,
  }) {
    if (total == 0) return 0;
    final accuracy = correct / total;
    if (accuracy >= 0.9 && hintsUsed <= 1) return 3;
    if (accuracy >= 0.7) return 2;
    return 1;
  }

  int coins({
    required int correct,
    required int baseCoinsPerQuestion,
    required bool firstCompletion,
  }) {
    final earned = correct * baseCoinsPerQuestion;
    return firstCompletion ? earned + 20 : earned ~/ 2;
  }

  int xp({required int correct, required int baseXpPerQuestion}) =>
      correct * baseXpPerQuestion;
}
