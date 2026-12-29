// lib/features/shopping_list/data/models/shopping_list_item_model.dart

import 'package:hive/hive.dart';

part 'shopping_list_item_model.g.dart';

@HiveType(typeId: 4)
class ShoppingListItemModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  double quantity;

  @HiveField(3)
  bool isChecked;

  @HiveField(4)
  bool isGlutenFree;

  @HiveField(5)
  double? defaultPrice;

  @HiveField(6)
  String? barcode;

  ShoppingListItemModel({
    required this.id,
    required this.name,
    this.quantity = 1,
    this.isChecked = false,
    this.isGlutenFree = false,
    this.defaultPrice,
    this.barcode,
  });

  /// Converte l'oggetto in una mappa JSON per Firestore.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'isChecked': isChecked,
      'isGlutenFree': isGlutenFree,
      'defaultPrice': defaultPrice,
      'barcode': barcode,
    };
  }

  /// Crea un'istanza dell'oggetto da una mappa JSON di Firestore.
  factory ShoppingListItemModel.fromJson(Map<String, dynamic> json) {
    return ShoppingListItemModel(
      id: json['id'] as String,
      name: json['name'] as String,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1.0,
      isChecked: json['isChecked'] as bool? ?? false,
      isGlutenFree: json['isGlutenFree'] as bool? ?? false,
      defaultPrice: (json['defaultPrice'] as num?)?.toDouble(),
      barcode: json['barcode'] as String?,
    );
  }
}
