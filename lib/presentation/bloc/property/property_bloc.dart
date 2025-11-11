// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:equatable/equatable.dart';
// import '../../../data/models/property_model.dart';
// import '../../../data/repositories/property_repository.dart';
//
// part 'property_event.dart';
// part 'property_state.dart';
//
// class PropertyBloc extends Bloc<PropertyEvent, PropertyState> {
//   final PropertyRepository repo;
//   PropertyBloc(this.repo) : super(PropertyInitial()) {
//     on<LoadPopularProperties>(_onLoadProperties);
//   }
//
//   Future<void> _onLoadProperties(
//       LoadPopularProperties event, Emitter<PropertyState> emit) async {
//     emit(PropertyLoading());
//     try {
//       final properties =
//       await repo.fetchPopularProperties(visitorToken: event.visitorToken);
//       emit(PropertyLoaded(properties));
//     } catch (e) {
//       emit(PropertyError(e.toString()));
//     }
//   }
// }


import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/property_model.dart';
import '../../../data/repositories/property_repository.dart';

part 'property_event.dart';
part 'property_state.dart';

class PropertyBloc extends Bloc<PropertyEvent, PropertyState> {
  final PropertyRepository repo;
  PropertyBloc(this.repo) : super(PropertyInitial()) {
    on<LoadPopularProperties>(_onLoadProperties);
    on<LoadFilteredProperties>(_onLoadFilteredProperties);
  }

  Future<void> _onLoadProperties(
      LoadPopularProperties event, Emitter<PropertyState> emit) async {
    emit(PropertyLoading());
    try {
      final properties =
      await repo.fetchPopularProperties(visitorToken: event.visitorToken);
      emit(PropertyLoaded(properties));
    } catch (e) {
      emit(PropertyError(e.toString()));
    }
  }

  Future<void> _onLoadFilteredProperties(
      LoadFilteredProperties event, Emitter<PropertyState> emit) async {
    emit(PropertyLoading());
    try {
      final properties = await repo.fetchPopularProperties(
        visitorToken: event.visitorToken,
        city: event.city,
        state: event.state,
        country: event.country ?? "India",
        type: event.type, // 👈 Added this
      );
      emit(PropertyLoaded(properties));
    } catch (e) {
      emit(PropertyError("Failed to load filtered properties: $e"));
    }
  }

}
