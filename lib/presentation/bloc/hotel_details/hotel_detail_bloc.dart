import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/repositories/hotel_repository.dart';
import '../../../data/models/hotel_detail_model.dart'; // if your model is here, else remove

part 'hotel_detail_event.dart';
part 'hotel_detail_state.dart';

class HotelDetailBloc extends Bloc<HotelDetailEvent, HotelDetailState> {
  final HotelRepository repo;

  HotelDetailBloc(this.repo) : super(HotelDetailInitial()) {
    on<LoadHotelDetail>(_onLoadDetail);
  }

  Future<void> _onLoadDetail(
      LoadHotelDetail event, Emitter<HotelDetailState> emit) async {
    emit(HotelDetailLoading());
    try {
      final result = await repo.fetchSearchResults(
        visitorToken: event.visitorToken,
        hotelId: event.hotelId,
      );

      if (result.isNotEmpty) {
        emit(HotelDetailLoaded(result.first)); // ✅ your repo returns a list
      } else {
        emit(const HotelDetailError("No details found for this hotel."));
      }
    } catch (e) {
      emit(HotelDetailError(e.toString()));
    }
  }
}
