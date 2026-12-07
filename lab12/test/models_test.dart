import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('fixture gives three people with String postcode and double coordinates', () {
    final json = jsonDecode(File('test/fixtures/people.json').readAsStringSync()) as Map<String, dynamic>;
    final page = PeoplePage.fromJson(json);
    expect(page.people, hasLength(3));
    expect(page.seed, 'lab12');
    expect(page.page, 1);
    for (final p in page.people) {
      expect(p.postcode, isA<String>());
      expect(p.latitude, isA<double>());
      expect(p.longitude, isA<double>());
    }
    expect(page.people.last.idValue, isNull);
  });

  test('numeric postcode and null id.value do not crash', () {
    final person = Person.fromJson({
      'name': {'first': 'Ann', 'last': 'Lee'},
      'location': {
        'city': 'Austin',
        'country': 'United States',
        'postcode': 12345,
        'coordinates': {'latitude': '30.2672', 'longitude': -97.7431},
      },
      'email': 'ann@example.com',
      'login': {'uuid': 'u-1'},
      'dob': {'date': '1990-01-01T00:00:00.000Z', 'age': 36},
      'phone': '555',
      'id': {'name': 'SSN', 'value': null},
      'picture': {'large': 'l', 'medium': 'm', 'thumbnail': 't'},
      'nat': 'US',
    });
    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, 30.2672);
    expect(person.longitude, -97.7431);
  });
}
