import 'package:people_book/models/person.dart';

Person makePerson(String uuid, String first, String last, {String nat = 'GB'}) => Person(
      uuid: uuid,
      firstName: first,
      lastName: last,
      email: '$first@example.com',
      phone: '123',
      city: 'Leeds',
      country: 'United Kingdom',
      postcode: 'LS1',
      nat: nat,
      age: 30,
      thumbnail: 'https://example.com/t.jpg',
      picture: 'https://example.com/l.jpg',
      birthday: DateTime.utc(1996, 1, 2),
      latitude: 53.8,
      longitude: -1.55,
    );
