# Android integration suite matrix (final regression)

Device: `emulator-5554` · Android 14 / API 34

## Pass 1 (full enumerate)

| File | Result | Notes |
|---|---|---|
| about_legal_runtime_test.dart | Failed (1/3) | Finder fixes applied |
| achievements_runtime_test.dart | Passed (1) | |
| all_guardians_runtime_test.dart | Passed (14) | |
| app_flow_test.dart | Passed (1) | |
| batch_b_progression_test.dart | Passed (4) | |
| batch_cde_progression_test.dart | Passed (4) | |
| chapter_01_04_runtime_test.dart | Passed (5) | Title-based opener |
| chapter_05_07_runtime_test.dart | Failed | Intra-chapter lock + index taps |
| chapter_08_10_runtime_test.dart | Failed | Same + FocusManager flake |
| chapter_11_12_runtime_test.dart | Failed | Same root cause |
| chapter_13_14_runtime_test.dart | Passed (3) | |
| chapter_progression_test.dart | Passed (3) | |
| final_game_completion_test.dart | Passed (2) | |
| persistence_isolation_test.dart | Passed (3) | |

## Pass 2 (fixes + targeted rerun)

| File | Result |
|---|---|
| about_legal_runtime_test.dart | Passed (3) |
| chapter_05_07_runtime_test.dart | Passed (4) |
| chapter_08_10_runtime_test.dart | Passed (5) |
| chapter_11_12_runtime_test.dart | Passed (3) |

## Root cause (Ch 5–12 every-lesson)

`openEveryLessonToActivity` tapped `lesson-card-N` while intra-chapter sequential unlock left lessons 2+ locked (`onTap: null`). Fixed by seeding chapter lessons complete before opening and using title-based `openLessonByTitle` on real `LessonCard` widgets.
