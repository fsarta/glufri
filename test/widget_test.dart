import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/app.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/onboarding/presentation/screens/onboarding_screen.dart';

void main() {
  testWidgets('AuthWrapper shows OnboardingScreen when onboarding not seen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('it'),
          home: AuthWrapper(hasInitiallySeenOnboarding: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
  });
}
