part of 'app_settings_bloc.dart';

abstract class AppSettingsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AppSettingsInitial extends AppSettingsState {}
class AppSettingsLoading extends AppSettingsState {}
class AppSettingsLoaded extends AppSettingsState {
  final AppSettings settings;
  AppSettingsLoaded(this.settings);

  @override
  List<Object?> get props => [settings];
}
class AppSettingsError extends AppSettingsState {
  final String message;
  AppSettingsError(this.message);

  @override
  List<Object?> get props => [message];
}
