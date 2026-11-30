import 'dart:convert';
import 'dart:io';
import 'package:api_catalog/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses product fixture including double price, tags, and 3 reviews', () {
    final raw = File('test/fixtures/product.json').readAsStringSync();
    final jsonMap = jsonDecode(raw) as Map<String, dynamic>;
    final product = Product.fromJson(jsonMap);

    expect(product.title, isNotEmpty);
    expect(product.price, isA<double>());
    expect(product.tags.length, greaterThanOrEqualTo(2));
    expect(product.reviews.length, 3);
  });

  test('handles missing brand and missing tags without crashing', () {
    final map = <String, dynamic>{
      'id': 99,
      'title': 'Generic Item',
      'price': 10,
      'rating': 4,
      'thumbnail': 'https://example.com/thumb.png',
      'dimensions': {'width': 10, 'height': 5, 'depth': 2},
      'reviews': [],
    };

    final product = Product.fromJson(map);
    expect(product.brand, isNull);
    expect(product.tags, isEmpty);
    expect(product.price, 10.0);
  });
}