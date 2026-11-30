
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/product_page.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ProductApi {
  ProductApi([http.Client? client])
      : _client = client ?? http.Client();

  final http.Client _client;

  static const String _host = 'dummyjson.com';
  static const Duration _timeout = Duration(seconds: 10);

  Future<ProductPage> getProducts({
    int limit = 20,
    int skip = 0,
    int? delay,
  }) async {
    final query = <String, String>{
      'limit': '$limit',
      'skip': '$skip',
      if (delay != null) 'delay': '$delay',
    };

    final uri = Uri.https(_host, '/products', query);
    return ProductPage.fromJson(await _get(uri));
  }

  Future<Product> getProduct(int id) async {
    final uri = Uri.https(_host, '/products/$id');
    return Product.fromJson(await _get(uri));
  }

  Future<ProductPage> search(String query, {int? delay}) async {
    final params = <String, String>{
      'q': query,
      if (delay != null) 'delay': '$delay',
    };

    final uri = Uri.https(_host, '/products/search', params);
    return ProductPage.fromJson(await _get(uri));
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'Could not load data (server status ${response.statusCode}). Please try again.',
        );
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw const ApiException(
          'Received unexpected response format from server.',
        );
      }

      return decoded;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'The request timed out. Please check your connection and retry.',
      );
    } on http.ClientException {
      throw const ApiException(
        'No internet connection. Please check your network and retry.',
      );
    } on FormatException {
      throw const ApiException(
        'Received invalid data from the server.',
      );
    } catch (_) {
      throw const ApiException(
        'Something went wrong while contacting the server.',
      );
    }
  }
}
