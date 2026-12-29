import 'package:csv/csv.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:intl/intl.dart';

class ExportService {
  /// Converte un singolo acquisto in una stringa in formato CSV.
  String purchaseToCsv(PurchaseModel purchase) {
    final List<String> headers = [
      'Item Name',
      'Quantity',
      'Unit Price',
      'Subtotal',
      'Gluten-Free',
      'Barcode',
    ];

    final List<List<dynamic>> rows = purchase.items.map((item) {
      return [
        item.name,
        item.quantity,
        item.unitPrice,
        item.subtotal,
        item.isGlutenFree ? 'Yes' : 'No',
        item.barcode ?? '',
      ];
    }).toList();

    final summaryRows = [
      ['Store', purchase.store ?? 'N/A'],
      ['Date', DateFormat.yMd().format(purchase.date)],
      ['Gluten-Free Total', purchase.totalGlutenFree],
      ['Other Total', purchase.totalRegular],
      ['Total', purchase.total],
      <String>[],
      headers,
    ];

    final List<List<Object?>> allRows = [...summaryRows, ...rows];

    return const ListToCsvConverter(eol: '\n').convert(allRows);
  }
}
