part of 'home_bloc.dart';

abstract class HomeEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadPopularProperties extends HomeEvent {
  final String visitorToken;
  final String? city;
  LoadPopularProperties({required this.visitorToken, this.city});
}
