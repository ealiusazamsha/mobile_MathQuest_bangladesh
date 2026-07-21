import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/test_env.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('music preference persists across relaunch', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('lc', 'Scout');
    await env.selectProfile('lc');
    await env.prefs.setBool('musicEnabled', false);
    await env.prefs.setDouble('musicVolume', 0.2);
    await env.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.map));
    await env.dispose(tester);

    final again = await TestEnv.relaunch();
    expect(again.prefs.getBool('musicEnabled'), isFalse);
    expect(again.prefs.getDouble('musicVolume'), closeTo(0.2, 0.001));
    await again.selectProfile('lc');
    await again.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.map));
    await again.dispose(tester);
  });
}
