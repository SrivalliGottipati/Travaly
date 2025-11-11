import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/app_settings_model.dart';
import '../../../data/repositories/app_settings_repository.dart';

part 'app_settings_event.dart';
part 'app_settings_state.dart';

class AppSettingsBloc extends Bloc<AppSettingsEvent, AppSettingsState> {
  final AppSettingsRepository repo;

  AppSettingsBloc(this.repo) : super(AppSettingsInitial()) {
    on<LoadAppSettings>((event, emit) async {
      emit(AppSettingsLoading());
      try {
        final data = await repo.fetchAppSettings();
        final settings = AppSettings.fromJson({'data': data});
        emit(AppSettingsLoaded(settings));
      } catch (e) {
        emit(AppSettingsError(e.toString()));
      }
    });
  }
}
