import 'package:fawateer/app.dart';
import 'package:fawateer/l10n/app_localizations.dart';
import 'package:fawateer/screens/consent_screen.dart';
import 'package:fawateer/screens/login_screen.dart';
import 'package:fawateer/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('The app starts in Arabic (right-to-left) and switches to English',
      (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const FawateerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(LoginScreen))),
        TextDirection.rtl);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Log in'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(LoginScreen))),
        TextDirection.ltr);
  });

  testWidgets('Consent: Continue stays disabled until the user accepts',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ConsentScreen(),
      ),
    );
    await tester.pumpAndSettle();

    FilledButton continueButton() =>
        tester.widget<FilledButton>(find.byType(FilledButton));

    expect(continueButton().onPressed, isNull); // disabled

    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    expect(continueButton().onPressed, isNotNull); // enabled
  });
}
