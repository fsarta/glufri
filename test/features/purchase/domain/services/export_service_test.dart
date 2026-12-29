import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/features/purchase/data/models/purchase_item_model.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/purchase/domain/services/export_service.dart';
import 'package:intl/intl.dart';

void main() {
  group('ExportService', () {
    final exportService = ExportService();

    test(
      'should correctly convert a purchase with gluten-free and regular items to a CSV string',
      () {
        final purchase = PurchaseModel(
          id: 'test-id-123',
          date: DateTime(2025, 9, 22, 10, 30),
          store: 'Supermercato Test',
          total: 14.25,
          currency: 'EUR',
          items: [
            PurchaseItemModel(
              id: 'item-1',
              name: 'Pasta Senza Glutine',
              quantity: 2,
              unitPrice: 3.5,
              isGlutenFree: true,
              barcode: '111',
            ),
            PurchaseItemModel(
              id: 'item-2',
              name: 'Biscotti Normali',
              quantity: 1.5,
              unitPrice: 2.0,
              isGlutenFree: false,
            ),
            PurchaseItemModel(
              id: 'item-3',
              name: 'Pane SG',
              quantity: 1,
              unitPrice: 4.25,
              isGlutenFree: true,
              barcode: '333',
            ),
          ],
        );

        final expectedCsvString =
            '''Store,Supermercato Test
Date,${DateFormat.yMd().format(purchase.date)}
Gluten-Free Total,11.25
Other Total,3.0
Total,14.25

Item Name,Quantity,Unit Price,Subtotal,Gluten-Free,Barcode
Pasta Senza Glutine,2.0,3.5,7.0,Yes,111
Biscotti Normali,1.5,2.0,3.0,No,
Pane SG,1.0,4.25,4.25,Yes,333''';

        final resultCsvString = exportService.purchaseToCsv(purchase);

        expect(resultCsvString, expectedCsvString);
      },
    );

    test('should handle a purchase with no items', () {
      final emptyPurchase = PurchaseModel(
        id: 'empty-id',
        date: DateTime(2025, 1, 1),
        store: 'Negozio Vuoto',
        total: 0.0,
        items: [],
      );

      final expectedCsvString =
          '''Store,Negozio Vuoto
Date,${DateFormat.yMd().format(emptyPurchase.date)}
Gluten-Free Total,0.0
Other Total,0.0
Total,0.0

Item Name,Quantity,Unit Price,Subtotal,Gluten-Free,Barcode''';

      final resultCsvString = exportService.purchaseToCsv(emptyPurchase);

      expect(resultCsvString, expectedCsvString);
    });
  });
}
