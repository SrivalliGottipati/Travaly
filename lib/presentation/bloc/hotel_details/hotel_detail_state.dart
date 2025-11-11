part of 'hotel_detail_bloc.dart';

abstract class HotelDetailState extends Equatable {
  const HotelDetailState();

  @override
  List<Object?> get props => [];
}

class HotelDetailInitial extends HotelDetailState {}

class HotelDetailLoading extends HotelDetailState {}

class HotelDetailLoaded extends HotelDetailState {
  final HotelDetail hotel; // ✅ match your model class

  const HotelDetailLoaded(this.hotel);

  @override
  List<Object?> get props => [hotel];
}

class HotelDetailError extends HotelDetailState {
  final String message;

  const HotelDetailError(this.message);

  @override
  List<Object?> get props => [message];
}
