import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'test_helpers.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  group('in memory', () {
    late FavouritesDb db;

    setUp(() async {
      db = await FavouritesDb.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    });
    tearDown(() => db.close());

    test('newest first, and adding the same person again keeps count at 2', () async {
      await db.add(makePerson('a', 'Amelia', 'Clarke'), savedAt: DateTime(2026, 1, 1));
      await db.add(makePerson('b', 'Lucas', 'Bernard'), savedAt: DateTime(2026, 1, 2));
      final all = await db.all();
      expect(all.map((p) => p.uuid), ['b', 'a']);
      await db.add(makePerson('a', 'Amelia', 'Clarke'), savedAt: DateTime(2026, 1, 3));
      expect(await db.count(), 2);
    });

    test('after remove, isFavourite is false', () async {
      await db.add(makePerson('a', 'Amelia', 'Clarke'));
      expect(await db.isFavourite('a'), isTrue);
      await db.remove('a');
      expect(await db.isFavourite('a'), isFalse);
    });

    test('search survives an apostrophe, and notes can be saved', () async {
      await db.add(makePerson('o', 'Sean', "O'Brien"));
      expect(await db.search("O'Brien"), hasLength(1));
      await db.updateNote('o', 'met at the lab');
      expect((await db.byUuid('o'))!.note, 'met at the lab');
    });
  });

  test('upgrade from version 1 keeps the rows and adds the note column', () async {
    final dir = await Directory.systemTemp.createTemp('people_book_test');
    addTearDown(() => dir.delete(recursive: true));
    final path = join(dir.path, 'v1.db');

    final old = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute('''
          CREATE TABLE favourites (
            uuid TEXT PRIMARY KEY, first_name TEXT NOT NULL, last_name TEXT NOT NULL,
            email TEXT NOT NULL, phone TEXT NOT NULL, city TEXT NOT NULL, country TEXT NOT NULL,
            postcode TEXT NOT NULL, nat TEXT NOT NULL, age INTEGER NOT NULL,
            thumbnail TEXT NOT NULL, picture TEXT NOT NULL, birthday TEXT NOT NULL,
            latitude REAL NOT NULL, longitude REAL NOT NULL, id_value TEXT,
            saved_at INTEGER NOT NULL
          )'''),
      ),
    );
    final row = {...makePerson('old', 'Old', 'Row').toMap(), 'saved_at': 1}..remove('note');
    await old.insert('favourites', row);
    await old.close();

    final db = await FavouritesDb.open(factory: databaseFactoryFfi, path: path);
    expect(await db.count(), 1);
    await db.updateNote('old', 'still here');
    expect((await db.byUuid('old'))!.note, 'still here');
    await db.close();
  });
}
