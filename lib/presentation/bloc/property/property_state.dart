// part of 'property_bloc.dart';
//
// abstract class PropertyState extends Equatable {
//   const PropertyState();
//
//   @override
//   List<Object?> get props => [];
// }
//
// class PropertyInitial extends PropertyState {}
//
// class PropertyLoading extends PropertyState {}
//
// class PropertyLoaded extends PropertyState {
//   final List<Property> properties;
//   const PropertyLoaded(this.properties);
//
//   @override
//   List<Object?> get props => [properties];
// }
//
// class PropertyError extends PropertyState {
//   final String message;
//   const PropertyError(this.message);
//
//   @override
//   List<Object?> get props => [message];
// }


part of 'property_bloc.dart';

abstract class PropertyState extends Equatable {
  const PropertyState();

  @override
  List<Object?> get props => [];
}

class PropertyInitial extends PropertyState {}

class PropertyLoading extends PropertyState {}

class PropertyLoaded extends PropertyState {
  final List<Property> properties;
  const PropertyLoaded(this.properties);

  @override
  List<Object?> get props => [properties];
}

class PropertyError extends PropertyState {
  final String message;
  const PropertyError(this.message);

  @override
  List<Object?> get props => [message];
}
