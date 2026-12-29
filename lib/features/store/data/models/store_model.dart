import 'package:hive/hive.dart';

part 'store_model.g.dart';

/// Modello per un supermercato / punto vendita salvato opzionalmente dall'utente.
@HiveType(typeId: 6)
class StoreModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  String? businessName;

  @HiveField(3)
  String? vatNumber;

  @HiveField(4)
  String? address;

  @HiveField(5)
  String? city;

  @HiveField(6)
  String? postalCode;

  @HiveField(7)
  String? province;

  @HiveField(8)
  String? country;

  @HiveField(9)
  String? phone;

  @HiveField(10)
  String? notes;

  @HiveField(11)
  double? latitude;

  @HiveField(12)
  double? longitude;

  StoreModel({
    required this.id,
    required this.name,
    this.businessName,
    this.vatNumber,
    this.address,
    this.city,
    this.postalCode,
    this.province,
    this.country,
    this.phone,
    this.notes,
    this.latitude,
    this.longitude,
  });

  /// Restituisce l'indirizzo formattato su una riga (vuoto se nessun campo presente).
  String get fullAddress {
    final cityLine = [
      postalCode?.trim(),
      city?.trim(),
    ].where((s) => s != null && s.isNotEmpty).join(' ');
    return [
      address?.trim(),
      cityLine,
      province?.trim(),
      country?.trim(),
    ].where((s) => s != null && s.isNotEmpty).join(', ');
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'businessName': businessName,
      'vatNumber': vatNumber,
      'address': address,
      'city': city,
      'postalCode': postalCode,
      'province': province,
      'country': country,
      'phone': phone,
      'notes': notes,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    return StoreModel(
      id: json['id'] as String,
      name: (json['name'] as String?) ?? '',
      businessName: json['businessName'] as String?,
      vatNumber: json['vatNumber'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String?,
      postalCode: json['postalCode'] as String?,
      province: json['province'] as String?,
      country: json['country'] as String?,
      phone: json['phone'] as String?,
      notes: json['notes'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }
}
