class OffProduct {
  final String barcode;
  final String? name;
  final String? brand;
  final String? imageUrl;
  final String? ingredients;
  final String? allergens;
  final String? nutriScore;
  final int? novaGroup;
  final bool isGlutenFree;
  final bool containsGluten;

  OffProduct({
    required this.barcode,
    this.name,
    this.brand,
    this.imageUrl,
    this.ingredients,
    this.allergens,
    this.nutriScore,
    this.novaGroup,
    this.isGlutenFree = false,
    this.containsGluten = false,
  });

  static String? _firstNonEmpty(List<dynamic> candidates) {
    for (final candidate in candidates) {
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }
    return null;
  }

  factory OffProduct.fromJson(Map<String, dynamic> json) {
    final productJson = json['product'];
    if (productJson == null || productJson is! Map<String, dynamic>) {
      throw const FormatException('Product data is missing');
    }

    final name = _firstNonEmpty([
      productJson['product_name_it'],
      productJson['product_name_en'],
      productJson['product_name'],
    ]);

    final labelsTags = (productJson['labels_tags'] as List? ?? const [])
        .map((e) => e.toString().toLowerCase())
        .toList();
    final allergensTags = (productJson['allergens_tags'] as List? ?? const [])
        .map((e) => e.toString().toLowerCase())
        .toList();

    final isGlutenFree = labelsTags.any(
      (t) =>
          t == 'en:gluten-free' ||
          t == 'it:senza-glutine' ||
          t.endsWith(':gluten-free'),
    );
    final containsGluten = allergensTags.any(
      (t) => t == 'en:gluten' || t.endsWith(':gluten'),
    );

    return OffProduct(
      barcode: json['code']?.toString() ?? '',
      name: name,
      brand: productJson['brands'] as String?,
      imageUrl: productJson['image_front_url'] as String?,
      ingredients: _firstNonEmpty([
        productJson['ingredients_text_it'],
        productJson['ingredients_text'],
      ]),
      allergens: _firstNonEmpty([productJson['allergens_from_ingredients']]),
      nutriScore: productJson['nutriscore_grade'] as String?,
      novaGroup: int.tryParse(productJson['nova_group']?.toString() ?? ''),
      isGlutenFree: isGlutenFree,
      containsGluten: containsGluten,
    );
  }
}
