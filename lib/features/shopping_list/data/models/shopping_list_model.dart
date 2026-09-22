// lib/features/shopping_list/data/models/shopping_list_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:glufri/features/shopping_list/data/models/shopping_list_item_model.dart';
import 'package:hive/hive.dart';

part 'shopping_list_model.g.dart';

@HiveType(typeId: 5)
class ShoppingListModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late DateTime dateCreated;

  @HiveField(3)
  late HiveList<ShoppingListItemModel> items;

  /// Timestamp dell'ultima modifica, per il merge di sincronizzazione per-record.
  /// Fallback alla data di creazione per i record esistenti.
  @HiveField(4)
  late DateTime updatedAt;

  ShoppingListModel({
    required this.id,
    required this.name,
    required this.dateCreated,
    required this.items,
    DateTime? updatedAt,
  }) {
    this.updatedAt = updatedAt ?? dateCreated;
  }

  Map<String, dynamic> toJson() {
    final itemsJson = items.map((item) => item.toJson()).toList();
    return {
      'id': id,
      'name': name,
      'dateCreated': Timestamp.fromDate(dateCreated),
      'items': itemsJson,
      'updatedAt': Timestamp.fromDate(updatedAt),
      'deleted': false,
    };
  }

  factory ShoppingListModel.fromJson(
    Map<String, dynamic> json, {
    required HiveList<ShoppingListItemModel> items,
  }) {
    return ShoppingListModel(
      id: json['id'],
      name: json['name'],
      dateCreated: (json['dateCreated'] as Timestamp).toDate(),
      items: items,
      updatedAt: (json['updatedAt'] as Timestamp?)?.toDate() ??
          (json['dateCreated'] as Timestamp).toDate(),
    );
  }
}
