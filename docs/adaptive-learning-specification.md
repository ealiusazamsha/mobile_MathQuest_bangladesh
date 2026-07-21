# Adaptive Learning Specification (as implemented)

Last updated: 2026-07-19, after the correctness-gating fix.

## Mastery score (MasteryCalculator.calculate)

For a skill with ≥1 attempt:

```
accuracy      = correctCount / attemptCount
firstAttempt  = firstAttemptCorrectCount / attemptCount
hintFreeRate  = (attemptCount − hintedAttempts) / attemptCount
independence  = hintFreeRate × accuracy          ← gated by correctness
consistency   = min(consecutiveCorrect / 5, 1)   ← inherently correctness-based
decay         = 1 within 3 days of practice, linear to 0 at 21 days
retention     = decay × accuracy                 ← gated by correctness

score = round(100 × (0.50·accuracy + 0.20·firstAttempt
        + 0.15·independence + 0.10·consistency + 0.05·retention))
```

Zero attempts → 0. Bounded 0–100.

**Why gating:** on 2026-07-19 the real test run exposed that an all-wrong
student scored 20 (independence 15 + retention 5 credited without any correct
answer). Independence and retention are now multiplied by accuracy, so
non-accuracy components reward only demonstrated learning. Proven properties
(test/unit/mastery_regression_test.dart, anti_gaming_test.dart,
mastery_calculator_test.dart): all-wrong = 0 with or without hints; one
correct answer can score high but can never classify as mastered; 3-choice
guessing (~33% accuracy) scores ≈32 — below proficient; hint dependence
strictly lowers score; perfect sustained performance = 100; inactivity costs
at most the 5-point retention share and never erases demonstrated learning.

## Classification (SRS 14.4)
<40 needs support · 40–59 developing · 60–79 proficient · ≥80 **and** ≥5
attempts mastered. Mastery is impossible from a single attempt.

## Difficulty adjustment (AdaptiveDifficulty.adjust, SRS 14.3)
Window = last 5 answers of the skill.
Increase (cap 3) only when all of: ≥4/5 correct, total hints ≤1, mean
response time ≤ expected (30 s default). Decrease (floor 1) when any of:
≥3/5 incorrect, hints ≥ 2× window, or ≥3 fast-wrong answers (<2 s —
guessing signal). Response time alone never *decreases* mastery and never
punishes a slow-but-correct student; it only withholds difficulty increases
and detects guessing.

## Remediation path
Wrong answer → same-question explanation (positive-failure feedback) →
mistake review regenerates the exact question from its stored seed →
"practice similar" generates fresh questions from the same generator and
difficulty → adaptive difficulty lowers the level after repeated errors.
Weak skills (needs-support classification) surface in the Parent Dashboard.
Retention review scheduling is NOT yet implemented (see remaining-work.md).
