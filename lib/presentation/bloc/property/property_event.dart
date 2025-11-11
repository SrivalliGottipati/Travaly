// part of 'property_bloc.dart';
//
// abstract class PropertyEvent extends Equatable {
//   const PropertyEvent();
//
//   @override
//   List<Object?> get props => [];
// }
//
// class LoadPopularProperties extends PropertyEvent {
//   final String visitorToken;
//   const LoadPopularProperties(this.visitorToken);
//
//   @override
//   List<Object?> get props => [visitorToken];
// }

part of 'property_bloc.dart';

abstract class PropertyEvent extends Equatable {
  const PropertyEvent();

  @override
  List<Object?> get props => [];
}

/// 🔹 Default event for home loading
class LoadPopularProperties extends PropertyEvent {
  final String visitorToken;
  const LoadPopularProperties(this.visitorToken);

  @override
  List<Object?> get props => [visitorToken];
}

/// 🔹 New event for filtered search (city/type/date)
class LoadFilteredProperties extends PropertyEvent {
  final String visitorToken;
  final String? city;
  final String? state;
  final String? country;
  final String? type;
  final String? checkIn;
  final String? checkOut;
  final int? rooms;
  final int? adults;
  final int? children;

  const LoadFilteredProperties({
    required this.visitorToken,
    this.city,
    this.state,
    this.country,
    this.type,
    this.checkIn,
    this.checkOut,
    this.rooms,
    this.adults,
    this.children,
  });

  @override
  List<Object?> get props => [
    visitorToken,
    city,
    state,
    country,
    type,
    checkIn,
    checkOut,
    rooms,
    adults,
    children,
  ];
}
