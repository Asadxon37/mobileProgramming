import 'dart:convert';
import 'dart:io';
import 'package:api_catalog/bloc/search_bloc.dart';
import 'package:api_catalog/bloc/search_event.dart';
import 'package:api_catalog/bloc/search_state.dart';
import 'package:api_catalog/data/product_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  blocTest<SearchBloc, SearchState>(
    'emits [SearchLoading, SearchResults] for non-empty query',
    build: () {
      final fixture = jsonDecode(
        File('test/fixtures/product.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final client = MockClient((_) async {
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
      return SearchBloc(ProductApi(client));
    },
    act: (bloc) => bloc.add(const SearchSubmitted('phone')),
    expect: () => [
      isA<SearchLoading>(),
      isA<SearchResults>(),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'emits only SearchIdle when query is empty',
    build: () {
      final client = MockClient((_) async {
        return http.Response('{"products":[],"total":0,"skip":0,"limit":20}', 200);
      });
      return SearchBloc(ProductApi(client));
    },
    act: (bloc) => bloc.add(const SearchSubmitted(' ')),
    expect: () => [
      isA<SearchIdle>(),
    ],
  );
}