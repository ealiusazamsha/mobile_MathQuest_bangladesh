import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mathquest_bangladesh/core/branding/resilient_solutions.dart';

import 'helpers/test_env.dart';

Future<void> _openSettings(WidgetTester tester) async {
  final settingsBtn = find.byKey(const Key('home-settings'));
  await waitFor(tester, settingsBtn);
  await tester.ensureVisible(settingsBtn);
  await tester.tap(settingsBtn);
  await tester.pump(const Duration(milliseconds: 400));
  await waitFor(tester, find.byKey(const Key('settings-about-legal')),
      maxPumps: 200);
  await tester.ensureVisible(find.byKey(const Key('settings-about-legal')));
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Settings opens About/Legal with English copyright',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('legal1', 'Lina');
    await env.selectProfile('legal1');
    await env.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.play_arrow));
    await _openSettings(tester);
    await tester.tap(find.byKey(const Key('settings-about-legal')));
    await waitFor(tester, find.byKey(const Key('about-legal-screen')));
    expect(find.text(ResilientSolutions.copyrightEn), findsWidgets);
    expect(find.text(ResilientSolutions.developedByEn), findsOneWidget);
    expect(find.textContaining(ResilientSolutions.developerName), findsWidgets);
    await env.dispose(tester);
  });

  testWidgets('About/Legal open-source licenses page opens and returns',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('legal2', 'Lina');
    await env.selectProfile('legal2');
    await env.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.play_arrow));
    await _openSettings(tester);
    await tester.tap(find.byKey(const Key('settings-about-legal')));
    await waitFor(tester, find.byKey(const Key('open-source-licenses-button')));
    await tester
        .ensureVisible(find.byKey(const Key('open-source-licenses-button')));
    await tester.tap(find.byKey(const Key('open-source-licenses-button')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(LicensePage), findsOneWidget);
    final back = find.byTooltip('Back');
    if (back.evaluate().isNotEmpty) {
      await tester.tap(back);
    } else {
      await tester.pageBack();
    }
    await waitFor(tester, find.byKey(const Key('about-legal-screen')));
    await env.dispose(tester);
  });

  testWidgets('Parent Dashboard opens About/Legal', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('legal3', 'Lina');
    await env.selectProfile('legal3');
    await env.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.play_arrow));
    await _openSettings(tester);
    final parentTile = find.text('Parent Dashboard').last;
    await tester.ensureVisible(parentTile);
    await tester.tap(parentTile);
    await waitFor(tester, find.byType(TextField));
    await _solveParentGate(tester);
    await waitFor(tester, find.byKey(const Key('parent-about-legal')),
        maxPumps: 200);
    await tester.ensureVisible(find.byKey(const Key('parent-about-legal')));
    await tester.tap(find.byKey(const Key('parent-about-legal')));
    await waitFor(tester, find.byKey(const Key('about-legal-screen')));
    expect(find.byKey(const Key('copyright-notice')), findsWidgets);
    await env.dispose(tester);
  });
}

Future<void> _solveParentGate(WidgetTester tester) async {
  final promptTexts = find
      .byType(Text)
      .evaluate()
      .map((e) => (e.widget as Text).data ?? '')
      .where((t) => t.contains('solve') || t.contains('×') || t.contains('x'))
      .toList();
  final joined = promptTexts.join(' ');
  final match = RegExp(r'(\d+)\D+(\d+)').firstMatch(joined);
  expect(match, isNotNull, reason: 'parent gate prompt digits not found');
  final a = int.parse(match!.group(1)!);
  final b = int.parse(match.group(2)!);
  await tester.enterText(find.byType(TextField).first, '${a * b}');
  await tester.tap(find.text('Confirm'));
  await tester.pump(const Duration(milliseconds: 500));
}
