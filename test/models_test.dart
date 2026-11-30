import 'dart:convert';
import 'dart:io';
import 'package:api_catalog/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses product fixture including double price, tags, and 3 reviews', () {
    final raw = File('test/fixtures/product.json').readAsStringSync();
    final jsonMap = jsonDecode(raw) as Map<String, dynamic>;
    final product = Product.fromJson(jsonMap);

    expect(product.title, 'Essence Mascara Lash Princess');
    expect(product.price, isA<double>());
    expect(product.price, closeTo(9.99, 0.001));
    expect(product.tags, containsAll(['beauty', 'mascara']));
    expect(product.reviews.length, 3);
    expect(product.dimensions.width, closeTo(23.17, 0.001));
  });

  test('handles missing brand and missing tags without crashing', () {
    final map = <String, dynamic>{
      'id': 99,
      'title': 'Generic Item',
      'price': 10, // integer in JSON -> double in Dart
      'rating': 4,
      'thumbnail': 'https://example.com/thumb.png',
      'dimensions': {'width': 10, 'height': 5, 'depth': 2},
      'reviews': [],
    };

    final product = Product.fromJson(map);
    expect(product.brand, isNull);
    // Missing tags defaults to an empty list so UI/list operations remain null-safe.
    expect(product.tags, isEmpty);
    expect(product.price, 10.0);
  });
}
