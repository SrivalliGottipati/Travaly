import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/property_model.dart';
import '../../../data/models/search_model.dart';
import '../../../data/repositories/search_repository.dart';

part 'search_event.dart';
part 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final SearchRepository repo;

  SearchBloc(this.repo) : super(SearchInitial()) {
    on<FetchSuggestions>(_onFetchSuggestions);
    on<PerformSearch>(_onPerformSearch);
  }

  Future<void> _onFetchSuggestions(FetchSuggestions event, Emitter<SearchState> emit) async {
    try {
      emit(SearchLoading());
      final suggestions = await repo.fetchSearchSuggestions(
        visitorToken: event.visitorToken,
        query: event.query,
      );
      emit(SuggestionsLoaded(suggestions));
    } catch (e) {
      emit(SearchError(e.toString()));
    }
  }

  Future<void> _onPerformSearch(PerformSearch event, Emitter<SearchState> emit) async {
    try {
      emit(SearchLoading());
      final results = await repo.fetchSearchResults(
        visitorToken: event.visitorToken,
        checkIn: event.checkIn,
        checkOut: event.checkOut,
        adults: event.adults,
        children: event.children,
        rooms: event.rooms,
        searchType: event.searchType,
        searchQuery: event.searchQuery,
        accommodation: event.accommodation,
      );
      emit(SearchResultsLoaded(results));
    } catch (e) {
      emit(SearchError(e.toString()));
    }
  }
}
