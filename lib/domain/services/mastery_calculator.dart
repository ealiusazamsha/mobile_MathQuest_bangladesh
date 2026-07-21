import '../entities/skill_progress.dart';

/// Mastery score 0-100 (SRS 14.2 weighting, correctness-gated).
///
/// Components:
///   accuracy      = correct / attempts
///   firstAttempt  = first-attempt-correct / attempts
///   independence  = hintFreeRate × accuracy
///   consistency   = min(consecutiveCorrect / 5, 1)   (inherently correct-based)
///   retention     = recencyDecay × accuracy
///
///   score = 100 × (0.50·accuracy + 0.20·firstAttempt + 0.15·independence
///                  + 0.10·consistency + 0.05·retention)
///
/// Independence and retention are multiplied by accuracy so that a student
/// who answers everything incorrectly cannot earn mastery credit merely for
/// being hint-free, fast, or recent (root cause of the 2026-07-19 test
/// failure: all-wrong performance previously scored 20 from ungated
/// independence 15 + retention 5). Guarantees preserved:
///   • zero attempts → 0            • all wrong → 0 (needs support)
///   • guessing cannot reach proficient
///   • perfect sustained performance → 100
///   • bounded 0-100; retention decays only demonstrated learning.
class MasteryCalculator {
  const MasteryCalculator();

  int calculate(SkillProgress p, {DateTime? now}) {
    if (p.attemptCount == 0) return 0;
    final current = now ?? DateTime.now();

    final accuracy = p.correctCount / p.attemptCount;
    final firstAttempt = p.firstAttemptCorrectCount / p.attemptCount;
    final hintFreeRate =
        ((p.attemptCount - p.hintCount).clamp(0, p.attemptCount)) /
            p.attemptCount;
    // Gated: independence only counts alongside demonstrated correctness.
    final independence = hintFreeRate * accuracy;
    // Consistency: streak of 5+ consecutive correct = full credit.
    final consistency = (p.consecutiveCorrect / 5).clamp(0.0, 1.0);
    // Retention: full within 3 days, decays to 0 at 21 days unused —
    // applied only to demonstrated learning (× accuracy).
    double decay = 1.0;
    if (p.lastPractisedAt != null) {
      final days = current.difference(p.lastPractisedAt!).inDays;
      if (days > 3) decay = (1 - (days - 3) / 18).clamp(0.0, 1.0);
    }
    final retention = decay * accuracy;

    final score = 100 *
        (0.50 * accuracy +
            0.20 * firstAttempt +
            0.15 * independence +
            0.10 * consistency +
            0.05 * retention);
    return score.round().clamp(0, 100);
  }

  /// SRS 14.4 classification. A skill is never 'mastered' from one attempt.
  MasteryStatus classify(int score, int attemptCount) {
    if (score >= 80 && attemptCount >= 5) return MasteryStatus.mastered;
    if (score >= 60) return MasteryStatus.proficient;
    if (score >= 40) return MasteryStatus.developing;
    return MasteryStatus.needsSupport;
  }
}

enum MasteryStatus { needsSupport, developing, proficient, mastered }
