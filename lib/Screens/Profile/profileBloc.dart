import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji_partner_service/Constant/api.dart';
import 'package:okji_partner_service/Model/ProfileModel.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(ProfileInitialState()) {
    ProfileApi profileApi = ProfileApi();

    on<ProfileLoadEvent>((event, emit) async {
      emit(ProfileLoadingState());
      var cartResponse = await profileApi.getProfile();

      ProfileModel profileModel = ProfileModel.fromJson(cartResponse['data']);

      emit(ProfileLoadedState(profileModel));
    });

    on<ProfileOpenWebViewEvent>((event, emit) {
      emit(ProfileNavigateToWebViewState(title: event.title, url: event.url));
    });
  }
}

abstract class ProfileEvent {}

class ProfileLoadEvent extends ProfileEvent {}

class ProfileOpenWebViewEvent extends ProfileEvent {
  final String title;
  final String url;

  ProfileOpenWebViewEvent({required this.title, required this.url});
}

abstract class ProfileState {}

class ProfileInitialState extends ProfileState {}

class ProfileLoadingState extends ProfileState {}

class ProfileLoadedState extends ProfileState {
  ProfileModel profileModel;

  ProfileLoadedState(this.profileModel);
}

class ProfileNavigateToWebViewState extends ProfileState {
  final String title;
  final String url;

  ProfileNavigateToWebViewState({required this.title, required this.url});
}

