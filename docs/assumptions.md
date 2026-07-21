# Assumptions

1. **Database package**: SRS 24.1 allows "Drift or an equivalent maintained
   package". `sqflite` with a hand-written schema/DAO layer was chosen because
   it avoids build_runner code generation, keeping the project buildable
   without a codegen step. Migration to Drift is possible behind the
   repository interfaces.
2. **Localization format**: SRS 20.2 allows JSON i18n files or ARB. JSON
   (`assets/i18n/bn.json`, `assets/i18n/en.json`) was chosen with a custom
   `AppLocalizations` delegate, again avoiding codegen.
3. **Curriculum structure**: The 14-chapter structure from SRS section 2 is
   used as-is. It must be verified against the final official 2026 NCTB PDF
   before content freeze (SRS section 41).
4. **Chapter 1 vertical slice**: Chapter 1 (Large Numbers and Place Value) is
   the production-quality slice per SRS 37 Phase 2. Chapters 2-14 have region
   metadata, skills, and locked world-map entries but no playable lessons yet.
5. **Activity rendering**: Chapter 1 activities use Flutter widgets
   (Draggable/DragTarget) rather than Flame. Flame scaffolding exists in
   `lib/game/` for later real-time scenes (SRS 24.1 says Flame "for game
   scenes that require real-time interaction"; place-value drag activities do
   not require a game loop).
6. **Bangla digits**: Bangla UI defaults to Bangla numerals (০-৯) with a
   settings toggle for international digits (SRS 20.3).
7. **Number ranges**: Class Four large numbers assumed up to 5 digits
   (10,000-99,999 for hard difficulty). Academic reviewer must confirm against
   the NCTB textbook.
8. **Parent gate**: A simple arithmetic challenge (multiply two two-digit
   numbers) gates the parent dashboard; a PIN can be added later.
9. **Audio**: Narration hooks and settings exist; no audio assets are bundled
   yet. All instructions are readable on screen (SRS 21).
10. **This code was written without a local Flutter toolchain**, so it has not
    been compiled. Expect minor `flutter analyze` fixes on first run. Run
    `scripts/verify_project.sh` (bash) or `scripts/verify_project.ps1`
    (PowerShell) — they execute the exact SRS gate commands.
11. **Minimum Flutter version 3.27+**: the code uses `Color.withValues`,
    `ColorScheme.surfaceContainerHighest`, records, and switch expressions
    (Dart 3.4+).
12. **Bangla number words**: composed as "<1-99> হাজার <1-9> শত <1-99>"
    (e.g. ৪৫২৭০ → পঁয়তাল্লিশ হাজার দুই শত সত্তর) from a hand-written 0-99
    table. English words cross-checked against the num2words library
    (0 mismatches / 2,703 samples). Both languages collision-free across
    0-99999. Style requires NCTB reviewer sign-off.
13. **Guardian challenge** is a deterministic mixed assessment delegating to
    the 8 chapter generators; recorded attempts keep the inner generator id
    so mistake review regenerates the exact question.
14. **Mastery formula (documented, as implemented)**:
    score = 100 × (0.50·accuracy + 0.20·firstAttemptRate
            + 0.15·hintFreeRate + 0.10·min(streak/5, 1)
            + 0.05·retention), where retention decays linearly from 1 to 0
    between day 3 and day 21 since last practice. Status: <40 needs
    support, 40-59 developing, 60-79 proficient, ≥80 AND ≥5 attempts
    mastered (never from a single attempt).
