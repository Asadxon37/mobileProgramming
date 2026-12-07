import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/favourites_db.dart';
import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesError extends FavouritesState {
  const FavouritesError(this.message);
  final String message;
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded({
    required this.people,
    required this.uuids,
    required this.count,
    this.query = '',
  });

  /// The list on screen (filtered when [query] is not empty).
  final List<Person> people;

  /// uuids of ALL favourites, used by the star buttons.
  final Set<String> uuids;
  final int count;
  final String query;
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());
  final FavouritesDb _db;
  String _query = '';

  Future<void> load() async {
    try {
      final all = await _db.all();
      final shown = _query.isEmpty ? all : await _db.search(_query);
      final count = await _db.count();
      if (isClosed) return;
      emit(FavouritesLoaded(
        people: shown,
        uuids: all.map((p) => p.uuid).toSet(),
        count: count,
        query: _query,
      ));
    } on Exception {
      if (!isClosed) emit(const FavouritesError('Could not read your favourites.'));
    }
  }

  Future<void> search(String text) {
    _query = text.trim();
    return load();
  }

  Future<void> toggle(Person person) async {
    final current = state;
    final isFav = current is FavouritesLoaded && current.uuids.contains(person.uuid);
    if (isFav) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  Future<void> remove(String uuid) async {
    await _db.remove(uuid);
    await load();
  }

  Future<String?> noteFor(String uuid) async => (await _db.byUuid(uuid))?.note;

  Future<void> updateNote(String uuid, String note) async {
    await _db.updateNote(uuid, note);
    await load();
  }
}
