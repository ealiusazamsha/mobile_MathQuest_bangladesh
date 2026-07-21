/// Application-wide constants.
class AppConstants {
  AppConstants._();

  static const int maxProfilesPerDevice = 5;
  static const int maxHintsPerQuestion = 3;
  static const int minDifficulty = 1;
  static const int maxDifficulty = 3;
  static const int chapterCount = 14;
  static const String contentVersion = '2026.1.0';

  /// Recent-window size used by adaptive difficulty (SRS 14.3).
  static const int adaptiveWindow = 5;
}
