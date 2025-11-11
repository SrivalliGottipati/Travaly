import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/property_model.dart';
import '../../../data/repositories/property_repository.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final PropertyRepository repo;
  HomeBloc(this.repo) : super(HomeInitial()) {
    on<LoadPopularProperties>(_onLoadPopular);
  }

  Future<void> _onLoadPopular(LoadPopularProperties event, Emitter<HomeState> emit) async {
    emit(HomeLoading());
    try {
      final props = await repo.fetchPopularProperties(
        visitorToken: event.visitorToken,
        city: event.city,
      );
      emit(HomeLoaded(props));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}
