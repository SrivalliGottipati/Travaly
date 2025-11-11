part of 'hotel_detail_bloc.dart';

abstract class HotelDetailEvent extends Equatable {
  const HotelDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadHotelDetail extends HotelDetailEvent {
  final String visitorToken;
  final String hotelId;

  const LoadHotelDetail({
    required this.visitorToken,
    required this.hotelId,
  });

  @override
  List<Object?> get props => [visitorToken, hotelId];
}
