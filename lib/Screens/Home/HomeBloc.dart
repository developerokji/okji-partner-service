import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji_partner_service/Constant/api.dart';
import 'package:okji_partner_service/Model/LeadModel.dart';
import 'package:okji_partner_service/Model/ProfileModel.dart';
import 'package:okji_partner_service/Model/StartBookingModel.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(HomeInitialState()) {
    HomeApi homeApi = HomeApi();
    ProfileApi profileApi = ProfileApi();

    // ─── Initial / Full Load (page 1, replaces list) ───────────────────
    on<HomeLoadEvent>((event, emit) async {
      emit(HomeLoadingState());

      final homeResponse = await homeApi.getLeads(
        event.page,
        event.limit,
        event.workStatus,
      );
      final cartResponse = await profileApi.getProfile();

      if (homeResponse != null &&
          (homeResponse['success'] == true || homeResponse['data'] != null)) {
        final List<LeadModel> leadModel = List<LeadModel>.from(
          (homeResponse['data']?['items'] as List? ?? []).map(
            (model) => LeadModel.fromJson(model),
          ),
        );

        final int totalPages =
            (homeResponse['data']?['meta']?['totalPages'] as num? ?? 0).toInt();
        final int currentPage =
            (homeResponse['data']?['meta']?['currentPage'] as num? ?? 1).toInt();

        final ProfileModel profileModel =
            (cartResponse != null && cartResponse['data'] != null)
                ? ProfileModel.fromJson(cartResponse['data'])
                : ProfileModel.object();

        emit(
          HomeLoadedState(
            leadModel: leadModel,
            profileModel: profileModel,
            currentPage: currentPage,
            totalPages: totalPages,
          ),
        );
      } else {
        emit(
          HomeErrorState(
            error:
                homeResponse?['message']?.toString() ?? 'Failed to load leads',
          ),
        );
      }
    });

    // ─── Pull-to-Refresh Load (refreshes data without full shimmer) ──────
    on<HomeRefreshEvent>((event, emit) async {
      final homeResponse = await homeApi.getLeads(
        event.page,
        event.limit,
        event.workStatus,
      );
      final cartResponse = await profileApi.getProfile();

      if (homeResponse != null &&
          (homeResponse['success'] == true || homeResponse['data'] != null)) {
        final List<LeadModel> leadModel = List<LeadModel>.from(
          (homeResponse['data']?['items'] as List? ?? []).map(
            (model) => LeadModel.fromJson(model),
          ),
        );

        final int totalPages =
            (homeResponse['data']?['meta']?['totalPages'] as num? ?? 0).toInt();
        final int currentPage =
            (homeResponse['data']?['meta']?['currentPage'] as num? ?? 1).toInt();

        final ProfileModel profileModel =
            (cartResponse != null && cartResponse['data'] != null)
                ? ProfileModel.fromJson(cartResponse['data'])
                : ProfileModel.object();

        emit(
          HomeLoadedState(
            leadModel: leadModel,
            profileModel: profileModel,
            currentPage: currentPage,
            totalPages: totalPages,
          ),
        );
      } else {
        emit(
          HomeErrorState(
            error:
                homeResponse?['message']?.toString() ??
                'Failed to refresh leads',
          ),
        );
      }
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    });

    // ─── Load More (next page, appends to list) ───────────────────
    on<HomeLoadMoreEvent>((event, emit) async {
      emit(HomeLoadingMoreState());

      final homeResponse = await homeApi.getLeads(
        event.page,
        event.limit,
        event.workStatus,
      );

      final List<LeadModel> moreLeads = List<LeadModel>.from(
        (homeResponse['data']['items'] as List? ?? []).map(
          (model) => LeadModel.fromJson(model),
        ),
      );

      final int totalPages =
          (homeResponse['data']['meta']['totalPages'] as num? ?? 0).toInt();
      final int currentPage =
          (homeResponse['data']['meta']['currentPage'] as num? ?? 1).toInt();

      emit(
        HomeLoadMoreState(
          newLeads: moreLeads,
          currentPage: currentPage,
          totalPages: totalPages,
        ),
      );
    });

    // ─── Start Booking ───────────────────
    on<HomeStartBookingEvent>((event, emit) async {
      emit(HomeStartBookingLoadingState());

      final response = await homeApi.startBooking(event.bookingId);

      if (response != null &&
          (response['success'] == true || response['status'] == 'success')) {
        final StartBookingModel startBookingModel = StartBookingModel.fromJson(
          response['data'],
        );
        emit(
          HomeStartBookingSuccessState(
            startBookingModel: startBookingModel,
            message:
                response['message']?.toString() ??
                'Partner started work successfully',
          ),
        );
      } else {
        emit(
          HomeStartBookingErrorState(
            error:
                response?['message']?.toString() ?? 'Failed to start booking',
          ),
        );
      }
    });
    // ─── Verify Start OTP (partner enters OTP received from customer) ───────────────────
    on<HomeVerifyOtpEvent>((event, emit) async {
      emit(HomeVerifyOtpLoadingState());

      final response = await homeApi.verifyStartOtp(
        event.bookingId,
        event.phone,
        event.otp,
      );

      if (response != null &&
          (response['success'] == true || response['status'] == 'success')) {
        emit(
          HomeVerifyOtpSuccessState(
            message:
                response['message']?.toString() ??
                'OTP verified. Work started!',
          ),
        );
      } else {
        emit(
          HomeVerifyOtpErrorState(
            error:
                response?['message']?.toString() ??
                'Invalid OTP. Please try again.',
          ),
        );
      }
    });
    // ─── Finish Booking ─────────────────────────────────
    on<HomeFinishBookingEvent>((event, emit) async {
      emit(HomeFinishBookingLoadingState());

      final response = await homeApi.finishBooking(event.bookingId);

      if (response != null &&
          (response['success'] == true || response['status'] == 'success')) {
        emit(
          HomeFinishBookingSuccessState(
            message:
                response['message']?.toString() ??
                'Task completed successfully!',
          ),
        );
      } else {
        emit(
          HomeFinishBookingErrorState(
            error:
                response?['message']?.toString() ??
                'Failed to finish booking.',
          ),
        );
      }
    });

    // ─── Accept Broadcasted Lead ────────────────────────
    on<HomeAcceptLeadEvent>((event, emit) async {
      emit(HomeAcceptLeadLoadingState(bookingId: event.bookingId));

      final response = await homeApi.acceptLead(event.bookingId);

      if (response != null &&
          (response['success'] == true || response['status'] == 'success')) {
        emit(
          HomeAcceptLeadSuccessState(
            message:
                response['message']?.toString() ??
                'Lead accepted and added to your bucket!',
          ),
        );
      } else {
        emit(
          HomeAcceptLeadErrorState(
            error:
                response?['message']?.toString() ??
                'This lead was already accepted by another partner or is unavailable.',
          ),
        );
      }
    });

    // ─── Reject Broadcasted Lead ────────────────────────
    on<HomeRejectLeadEvent>((event, emit) async {
      emit(HomeAcceptLeadLoadingState(bookingId: event.bookingId));

      final response = await homeApi.rejectLead(
        event.bookingId,
        reason: event.reason,
      );

      if (response != null &&
          (response['success'] == true || response['status'] == 'success')) {
        emit(
          HomeRejectLeadSuccessState(
            message:
                response['message']?.toString() ?? 'Lead declined successfully',
          ),
        );
      } else {
        emit(
          HomeAcceptLeadErrorState(
            error:
                response?['message']?.toString() ?? 'Failed to decline lead.',
          ),
        );
      }
    });
  }
}

// ─── Events ───────────────────
abstract class HomeEvent {}

class HomeLoadEvent extends HomeEvent {
  final int page;
  final int limit;
  final String workStatus;

  HomeLoadEvent({this.page = 1, this.limit = 10, required this.workStatus});
}

class HomeRefreshEvent extends HomeEvent {
  final Completer<void>? completer;
  final int page;
  final int limit;
  final String workStatus;

  HomeRefreshEvent({
    this.completer,
    this.page = 1,
    this.limit = 10,
    required this.workStatus,
  });
}

class HomeLoadMoreEvent extends HomeEvent {
  final int page;
  final int limit;
  final String workStatus;

  HomeLoadMoreEvent({
    required this.page,
    this.limit = 10,
    required this.workStatus,
  });
}

class HomeStartBookingEvent extends HomeEvent {
  final int bookingId;

  HomeStartBookingEvent({required this.bookingId});
}

class HomeVerifyOtpEvent extends HomeEvent {
  final String bookingId;
  final String phone;
  final String otp;

  HomeVerifyOtpEvent({
    required this.bookingId,
    required this.phone,
    required this.otp,
  });
}

class HomeFinishBookingEvent extends HomeEvent {
  final int bookingId;
  HomeFinishBookingEvent({required this.bookingId});
}

class HomeAcceptLeadEvent extends HomeEvent {
  final int bookingId;
  HomeAcceptLeadEvent({required this.bookingId});
}

class HomeRejectLeadEvent extends HomeEvent {
  final int bookingId;
  final String? reason;
  HomeRejectLeadEvent({required this.bookingId, this.reason});
}

class HomeSubmitEvent extends HomeEvent {}

// ─── States ───────────────────
abstract class HomeState {}

class HomeInitialState extends HomeState {}

class HomeLoadingState extends HomeState {}

class HomeLoadingMoreState extends HomeState {}

class HomeLoadedState extends HomeState {
  final List<LeadModel> leadModel;
  final ProfileModel profileModel;
  final int currentPage;
  final int totalPages;

  HomeLoadedState({
    required this.leadModel,
    required this.profileModel,
    required this.currentPage,
    required this.totalPages,
  });
}

class HomeLoadMoreState extends HomeState {
  final List<LeadModel> newLeads;
  final int currentPage;
  final int totalPages;

  HomeLoadMoreState({
    required this.newLeads,
    required this.currentPage,
    required this.totalPages,
  });
}

class HomeStartBookingLoadingState extends HomeState {}

class HomeStartBookingSuccessState extends HomeState {
  final StartBookingModel startBookingModel;
  final String message;

  HomeStartBookingSuccessState({
    required this.startBookingModel,
    required this.message,
  });
}

class HomeStartBookingErrorState extends HomeState {
  final String error;

  HomeStartBookingErrorState({required this.error});
}

class HomeVerifyOtpLoadingState extends HomeState {}

class HomeVerifyOtpSuccessState extends HomeState {
  final String message;

  HomeVerifyOtpSuccessState({required this.message});
}

class HomeVerifyOtpErrorState extends HomeState {
  final String error;

  HomeVerifyOtpErrorState({required this.error});
}

class HomeFinishBookingLoadingState extends HomeState {}

class HomeFinishBookingSuccessState extends HomeState {
  final String message;
  HomeFinishBookingSuccessState({required this.message});
}

class HomeFinishBookingErrorState extends HomeState {
  final String error;
  HomeFinishBookingErrorState({required this.error});
}

class HomeAcceptLeadLoadingState extends HomeState {
  final int bookingId;
  HomeAcceptLeadLoadingState({required this.bookingId});
}

class HomeAcceptLeadSuccessState extends HomeState {
  final String message;
  HomeAcceptLeadSuccessState({required this.message});
}

class HomeRejectLeadSuccessState extends HomeState {
  final String message;
  HomeRejectLeadSuccessState({required this.message});
}

class HomeAcceptLeadErrorState extends HomeState {
  final String error;
  HomeAcceptLeadErrorState({required this.error});
}

class HomeErrorState extends HomeState {
  final String error;
  HomeErrorState({required this.error});
}
