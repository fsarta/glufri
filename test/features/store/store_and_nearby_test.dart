import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/features/store/data/models/store_model.dart';
import 'package:glufri/features/store/domain/services/nearby_store_service.dart';

void main() {
  group('StoreModel', () {
    test('fullAddress formats complete, partial and empty addresses', () {
      final complete = StoreModel(
        id: '1',
        name: 'Conad',
        address: 'Via Roma 10',
        postalCode: '20121',
        city: 'Milano',
        province: 'MI',
        country: 'IT',
      );
      expect(complete.fullAddress, 'Via Roma 10, 20121 Milano, MI, IT');

      final partial = StoreModel(
        id: '2',
        name: 'Coop',
        city: 'Torino',
        province: ' ',
      );
      expect(partial.fullAddress, 'Torino');

      final empty = StoreModel(id: '3', name: 'Lidl');
      expect(empty.fullAddress, isEmpty);
    });

    test('toJson and fromJson round-trip including num coordinates', () {
      final original = StoreModel(
        id: 'store-1',
        name: 'Esselunga',
        businessName: 'Esselunga S.p.A.',
        vatNumber: 'IT01234567890',
        address: 'Viale Fulvio Testi 1',
        city: 'Milano',
        postalCode: '20162',
        province: 'MI',
        country: 'IT',
        phone: '+39 02 123456',
        notes: 'Reparto senza glutine in fondo',
        latitude: 45.5,
        longitude: 9.2,
      );

      final jsonMap = original.toJson();
      final restored = StoreModel.fromJson(jsonMap);

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.businessName, original.businessName);
      expect(restored.vatNumber, original.vatNumber);
      expect(restored.address, original.address);
      expect(restored.city, original.city);
      expect(restored.postalCode, original.postalCode);
      expect(restored.province, original.province);
      expect(restored.country, original.country);
      expect(restored.phone, original.phone);
      expect(restored.notes, original.notes);
      expect(restored.latitude, original.latitude);
      expect(restored.longitude, original.longitude);

      // Integer coordinates from JSON should deserialize to double cleanly.
      final fromInts = StoreModel.fromJson({
        'id': 'store-2',
        'name': 'Eurospin',
        'latitude': 45,
        'longitude': 9,
      });
      expect(fromInts.latitude, 45.0);
      expect(fromInts.longitude, 9.0);
    });
  });

  group('haversineDistanceMeters', () {
    test('returns 0 for identical coordinates', () {
      expect(haversineDistanceMeters(45.4642, 9.19, 45.4642, 9.19), 0);
    });

    test('returns approximately 111m for 0.001 degree latitude delta', () {
      final dist = haversineDistanceMeters(45.0, 9.0, 45.001, 9.0);
      expect(dist, closeTo(111.2, 1.0));
    });
  });

  group('NearbyStoreService.parseOverpassResponse', () {
    test('parses node and way center and skips nameless elements', () {
      final payload = jsonEncode({
        'elements': [
          {
            'type': 'node',
            'lat': 45.4645,
            'lon': 9.1900,
            'tags': {
              'name': 'Carrefour Express',
              'shop': 'supermarket',
              'addr:street': 'Via Torino',
              'addr:housenumber': '25',
              'addr:city': 'Milano',
              'addr:postcode': '20123',
              'addr:province': 'MI',
              'addr:country': 'IT',
            },
          },
          {
            'type': 'way',
            'center': {'lat': 45.4650, 'lon': 9.1905},
            'tags': {
              'name': 'NaturaSì',
              'shop': 'organic',
              'addr:state': 'Lombardia',
            },
          },
          {
            'type': 'node',
            'lat': 45.4642,
            'lon': 9.1900,
            'tags': {'shop': 'supermarket'},
          },
          {
            'type': 'way',
            'tags': {'name': 'Missing Coords'},
          },
        ],
      });

      final results = NearbyStoreService.parseOverpassResponse(
        payload,
        45.4642,
        9.1900,
      );

      expect(results, hasLength(2));
      expect(results[0].name, 'Carrefour Express');
      expect(results[0].address, 'Via Torino 25');
      expect(results[0].city, 'Milano');
      expect(results[0].postalCode, '20123');
      expect(results[0].province, 'MI');
      expect(results[0].country, 'IT');
      expect(results[0].distanceMeters, greaterThan(0));

      expect(results[1].name, 'NaturaSì');
      expect(results[1].province, 'Lombardia');
      expect(results[1].address, isNull);
    });

    test('returns empty list for non-map JSON or missing elements', () {
      expect(
        NearbyStoreService.parseOverpassResponse('[]', 45.0, 9.0),
        isEmpty,
      );
      expect(
        NearbyStoreService.parseOverpassResponse('{}', 45.0, 9.0),
        isEmpty,
      );
    });
  });

  group('NearbyStoreService.mergeAndSortSuggestions', () {
    test('prefers saved store over duplicate OSM, filters distant, sorts and limits', () {
      const userLat = 45.4642;
      const userLon = 9.1900;

      final savedNear = StoreModel(
        id: 'saved-1',
        name: 'Conad City',
        address: 'Via Salvata 1',
        latitude: 45.4644,
        longitude: 9.1900,
      );
      final savedFar = StoreModel(
        id: 'saved-far',
        name: 'Conad Lontano',
        latitude: 45.4800,
        longitude: 9.1900,
      );

      final osmSuggestions = [
        // Duplicate of savedNear (different casing) with closer fake distance — saved must win.
        const NearbyStoreSuggestion(
          name: 'conad city',
          address: 'Via OSM 99',
          latitude: 45.46425,
          longitude: 9.1900,
          distanceMeters: 5,
        ),
        const NearbyStoreSuggestion(
          name: 'Store A',
          latitude: 45.4643,
          longitude: 9.1900,
          distanceMeters: 11,
        ),
        const NearbyStoreSuggestion(
          name: 'Store B',
          latitude: 45.4650,
          longitude: 9.1900,
          distanceMeters: 89,
        ),
        const NearbyStoreSuggestion(
          name: 'Store C',
          latitude: 45.4655,
          longitude: 9.1900,
          distanceMeters: 145,
        ),
        const NearbyStoreSuggestion(
          name: 'Store D',
          latitude: 45.4660,
          longitude: 9.1900,
          distanceMeters: 200,
        ),
        const NearbyStoreSuggestion(
          name: 'Store E',
          latitude: 45.4665,
          longitude: 9.1900,
          distanceMeters: 255,
        ),
        const NearbyStoreSuggestion(
          name: 'Store Too Far',
          latitude: 45.4700,
          longitude: 9.1900,
          distanceMeters: 645,
        ),
      ];

      final merged = NearbyStoreService.mergeAndSortSuggestions(
        savedStores: [savedNear, savedFar],
        osmSuggestions: osmSuggestions,
        userLat: userLat,
        userLon: userLon,
        maxDistanceMeters: 350,
        limit: 5,
      );

      expect(merged, hasLength(5));
      expect(merged.any((s) => s.name == 'Conad Lontano'), isFalse);
      expect(merged.any((s) => s.name == 'Store Too Far'), isFalse);

      final conad = merged.firstWhere((s) => s.name == 'Conad City');
      expect(conad.isSaved, isTrue);
      expect(conad.address, 'Via Salvata 1');

      // Sorted ascending by distanceMeters.
      for (var i = 1; i < merged.length; i++) {
        expect(
          merged[i].distanceMeters,
          greaterThanOrEqualTo(merged[i - 1].distanceMeters),
        );
      }
      expect(merged.first.name, 'Store A');
      expect(merged[1].name, 'Conad City');
    });
  });
}
