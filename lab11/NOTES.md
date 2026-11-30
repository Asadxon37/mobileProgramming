# Lab 11 Notes — REST API Client with Cubit and Bloc

## Part 1 Inline Questions
- **Fields in `product.json`:**
  - Number: `price` (`9.99`), `rating` (`2.6`), or `stock` (`5`)
  - List of strings: `tags` (`["beauty", "mascara"]`)
  - Nested object: `dimensions` (`{"width": 23.17, "height": 14.43, "depth": 28.01}`)
  - List of objects: `reviews` (`[...]`)
- **`/products/0`:** Returns HTTP status `404` with body `{"message":"Product with id '0' not found"}`.

## Part 2 Inline Questions
- **`json['price'] as double` when server sends `10`:** Fails at **runtime** with a `TypeError` (`type 'int' is not a subtype of type 'double'`).
- **Saved fixture vs. live request:** Fixture tests are fast, deterministic, offline-safe, and unaffected by API outages or data changes.

## Part 4 Inline Questions
- **Leaving screen with `?delay=3000` without `isClosed`:** Calling `emit(...)` after the Cubit closes throws a `StateError: Cannot emit new events after calling close`.
- **`isA<...>()` vs value equality:** State classes do not override `==` / `hashCode` (or use `Equatable`), so `isA<ProductsLoaded>()` checks the runtime type. Overriding `==` and `hashCode` (or using `Equatable`) enables value comparison.

## Part 5 Inline Task (T15)
- With `delay: 3000`, submitting `"phone"` followed immediately by `"laptop"` cancels the in-flight `"phone"` handler via `restartable()`, so only `"laptop"` results appear.

## Checkpoint Questions
1. **Trace one product from HTTP response to screen:**
   - Raw JSON `String` (`http.Response.body`) -> decoded `Map<String, dynamic>` (`jsonDecode`) in `ProductApi._get` (`lib/data/product_api.dart`)
   - Typed `ProductPage` / `Product` / `Dimensions` / `Review` via `fromJson` (`lib/models/`)
   - `ProductsLoaded` state emitted by `ProductsCubit.load` (`lib/cubit/products_cubit.dart`)
   - Drawn by `ProductTile` inside `ProductsScreen` (`lib/screens/products_screen.dart`, `lib/widgets/product_tile.dart`)
2. **Errors `getProducts` can meet and user-facing state:**
   - Non-200 HTTP status, `TimeoutException`, `http.ClientException` (offline), and `FormatException` (bad JSON) all throw `ApiException` in `ProductApi`, which `ProductsCubit` catches and emits as `ProductsError(message)` (showing the error text + `Retry` button).
3. **Cubit vs. Bloc:**
   - **Cubit** (`ProductsCubit`, `DetailsCubit`) fits direct method triggers (`load()`, `loadMore()`) with linear state transitions.
   - **Bloc** (`SearchBloc`) fits event streams (`SearchSubmitted`, `SearchCleared`) that need event transformers like `restartable()`.
4. **`restartable()` vs. default transformer:**
   - `restartable()` cancels an in-flight `SearchSubmitted` when a newer one arrives, so stale responses never overwrite newer results. Without it, a slower earlier request could finish later and overwrite the newer results.
5. **Why widgets must never call `http.get` or read `Map` directly:**
   - Separation of concerns & offline testability without rendering UI widgets.
   - Type safety & lifecycle safety (avoiding runtime `Map` key/cast crashes and async calls outliving disposed widgets).