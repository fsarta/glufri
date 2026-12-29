import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:glufri/features/purchase/domain/entities/off_product.dart';

abstract class ProductRemoteDataSource {
  Future<OffProduct?> getProductByBarcode(String barcode);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final http.Client client;
  final String baseUrl = 'https://world.openfoodfacts.org/api/v2/product/';

  ProductRemoteDataSourceImpl(this.client);

  @override
  Future<OffProduct?> getProductByBarcode(String barcode) async {
    final fields = [
      'product_name_it',
      'product_name_en',
      'product_name',
      'brands',
      'image_front_url',
      'ingredients_text_it',
      'ingredients_text',
      'allergens_from_ingredients',
      'nutriscore_grade',
      'nova_group',
      'labels_tags',
      'allergens_tags',
    ].join(',');

    final response = await client
        .get(
          Uri.parse('$baseUrl$barcode?fields=$fields'),
          headers: const {'User-Agent': 'Glufri/1.0 (https://glufri.app)'},
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == 1 && data['product'] != null) {
        return OffProduct.fromJson(data);
      }
    }
    return null;
  }
}
