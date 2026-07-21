import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/entities/lesson.dart';
import '../features/achievements/achievements_screen.dart';
import '../features/home/home_screen.dart';
import '../features/legal/about_legal_screen.dart';
import '../features/lessons/lesson_screen.dart';
import '../features/lessons/mistake_review_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/lessons/practice_screen.dart';
import '../features/parent_dashboard/parent_dashboard_screen.dart';
import '../features/profiles/profile_select_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/story/story_journal_screen.dart';
import '../features/world_map/chapter_screen.dart';
import '../features/world_map/world_map_screen.dart';

/// Stable router instance — must not be rebuilt when locale/settings change,
/// or onboarding and in-flight navigation state are wiped.
final appRouterProvider = Provider<GoRouter>((ref) => buildRouter());

/// Declarative routes (SRS 24.1). The parent dashboard is only reachable
/// via the gated '/parent-verified' route (FR-016, SRS 31).
GoRouter buildRouter() => GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
        GoRoute(
            path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
        GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
        GoRoute(path: '/map', builder: (_, __) => const WorldMapScreen()),
        GoRoute(
          path: '/chapter/:id',
          builder: (_, state) =>
              ChapterScreen(chapterId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/lesson',
          builder: (_, state) => LessonScreen(lesson: state.extra! as Lesson),
        ),
        GoRoute(
            path: '/mistakes', builder: (_, __) => const MistakeReviewScreen()),
        GoRoute(
            path: '/profiles', builder: (_, __) => const ProfileSelectScreen()),
        GoRoute(
          path: '/practice',
          builder: (_, state) {
            final (generatorId, difficulty) = state.extra! as (String, int);
            return PracticeScreen(
                generatorId: generatorId, difficulty: difficulty);
          },
        ),
        GoRoute(
            path: '/parent-verified',
            builder: (_, __) => const ParentDashboardScreen()),
        GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
        GoRoute(
            path: '/story-journal',
            builder: (_, __) => const StoryJournalScreen()),
        GoRoute(
            path: '/achievements',
            builder: (_, __) => const AchievementsScreen()),
        GoRoute(
            path: '/about-legal', builder: (_, __) => const AboutLegalScreen()),
      ],
    );
