import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:glufri/features/store/data/models/store_model.dart';
import 'package:http/http.dart' as http;

/// Suggerimento di un punto vendita vicino ottenuto da GPS (salvato localmente o OpenStreetMap).
class NearbyStoreSuggestion {
  final String name;
  final String? address;
  final String? city;
  final String? postalCode;
  final String? province;
  final String? country;
  final double latitude;
  final double longitude;
  final double distanceMeters;
  final StoreModel? savedStore;

  const NearbyStoreSuggestion({
    required this.name,
    this.address,
    this.city,
    this.postalCode,
    this.province,
    this.country,
    required this.latitude,
    required this.longitude,
    required this.distanceMeters,
    this.savedStore,
  });

  bool get isSaved => savedStore != null;
}

enum GpsLookupStatus {
  success,
  unsupportedPlatform,
  serviceDisabled,
  permissionDenied,
  error,
}

class GpsLookupResult {
  final List<NearbyStoreSuggestion> suggestions;
  final double? latitude;
  final double? longitude;
  final GpsLookupStatus status;

  const GpsLookupResult({
    this.suggestions = const [],
    this.latitude,
    this.longitude,
    required this.status,
  });
}

/// Calcola la distanza in metri tra due coordinate (formula di Haversine).
double haversineDistanceMeters(
  double lat1,
  double lon1,
  double lat2,
  double lon2,
) {
  const double earthRadius = 6371000.0;
  final dLat = _degToRad(lat2 - lat1);
  final dLon = _degToRad(lon2 - lon1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_degToRad(lat1)) *
          math.cos(_degToRad(lat2)) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadius * c;
}

double _degToRad(double degrees) => degrees * (math.pi / 180.0);

/// Servizio che suggerisce supermercati vicini usando prima i punti vendita salvati
/// localmente (offline) e poi, se online, OpenStreetMap Overpass API.
class NearbyStoreService {
  final http.Client _client;

  NearbyStoreService({http.Client? client}) : _client = client ?? http.Client();

  bool get isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Parsing puro della risposta JSON Overpass (testabile senza plugin nativi).
  static List<NearbyStoreSuggestion> parseOverpassResponse(
    String body,
    double userLat,
    double userLon,
  ) {
    final decoded = json.decode(body);
    if (decoded is! Map<String, dynamic>) return const [];
    final elements = decoded['elements'];
    if (elements is! List) return const [];

    final results = <NearbyStoreSuggestion>[];
    for (final raw in elements) {
      if (raw is! Map<String, dynamic>) continue;
      final tags = raw['tags'];
      if (tags is! Map<String, dynamic>) continue;
      final name = (tags['name'] as String?)?.trim();
      if (name == null || name.isEmpty) continue;

      double? lat = (raw['lat'] as num?)?.toDouble();
      double? lon = (raw['lon'] as num?)?.toDouble();
      final center = raw['center'];
      if ((lat == null || lon == null) && center is Map<String, dynamic>) {
        lat = (center['lat'] as num?)?.toDouble();
        lon = (center['lon'] as num?)?.toDouble();
      }
      if (lat == null || lon == null) continue;

      final street = (tags['addr:street'] as String?)?.trim();
      final houseNumber = (tags['addr:housenumber'] as String?)?.trim();
      final address = [
        street,
        houseNumber,
      ].where((s) => s != null && s.isNotEmpty).join(' ');

      results.add(
        NearbyStoreSuggestion(
          name: name,
          address: address.isEmpty ? null : address,
          city: (tags['addr:city'] as String?)?.trim(),
          postalCode: (tags['addr:postcode'] as String?)?.trim(),
          province:
              (tags['addr:province'] as String?)?.trim() ??
              (tags['addr:state'] as String?)?.trim(),
          country: (tags['addr:country'] as String?)?.trim(),
          latitude: lat,
          longitude: lon,
          distanceMeters: haversineDistanceMeters(userLat, userLon, lat, lon),
        ),
      );
    }

    return results;
  }

  /// Unisce negozi salvati vicini e risultati OSM, deduplicando per nome e ordinando per distanza.
  static List<NearbyStoreSuggestion> mergeAndSortSuggestions({
    required List<StoreModel> savedStores,
    required List<NearbyStoreSuggestion> osmSuggestions,
    required double userLat,
    required double userLon,
    double maxDistanceMeters = 350,
    int limit = 5,
  }) {
    final byNormalizedName = <String, NearbyStoreSuggestion>{};

    // 1. Prima i supermercati salvati con coordinate vicine (priorità locale/offline).
    for (final store in savedStores) {
      if (store.latitude == null || store.longitude == null) continue;
      final dist = haversineDistanceMeters(
        userLat,
        userLon,
        store.latitude!,
        store.longitude!,
      );
      if (dist > maxDistanceMeters) continue;
      final key = store.name.trim().toLowerCase();
      final existing = byNormalizedName[key];
      if (existing == null || dist < existing.distanceMeters) {
        byNormalizedName[key] = NearbyStoreSuggestion(
          name: store.name,
          address: store.address,
          city: store.city,
          postalCode: store.postalCode,
          province: store.province,
          country: store.country,
          latitude: store.latitude!,
          longitude: store.longitude!,
          distanceMeters: dist,
          savedStore: store,
        );
      }
    }

    // 2. Poi i suggerimenti OpenStreetMap (evita duplicati se già salvato).
    for (final osm in osmSuggestions) {
      if (osm.distanceMeters > maxDistanceMeters) continue;
      final key = osm.name.trim().toLowerCase();
      if (!byNormalizedName.containsKey(key)) {
        byNormalizedName[key] = osm;
      }
    }

    final sorted = byNormalizedName.values.toList()
      ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return sorted.take(limit).toList();
  }

  /// Ottiene la posizione GPS corrente se consentita.
  Future<({double? latitude, double? longitude, GpsLookupStatus status})>
  getCurrentCoordinates({bool requestPermissionIfNeeded = true}) async {
    if (!isSupportedPlatform) {
      return (
        latitude: null,
        longitude: null,
        status: GpsLookupStatus.unsupportedPlatform,
      );
    }

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return (
          latitude: null,
          longitude: null,
          status: GpsLookupStatus.serviceDisabled,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        if (!requestPermissionIfNeeded) {
          return (
            latitude: null,
            longitude: null,
            status: GpsLookupStatus.permissionDenied,
          );
        }
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return (
          latitude: null,
          longitude: null,
          status: GpsLookupStatus.permissionDenied,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      ).timeout(const Duration(seconds: 6));

      return (
        latitude: position.latitude,
        longitude: position.longitude,
        status: GpsLookupStatus.success,
      );
    } catch (e) {
      debugPrint('[GPS] Errore lettura posizione: $e');
      return (
        latitude: null,
        longitude: null,
        status: GpsLookupStatus.error,
      );
    }
  }

  /// Cerca supermercati vicini (locali salvati + OSM Overpass se online).
  Future<GpsLookupResult> findNearbyStores({
    required List<StoreModel> savedStores,
    required bool requestPermissionIfNeeded,
    required bool hasInternet,
  }) async {
    final pos = await getCurrentCoordinates(
      requestPermissionIfNeeded: requestPermissionIfNeeded,
    );
    if (pos.status != GpsLookupStatus.success ||
        pos.latitude == null ||
        pos.longitude == null) {
      return GpsLookupResult(status: pos.status);
    }

    final userLat = pos.latitude!;
    final userLon = pos.longitude!;
    var osmSuggestions = const <NearbyStoreSuggestion>[];

    if (hasInternet) {
      try {
        final query =
            '[out:json][timeout:5];('
            'node["shop"~"supermarket|convenience|grocery|health_food|organic|bakery|farm"](around:300,$userLat,$userLon);'
            'way["shop"~"supermarket|convenience|grocery|health_food|organic|bakery|farm"](around:300,$userLat,$userLon);'
            ');out center 15;';

        final response = await _client
            .post(
              Uri.parse('https://overpass-api.de/api/interpreter'),
              headers: const {
                'User-Agent': 'Glufri/1.0 (https://glufri.app)',
                'Content-Type': 'application/x-www-form-urlencoded',
              },
              body: {'data': query},
            )
            .timeout(const Duration(seconds: 6));

        if (response.statusCode == 200) {
          osmSuggestions = parseOverpassResponse(
            response.body,
            userLat,
            userLon,
          );
        }
      } catch (e) {
        debugPrint('[Overpass] Errore ricerca supermercati vicini: $e');
      }
    }

    final merged = mergeAndSortSuggestions(
      savedStores: savedStores,
      osmSuggestions: osmSuggestions,
      userLat: userLat,
      userLon: userLon,
    );

    return GpsLookupResult(
      suggestions: merged,
      latitude: userLat,
      longitude: userLon,
      status: GpsLookupStatus.success,
    );
  }
}

final nearbyStoreServiceProvider = Provider<NearbyStoreService>((ref) {
  return NearbyStoreService();
});
