import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/data/people_api.dart';

void main() {
  const headers = {'content-type': 'application/json; charset=utf-8'};

  test('an error body with status 200 becomes an ApiException', () {
    final api = PeopleApi(client: MockClient((_) async => http.Response('{"error": "down"}', 200, headers: headers)));
    expect(api.getPeople(seed: 'x'), throwsA(isA<ApiException>()));
  });

  test('a non-200 status becomes an ApiException', () {
    final api = PeopleApi(client: MockClient((_) async => http.Response('oops', 503)));
    expect(api.getPeople(seed: 'x'), throwsA(isA<ApiException>()));
  });
}
