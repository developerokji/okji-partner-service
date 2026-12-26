import 'package:bloc/bloc.dart';
import 'package:okji_partner_service/Constant/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OtpBloc extends Bloc<OtpEvent, OtpState> {
  OtpBloc() : super(OtpInitialState()) {
    LoginFlowApi loginFlowApi = LoginFlowApi();

    on<OtpSubmitEvent>((event, emit) async {
      emit(OtpLoadingState());

      final value = await loginFlowApi.otpVerify(
        event.mobileNumber,
        event.otp,
        event.role,
        event.deviceId,
      );

      if (value['success'] == true) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          'token',
          value['data']?['token']?.toString() ?? '',
        );
        if (value['data']?['refreshToken'] != null) {
          await prefs.setString(
            'refreshToken',
            value['data']['refreshToken'].toString(),
          );
        }
        String onboardingStatus =
            value['data']?['user']?['onboardingStatus']?.toString() ?? '';
        await prefs.setString('stepFive', onboardingStatus);

        emit(OtpSubmitSuccessState(onboardingStatus: onboardingStatus));
      }

      String otpError = '';

      final errors = value['error'];

      if (errors != null && errors is List) {
        for (var error in errors) {
          String message = error['message'].toString();

          List path = error['path'] ?? [];

          if (path.contains('otp') || otpError.isEmpty) {
            otpError = message;
          }
        }
      }

      if (value['success'] != true && otpError.isEmpty) {
        otpError =
            value['message']?.toString() ?? 'Invalid or expired OTP';
      }

      if (otpError.isNotEmpty) {
        emit(OtpSubmitErrorState(otpError));
      }
    });

    on<OtpResendSubmitEvent>((event, emit) async {
      emit(OtpResendLoadingState());
      final value = await loginFlowApi.loginApi(event.mobileNumber);

      if (value['success'] == true) {
        emit(OtpResendSuccessState());
      } else {
        emit(OtpResendErrorState());
      }
    });

    on<OtpTokenSubmitEvent>((event, emit) async {
      final value = await loginFlowApi.notificationApi(
        event.fcmToken,
        event.deviceType,
        event.deviceId,
      );

      if (value['success'] == true) {
        emit(TokenSuccessState());
      } else {
        emit(TokenErrorState());
      }
    });
  }
}

abstract class OtpEvent {}

class OtpLoadEvent extends OtpEvent {}

class OtpSubmitEvent extends OtpEvent {
  String mobileNumber;
  String otp;
  String role;
  String deviceId;

  OtpSubmitEvent(this.mobileNumber, this.otp, this.role, this.deviceId);
}

class OtpResendSubmitEvent extends OtpEvent {
  String mobileNumber;

  OtpResendSubmitEvent(this.mobileNumber);
}

class OtpTokenSubmitEvent extends OtpEvent {
  final String fcmToken;
  final String deviceType;
  final String deviceId;

  OtpTokenSubmitEvent({
    required this.fcmToken,
    required this.deviceType,
    required this.deviceId,
  });
}

abstract class OtpState {}

class OtpInitialState extends OtpState {}

class OtpLoadingState extends OtpState {}

class OtpResendLoadingState extends OtpState {}

class OtpLoadedState extends OtpState {}

class OtpSubmitSuccessState extends OtpState {
  final String onboardingStatus;

  OtpSubmitSuccessState({this.onboardingStatus = ''});
}

class OtpSubmitErrorState extends OtpState {
  String otpError;

  OtpSubmitErrorState(this.otpError);
}

class TokenSuccessState extends OtpState {}

class TokenErrorState extends OtpState {}

class OtpResendSuccessState extends OtpState {}

class OtpResendErrorState extends OtpState {}
