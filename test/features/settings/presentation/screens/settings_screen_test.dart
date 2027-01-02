import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/core/providers/connectivity_provider.dart';
import 'package:glufri/features/backup/domain/user_model.dart';
import 'package:glufri/features/backup/presentation/providers/user_provider.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/settings/presentation/providers/settings_provider.dart';
import 'package:glufri/features/settings/presentation/screens/settings_screen.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';

class MockThemeModeNotifier extends StateNotifier<ThemeMode>
    with Mock
    implements ThemeModeNotifier {
  MockThemeModeNotifier(super.initialState);
}

class MockLocaleNotifier extends StateNotifier<Locale?>
    with Mock
    implements LocaleNotifier {
  MockLocaleNotifier(super.initialState);
}

class MockUserNotifier extends StateNotifier<UserModel?>
    with Mock
    implements UserNotifier {
  MockUserNotifier() : super(null);
}

void main() {
  setUpAll(() {
    registerFallbackValue(ThemeMode.system);
    registerFallbackValue(const Locale('en'));
  });

  late MockThemeModeNotifier mockThemeModeNotifier;
  late MockLocaleNotifier mockLocaleNotifier;

  final mockPackageInfo = PackageInfo(
    appName: 'Glufri',
    packageName: 'com.example.glufri',
    version: '1.0.0',
    buildNumber: '1',
  );

  Future<void> pumpSettingsScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themeModeProvider.overrideWith((ref) => mockThemeModeNotifier),
          localeProvider.overrideWith((ref) => mockLocaleNotifier),
          userProvider.overrideWith((ref) => MockUserNotifier()),
          isProUserProvider.overrideWithValue(false),
          hasConnectionProvider.overrideWithValue(true),
          appPackageInfoProvider.overrideWith(
            (ref) => Future.value(mockPackageInfo),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('it'),
          home: SettingsScreen(),
        ),
      ),
    );
  }

  group('SettingsScreen', () {
    testWidgets('displays initial values and Info/Privacy entries correctly', (
      tester,
    ) async {
      mockThemeModeNotifier = MockThemeModeNotifier(ThemeMode.dark);
      mockLocaleNotifier = MockLocaleNotifier(const Locale('it'));

      await pumpSettingsScreen(tester);
      await tester.pumpAndSettle();

      expect(find.text('Passa a Glufri Pro'), findsOneWidget);
      expect(find.text('Scuro'), findsOneWidget);
      expect(find.text('Italiano'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Versione 1.0.0 (1)'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Informativa Privacy'), findsOneWidget);
      expect(find.text('Preferenze privacy annunci'), findsOneWidget);
      expect(find.text('Aiuto e Supporto'), findsOneWidget);
      expect(find.text('Info su Glufri'), findsOneWidget);
      expect(find.text('Versione 1.0.0 (1)'), findsOneWidget);
    });

    testWidgets('calls setThemeMode on notifier when a new theme is selected', (
      tester,
    ) async {
      mockThemeModeNotifier = MockThemeModeNotifier(ThemeMode.system);
      mockLocaleNotifier = MockLocaleNotifier(const Locale('it'));

      when(
        () => mockThemeModeNotifier.setThemeMode(any()),
      ).thenAnswer((_) async {});

      await pumpSettingsScreen(tester);

      await tester.tap(find.text('Sistema'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Chiaro').last);
      await tester.pumpAndSettle();

      verify(
        () => mockThemeModeNotifier.setThemeMode(ThemeMode.light),
      ).called(1);
    });
  });
}
