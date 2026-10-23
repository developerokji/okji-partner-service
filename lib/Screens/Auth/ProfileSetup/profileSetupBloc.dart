import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji_partner_service/Constant/api.dart';
import 'package:okji_partner_service/Model/CategoryModel.dart';
import 'package:okji_partner_service/Model/StateModel.dart';
import 'package:okji_partner_service/Model/CityModel.dart';
import 'package:okji_partner_service/Model/ServiceLocationModel.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileSetupBloc extends Bloc<ProfileSetupEvent, ProfileSetupState> {
  ProfileSetupBloc() : super(ProfileSetupInitialState()) {
    OnboardingApi onboardingApi = OnboardingApi();

    on<ProfileSetupLoadEvent>((event, emit) async {
      emit(ProfileSetupLoadingState());

      var serviceResponse = await onboardingApi.getServices();
      var statesResponse = await onboardingApi.getStates();
      var locationsResponse = await onboardingApi.getServiceLocation();

      List<CategoryModel> serviceModel = List<CategoryModel>.from(
        serviceResponse['data']['items'].map(
          (model) => CategoryModel.fromJson(model),
        ),
      );

      List<StateModel> stateModel = List<StateModel>.from(
        statesResponse['data'].map((model) => StateModel.fromJson(model)),
      );

      List<ServiceLocationModel> serviceLocationModel = [];
      if (locationsResponse != null && locationsResponse['data'] != null) {
        if (locationsResponse['data'] is Map &&
            locationsResponse['data']['items'] is List) {
          serviceLocationModel = List<ServiceLocationModel>.from(
            locationsResponse['data']['items'].map(
              (model) => ServiceLocationModel.fromJson(model),
            ),
          );
        } else if (locationsResponse['data'] is List) {
          serviceLocationModel = List<ServiceLocationModel>.from(
            locationsResponse['data'].map(
              (model) => ServiceLocationModel.fromJson(model),
            ),
          );
        }
      }

      emit(
        ProfileSetupLoadedState(serviceModel, stateModel, serviceLocationModel),
      );
    });

    on<ProfileSetupLoadServiceLocationsEvent>((event, emit) async {
      var locationsResponse = await onboardingApi.getServiceLocation();
      List<ServiceLocationModel> serviceLocationModel = [];
      if (locationsResponse != null && locationsResponse['data'] != null) {
        if (locationsResponse['data'] is Map &&
            locationsResponse['data']['items'] is List) {
          serviceLocationModel = List<ServiceLocationModel>.from(
            locationsResponse['data']['items'].map(
              (model) => ServiceLocationModel.fromJson(model),
            ),
          );
        } else if (locationsResponse['data'] is List) {
          serviceLocationModel = List<ServiceLocationModel>.from(
            locationsResponse['data'].map(
              (model) => ServiceLocationModel.fromJson(model),
            ),
          );
        }
      }
      emit(ProfileSetupServiceLocationsLoadedState(serviceLocationModel));
    });

    on<ProfileSetupLoadCitiesEvent>((event, emit) async {
      var cityResponse = await onboardingApi.getCity(event.stateId);

      List<CityModel> cityModel = List<CityModel>.from(
        cityResponse['data'].map((model) => CityModel.fromJson(model)),
      );

      emit(ProfileSetupCitiesLoadedState(cityModel));
    });

    on<ProfileSetupSubmitStepOneEvent>((event, emit) async {
      emit(ProfileSetupLoadingState());
      var response = await onboardingApi.submitProfileStepOne(
        name: event.name,
        email: event.email,
        categoryId: event.categoryId,
        avatar: event.avatar,
      );

      if (response['success'] == true) {
        emit(ProfileSetupStepOneSubmittedState());
      } else {
        emit(
          ProfileSetupStepOneSubmitFailureState(
            response['message'] ?? 'Error occurred',
          ),
        );
      }
    });

    on<ProfileSetupSubmitStepTwoEvent>((event, emit) async {
      emit(ProfileSetupLoadingState());
      var response = await onboardingApi.submitProfileStepTwo(
        state: event.state,
        city: event.city,
        address: event.address,
        pincode: event.pincode,
        houseFlat: event.houseFlat,
        landmark: event.landmark,
        latitude: event.latitude,
        longitude: event.longitude,
        isDefault: event.isDefault,
        tag: event.tag,
      );

      if (response['success'] == true) {
        emit(ProfileSetupStepTwoSubmittedState());
      } else {
        emit(
          ProfileSetupStepTwoSubmitFailureState(
            response['message'] ?? 'Error occurred',
          ),
        );
      }
    });

    on<ProfileSetupSubmitStepThreeEvent>((event, emit) async {
      emit(ProfileSetupLoadingState());
      var response = await onboardingApi.submitServiceLocations(
        services: event.services,
      );

      if (response['success'] == true) {
        emit(ProfileSetupStepThreeSubmittedState());
      } else {
        emit(
          ProfileSetupStepThreeSubmitFailureState(
            response['message'] ?? 'Error occurred',
          ),
        );
      }
    });

    on<ProfileSetupSubmitStepFourEvent>((event, emit) async {
      emit(ProfileSetupLoadingState());
      var response = await onboardingApi.submitProfileStepFour(
        aadharNumber: event.aadharNumber,
        panNumber: event.panNumber,
        aadharFront: event.aadharFront,
        aadharBack: event.aadharBack,
        panImage: event.panImage,
      );

      if (response['success'] == true) {
        emit(ProfileSetupStepFourSubmittedState());
      } else {
        emit(
          ProfileSetupStepFourSubmitFailureState(
            response['message'] ?? 'Error occurred',
          ),
        );
      }
    });

    on<ProfileSetupSubmitStepFiveEvent>((event, emit) async {
      emit(ProfileSetupLoadingState());
      var response = await onboardingApi.submitProfileStepFive(
        beneficiaryName: event.beneficiaryName,
        accountNumber: event.accountNumber,
        ifscCode: event.ifscCode,
        bankName: event.bankName,
        branch: event.branch,
        passbookImage: event.passbookImage,
        isOnboard: event.isOnboard,
      );

      if (response['success'] == true) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString('stepFive', 'step_5');
        emit(ProfileSetupStepFiveSubmittedState());
      } else {
        emit(
          ProfileSetupStepFiveSubmitFailureState(
            response['message'] ?? 'Error occurred',
          ),
        );
      }
    });
  }
}

abstract class ProfileSetupEvent {}

class ProfileSetupLoadEvent extends ProfileSetupEvent {}

class ProfileSetupLoadCitiesEvent extends ProfileSetupEvent {
  final int stateId;
  ProfileSetupLoadCitiesEvent(this.stateId);
}

class ProfileSetupLoadServiceLocationsEvent extends ProfileSetupEvent {}

class ProfileSetupSubmitStepOneEvent extends ProfileSetupEvent {
  final String name;
  final String email;
  final int categoryId;
  final File? avatar;

  ProfileSetupSubmitStepOneEvent({
    required this.name,
    required this.email,
    required this.categoryId,
    required this.avatar,
  });
}

class ProfileSetupSubmitStepTwoEvent extends ProfileSetupEvent {
  final String state;
  final String city;
  final String address;
  final String pincode;
  final String houseFlat;
  final String landmark;
  final double latitude;
  final double longitude;
  final bool isDefault;
  final String tag;

  ProfileSetupSubmitStepTwoEvent({
    required this.state,
    required this.city,
    required this.address,
    required this.pincode,
    required this.houseFlat,
    required this.landmark,
    required this.latitude,
    required this.longitude,
    required this.isDefault,
    required this.tag,
  });
}

class ProfileSetupSubmitStepThreeEvent extends ProfileSetupEvent {
  final List<String> services;
  ProfileSetupSubmitStepThreeEvent({required this.services});
}

class ProfileSetupSubmitStepFourEvent extends ProfileSetupEvent {
  final String aadharNumber;
  final String panNumber;
  final File? aadharFront;
  final File? aadharBack;
  final File? panImage;

  ProfileSetupSubmitStepFourEvent({
    required this.aadharNumber,
    required this.panNumber,
    required this.aadharFront,
    required this.aadharBack,
    required this.panImage,
  });
}

class ProfileSetupSubmitStepFiveEvent extends ProfileSetupEvent {
  final String beneficiaryName;
  final String accountNumber;
  final String ifscCode;
  final String bankName;
  final String branch;
  final File? passbookImage;
  final String isOnboard;

  ProfileSetupSubmitStepFiveEvent({
    required this.beneficiaryName,
    required this.accountNumber,
    required this.ifscCode,
    required this.bankName,
    required this.branch,
    required this.passbookImage,
    required this.isOnboard,
  });
}

abstract class ProfileSetupState {}

class ProfileSetupInitialState extends ProfileSetupState {}

class ProfileSetupLoadingState extends ProfileSetupState {}

class ProfileSetupLoadedState extends ProfileSetupState {
  List<CategoryModel> serviceModel;
  List<StateModel> stateModel;
  List<ServiceLocationModel> serviceLocationModel;

  ProfileSetupLoadedState(
    this.serviceModel,
    this.stateModel,
    this.serviceLocationModel,
  );
}

class ProfileSetupServiceLocationsLoadedState extends ProfileSetupState {
  final List<ServiceLocationModel> serviceLocationModel;
  ProfileSetupServiceLocationsLoadedState(this.serviceLocationModel);
}

class ProfileSetupCitiesLoadedState extends ProfileSetupState {
  final List<CityModel> cityModel;
  ProfileSetupCitiesLoadedState(this.cityModel);
}

class ProfileSetupStepOneSubmittedState extends ProfileSetupState {}

class ProfileSetupStepOneSubmitFailureState extends ProfileSetupState {
  final String errorMessage;
  ProfileSetupStepOneSubmitFailureState(this.errorMessage);
}

class ProfileSetupStepTwoSubmittedState extends ProfileSetupState {}

class ProfileSetupStepTwoSubmitFailureState extends ProfileSetupState {
  final String errorMessage;
  ProfileSetupStepTwoSubmitFailureState(this.errorMessage);
}

class ProfileSetupStepThreeSubmittedState extends ProfileSetupState {}

class ProfileSetupStepThreeSubmitFailureState extends ProfileSetupState {
  final String errorMessage;
  ProfileSetupStepThreeSubmitFailureState(this.errorMessage);
}

class ProfileSetupStepFourSubmittedState extends ProfileSetupState {}

class ProfileSetupStepFourSubmitFailureState extends ProfileSetupState {
  final String errorMessage;
  ProfileSetupStepFourSubmitFailureState(this.errorMessage);
}

class ProfileSetupStepFiveSubmittedState extends ProfileSetupState {}

class ProfileSetupStepFiveSubmitFailureState extends ProfileSetupState {
  final String errorMessage;
  ProfileSetupStepFiveSubmitFailureState(this.errorMessage);
}
