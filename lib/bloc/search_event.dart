sealed class SearchEvent {
  const SearchEvent();
}

final class SearchSubmitted extends SearchEvent {
  const SearchSubmitted(this.query, {this.delay});
  final String query;
  final int? delay;
}

final class SearchCleared extends SearchEvent {
  const SearchCleared();
}
