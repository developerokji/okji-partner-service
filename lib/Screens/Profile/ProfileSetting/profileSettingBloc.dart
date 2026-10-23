import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileSettingBloc
    extends Bloc<ProfileSettingEvent, ProfileSettingState> {
  ProfileSettingBloc() : super(ProfileSettingInitialState()) {
    on<ProfileSettingLoadEvent>((event, emit) async {
      emit(ProfileSettingLoadingState());
      emit(ProfileSettingLoadedState());
    });
  }
}

// Event
abstract class ProfileSettingEvent {}

class ProfileSettingLoadEvent extends ProfileSettingEvent {}

// State
abstract class ProfileSettingState {}

class ProfileSettingInitialState extends ProfileSettingState {}

class ProfileSettingLoadingState extends ProfileSettingState {}

class ProfileSettingLoadedState extends ProfileSettingState {}
