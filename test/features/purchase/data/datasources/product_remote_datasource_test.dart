import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/features/purchase/data/datasources/product_remote_datasource.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  late MockHttpClient mockClient;
  late ProductRemoteDataSourceImpl dataSource;

  setUpAll(() {
    registerFallbackValue(Uri.parse('https://example.com'));
  });

  setUp(() {
    mockClient = MockHttpClient();
    dataSource = ProductRemoteDataSourceImpl(mockClient);
  });

  test('sends User-Agent header, handles empty name fallback and gluten tags',
      () async {
    final payload = {
      'status': 1,
      'code': '8001234567890',
      'product': {
        'product_name_it': '',
        'product_name_en': 'Gluten Free Pasta',
        'brands': 'Schar',
        'labels_tags': ['en:gluten-free'],
        'allergens_tags': ['en:soybeans'],
      },
    };

    when(
      () => mockClient.get(any(), headers: any(named: 'headers')),
    ).thenAnswer((_) async => http.Response(json.encode(payload), 200));

    final result = await dataSource.getProductByBarcode('8001234567890');

    expect(result, isNotNull);
    expect(result!.name, 'Gluten Free Pasta');
    expect(result.isGlutenFree, isTrue);
    expect(result.containsGluten, isFalse);

    final captured = verify(
      () => mockClient.get(captureAny(), headers: captureAny(named: 'headers')),
    ).captured;
    final headers = captured[1] as Map<String, String>;
    expect(headers['User-Agent'], isNotNull);
    expect(headers['User-Agent'], contains('Glufri'));
  });

  test('detects gluten warning from allergens_tags', () async {
    final payload = {
      'status': 1,
      'code': '1234567890123',
      'product': {
        'product_name_it': 'Biscotti classici',
        'labels_tags': [],
        'allergens_tags': ['en:gluten'],
      },
    };

    when(
      () => mockClient.get(any(), headers: any(named: 'headers')),
    ).thenAnswer((_) async => http.Response(json.encode(payload), 200));

    final result = await dataSource.getProductByBarcode('1234567890123');

    expect(result, isNotNull);
    expect(result!.name, 'Biscotti classici');
    expect(result.isGlutenFree, isFalse);
    expect(result.containsGluten, isTrue);
  });
}
