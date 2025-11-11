part of 'app_settings_bloc.dart';

abstract class AppSettingsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadAppSettings extends AppSettingsEvent {}
