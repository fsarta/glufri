// lib/features/favorites/data/models/favorite_product_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';

part 'favorite_product_model.g.dart';

@HiveType(typeId: 3) // <-- Nuovo typeId, assicurati sia univoco!
class FavoriteProductModel extends HiveObject {
  @HiveField(0)
  late String id; // UUID univoco

  @HiveField(1)
  late String name;

  @HiveField(2)
  String? barcode;

  @HiveField(3)
  bool isGlutenFree;

  @HiveField(4)
  double? defaultPrice; // Prezzo di default opzionale

  /// Timestamp dell'ultima modifica, per il merge di sincronizzazione per-record.
  @HiveField(5)
  late DateTime updatedAt;

  FavoriteProductModel({
    required this.id,
    required this.name,
    this.barcode,
    this.isGlutenFree = false,
    this.defaultPrice,
    DateTime? updatedAt,
  }) {
    this.updatedAt = updatedAt ?? DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'barcode': barcode,
      'isGlutenFree': isGlutenFree,
      'defaultPrice': defaultPrice,
      'updatedAt': Timestamp.fromDate(updatedAt),
      'deleted': false,
    };
  }

  factory FavoriteProductModel.fromJson(Map<String, dynamic> json) {
    return FavoriteProductModel(
      id: json['id'],
      name: json['name'],
      barcode: json['barcode'],
      isGlutenFree: json['isGlutenFree'],
      defaultPrice: (json['defaultPrice'] as num?)?.toDouble(),
      updatedAt: (json['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
