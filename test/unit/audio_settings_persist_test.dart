import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mathquest_bangladesh/app/providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('audio and timer settings persist', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
    ]);
    addTearDown(container.dispose);

    final notifier = container.read(appSettingsProvider.notifier);
    await notifier.update(container.read(appSettingsProvider).copyWith(
          musicEnabled: false,
          effectsEnabled: false,
          narrationEnabled: false,
          showTimer: false,
          autoPlayStories: false,
          musicVolume: 0.3,
        ));

    final again = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
    ]);
    addTearDown(again.dispose);
    final s = again.read(appSettingsProvider);
    expect(s.musicEnabled, isFalse);
    expect(s.effectsEnabled, isFalse);
    expect(s.narrationEnabled, isFalse);
    expect(s.showTimer, isFalse);
    expect(s.autoPlayStories, isFalse);
    expect(s.musicVolume, closeTo(0.3, 0.001));
  });
}
