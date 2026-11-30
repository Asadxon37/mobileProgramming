import 'dart:convert';
import 'dart:io';
import 'package:api_catalog/data/product_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('getProducts returns ProductPage from fixture JSON', () async {
    final fixture = jsonDecode(
      File('test/fixtures/product.json').readAsStringSync(),
    ) as Map<String, dynamic>;

    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'products': [fixture],
          'total': 1,
          'skip': 0,
          'limit': 20,
        }),
        200,
      );
    });

    final api = ProductApi(mockClient);
    final page = await api.getProducts();

    expect(page.products.length, 1);
    expect(page.products.first.title, 'Essence Mascara Lash Princess');
  });

  test('getProduct throws ApiException on 404 response', () async {
    final mockClient = MockClient((request) async {
      return http.Response('{"message":"Product not found"}', 404);
    });

    final api = ProductApi(mockClient);

    expect(
      () => api.getProduct(99999),
      throwsA(isA<ApiException>()),
    );
  });
}
