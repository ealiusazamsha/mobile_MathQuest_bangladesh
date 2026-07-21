import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mathquest_bangladesh/app/localization/app_localizations.dart';
import 'package:mathquest_bangladesh/app/providers.dart';
import 'package:mathquest_bangladesh/core/widgets/section_timer_bar.dart';
import 'package:mathquest_bangladesh/domain/services/section_timer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('timer visible and can pause', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final timer = SectionTimer(sectionId: 'x', targetSeconds: 90);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appSettingsProvider.overrideWith((ref) => AppSettingsNotifier(ref,
              seed: const AppSettings(showTimer: true))),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SectionTimerBar(timer: timer, onTick: () {}),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('section-timer-bar')), findsOneWidget);
    await tester.tap(find.byKey(const Key('section-timer-pause')));
    await tester.pump();
    expect(timer.isPaused, isTrue);
  });
}
