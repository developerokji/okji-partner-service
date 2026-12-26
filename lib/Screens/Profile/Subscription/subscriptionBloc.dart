import 'package:bloc/bloc.dart';
import 'package:okji_partner_service/Constant/api.dart';
import 'package:okji_partner_service/Model/PaymentSessionModel.dart';
import 'package:okji_partner_service/Model/SubscriptionOptionModel.dart';

class SubscriptionBloc extends Bloc<SubscriptionEvent, SubscriptionState> {
  SubscriptionBloc() : super(SubscriptionInitialState()) {
    ProfileApi profileApi = ProfileApi();

    on<SubscriptionLoadEvent>((event, emit) async {
      emit(SubscriptionLoadingState());

      var response = await profileApi.getPackages(event.subscriptionId);
      if (response != null &&
          (response['success'] == true || response['status'] == 'success')) {
        final subscriptionOption = SubscriptionOptionModel.fromJson(
          response['data'] is Map<String, dynamic>
              ? response['data']
              : {'items': []},
        );
        emit(SubscriptionLoadedState(subscriptionOption: subscriptionOption));
      } else {
        emit(
          SubscriptionErrorState(
            error: response?['message'] ?? "Failed to load packages",
          ),
        );
      }
    });

    on<PaymentEvent>((event, emit) async {
      var paymentResponse = await profileApi.subscriptionPayment(
        event.subscriptionId,
      );

      if (paymentResponse != null &&
          (paymentResponse['success'] == true ||
              paymentResponse['status'] == 'success') &&
          paymentResponse['data'] is Map<String, dynamic>) {
        PaymentSessionModel paymentSessionModel = PaymentSessionModel.fromJson(
          paymentResponse['data'],
        );

        emit(PaymentSessionLoadedState(paymentSessionModel));
      } else {
        emit(
          SubscriptionErrorState(
            error:
                paymentResponse?['message']?.toString() ??
                "Failed to initiate payment",
          ),
        );
      }
    });

    // ─── Verify Payment ─────────────────────────────────────────
    on<VerifyPaymentEvent>((event, emit) async {
      emit(VerifyPaymentLoadingState());

      var verifyResponse = await profileApi.verifyPayment(event.orderId);

      if (verifyResponse['success'] == true) {
        emit(PaymentVerifiedState());
      } else {
        emit(PaymentVerifyErrorState());
      }
    });
  }
}

abstract class SubscriptionEvent {}

class SubscriptionLoadEvent extends SubscriptionEvent {
  int subscriptionId;
  SubscriptionLoadEvent(this.subscriptionId);
}

class PaymentEvent extends SubscriptionEvent {
  int subscriptionId;

  PaymentEvent(this.subscriptionId);
}

class VerifyPaymentEvent extends SubscriptionEvent {
  final String orderId;

  VerifyPaymentEvent(this.orderId);
}

abstract class SubscriptionState {}

class SubscriptionInitialState extends SubscriptionState {}

class SubscriptionLoadingState extends SubscriptionState {}

class SubscriptionLoadedState extends SubscriptionState {
  final SubscriptionOptionModel subscriptionOption;

  SubscriptionLoadedState({required this.subscriptionOption});

  List<SubscriptionPackageModel> get packages => subscriptionOption.items;
}

class PaymentSessionLoadedState extends SubscriptionState {
  final PaymentSessionModel paymentSession;

  PaymentSessionLoadedState(this.paymentSession);
}

class SubscriptionErrorState extends SubscriptionState {
  final String error;
  SubscriptionErrorState({required this.error});
}

class VerifyPaymentLoadingState extends SubscriptionState {}

class PaymentVerifiedState extends SubscriptionState {}

class PaymentVerifyErrorState extends SubscriptionState {}
