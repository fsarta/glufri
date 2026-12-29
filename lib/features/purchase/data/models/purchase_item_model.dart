import 'package:glufri/features/purchase/domain/entities/unit_of_measure.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

part 'purchase_item_model.g.dart';

@HiveType(typeId: 1)
class PurchaseItemModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late double unitPrice;

  @HiveField(3)
  late double quantity;

  @HiveField(4)
  String? barcode;

  @HiveField(5)
  String? imagePath;

  @HiveField(6)
  late bool isGlutenFree;

  @HiveField(7)
  double? unitValue;

  @HiveField(8)
  String? unitOfMeasure;

  PurchaseItemModel({
    required this.id,
    required this.name,
    required this.unitPrice,
    required this.quantity,
    this.barcode,
    this.imagePath,
    this.isGlutenFree = false,
    this.unitValue,
    this.unitOfMeasure,
  });

  double get subtotal => unitPrice * quantity;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'unitPrice': unitPrice,
      'quantity': quantity,
      'barcode': barcode,
      'imagePath': imagePath,
      'isGlutenFree': isGlutenFree,
      'unitValue': unitValue,
      'unitOfMeasure': unitOfMeasure,
    };
  }

  factory PurchaseItemModel.fromJson(Map<String, dynamic> json) {
    return PurchaseItemModel(
      id: json['id'] as String,
      name: json['name'] as String,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1.0,
      barcode: json['barcode'] as String?,
      imagePath: json['imagePath'] as String?,
      isGlutenFree: (json['isGlutenFree'] as bool?) ?? false,
      unitValue: (json['unitValue'] as num?)?.toDouble(),
      unitOfMeasure: json['unitOfMeasure'] as String?,
    );
  }

  /// Calcola il prezzo per unità standard (Kg, Litro o pezzo).
  double? get pricePerStandardUnit {
    if (unitValue == null || unitValue! <= 0 || unitOfMeasure == null) {
      return null;
    }

    try {
      final unitEnum = UnitOfMeasure.values.firstWhere(
        (e) => e.name == unitOfMeasure,
      );
      switch (unitEnum) {
        case UnitOfMeasure.grams:
          return unitPrice / (unitValue! / 1000);
        case UnitOfMeasure.kilograms:
          return unitPrice / unitValue!;
        case UnitOfMeasure.milliliters:
          return unitPrice / (unitValue! / 1000);
        case UnitOfMeasure.liters:
          return unitPrice / unitValue!;
        case UnitOfMeasure.pieces:
          return unitPrice / unitValue!;
      }
    } catch (_) {
      return null;
    }
  }

  /// Restituisce una stringa formattata per il prezzo per unità, es. "12,50 €/Kg".
  String get pricePerStandardUnitDisplayString {
    final price = pricePerStandardUnit;
    if (price == null || unitOfMeasure == null) return '';

    final formattedPrice = NumberFormat.currency(
      locale: Intl.getCurrentLocale(),
      symbol: '€',
    ).format(price);

    final unitEnum = UnitOfMeasure.values.firstWhere(
      (e) => e.name == unitOfMeasure,
    );
    final unitSuffix = switch (unitEnum) {
      UnitOfMeasure.grams || UnitOfMeasure.kilograms => '/Kg',
      UnitOfMeasure.milliliters || UnitOfMeasure.liters => '/L',
      UnitOfMeasure.pieces => '/pz',
    };

    return '$formattedPrice$unitSuffix';
  }
}
