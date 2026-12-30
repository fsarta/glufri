import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/features/purchase/data/models/purchase_item_model.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/statistics/domain/statistics_calculator.dart';

PurchaseModel _makePurchase({
  required String id,
  required DateTime date,
  String? store,
  required List<PurchaseItemModel> items,
}) {
  final total = items.fold<double>(0.0, (s, i) => s + i.subtotal);
  return PurchaseModel(
    id: id,
    date: date,
    store: store,
    total: total,
    items: items,
  );
}

PurchaseItemModel _item(String name, double price, {bool gf = true}) {
  return PurchaseItemModel(
    id: '$name-$price',
    name: name,
    unitPrice: price,
    quantity: 1,
    isGlutenFree: gf,
  );
}

void main() {
  group('computeStatistics', () {
    test('returns continuous zero-filled series when purchases list is empty', () {
      final summary = computeStatistics(
        const [],
        monthsBack: 6,
        referenceDate: DateTime(2026, 12, 30),
      );

      expect(summary.monthlyPoints, hasLength(6));
      expect(summary.monthlyPoints.first.year, 2026);
      expect(summary.monthlyPoints.first.month, 7);
      expect(summary.monthlyPoints.last.year, 2026);
      expect(summary.monthlyPoints.last.month, 12);
      expect(summary.totalSpent, 0);
      expect(summary.purchaseCount, 0);
      expect(summary.averagePerPurchase, 0);
      expect(summary.averagePerMonth, 0);
      expect(summary.glutenFreePercent, 0);
      expect(summary.topStores, isEmpty);
    });

    test('aggregates 12 months, ignores older purchases, computes KPIs and topStores', () {
      final purchases = [
        // Out of 12-month window (should be ignored)
        _makePurchase(
          id: 'old',
          date: DateTime(2025, 12, 31, 23, 59),
          store: 'Vecchio Market',
          items: [_item('Pasta', 50, gf: true)],
        ),
        _makePurchase(
          id: 'p1',
          date: DateTime(2026, 10, 5),
          store: 'Esselunga',
          items: [
            _item('Pane SG', 10, gf: true),
            _item('Acqua', 5, gf: false),
          ],
        ),
        _makePurchase(
          id: 'p2',
          date: DateTime(2026, 10, 20),
          store: 'esselunga',
          items: [_item('Biscotti SG', 20, gf: true)],
        ),
        _makePurchase(
          id: 'p3',
          date: DateTime(2026, 12, 10),
          store: 'Coop',
          items: [_item('Farina SG', 15, gf: true)],
        ),
        _makePurchase(
          id: 'p4',
          date: DateTime(2026, 12, 12),
          store: '   ',
          items: [_item('Latte', 10, gf: false)],
        ),
      ];

      final summary = computeStatistics(
        purchases,
        monthsBack: 12,
        referenceDate: DateTime(2026, 12, 30),
      );

      expect(summary.monthlyPoints, hasLength(12));
      expect(summary.monthlyPoints.first.year, 2026);
      expect(summary.monthlyPoints.first.month, 1);
      expect(summary.monthlyPoints.last.month, 12);

      expect(summary.purchaseCount, 4);
      expect(summary.totalSpent, 60.0);
      expect(summary.totalGlutenFree, 45.0);
      expect(summary.totalOther, 15.0);
      expect(summary.glutenFreePercent, closeTo(75.0, 0.01));
      expect(summary.averagePerPurchase, closeTo(15.0, 0.01));
      expect(summary.averagePerMonth, closeTo(5.0, 0.01));

      final oct = summary.monthlyPoints.firstWhere((m) => m.month == 10);
      expect(oct.purchaseCount, 2);
      expect(oct.glutenFreeSpent, 30.0);
      expect(oct.otherSpent, 5.0);

      final nov = summary.monthlyPoints.firstWhere((m) => m.month == 11);
      expect(nov.totalSpent, 0.0);

      expect(summary.topStores, hasLength(3));
      expect(summary.topStores[0].storeName, 'Esselunga');
      expect(summary.topStores[0].purchaseCount, 2);
      expect(summary.topStores[0].totalSpent, 35.0);
      expect(summary.topStores[0].averageTicket, closeTo(17.5, 0.01));
      expect(summary.topStores[1].storeName, 'Coop');
      expect(summary.topStores[1].totalSpent, 15.0);
      expect(summary.topStores[2].storeName, isNull);
      expect(summary.topStores[2].totalSpent, 10.0);
    });
  });
}
