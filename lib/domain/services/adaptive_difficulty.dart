import '../../core/constants/app_constants.dart';

/// One recent answer, as seen by the adaptive engine.
class RecentResult {
  const RecentResult({
    required this.isCorrect,
    required this.hintCount,
    required this.responseTimeMs,
  });

  final bool isCorrect;
  final int hintCount;
  final int responseTimeMs;
}

/// Local, deterministic difficulty adjustment (SRS 14.3).
class AdaptiveDifficulty {
  const AdaptiveDifficulty({this.expectedResponseTimeMs = 30000});

  final int expectedResponseTimeMs;

  /// Returns the new difficulty level (1-3) given the last results
  /// (most recent last). Only the trailing [AppConstants.adaptiveWindow]
  /// results are considered.
  int adjust(int currentDifficulty, List<RecentResult> results) {
    if (results.length < AppConstants.adaptiveWindow) {
      return currentDifficulty;
    }
    final window =
        results.sublist(results.length - AppConstants.adaptiveWindow);
    final correct = window.where((r) => r.isCorrect).length;
    final totalHints = window.fold<int>(0, (sum, r) => sum + r.hintCount);
    final avgTime =
        window.fold<int>(0, (s, r) => s + r.responseTimeMs) / window.length;

    // Increase: >=4/5 correct, <=1 hint, response time in expected range.
    if (correct >= 4 && totalHints <= 1 && avgTime <= expectedResponseTimeMs) {
      return (currentDifficulty + 1)
          .clamp(AppConstants.minDifficulty, AppConstants.maxDifficulty);
    }
    // Decrease: >=3/5 incorrect, or heavy hint dependence, or very fast
    // wrong answers (random guessing signal).
    final incorrect = window.length - correct;
    final guessing =
        window.where((r) => !r.isCorrect && r.responseTimeMs < 2000).length >=
            3;
    if (incorrect >= 3 || totalHints >= 2 * window.length || guessing) {
      return (currentDifficulty - 1)
          .clamp(AppConstants.minDifficulty, AppConstants.maxDifficulty);
    }
    return currentDifficulty;
  }
}
