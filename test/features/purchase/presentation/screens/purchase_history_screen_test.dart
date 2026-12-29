import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/core/providers/connectivity_provider.dart';
import 'package:glufri/features/backup/domain/user_model.dart';
import 'package:glufri/features/backup/presentation/providers/user_provider.dart';
import 'package:glufri/features/budget/presentation/providers/budget_providers.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/monetization/presentation/widgets/ad_banner_widget.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';
import 'package:glufri/features/purchase/presentation/screens/purchase_history_screen.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

class MockUserNotifier extends StateNotifier<UserModel?>
    with Mock
    implements UserNotifier {
  MockUserNotifier() : super(null);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('it');
  });

  testWidgets(
    'PurchaseHistoryScreen shows list of purchases and hides ad for Pro users',
    (WidgetTester tester) async {
      final now = DateTime(2026, 3, 15, 10, 30);
      final mockPurchases = [
        PurchaseModel(
          id: '1',
          date: now,
          store: 'Supermercato Mock',
          total: 12.99,
          items: const [],
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            allPurchasesProvider.overrideWith(
              (ref) => Future.value(mockPurchases),
            ),
            purchaseListProvider.overrideWith(
              (ref) => Future.value(mockPurchases),
            ),
            isProUserProvider.overrideWithValue(true),
            currentMonthBudgetProvider.overrideWith(
              (ref) => Future.value(null),
            ),
            userProvider.overrideWith((ref) => MockUserNotifier()),
            hasConnectionProvider.overrideWithValue(true),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('it'),
            home: PurchaseHistoryScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('marzo'));
      await tester.pumpAndSettle();

      expect(find.text('Supermercato Mock'), findsOneWidget);
      expect(find.text('12.99 €'), findsWidgets);
      expect(find.byType(AdBannerWidget), findsNothing);
    },
  );
}
