# Lab 12 — People Book

## 1. Random User API

The Random User API (`randomuser.me`) generates random people. It is free, requires no API key and only supports GET requests. It doesn't save anything, so favourites must be stored locally.

**Important parameters:**

- `results` — number of people to return.
- `seed` — makes results repeatable.
- `page` — selects a page from the same dataset.
- `nat` — filters by nationality.
- `gender` — filters by gender.
- `inc` / `exc` — includes or excludes specific fields.

**Seed and pagination**

The same seed always produces the same dataset. Changing the page gives you another part of that dataset.

Without a seed, results are random, so pagination becomes unreliable. A seed is also useful for testing because results stay predictable.

The API doesn't provide a `total` field, meaning we don't know how many pages are available.

**JSON observations**

- JSON can contain deeply nested objects, such as `location.coordinates.latitude`.
- Coordinates may arrive as Strings, even though we need doubles. Use `double.parse()` or `double.tryParse()`.
- Postcodes can be either String or int, so `toString()` handles both.
- `login.uuid` is the unique identifier for each person.
- Some fields, such as `id.value`, can be null.

We should only parse the fields we actually need. There's no reason to store sensitive information such as passwords or password hashes.

## 2. Models and API Service

`Person` represents one person, while `PeoplePage` represents the complete API response, including the list of people, seed and page number.

**Useful conversion methods:**

- `fromJson()` — converts API JSON into a Person object.
- `toMap()` — converts a Person into a map suitable for SQLite.
- `fromMap()` — reconstructs a Person from a database row.

The API returns nested JSON, but we can flatten it into one Person object instead of creating separate classes for every nested object. This also makes storing people in SQLite easier.

`PeopleApi` handles HTTP requests, JSON decoding and API errors. Injecting an `http.Client` makes it possible to use a MockClient during testing.

Errors such as non-200 responses, timeouts, client exceptions and invalid JSON should be converted into a custom `ApiException`.

The `inc` parameter is useful because it lets us request only the fields we need, reducing unnecessary response data.

## 3. Cubit and State Management

`PeopleCubit` manages the people list. It communicates with `PeopleApi`, while the UI simply displays the current state.

There are three main states:

- `PeopleLoading` — data is being loaded.
- `PeopleError` — something went wrong.
- `PeopleLoaded` — contains the people, seed, current page and loading status.

**Retry vs Refresh**

These two actions are different:

- Retry keeps the same seed because we're simply repeating a failed request.
- Refresh generates a new seed because we want a completely new set of people.

**Load more**

To load another page, we reuse the current seed and increase the page number by one. The new people are appended to the existing list using the spread operator (`...`).

The `loadingMore` flag prevents multiple requests from starting at the same time.

**Details screen**

Unlike Lab 11, we don't need another API request for details. Random User already provides all the required information in the initial response, so we can simply pass the existing Person object to the details screen.

## 4. shared_preferences

`shared_preferences` is used to store small key-value settings locally. These values survive normal app restarts.

In this lab, it stores:
- Dark mode.
- Page size.
- Selected nationalities.
- Last used seed.

It supports `bool`, `int`, `double`, `String` and `List<String>`.

For example:

```dart
bool get darkMode =>
    _prefs.getBool('dark_mode') ?? false;
```

The `??` operator provides a default value when nothing has been saved yet.

Reads are synchronous after initialization, but writes are asynchronous, so use `await` when necessary.

**A few things worth remembering:**

- Preference keys should be constants. A typo won't cause a compiler error; it simply reads or writes a different key.
- `WidgetsFlutterBinding.ensureInitialized()` must be called before initializing preferences in `main()`.
- Uninstalling the app normally deletes its preferences.
- Login tokens shouldn't be stored in ordinary preferences because they require secure storage.
- Large collections of structured data belong in SQLite, not shared_preferences.

## 5. SQLite and Favourites

SQLite is a local database. Unlike shared_preferences, it is designed for structured data that needs searching, sorting, inserting, updating and deleting.

We use it to store favourite people so they remain available even without internet.

**Data conversion**

A Person needs two additional methods:

- `toMap()` converts the object into a database row.
- `fromMap()` converts a database row back into a Person.

SQLite supports `NULL`, `INTEGER`, `REAL`, `TEXT` and `BLOB`. It doesn't have dedicated Boolean or DateTime types.

For example, dates can be stored as text or timestamps, while Boolean values can be represented by 0 and 1.

**Primary key**

The person's UUID is used as the primary key. This ensures that the same person isn't stored as multiple separate favourites.

`ConflictAlgorithm.replace` replaces an existing record if the same UUID is inserted again.

**CRUD operations**

| Operation | Method |
|---|---|
| Create | `insert()` |
| Read | `query()` |
| Update | `update()` |
| Delete | `delete()` |

We can also use `rawQuery()` for custom SQL queries.

**SQL safety**

Always use `?` placeholders and `whereArgs` instead of inserting user input directly into SQL.

For example, searching for `O'Brien` using string interpolation can break the query because of the apostrophe. It can also introduce SQL injection vulnerabilities.

With `whereArgs`, the input is treated as data rather than SQL instructions.

**Useful SQL examples:**

```sql
SELECT COUNT(*) FROM favourites;

SELECT nat, COUNT(*)
FROM favourites
GROUP BY nat;

SELECT *
FROM favourites
ORDER BY saved_at DESC;
```

`GROUP BY` groups records by a particular column, while `DESC` sorts results from newest to oldest when used with a timestamp.

## 6. Database Migrations

Two important callbacks:

- `onCreate()` runs when the database is first created.
- `onUpgrade()` runs when an existing database is opened with a newer version.

An important thing to understand: changing the `CREATE TABLE` statement doesn't automatically change an existing database.

For example, if we add a `note` column, an old database won't have it. We need a migration:

```sql
ALTER TABLE favourites ADD COLUMN note TEXT;
```

We also increase the database version from 1 to 2.

There are two ways to fix a missing column:

1. Uninstall and reinstall the app, which creates a fresh database but deletes saved data.
2. Use `onUpgrade()` to modify the existing database while preserving its records.

The second approach is the proper solution for real applications.

## 7. Testing

We don't need a physical phone or real network connection for every test.

- **MockClient:** simulates HTTP responses.
- **SharedPreferences.setMockInitialValues({}):** creates an empty mock preferences store.
- **sqflite_common_ffi:** allows SQLite tests to run on a computer.
- **In-memory database:** provides a temporary database for tests.

This makes testing faster and prevents tests from depending on internet access or existing user data.

---

## Important Questions — Quick Revision

**1. Why does a seed matter?**

It makes API results repeatable. The same seed with different page numbers gives pages from the same dataset.

**2. What happens when coordinates are converted using `as double`?**

A runtime type error occurs because the JSON value is actually a String. Use `double.parse()`.

**3. Why ignore unused JSON fields?**

To keep the model simple, avoid unnecessary data handling and avoid processing sensitive fields.

**4. Why does Retry keep the seed while Refresh changes it?**

Retry repeats the same request. Refresh asks for a new dataset.

**5. Why doesn't Lab 12 need a second details request?**

The initial API response already contains all the information needed by the details screen.

**6. What belongs in shared_preferences?**

Small settings such as theme, page size, nationality filters and seed. Not large collections or sensitive credentials.

**7. What happens when a preference key is misspelled?**

No compiler error. The getter returns null and uses its default value.

**8. What happens when searching for O'Brien using SQL interpolation?**

The apostrophe can break the SQL query. `whereArgs` safely passes it as data.

**9. Why store the whole person instead of just UUID?**

The API cannot retrieve a person later using UUID. Storing the whole record allows offline access.

**10. Why use database migrations?**

To change an existing database structure without deleting saved user data.

**11. What does GROUP BY nat do?**

It groups favourites by nationality and counts how many belong to each nationality.

**12. Why use constants for preference keys?**

To avoid spelling inconsistencies between reading and writing preferences.

---

## Overall Data Flow

**Fetching people:**

HTTP response → JSON → Person → PeoplePage → PeopleCubit → UI

**Saving favourites:**

Person → `toMap()` → SQLite

**Loading favourites:**

SQLite → `fromMap()` → Person → FavouritesCubit → UI

Remember the difference:

- Network = fresh data.
- shared_preferences = small settings.
- SQLite = structured data that must persist offline.