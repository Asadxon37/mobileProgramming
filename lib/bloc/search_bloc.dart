import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/product_api.dart';
import 'search_event.dart';
import 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._api) : super(const SearchIdle()) {
    on<SearchSubmitted>(_onSubmitted, transformer: restartable());
    on<SearchCleared>(_onCleared);
  }

  final ProductApi _api;

  Future<void> _onSubmitted(
    SearchSubmitted event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) {
      emit(const SearchIdle());
      return;
    }

    emit(const SearchLoading());
    try {
      final page = await _api.search(query, delay: event.delay);
      if (emit.isDone) return;
      if (page.products.isEmpty) {
        emit(SearchEmpty(query));
      } else {
        emit(SearchResults(page.products));
      }
    } on ApiException catch (e) {
      if (!emit.isDone) emit(SearchError(e.message));
    }
  }

  void _onCleared(SearchCleared event, Emitter<SearchState> emit) {
    emit(const SearchIdle());
  }
}
