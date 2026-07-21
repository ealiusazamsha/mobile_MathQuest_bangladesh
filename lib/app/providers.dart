import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database/app_database.dart';
import '../data/repositories/asset_curriculum_repository.dart';
import '../data/repositories/sqlite_profile_repository.dart';
import '../data/repositories/sqlite_progress_repository.dart';
import '../domain/entities/chapter.dart';
import '../domain/entities/student_profile.dart';
import '../domain/generators/generator_registry_factory.dart';
import '../domain/generators/question_generator.dart';
import '../domain/repositories/curriculum_repository.dart';
import '../domain/repositories/profile_repository.dart';
import '../domain/repositories/progress_repository.dart';
import '../domain/services/adaptive_difficulty.dart';
import '../domain/services/answer_validator.dart';
import '../domain/services/mastery_calculator.dart';
import '../domain/services/reward_calculator.dart';
import '../data/repositories/sqlite_timing_repository.dart';
import '../core/audio/audio_controller.dart';

/// Overridden in main() after async init.
final databaseProvider = Provider<AppDatabase>(
    (ref) => throw UnimplementedError('Override in main()'));
final sharedPreferencesProvider = Provider<SharedPreferences>(
    (ref) => throw UnimplementedError('Override in main()'));

final profileRepositoryProvider = Provider<ProfileRepository>(
    (ref) => SqliteProfileRepository(ref.watch(databaseProvider)));
final progressRepositoryProvider = Provider<ProgressRepository>(
    (ref) => SqliteProgressRepository(ref.watch(databaseProvider)));
final curriculumRepositoryProvider =
    Provider<CurriculumRepository>((ref) => AssetCurriculumRepository());

final generatorRegistryProvider =
    Provider<GeneratorRegistry>((ref) => buildGeneratorRegistry());
final answerValidatorProvider =
    Provider<AnswerValidator>((ref) => const AnswerValidator());
final masteryCalculatorProvider =
    Provider<MasteryCalculator>((ref) => const MasteryCalculator());
final adaptiveDifficultyProvider =
    Provider<AdaptiveDifficulty>((ref) => const AdaptiveDifficulty());
final rewardCalculatorProvider =
    Provider<RewardCalculator>((ref) => const RewardCalculator());

final timingRepositoryProvider = Provider<SqliteTimingRepository>(
    (ref) => SqliteTimingRepository(ref.watch(databaseProvider).db));
final storyProgressRepositoryProvider = Provider<SqliteStoryProgressRepository>(
    (ref) => SqliteStoryProgressRepository(ref.watch(databaseProvider).db));

// Re-export audio controller provider from core for app wiring convenience.
final mqAudioProvider = audioControllerProvider;

final chaptersProvider = FutureProvider<List<Chapter>>(
    (ref) => ref.watch(curriculumRepositoryProvider).loadChapters());

final profilesProvider = FutureProvider<List<StudentProfile>>(
    (ref) => ref.watch(profileRepositoryProvider).getAll());

/// Currently selected student profile.
class ActiveProfileNotifier extends StateNotifier<StudentProfile?> {
  ActiveProfileNotifier(this._ref) : super(null);

  final Ref _ref;

  Future<void> select(StudentProfile profile) async {
    state = profile;
    final prefs = _ref.read(sharedPreferencesProvider);
    await prefs.setString('active_profile_id', profile.id);
  }

  Future<void> refresh() async {
    if (state == null) return;
    final updated =
        await _ref.read(profileRepositoryProvider).getById(state!.id);
    state = updated;
  }

  Future<bool> restoreLast() async {
    final prefs = _ref.read(sharedPreferencesProvider);
    final id = prefs.getString('active_profile_id');
    if (id == null) return false;
    final profile = await _ref.read(profileRepositoryProvider).getById(id);
    if (profile == null) return false;
    state = profile;
    return true;
  }
}

final activeProfileProvider =
    StateNotifierProvider<ActiveProfileNotifier, StudentProfile?>(
        (ref) => ActiveProfileNotifier(ref));

/// App locale, persisted (FR-003).
class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier(this._ref)
      : super(Locale(
            _ref.read(sharedPreferencesProvider).getString('locale') ?? 'bn'));

  final Ref _ref;

  Future<void> set(String code) async {
    state = Locale(code);
    await _ref.read(sharedPreferencesProvider).setString('locale', code);
  }
}

final localeProvider =
    StateNotifierProvider<LocaleNotifier, Locale>((ref) => LocaleNotifier(ref));

/// Accessibility + audio settings (SRS 19.9, 21, 22), persisted globally.
class AppSettings {
  const AppSettings({
    this.musicEnabled = true,
    this.musicVolume = 0.6,
    this.effectsEnabled = true,
    this.effectsVolume = 0.8,
    this.narrationEnabled = true,
    this.narrationVolume = 1.0,
    this.hapticsEnabled = true,
    this.autoPlayStories = false,
    this.showTimer = true,
    this.timerReminderSounds = true,
    this.reducedMotion = false,
    this.highContrast = false,
    this.largerText = false,
    this.banglaDigits = true,
  });

  final bool musicEnabled;
  final double musicVolume;
  final bool effectsEnabled;
  final double effectsVolume;
  final bool narrationEnabled;
  final double narrationVolume;
  final bool hapticsEnabled;
  final bool autoPlayStories;
  final bool showTimer;
  final bool timerReminderSounds;
  final bool reducedMotion;
  final bool highContrast;
  final bool largerText;
  final bool banglaDigits;

  AppSettings copyWith({
    bool? musicEnabled,
    double? musicVolume,
    bool? effectsEnabled,
    double? effectsVolume,
    bool? narrationEnabled,
    double? narrationVolume,
    bool? hapticsEnabled,
    bool? autoPlayStories,
    bool? showTimer,
    bool? timerReminderSounds,
    bool? reducedMotion,
    bool? highContrast,
    bool? largerText,
    bool? banglaDigits,
  }) =>
      AppSettings(
        musicEnabled: musicEnabled ?? this.musicEnabled,
        musicVolume: musicVolume ?? this.musicVolume,
        effectsEnabled: effectsEnabled ?? this.effectsEnabled,
        effectsVolume: effectsVolume ?? this.effectsVolume,
        narrationEnabled: narrationEnabled ?? this.narrationEnabled,
        narrationVolume: narrationVolume ?? this.narrationVolume,
        hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
        autoPlayStories: autoPlayStories ?? this.autoPlayStories,
        showTimer: showTimer ?? this.showTimer,
        timerReminderSounds: timerReminderSounds ?? this.timerReminderSounds,
        reducedMotion: reducedMotion ?? this.reducedMotion,
        highContrast: highContrast ?? this.highContrast,
        largerText: largerText ?? this.largerText,
        banglaDigits: banglaDigits ?? this.banglaDigits,
      );
}

class AppSettingsNotifier extends StateNotifier<AppSettings> {
  AppSettingsNotifier(this._ref, {AppSettings? seed})
      : super(seed ?? const AppSettings()) {
    if (seed == null) _load();
  }

  final Ref _ref;

  void _load() {
    final p = _ref.read(sharedPreferencesProvider);
    state = AppSettings(
      musicEnabled: p.getBool('musicEnabled') ?? true,
      musicVolume: p.getDouble('musicVolume') ?? 0.6,
      effectsEnabled: p.getBool('effectsEnabled') ?? true,
      effectsVolume: p.getDouble('effectsVolume') ?? 0.8,
      narrationEnabled: p.getBool('narrationEnabled') ?? true,
      narrationVolume: p.getDouble('narrationVolume') ?? 1.0,
      hapticsEnabled: p.getBool('hapticsEnabled') ?? true,
      autoPlayStories: p.getBool('autoPlayStories') ?? false,
      showTimer: p.getBool('showTimer') ?? true,
      timerReminderSounds: p.getBool('timerReminderSounds') ?? true,
      reducedMotion: p.getBool('reducedMotion') ?? false,
      highContrast: p.getBool('highContrast') ?? false,
      largerText: p.getBool('largerText') ?? false,
      banglaDigits: p.getBool('banglaDigits') ?? true,
    );
  }

  Future<void> update(AppSettings settings) async {
    state = settings;
    final p = _ref.read(sharedPreferencesProvider);
    await p.setBool('musicEnabled', settings.musicEnabled);
    await p.setDouble('musicVolume', settings.musicVolume);
    await p.setBool('effectsEnabled', settings.effectsEnabled);
    await p.setDouble('effectsVolume', settings.effectsVolume);
    await p.setBool('narrationEnabled', settings.narrationEnabled);
    await p.setDouble('narrationVolume', settings.narrationVolume);
    await p.setBool('hapticsEnabled', settings.hapticsEnabled);
    await p.setBool('autoPlayStories', settings.autoPlayStories);
    await p.setBool('showTimer', settings.showTimer);
    await p.setBool('timerReminderSounds', settings.timerReminderSounds);
    await p.setBool('reducedMotion', settings.reducedMotion);
    await p.setBool('highContrast', settings.highContrast);
    await p.setBool('largerText', settings.largerText);
    await p.setBool('banglaDigits', settings.banglaDigits);
  }
}

final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettings>(
        (ref) => AppSettingsNotifier(ref));
