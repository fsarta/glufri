import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/features/budget/domain/celiac_voucher_presets.dart';
import 'package:glufri/features/purchase/data/models/purchase_item_model.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/store/presentation/providers/store_providers.dart';

void main() {
  group('PurchaseModel receiptImagePath', () {
    test('toJson and fromJson round-trip receiptImagePath', () {
      final original = PurchaseModel(
        id: 'p-1',
        date: DateTime(2026, 12, 30, 10, 30),
        store: 'Conad',
        total: 12.5,
        items: [
          PurchaseItemModel(
            id: 'i-1',
            name: 'Pasta SG',
            unitPrice: 2.5,
            quantity: 5,
            isGlutenFree: true,
          ),
        ],
        receiptImagePath: '/data/receipts/abc.jpg',
      );

      final json = original.toJson();
      expect(json['receiptImagePath'], '/data/receipts/abc.jpg');

      final restored = PurchaseModel.fromJson(json);
      expect(restored.receiptImagePath, '/data/receipts/abc.jpg');
      expect(restored.store, 'Conad');
      expect(restored.total, 12.5);
    });

    test('fromJson handles missing receiptImagePath for backward compatibility', () {
      final legacyJson = {
        'id': 'p-legacy',
        'date': Timestamp.fromDate(DateTime(2026, 1, 1)),
        'store': 'Coop',
        'total': 9.0,
        'items': <Map<String, dynamic>>[],
        'currency': 'EUR',
      };

      final restored = PurchaseModel.fromJson(legacyJson);
      expect(restored.receiptImagePath, isNull);
      expect(restored.currency, 'EUR');
    });
  });

  group('computeStoreStatsMap', () {
    test('aggregates counts, totals, GF spent and last date case-insensitively', () {
      final p1 = PurchaseModel(
        id: '1',
        date: DateTime(2026, 10, 1),
        store: 'Esselunga',
        total: 20.0,
        items: [
          PurchaseItemModel(
            id: 'a',
            name: 'Pane',
            unitPrice: 12,
            quantity: 1,
            isGlutenFree: true,
          ),
          PurchaseItemModel(
            id: 'b',
            name: 'Acqua',
            unitPrice: 8,
            quantity: 1,
            isGlutenFree: false,
          ),
        ],
      );
      final p2 = PurchaseModel(
        id: '2',
        date: DateTime(2026, 11, 15),
        store: '  esselunga ',
        total: 30.0,
        items: [
          PurchaseItemModel(
            id: 'c',
            name: 'Biscotti',
            unitPrice: 30,
            quantity: 1,
            isGlutenFree: true,
          ),
        ],
      );
      final pUnnamed = PurchaseModel(
        id: '3',
        date: DateTime(2026, 12, 1),
        store: null,
        total: 10.0,
        items: const [],
      );

      final stats = computeStoreStatsMap([p1, p2, pUnnamed]);
      expect(stats.keys, ['esselunga']);
      final esselunga = stats['esselunga']!;
      expect(esselunga.purchaseCount, 2);
      expect(esselunga.totalSpent, 50.0);
      expect(esselunga.glutenFreeSpent, 42.0);
      expect(esselunga.lastPurchaseDate, DateTime(2026, 11, 15));
    });
  });

  group('kCeliacVoucherPresets', () {
    test('contains 10 unique official presets with positive amounts', () {
      expect(kCeliacVoucherPresets, hasLength(10));
      final ids = kCeliacVoucherPresets.map((p) => p.id).toSet();
      expect(ids, hasLength(10));
      for (final preset in kCeliacVoucherPresets) {
        expect(preset.monthlyAmount, greaterThan(0));
      }
      final adultMale = kCeliacVoucherPresets.firstWhere(
        (p) => p.id == 'age_18_59_m',
      );
      final adultFemale = kCeliacVoucherPresets.firstWhere(
        (p) => p.id == 'age_18_59_f',
      );
      expect(adultMale.monthlyAmount, 110);
      expect(adultFemale.monthlyAmount, 90);
    });
  });
}
