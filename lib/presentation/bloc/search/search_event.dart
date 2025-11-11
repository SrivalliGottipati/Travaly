part of 'search_bloc.dart';

abstract class SearchEvent {}

class FetchSuggestions extends SearchEvent {
  final String visitorToken;
  final String query;
  FetchSuggestions(this.visitorToken, this.query);
}

class PerformSearch extends SearchEvent {
  final String visitorToken;
  final DateTime checkIn;
  final DateTime checkOut;
  final int adults;
  final int children;
  final int rooms;
  final String searchType;
  final List<String> searchQuery;
  final List<String> accommodation;

  PerformSearch({
    required this.visitorToken,
    required this.checkIn,
    required this.checkOut,
    required this.adults,
    required this.children,
    required this.rooms,
    required this.searchType,
    required this.searchQuery,
    required this.accommodation,
  });
}
