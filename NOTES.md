# Lab 11 Notes — REST API Client with Cubit and Bloc

## Part 1 Inline Questions
- **Fields in `product.json`:**
  - Number: `price` (`9.99`) or `rating` (`2.6`) or `stock` (`5`)
  - List of strings: `tags` (`["beauty", "mascara"]`)
  - Nested object: `dimensions` (`{"width": 23.17, "height": 14.43, "depth": 28.01}`)
  - List of objects: `reviews` (`[...]`)
- **`/products/0`:** Returns HTTP status `404` with a JSON body containing `{"message":"Product with id '0' not found"}`.

## Part 2 Inline Questions
- **`json['price'] as double` when server sends `10`:** Fails at **runtime** with a `TypeError` (`type 'int' is not a subtype of type 'double' in type cast`). Dart cannot know at compile time what dynamic JSON values arrive over the network.
- **Testing `fromJson` with a saved fixture vs. live request:** Fixture tests are fast, deterministic, offline-safe, and immune to upstream API changes, rate limits, or transient outages.

## Part 4 Inline Questions
- **Leaving screen with `?delay=3000` without `isClosed`:** Calling `emit(...)` after a `Bloc`/`Cubit` is closed throws a `StateError: Cannot emit new events after calling close`.
- **`isA<...>()` vs value equality:** State classes here do not override `==` or `hashCode` (or use `Equatable`), so `isA<ProductsLoaded>()` checks runtime type rather than deep structural equality. Adding `==` and `hashCode` (or extending `Equatable`) enables value comparison.

## Part 5 Inline Task (T15)
- With `delay: 3000`, submitting `"phone"` followed immediately by `"laptop"` cancels the in-flight `"phone"` handler via `restartable()`, so only `"laptop"` results are emitted and displayed.

## Checkpoint Questions
1. **Trace one product from HTTP response to screen:**
   - Raw JSON string (`String` / `http.Response.body`) in `ProductApi._get` (`lib/data/product_api.dart`)
   - Decoded `Map<String, dynamic>` via `jsonDecode` in `ProductApi._get` (`lib/data/product_api.dart`)
   - Typed `Product` (and `Dimensions`, `Review`, `ProductPage`) via `Product.fromJson` (`lib/models/product.dart`, `lib/models/review.dart`, `lib/models/product_page.dart`)
   - Cubit state (`ProductsLoaded`) in `ProductsCubit.load` (`lib/cubit/products_cubit.dart`)
   - Widget rendering (`ProductTile`) inside `ProductsScreen` (`lib/screens/products_screen.dart`, `lib/widgets/product_tile.dart`)
2. **Errors `getProducts` can encounter and user-facing state:**
   - Non-200 status (e.g., 404/500), `TimeoutException`, `http.ClientException` (no network), and `FormatException` (invalid JSON) are all mapped to `ApiException` in `ProductApi`, then caught in `ProductsCubit` and emitted as `ProductsError(message)` which renders the error message and a `Retry` button.
3. **Cubit vs. Bloc:**
   - Use **Cubit** (`ProductsCubit`, `DetailsCubit`) when state transitions are triggered directly by straightforward method calls (`load()`, `loadMore()`) without special event stream concurrency rules.
   - Use **Bloc** (`SearchBloc`) when user inputs arrive as discrete events (`SearchSubmitted`, `SearchCleared`) that benefit from event transformers like `restartable()`.
4. **`restartable()` vs. default transformer:**
   - `restartable()` cancels any active execution of `SearchSubmitted` when a new `SearchSubmitted` arrives, preventing stale responses from overwriting newer queries. The default sequential/concurrent behavior without cancellation could let an earlier slow response overwrite newer search results or waste work.
5. **Why widgets must never call `http.get` or read `Map` directly:**
   - Separation of concerns & testability: widgets stay focused on UI and state rendering while networking/parsing logic can be unit-tested independently.
   - Type safety & lifecycle safety: raw `Map` keys can fail at runtime if typos or type mismatches occur, and widgets shouldn't manage async network lifecycles or raw HTTP responses.
