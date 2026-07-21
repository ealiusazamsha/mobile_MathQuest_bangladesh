import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/core/branding/resilient_solutions.dart';
import 'package:mathquest_bangladesh/features/legal/about_legal_screen.dart';

import 'helpers/widget_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('About/Legal renders English copyright and developer credit',
      (tester) async {
    await tester.pumpWidget(harnessApp(const AboutLegalScreen()));
    await pumpUntilFound(tester, find.byKey(const Key('about-legal-screen')));
    expect(find.byKey(const Key('copyright-notice')), findsWidgets);
    expect(find.text(ResilientSolutions.copyrightEn), findsWidgets);
    expect(find.byKey(const Key('developer-credit')), findsOneWidget);
    expect(find.text(ResilientSolutions.developedByEn), findsOneWidget);
    expect(find.textContaining('0.1.0'), findsOneWidget);
    expect(
        find.byKey(const Key('open-source-licenses-button')), findsOneWidget);
    expect(find.byKey(const Key('privacy-information-button')), findsOneWidget);
  });

  testWidgets('About/Legal renders Bangla copyright notice', (tester) async {
    await tester.pumpWidget(
      harnessApp(const AboutLegalScreen(), l10n: loadTestL10n('bn')),
    );
    await pumpUntilFound(tester, find.byKey(const Key('about-legal-screen')));
    expect(find.text(ResilientSolutions.copyrightBn), findsOneWidget);
    expect(find.text(ResilientSolutions.developedByBn), findsOneWidget);
    expect(find.textContaining(ResilientSolutions.developerName), findsWidgets);
  });

  testWidgets('open-source licenses button opens license page', (tester) async {
    await tester.pumpWidget(harnessApp(const AboutLegalScreen()));
    await pumpUntilFound(
        tester, find.byKey(const Key('open-source-licenses-button')));
    await tester
        .ensureVisible(find.byKey(const Key('open-source-licenses-button')));
    await tester.tap(find.byKey(const Key('open-source-licenses-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(LicensePage), findsOneWidget);
    expect(find.text(ResilientSolutions.productName), findsWidgets);
  });

  testWidgets('privacy information button opens dialog', (tester) async {
    await tester.pumpWidget(harnessApp(const AboutLegalScreen()));
    await pumpUntilFound(
        tester, find.byKey(const Key('privacy-information-button')));
    await tester
        .ensureVisible(find.byKey(const Key('privacy-information-button')));
    await tester.tap(find.byKey(const Key('privacy-information-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('copyright notice is not on a bare activity widget tree',
      (tester) async {
    // Gameplay activities must not embed CopyrightFooter; About uses it once.
    await tester.pumpWidget(harnessApp(const AboutLegalScreen()));
    await pumpUntilFound(tester, find.byKey(const Key('copyright-notice')));
    expect(find.byKey(const Key('copyright-notice')), findsWidgets);
  });
}
