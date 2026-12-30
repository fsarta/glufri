import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import 'package:glufri/features/purchase/data/models/purchase_item_model.dart';
import 'package:intl/intl.dart';

part 'purchase_model.g.dart';

@HiveType(typeId: 0)
class PurchaseModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late DateTime date;

  @HiveField(2)
  String? store;

  @HiveField(3)
  late double total;

  @HiveField(4)
  late List<PurchaseItemModel> items;

  @HiveField(5)
  String currency;

  @HiveField(6)
  String? receiptImagePath;

  String get smartTitle {
    if (items.isEmpty) {
      final formattedDate = DateFormat('dd/MM/yyyy HH:mm').format(date);
      return store ?? 'Acquisto del $formattedDate';
    }

    // Copia la lista prima di ordinare per non mutare lo stato interno.
    final sortedItems = List<PurchaseItemModel>.from(items)
      ..sort((a, b) => b.subtotal.compareTo(a.subtotal));
    final topProduct = sortedItems.first;

    final String baseTitle =
        store ?? 'Spesa del ${DateFormat('dd MMM').format(date)}';

    if (sortedItems.length == 1) {
      return '$baseTitle: ${topProduct.name}';
    }

    if (sortedItems.length <= 3) {
      final productNames = sortedItems.map((item) => item.name).join(', ');
      return '$baseTitle: $productNames';
    }

    final remainingCount = sortedItems.length - 1;
    return '$baseTitle: ${topProduct.name} e altri $remainingCount prodotti';
  }

  double get totalGlutenFree {
    return items
        .where((item) => item.isGlutenFree)
        .fold(0.0, (total, item) => total + item.subtotal);
  }

  double get totalRegular {
    return items
        .where((item) => !item.isGlutenFree)
        .fold(0.0, (total, item) => total + item.subtotal);
  }

  PurchaseModel({
    required this.id,
    required this.date,
    this.store,
    required this.total,
    required this.items,
    this.currency = 'EUR',
    this.receiptImagePath,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': Timestamp.fromDate(date),
      'store': store,
      'total': total,
      'items': items.map((item) => item.toJson()).toList(),
      'currency': currency,
      'receiptImagePath': receiptImagePath,
    };
  }

  factory PurchaseModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date'];
    final DateTime parsedDate = rawDate is Timestamp
        ? rawDate.toDate()
        : DateTime.parse(rawDate.toString());

    return PurchaseModel(
      id: json['id'] as String,
      date: parsedDate,
      store: json['store'] as String?,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      items: (json['items'] as List? ?? const [])
          .map(
            (itemJson) =>
                PurchaseItemModel.fromJson(itemJson as Map<String, dynamic>),
          )
          .toList(),
      currency: (json['currency'] as String?) ?? 'EUR',
      receiptImagePath: json['receiptImagePath'] as String?,
    );
  }
}
