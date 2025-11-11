part of 'search_bloc.dart';

abstract class SearchState {}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SuggestionsLoaded extends SearchState {
  final List<SearchSuggestion> suggestions;
  SuggestionsLoaded(this.suggestions);
}

class SearchResultsLoaded extends SearchState {
  final List<Property> results;
  SearchResultsLoaded(this.results);
}

class SearchError extends SearchState {
  final String message;
  SearchError(this.message);
}
