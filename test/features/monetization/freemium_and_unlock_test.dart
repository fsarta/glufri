import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/monetization/domain/freemium_limits.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/monetization/presentation/providers/rewarded_ad_manager.dart';
import 'package:glufri/features/monetization/presentation/screens/upsell_screen.dart';

class _FakeMonetizationNotifier extends StateNotifier<MonetizationState>
    implements MonetizationNotifier {
  _FakeMonetizationNotifier()
    : super(
        const MonetizationState(
          isPro: false,
          isProStatusLoading: false,
        ),
      );

  @override
  Future<void> loadStoreProducts() async {}

  @override
  Future<void> purchasePlan(ProPlanType plan) async {}

  @override
  Future<void> purchasePro() async {}

  @override
  Future<void> restorePurchases() async {}
}

void main() {
  group('freemium_limits', () {
    test('canCreateMoreLists enforces 1 free list and unlimited Pro', () {
      expect(canCreateMoreLists(isPro: false, currentCount: 0), isTrue);
      expect(canCreateMoreLists(isPro: false, currentCount: 1), isFalse);
      expect(canCreateMoreLists(isPro: false, currentCount: 3), isFalse);
      expect(canCreateMoreLists(isPro: true, currentCount: 10), isTrue);
    });

    test('canAddMoreFavorites enforces 15 free favorites and unlimited Pro', () {
      expect(canAddMoreFavorites(isPro: false, currentCount: 0), isTrue);
      expect(canAddMoreFavorites(isPro: false, currentCount: 14), isTrue);
      expect(canAddMoreFavorites(isPro: false, currentCount: 15), isFalse);
      expect(canAddMoreFavorites(isPro: true, currentCount: 100), isTrue);
    });

    test('shouldShowInterstitial respects frequency 3 and 90s cooldown', () {
      final base = DateTime(2027, 1, 2, 12, 0, 0);
      expect(
        shouldShowInterstitial(saveCount: 1, lastShownAt: null, now: base),
        isFalse,
      );
      expect(
        shouldShowInterstitial(saveCount: 2, lastShownAt: null, now: base),
        isFalse,
      );
      expect(
        shouldShowInterstitial(saveCount: 3, lastShownAt: null, now: base),
        isTrue,
      );
      expect(
        shouldShowInterstitial(
          saveCount: 6,
          lastShownAt: base,
          now: base.add(const Duration(seconds: 45)),
        ),
        isFalse,
      );
      expect(
        shouldShowInterstitial(
          saveCount: 6,
          lastShownAt: base,
          now: base.add(const Duration(seconds: 95)),
        ),
        isTrue,
      );
    });
  });

  group('TemporaryUnlockState', () {
    test('checks expiry and remaining duration properly', () {
      final now = DateTime(2027, 1, 2, 12, 0);
      const empty = TemporaryUnlockState();
      expect(empty.isPriceHistoryActiveAt(now), isFalse);
      expect(empty.remainingPriceHistoryAt(now), isNull);

      final active = TemporaryUnlockState(
        priceHistoryUntil: now.add(const Duration(hours: 24)),
      );
      expect(active.isPriceHistoryActiveAt(now), isTrue);
      expect(
        active.remainingPriceHistoryAt(now),
        const Duration(hours: 24),
      );
      expect(
        active.isPriceHistoryActiveAt(now.add(const Duration(hours: 25))),
        isFalse,
      );
    });
  });

  testWidgets('UpsellScreen shows Yearly and Lifetime plans plus legal links', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          monetizationProvider.overrideWith(
            (ref) => _FakeMonetizationNotifier(),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('it'),
          home: UpsellScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Per sempre'), findsOneWidget);
    expect(find.text('Annuale'), findsOneWidget);
    expect(find.text('Più scelto'), findsOneWidget);
    expect(find.text('Informativa Privacy'), findsOneWidget);
    expect(find.text("Termini d'uso"), findsOneWidget);
    expect(find.text('Ripristina Acquisti'), findsOneWidget);
    expect(find.text('Continua · 14,99 €'), findsOneWidget);

    await tester.tap(find.text('Annuale'));
    await tester.pumpAndSettle();
    expect(find.text('Continua · 5,99 €/anno'), findsOneWidget);
  });
}
