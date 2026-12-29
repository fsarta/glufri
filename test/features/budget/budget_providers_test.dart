import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/features/budget/data/models/budget_model.dart';
import 'package:glufri/features/budget/presentation/providers/budget_providers.dart';
import 'package:glufri/features/purchase/data/models/purchase_item_model.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/purchase/presentation/providers/cart_provider.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';

void main() {
  group('computeBudgetStatus', () {
    test('returns none when limit is null or non-positive', () {
      expect(computeBudgetStatus(50, null), BudgetStatus.none);
      expect(computeBudgetStatus(50, 0), BudgetStatus.none);
      expect(computeBudgetStatus(50, -10), BudgetStatus.none);
    });

    test('returns ok below 80%, warning at/above 80%, exceeded above 100%', () {
      expect(computeBudgetStatus(79.9, 100), BudgetStatus.ok);
      expect(computeBudgetStatus(80, 100), BudgetStatus.warning);
      expect(computeBudgetStatus(100, 100), BudgetStatus.warning);
      expect(computeBudgetStatus(100.01, 100), BudgetStatus.exceeded);
    });
  });

  group('spendingForMonthProvider', () {
    final purchases = [
      PurchaseModel(
        id: 'p1',
        date: DateTime(2026, 4, 5),
        store: 'Coop',
        total: 30,
        items: [
          PurchaseItemModel(
            id: 'i1',
            name: 'Pasta SG',
            quantity: 2,
            unitPrice: 5,
            isGlutenFree: true,
          ),
          PurchaseItemModel(
            id: 'i2',
            name: 'Acqua',
            quantity: 1,
            unitPrice: 20,
            isGlutenFree: false,
          ),
        ],
      ),
      PurchaseModel(
        id: 'p2',
        date: DateTime(2026, 4, 15),
        store: 'Esselunga',
        total: 15,
        items: [
          PurchaseItemModel(
            id: 'i3',
            name: 'Pane SG',
            quantity: 1,
            unitPrice: 15,
            isGlutenFree: true,
          ),
        ],
      ),
      PurchaseModel(
        id: 'p3',
        date: DateTime(2026, 3, 20),
        store: 'Conad',
        total: 50,
        items: const [],
      ),
    ];

    test('calculates monthly totals, count, and excludes given purchase', () async {
      final container = ProviderContainer(
        overrides: [
          allPurchasesProvider.overrideWith((ref) => Future.value(purchases)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allPurchasesProvider.future);

      final april = container.read(
        spendingForMonthProvider(
          const MonthlySpendingKey(year: 2026, month: 4),
        ),
      );
      expect(april.spentGlutenFree, 25);
      expect(april.spentTotal, 45);
      expect(april.purchaseCount, 2);

      final aprilExcludingP1 = container.read(
        spendingForMonthProvider(
          const MonthlySpendingKey(
            year: 2026,
            month: 4,
            purchaseIdToExclude: 'p1',
          ),
        ),
      );
      expect(aprilExcludingP1.spentGlutenFree, 15);
      expect(aprilExcludingP1.spentTotal, 15);
      expect(aprilExcludingP1.purchaseCount, 1);
    });
  });

  group('budgetResidueProvider', () {
    test('uses cart date month and detects exceeded budget', () async {
      final cartMonth = DateTime(2026, 5);
      final existingPurchases = [
        PurchaseModel(
          id: 'may1',
          date: DateTime(2026, 5, 2),
          store: 'Coop',
          total: 80,
          items: [
            PurchaseItemModel(
              id: 'im1',
              name: 'Farina SG',
              quantity: 1,
              unitPrice: 40,
              isGlutenFree: true,
            ),
            PurchaseItemModel(
              id: 'im2',
              name: 'Frutta',
              quantity: 1,
              unitPrice: 40,
              isGlutenFree: false,
            ),
          ],
        ),
      ];
      final mayBudget = BudgetModel(
        id: '2026-5',
        year: 2026,
        month: 5,
        glutenFreeBudget: 50,
        totalBudget: 100,
      );

      final container = ProviderContainer(
        overrides: [
          allPurchasesProvider.overrideWith(
            (ref) => Future.value(existingPurchases),
          ),
          budgetForMonthProvider(cartMonth).overrideWith(
            (ref) => Future.value(mayBudget),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Popola il carrello con un acquisto di maggio che sfora il budget SG e totale.
      final cartNotifier = container.read(cartProvider.notifier);
      cartNotifier.setDate(DateTime(2026, 5, 10));
      cartNotifier.addItem(
        PurchaseItemModel(
          id: 'cart1',
          name: 'Biscotti SG',
          quantity: 1,
          unitPrice: 25,
          isGlutenFree: true,
        ),
      );

      await container.read(allPurchasesProvider.future);
      await container.read(budgetForMonthProvider(cartMonth).future);

      final residue = container.read(budgetResidueProvider);
      expect(residue.hasAnyBudget, isTrue);
      expect(residue.projectedGlutenFree, 65);
      expect(residue.projectedTotal, 105);
      expect(residue.residueGlutenFree, -15);
      expect(residue.residueTotal, -5);
      expect(residue.statusGlutenFree, BudgetStatus.exceeded);
      expect(residue.statusTotal, BudgetStatus.exceeded);
      expect(residue.overallStatus, BudgetStatus.exceeded);
      expect(residue.maxExceededAmount, 15);
    });
  });
}
