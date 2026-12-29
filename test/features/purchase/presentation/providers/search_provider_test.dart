import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/features/purchase/data/models/purchase_item_model.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_filter_provider.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';

void main() {
  group('Search providers', () {
    final purchase1 = PurchaseModel(
      id: 'p1',
      date: DateTime.now(),
      store: 'Esselunga',
      total: 10,
      items: [
        PurchaseItemModel(
          id: 'i1',
          name: 'Biscotti al cioccolato',
          unitPrice: 2.5,
          quantity: 2,
          barcode: '111',
        ),
      ],
    );
    final purchase2 = PurchaseModel(
      id: 'p2',
      date: DateTime.now(),
      store: 'Coop',
      total: 12,
      items: [
        PurchaseItemModel(
          id: 'i2',
          name: 'Pasta SG',
          unitPrice: 3.0,
          quantity: 1,
          isGlutenFree: true,
        ),
        PurchaseItemModel(
          id: 'i3',
          name: 'Biscotti semplici',
          unitPrice: 2.0,
          quantity: 1,
          barcode: '222',
        ),
      ],
    );
    final purchase3 = PurchaseModel(
      id: 'p3',
      date: DateTime.now(),
      store: 'Esselunga Centro',
      total: 7,
      items: [
        PurchaseItemModel(
          id: 'i4',
          name: 'biscotti al cioccolato',
          unitPrice: 2.5,
          quantity: 1,
        ),
      ],
    );

    final allPurchases = [purchase1, purchase2, purchase3];

    test('groups matching product names case-insensitively', () async {
      final container = ProviderContainer(
        overrides: [
          purchaseListProvider.overrideWith(
            (ref) => Future.value(allPurchases),
          ),
          purchaseFilterProvider.overrideWith((ref) {
            final notifier = PurchaseFilterNotifier();
            notifier.setSearchQuery('Biscotti', immediate: true);
            return notifier;
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(purchaseListProvider.future);
      final result = container.read(searchedProductsSummaryProvider);

      expect(result.length, 2);
      final chocoSummary = result.firstWhere(
        (s) => s.productName.toLowerCase() == 'biscotti al cioccolato',
      );
      expect(chocoSummary.purchaseCount, 2);
      expect(chocoSummary.totalSpent, 7.5);
      expect(chocoSummary.totalQuantity, 3);

      final simpleSummary = result.firstWhere(
        (s) => s.productName == 'Biscotti semplici',
      );
      expect(simpleSummary.purchaseCount, 1);
      expect(simpleSummary.totalSpent, 2.0);
    });

    test('returns correct summary for a barcode search', () async {
      final container = ProviderContainer(
        overrides: [
          purchaseListProvider.overrideWith(
            (ref) => Future.value(allPurchases),
          ),
          purchaseFilterProvider.overrideWith((ref) {
            final notifier = PurchaseFilterNotifier();
            notifier.setSearchQuery('111', immediate: true);
            return notifier;
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(purchaseListProvider.future);
      final result = container.read(searchedProductsSummaryProvider);

      expect(result.length, 1);
      expect(result.first.productName, 'Biscotti al cioccolato');
      expect(result.first.purchaseCount, 1);
    });

    test('finds purchases matching store name', () async {
      final container = ProviderContainer(
        overrides: [
          purchaseListProvider.overrideWith(
            (ref) => Future.value(allPurchases),
          ),
          purchaseFilterProvider.overrideWith((ref) {
            final notifier = PurchaseFilterNotifier();
            notifier.setSearchQuery('esselunga', immediate: true);
            return notifier;
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(purchaseListProvider.future);
      final storeResults = container.read(searchedStorePurchasesProvider);

      expect(storeResults.length, 2);
      expect(storeResults.map((p) => p.id), containsAll(['p1', 'p3']));
    });

    test('debounces search query updates when immediate is false', () async {
      final notifier = PurchaseFilterNotifier();
      addTearDown(notifier.dispose);

      notifier.setSearchQuery('Pasta');
      expect(notifier.state.searchQuery, isEmpty);

      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(notifier.state.searchQuery, 'Pasta');
    });
  });
}
