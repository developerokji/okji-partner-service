import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:okji_partner_service/Constant/api.dart';
import 'package:okji_partner_service/Constant/appLocale.dart';
import 'package:okji_partner_service/Constant/colors.dart';
import 'package:okji_partner_service/Constant/constants.dart';
import 'package:okji_partner_service/Model/LeadModel.dart';
import 'package:okji_partner_service/Model/ProfileModel.dart';
import 'package:okji_partner_service/Model/StartBookingModel.dart';
import 'package:okji_partner_service/Screens/Home/HomeBloc.dart';
import 'package:okji_partner_service/Screens/Profile/Subscription/subscription.dart';
import 'package:okji_partner_service/Services/notification_service.dart';
import 'package:okji_partner_service/Widgets/appSnackBar.dart';
import 'package:okji_partner_service/Widgets/appWebViewScreen.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pinput/pinput.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

class Home extends StatefulWidget {
  final bool isOnline;
  const Home({super.key, this.isOnline = true});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool isLoading = false;
  bool isLoadingMore = false;
  bool isButtonLoading = false;
  HomeBloc homeBloc = HomeBloc();
  List<LeadModel> leads = [];
  ProfileModel profileModel = ProfileModel.object();

  int selectedIndex = 0;
  late bool isOnline;

  // ─── Pagination ───────────────────
  int _currentPage = 1;
  int _totalPages = 1;
  final ScrollController _scrollController = ScrollController();
  static const int _pageLimit = 10;

  // Tab 0: "pending" (broadcasted paid leads waiting for a partner to accept)
  // Tab 1: "accepted" (partner's bucket: 'active' + 'on_going' leads)
  // Tab 2: "close" (completed leads)
  final List<String> _workStatuses = ["pending", "accepted", "close"];
  StreamSubscription? _leadNotificationSub;

  @override
  void initState() {
    super.initState();
    isOnline = widget.isOnline;
    _scrollController.addListener(_onScroll);
    _fetchLeads();
    _leadNotificationSub = NotificationService.onLeadNotificationStream.stream
        .listen((_) {
          if (mounted) {
            _fetchLeads();
          }
        });
  }

  // ─── Scroll Listener: load more when near bottom ───────────────────
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _fetchMoreLeads();
    }
  }

  @override
  void didUpdateWidget(covariant Home oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOnline != widget.isOnline) {
      setState(() {
        isOnline = widget.isOnline;
      });
    }
  }

  // ─── Fetch first page (resets list) ───────────────────
  void _fetchLeads() {
    _currentPage = 1;
    homeBloc.add(
      HomeLoadEvent(
        page: 1,
        limit: _pageLimit,
        workStatus: _workStatuses[selectedIndex],
      ),
    );
  }

  // ─── Fetch next page (appends to list) ───────────────────
  void _fetchMoreLeads() {
    if (isLoadingMore || _currentPage >= _totalPages) return;
    homeBloc.add(
      HomeLoadMoreEvent(
        page: _currentPage + 1,
        limit: _pageLimit,
        workStatus: _workStatuses[selectedIndex],
      ),
    );
  }

  // ─── Pull down to refresh (resets pagination & loads fresh data) ──────────
  Future<void> _onRefresh() async {
    final completer = Completer<void>();
    _currentPage = 1;
    homeBloc.add(
      HomeRefreshEvent(
        completer: completer,
        page: 1,
        limit: _pageLimit,
        workStatus: _workStatuses[selectedIndex],
      ),
    );
    return completer.future;
  }

  @override
  void dispose() {
    _leadNotificationSub?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    homeBloc.close();
    super.dispose();
  }

  String _getInitials(String name) {
    if (name.trim().isEmpty) return "MS";
    List<String> parts = name.trim().split(" ");
    if (parts.length >= 2) {
      return "${parts[0][0]}${parts[1][0]}".toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  // ─── OTP Popup Dialog Handler ───────────────────
  // Called after HomeStartBookingSuccessState to let partner verify customer OTP
  void _openOtpVerificationDialog([StartBookingModel? bookingModel]) {
    final TextEditingController otpController = TextEditingController();
    final FocusNode focusNode = FocusNode();
    String? errorMessage;
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              elevation: 8,
              backgroundColor: Colors.white,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 24,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _buildOtpIcon(),
                          const SizedBox(height: 16),
                          _buildOtpHeader(bookingModel: bookingModel),
                          const SizedBox(height: 24),
                          _buildOtpInputField(
                            otpController,
                            focusNode,
                            (val) {
                              if (errorMessage != null) {
                                setDialogState(() => errorMessage = null);
                              }
                            },
                            () => _handleOtpSubmit(
                              dialogContext: dialogContext,
                              otpController: otpController,
                              setDialogState: setDialogState,
                              setErrorMessage: (error) => errorMessage = error,
                              setSubmitting: (loading) =>
                                  isSubmitting = loading,
                              bookingModel: bookingModel,
                            ),
                          ),
                          if (errorMessage != null) ...[
                            const SizedBox(height: 8),
                            _buildOtpErrorMessage(errorMessage!),
                          ],
                          const SizedBox(height: 24),
                          _buildOtpSubmitButton(
                            isSubmitting: isSubmitting,
                            onPressed: () => _handleOtpSubmit(
                              dialogContext: dialogContext,
                              otpController: otpController,
                              setDialogState: setDialogState,
                              setErrorMessage: (error) => errorMessage = error,
                              setSubmitting: (loading) =>
                                  isSubmitting = loading,
                              bookingModel: bookingModel,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _buildOtpCloseButton(dialogContext),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      otpController.dispose();
      focusNode.dispose();
    });
  }

  // ─── Handle OTP Submit: fire BLoC event ───────────────────
  void _handleOtpSubmit({
    required BuildContext dialogContext,
    required TextEditingController otpController,
    required StateSetter setDialogState,
    required Function(String?) setErrorMessage,
    required Function(bool) setSubmitting,
    StartBookingModel? bookingModel,
  }) {
    final otp = otpController.text.trim();
    if (otp.length < 4) {
      setDialogState(
        () => setErrorMessage("Please enter complete 4-digit OTP"),
      );
      return;
    }

    setDialogState(() {
      setErrorMessage(null);
      setSubmitting(true);
    });

    // Dispatch verify OTP event to BLoC
    homeBloc.add(
      HomeVerifyOtpEvent(
        bookingId: bookingModel?.id.toString() ?? '',
        phone: bookingModel?.clientPhone ?? '',
        otp: otp,
      ),
    );
  }

  // ─── Error Popup Dialog ───────────────────
  void _showErrorDialog(String errorMessage) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: softPinkBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.error_outline_rounded,
                    color: crimsonRed,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  "Error",
                  style: GoogleFonts.poppins(
                    fontSize: 18 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w700,
                    color: blackText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  errorMessage,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w400,
                    color: greyText,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: crimsonRed,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      "OK",
                      style: GoogleFonts.poppins(
                        fontSize: 14 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Finish Success Dialog ────────────────────────────────────────
  void _showFinishSuccessDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ─── Animated Green Check Icon ───
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFA5D6A7),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF2E7D32),
                    size: 42,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Task Completed!',
                  style: GoogleFonts.poppins(
                    fontSize: 20 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w700,
                    color: blackText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w400,
                    color: greyText,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Great!',
                      style: GoogleFonts.poppins(
                        fontSize: 15 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Build Main Screen ───────────────────
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => homeBloc,
      child: BlocListener<HomeBloc, HomeState>(
        listener: (context, state) {
          if (state is HomeLoadingState) {
            setState(() {
              isLoading = true;
              isLoadingMore = false;
            });
          }
          if (state is HomeLoadedState) {
            setState(() {
              isLoading = false;
              isLoadingMore = false;
              leads = state.leadModel;
              profileModel = state.profileModel;
              _currentPage = state.currentPage;
              _totalPages = state.totalPages;
            });
          }
          if (state is HomeLoadingMoreState) {
            setState(() {
              isLoadingMore = true;
            });
          }
          if (state is HomeLoadMoreState) {
            setState(() {
              isLoadingMore = false;
              leads = [...leads, ...state.newLeads];
              _currentPage = state.currentPage;
              _totalPages = state.totalPages;
            });
          }
          if (state is HomeStartBookingLoadingState) {
            setState(() {
              isButtonLoading = true;
            });
          }
          if (state is HomeStartBookingSuccessState) {
            setState(() {
              isButtonLoading = false;
            });
            _openOtpVerificationDialog(state.startBookingModel);
          }
          if (state is HomeStartBookingErrorState) {
            setState(() {
              isButtonLoading = false;
            });
            _showErrorDialog(state.error);
          }
          // ─── OTP Verify States ───────────────────
          if (state is HomeVerifyOtpSuccessState) {
            // Close dialog if open
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
            // Refresh the leads list to reflect updated workStatus
            _fetchLeads();
            AppSnackBar.showSuccess(
              context,
              message: state.message,
            );
          }
          if (state is HomeVerifyOtpErrorState) {
            // Show error inside the dialog (dialog stays open)
            AppSnackBar.showError(
              context,
              message: state.error,
            );
          }
          // ─── Finish Booking States ─────────────────────────────────
          if (state is HomeFinishBookingLoadingState) {
            setState(() => isButtonLoading = true);
          }
          if (state is HomeFinishBookingSuccessState) {
            setState(() => isButtonLoading = false);
            _fetchLeads(); // refresh list so card moves to 'close'
            _showFinishSuccessDialog(state.message);
          }
          if (state is HomeFinishBookingErrorState) {
            setState(() => isButtonLoading = false);
            AppSnackBar.showError(
              context,
              message: state.error,
            );
          }
          // ─── Accept / Reject Broadcasted Lead States ───────────────
          if (state is HomeAcceptLeadLoadingState) {
            setState(() => isButtonLoading = true);
          }
          if (state is HomeAcceptLeadSuccessState) {
            setState(() {
              isButtonLoading = false;
              selectedIndex = 1; // Switch directly to Accepted bucket tab
            });
            _fetchLeads();
            AppSnackBar.showSuccess(
              context,
              message: state.message,
            );
          }
          if (state is HomeRejectLeadSuccessState) {
            setState(() => isButtonLoading = false);
            _fetchLeads();
            AppSnackBar.showInfo(
              context,
              message: state.message,
            );
          }
          if (state is HomeAcceptLeadErrorState) {
            setState(() => isButtonLoading = false);
            AppSnackBar.showError(
              context,
              message: state.error,
            );
          }
          if (state is HomeErrorState) {
            setState(() {
              isLoading = false;
              isLoadingMore = false;
            });
            AppSnackBar.showError(
              context,
              message: state.error,
            );
          }
        },
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: homeGradientBg,
              body: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [softPinkBg, homeGradientBg, Colors.white],
                    stops: const [0.0, 0.3, 1.0],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        _buildHeader(),
                        if (profileModel.subscriptionStatus == 'expired') ...[
                          const SizedBox(height: 12),
                          _buildExpiredSubscriptionBanner(),
                        ],
                        const SizedBox(height: 18),
                        _buildMetricsRow(),
                        const SizedBox(height: 18),
                        _buildToggleButton(),
                        const SizedBox(height: 16),
                        Expanded(
                          child: RefreshIndicator(
                            color: crimsonRed,
                            backgroundColor: Colors.white,
                            onRefresh: _onRefresh,
                            child: _buildBody(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ─── Expired Subscription Banner ───────────────────
  Widget _buildExpiredSubscriptionBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: crimsonRed.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: crimsonRed, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your subscription has expired. Renew to receive new leads.',
              style: GoogleFonts.poppins(
                color: blackText,
                fontSize: 11.5 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute(
                      builder: (_) =>
                          Subscription(subscriptionId: profileModel.categoryId),
                    ),
                  )
                  .then((_) => _fetchLeads());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: crimsonRed,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: const Size(0, 32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Renew',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 11.5 / Constant.getTextScale(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Header Widget ───────────────────
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: crimsonRed,
              child: Text(
                profileModel.name.isNotEmpty
                    ? _getInitials(profileModel.name)
                    : 'MS',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.formatString(AppLocale.welcome, []),
                  style: GoogleFonts.poppins(
                    color: coralCaption,
                    fontSize: 10 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  profileModel.name,
                  style: GoogleFonts.poppins(
                    color: blackText,
                    fontSize: 16 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
        Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: isOnline
                    ? const Color(0xFFFFF0F3)
                    : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isOnline ? lightPinkBorder : const Color(0xFFE5E7EB),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isOnline ? crimsonRed : Colors.black).withValues(
                      alpha: isOnline ? 0.12 : 0.04,
                    ),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeInOut,
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isOnline ? crimsonRed : Colors.grey.shade600,
                      shape: BoxShape.circle,
                      boxShadow: isOnline
                          ? [
                              BoxShadow(
                                color: crimsonRed.withValues(alpha: 0.6),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ]
                          : [],
                    ),
                  ),
                  const SizedBox(width: 7),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SizeTransition(
                              sizeFactor: animation,
                              axis: Axis.horizontal,
                              axisAlignment: -1.0,
                              child: child,
                            ),
                          );
                        },
                    child: Text(
                      isOnline
                          ? context.formatString(AppLocale.online, [])
                          : context.formatString(AppLocale.offline, []),
                      key: ValueKey<bool>(isOnline),
                      style: GoogleFonts.poppins(
                        color: isOnline ? crimsonRed : Colors.grey.shade700,
                        fontSize: 12 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ─── Metrics Row Widget ───────────────────
  Widget _buildMetricsRow() {
    final int pending = leads
        .where((l) => l.workStatus == 'pending' || l.workStatus == 'review')
        .length;
    final int accepted = leads
        .where((l) => l.workStatus == 'active' || l.workStatus == 'on_going')
        .length;
    final int completed = leads.where((l) => l.workStatus == 'close').length;

    return Row(
      children: [
        Expanded(
          child: _buildMetricsCard(
            context.formatString(AppLocale.totalLeads, []),
            "${leads.length}",
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetricsCard(
            context.formatString(AppLocale.pending, []),
            selectedIndex == 0 ? "$pending" : "-",
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetricsCard(
            selectedIndex == 1
                ? context.formatString(AppLocale.accepted, [])
                : context.formatString(AppLocale.completed, []),
            selectedIndex == 1
                ? "$accepted"
                : selectedIndex == 2
                ? "$completed"
                : "-",
          ),
        ),
      ],
    );
  }

  Widget _buildMetricsCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: lightPinkBorder),
        boxShadow: [
          BoxShadow(
            color: crimsonRed.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              color: coralCaption,
              fontSize: 9.5 / Constant.getTextScale(context),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: crimsonRed,
              fontSize: 18 / Constant.getTextScale(context),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Toggle Button Widget ───────────────────
  Widget _buildToggleButton() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: lightPinkBorder),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: crimsonRed.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildToggleItem(context.formatString(AppLocale.pending, []), 0),
          _buildToggleItem(context.formatString(AppLocale.accepted, []), 1),
          _buildToggleItem(context.formatString(AppLocale.completed, []), 2),
        ],
      ),
    );
  }

  Widget _buildToggleItem(String title, int index) {
    final isSelected = selectedIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (selectedIndex != index) {
            setState(() {
              selectedIndex = index;
            });
            _fetchLeads();
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? crimsonRed : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            title,
            style: GoogleFonts.poppins(
              color: isSelected ? Colors.white : greyText,
              fontSize: 13 / Constant.getTextScale(context),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // ─── Body Switcher ───────────────────
  Widget _buildBody() {
    if (isLoading) {
      return _buildShimmer();
    }
    if (leads.isEmpty) {
      return _buildEmptyState();
    }
    return _buildContent();
  }

  // ─── Main Content ───────────────────
  Widget _buildContent() {
    // +1 for the bottom loader/end indicator row
    final int itemCount = leads.length + 1;

    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: itemCount,
      padding: const EdgeInsets.only(bottom: 20, top: 4),
      itemBuilder: (context, index) {
        // Last item = pagination footer
        if (index == leads.length) {
          return _buildPaginationFooter();
        }
        final lead = leads[index];
        return _buildLeadCard(lead, index);
      },
    );
  }

  // ─── Pagination Footer ───────────────────
  Widget _buildPaginationFooter() {
    if (isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(crimsonRed),
            ),
          ),
        ),
      );
    }

    if (_currentPage >= _totalPages && leads.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            'All leads loaded',
            style: GoogleFonts.poppins(
              color: greyText,
              fontSize: 12 / Constant.getTextScale(context),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  // ─── Lead Card Component ───────────────────
  Widget _buildLeadCard(LeadModel lead, int index) {
    // ─── Work Status Badge ───
    final String status = lead.workStatus;
    Color statusColor;
    Color statusBg;
    Color statusBorder;
    String statusLabel;

    switch (status) {
      case 'on_going':
        statusColor = const Color(0xFF1565C0);
        statusBg = const Color(0xFFE3F2FD);
        statusBorder = const Color(0xFF90CAF9);
        statusLabel = 'Ongoing';
        break;
      case 'close':
        statusColor = const Color(0xFF2E7D32);
        statusBg = const Color(0xFFE8F5E9);
        statusBorder = const Color(0xFFA5D6A7);
        statusLabel = 'Completed';
        break;
      case 'active':
        statusColor = const Color(0xFFE65100);
        statusBg = const Color(0xFFFFF3E0);
        statusBorder = const Color(0xFFFFCC80);
        statusLabel = 'Accepted';
        break;
      default: // 'pending' or 'review' (incoming broadcast lead)
        statusColor = crimsonRed;
        statusBg = softPinkBg;
        statusBorder = lightPinkBorder;
        statusLabel = 'New Lead';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: lightPinkBorder),
        boxShadow: [
          BoxShadow(
            color: crimsonRed.withValues(alpha: 0.07),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Row 1: Avatar + Name + Status Badge ───
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: crimsonRed,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: crimsonRed.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  _getInitials(lead.customerName),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 15 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lead.customerName.isNotEmpty
                          ? lead.customerName
                          : 'Customer',
                      style: GoogleFonts.poppins(
                        fontSize: 15 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w700,
                        color: blackText,
                      ),
                    ),
                    if ((lead.secondaryName != null &&
                            lead.secondaryName!.isNotEmpty) ||
                        (lead.serviceName != null &&
                            lead.serviceName!.isNotEmpty)) ...[
                      const SizedBox(height: 2),
                      Text(
                        (lead.secondaryName != null &&
                                lead.secondaryName!.isNotEmpty)
                            ? lead.secondaryName!
                            : lead.serviceName!,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5 / Constant.getTextScale(context),
                          color: greyText,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              // ─── Status Badge ───
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: statusBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      statusLabel,
                      style: GoogleFonts.poppins(
                        color: statusColor,
                        fontSize: 11 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // ─── Order ID ───
          if (lead.orderId.isNotEmpty)
            Text(
              'Order #${lead.orderId}',
              style: GoogleFonts.poppins(
                fontSize: 11 / Constant.getTextScale(context),
                color: greyText,
                fontWeight: FontWeight.w500,
              ),
            ),
          const SizedBox(height: 10),
          // ─── Row 2: Amount + Date & Time ───
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                lead.amount > 0
                    ? '\u20B9${lead.amount.toStringAsFixed(0)}'
                    : '\u20B9--',
                style: GoogleFonts.poppins(
                  fontSize: 17 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w800,
                  color: crimsonRed,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (lead.date.isNotEmpty)
                    Text(
                      lead.date,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5 / Constant.getTextScale(context),
                        color: blackText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (lead.time.isNotEmpty)
                    Text(
                      lead.time,
                      style: GoogleFonts.poppins(
                        fontSize: 11 / Constant.getTextScale(context),
                        color: greyText,
                      ),
                    ),
                ],
              ),
            ],
          ),
          // ─── Address ───
          if (lead.fullAddress != null && lead.fullAddress!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.location_on_rounded, size: 13, color: greyText),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    lead.fullAddress!,
                    style: GoogleFonts.poppins(
                      fontSize: 11 / Constant.getTextScale(context),
                      color: greyText,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          // ─── Action Row 1: Broadcasted Pending Lead (Accept / Decline) ───
          if (status == 'pending' || status == 'review') ...[
            const SizedBox(height: 12),
            Container(height: 1, color: shimmerBaseColor),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton(
                      onPressed: isButtonLoading
                          ? null
                          : () {
                              NotificationService.stopBell();
                              homeBloc.add(
                                HomeRejectLeadEvent(bookingId: lead.id),
                              );
                            },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: crimsonRed,
                        side: BorderSide(color: lightPinkBorder, width: 1.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Decline',
                        style: GoogleFonts.poppins(
                          fontSize: 13 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w600,
                          color: crimsonRed,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: isButtonLoading
                          ? null
                          : () {
                              NotificationService.stopBell();
                              homeBloc.add(
                                HomeAcceptLeadEvent(bookingId: lead.id),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        disabledBackgroundColor: const Color(0xFFA5D6A7),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: isButtonLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.check_circle_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                      label: Text(
                        isButtonLoading ? 'Accepting...' : 'Accept Lead',
                        style: GoogleFonts.poppins(
                          fontSize: 13.5 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          // ─── Action Row 2: Accepted Lead in Partner Bucket ('active' -> Start Work) ───
          if (status == 'active') ...[
            const SizedBox(height: 12),
            Container(height: 1, color: shimmerBaseColor),
            const SizedBox(height: 12),
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    AppSnackBar.showInfo(
                      context,
                      message:
                          "Calling ${lead.customerName} (${lead.clientPhone})",
                    );
                  },
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: softPinkBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: lightPinkBorder, width: 1.2),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.phone_rounded,
                        color: crimsonRed,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SlideToConfirmButton(
                    label: "Slide to Start Work",
                    onConfirmed: () {
                      homeBloc.add(HomeStartBookingEvent(bookingId: lead.id));
                    },
                  ),
                ),
              ],
            ),
          ],
          // ─── Finish Button (only for ongoing) ───
          if (status == 'on_going') ...[
            const SizedBox(height: 12),
            Container(height: 1, color: shimmerBaseColor),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: isButtonLoading
                    ? null
                    : () {
                        homeBloc.add(
                          HomeFinishBookingEvent(bookingId: lead.id),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  disabledBackgroundColor: const Color(0xFF90CAF9),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: isButtonLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.check_circle_outline_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                label: Text(
                  isButtonLoading ? 'Finishing...' : 'Finish Task',
                  style: GoogleFonts.poppins(
                    fontSize: 14 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
          // ─── Bill Receipt Row (Preview & Download PDF) ───
          if (lead.canViewReceipt) ...[
            const SizedBox(height: 10),
            Container(height: 1, color: shimmerBaseColor),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: OutlinedButton.icon(
                      onPressed: () => _previewPartnerReceipt(lead),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: blackText,
                        side: BorderSide(color: appGreyBorderColor, width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: Icon(Icons.visibility_outlined, size: 16, color: blackText),
                      label: Text(
                        'Preview Bill',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w600,
                          color: blackText,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: OutlinedButton.icon(
                      onPressed: () => _downloadPartnerReceiptPdf(lead),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: crimsonRed,
                        side: BorderSide(color: lightPinkBorder, width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: Icon(Icons.download_rounded, size: 16, color: crimsonRed),
                      label: Text(
                        'Download PDF',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w600,
                          color: crimsonRed,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _previewPartnerReceipt(LeadModel lead) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final url =
        '${AppConstants.appApiLink}/bookings/${lead.id}/receipt/preview?token=${Uri.encodeComponent(token)}';
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AppWebViewScreen(
          title: 'Receipt #${lead.orderId.isNotEmpty ? lead.orderId : lead.id}',
          url: url,
        ),
      ),
    );
  }

  Future<void> _downloadPartnerReceiptPdf(LeadModel lead) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final url = Uri.parse(
        '${AppConstants.appApiLink}/bookings/${lead.id}/receipt/download?token=${Uri.encodeComponent(token)}',
      );
      if (mounted) {
        AppSnackBar.showInfo(context, message: 'Downloading PDF Bill Receipt...');
      }
      final res = await http.get(url, headers: {'Authorization': 'Bearer $token'});
      if (res.statusCode == 200) {
        Directory? dir;
        if (Platform.isAndroid) {
          dir = Directory('/storage/emulated/0/Download');
          if (!await dir.exists()) {
            dir = await getExternalStorageDirectory();
          }
        }
        dir ??= await getApplicationDocumentsDirectory();
        final fileName =
            'OKJI-Receipt-${lead.orderId.isNotEmpty ? lead.orderId : lead.id}.pdf';
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(res.bodyBytes);
        if (mounted) {
          AppSnackBar.showSuccess(
            context,
            message: 'Saved $fileName to Downloads!',
          );
        }
      } else {
        if (mounted) {
          AppSnackBar.showError(context, message: 'Failed to download PDF receipt');
        }
      }
    } catch (e) {
      if (mounted) {
        AppSnackBar.showError(context, message: 'Download error: $e');
      }
    }
  }

  // ─── OTP Popup: Close Button ───────────────────
  Widget _buildOtpCloseButton(BuildContext dialogContext) {
    return Positioned(
      top: 12,
      right: 12,
      child: GestureDetector(
        onTap: () => Navigator.of(dialogContext).pop(),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: softPinkBg,
            shape: BoxShape.circle,
            border: Border.all(color: lightPinkBorder, width: 1),
          ),
          child: Icon(Icons.close_rounded, size: 18, color: crimsonRed),
        ),
      ),
    );
  }

  // ─── OTP Popup: Top Icon Badge ───────────────────
  Widget _buildOtpIcon() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: softPinkBg,
        shape: BoxShape.circle,
        border: Border.all(color: lightPinkBorder, width: 1.5),
      ),
      child: Center(
        child: Icon(
          Icons.play_circle_outline_rounded,
          color: crimsonRed,
          size: 34,
        ),
      ),
    );
  }

  // ─── OTP Popup: Header (Title & Subtitle) ───────────────────
  Widget _buildOtpHeader({StartBookingModel? bookingModel}) {
    final String client =
        bookingModel != null && bookingModel.clientName.isNotEmpty
        ? bookingModel.clientName
        : "customer";

    return Column(
      children: [
        Text(
          "Start Work Verification",
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: blackText,
            fontSize: 18 / Constant.getTextScale(context),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          "Ask $client for the 4-digit OTP to start the work",
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: greyText,
            fontSize: 13 / Constant.getTextScale(context),
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  // ─── OTP Popup: 4-Digit Pinput Field ───────────────────
  Widget _buildOtpInputField(
    TextEditingController controller,
    FocusNode focusNode,
    ValueChanged<String> onChanged,
    VoidCallback onCompleted,
  ) {
    final defaultPinTheme = PinTheme(
      width: 54,
      height: 54,
      textStyle: GoogleFonts.poppins(
        fontSize: 20 / Constant.getTextScale(context),
        fontWeight: FontWeight.w700,
        color: blackText,
      ),
      decoration: BoxDecoration(
        color: softPinkContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: lightPinkBorder, width: 1.2),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: crimsonRed, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: crimsonRed.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: BoxDecoration(
        color: softPinkContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: crimsonRed, width: 1.2),
      ),
    );

    final errorPinTheme = defaultPinTheme.copyWith(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: redText, width: 1.5),
      ),
    );

    return Pinput(
      length: 4,
      controller: controller,
      focusNode: focusNode,
      autofocus: true,
      defaultPinTheme: defaultPinTheme,
      focusedPinTheme: focusedPinTheme,
      submittedPinTheme: submittedPinTheme,
      errorPinTheme: errorPinTheme,
      cursor: Container(width: 2, height: 20, color: crimsonRed),
      onChanged: onChanged,
      onCompleted: (_) => onCompleted(),
    );
  }

  // ─── OTP Popup: Error Message ───────────────────
  Widget _buildOtpErrorMessage(String errorMessage) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error_outline, color: redText, size: 16),
        const SizedBox(width: 6),
        Text(
          errorMessage,
          style: GoogleFonts.poppins(
            color: redText,
            fontSize: 12 / Constant.getTextScale(context),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ─── OTP Popup: Submit Button ───────────────────
  Widget _buildOtpSubmitButton({
    required bool isSubmitting,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: isSubmitting ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: crimsonRed,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: isSubmitting
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "Verify & Start Work",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 15 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ─── Shimmer Loading Skeleton ───────────────────
  Widget _buildShimmer() {
    return ListView.builder(
      itemCount: 4,
      padding: const EdgeInsets.only(bottom: 20, top: 4),
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Shimmer.fromColors(
            baseColor: shimmerBaseColor,
            highlightColor: Colors.white,
            child: Container(
              height: 140,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        );
      },
    );
  }

  // ─── Empty State Widget ───────────────────
  Widget _buildEmptyState() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: softPinkBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.inbox_outlined, size: 48, color: crimsonRed),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.formatString(AppLocale.noLeadsFound, []),
                    style: GoogleFonts.poppins(
                      fontSize: 16 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w600,
                      color: crimsonRed,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.formatString(AppLocale.noLeadsDesc, []),
                    style: GoogleFonts.poppins(
                      fontSize: 12 / Constant.getTextScale(context),
                      color: textGrey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Slide To Confirm / Accept Button Widget ───────────────────
class _SlideToConfirmButton extends StatefulWidget {
  final VoidCallback onConfirmed;
  final String label;

  const _SlideToConfirmButton({
    required this.onConfirmed,
    this.label = "Slide to Confirm",
  });

  @override
  State<_SlideToConfirmButton> createState() => _SlideToConfirmButtonState();
}

class _SlideToConfirmButtonState extends State<_SlideToConfirmButton>
    with SingleTickerProviderStateMixin {
  double _dragPosition = 0.0;
  late AnimationController _resetController;
  late Animation<double> _resetAnimation;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _resetAnimation =
        Tween<double>(begin: 0.0, end: 0.0).animate(
          CurvedAnimation(parent: _resetController, curve: Curves.easeOutCubic),
        )..addListener(() {
          setState(() {
            _dragPosition = _resetAnimation.value;
          });
        });
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _reset() {
    _resetAnimation = Tween<double>(begin: _dragPosition, end: 0.0).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.easeOutCubic),
    );
    _resetController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double buttonHeight = 46.0;
        const double thumbSize = 38.0;
        const double thumbPadding = 4.0;
        final double maxDrag =
            constraints.maxWidth - thumbSize - (thumbPadding * 2);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragUpdate: (details) {
            setState(() {
              _dragPosition = (_dragPosition + details.delta.dx).clamp(
                0.0,
                maxDrag,
              );
            });
          },
          onHorizontalDragEnd: (details) {
            if (_dragPosition >= maxDrag * 0.55) {
              _reset();
              widget.onConfirmed();
            } else {
              _reset();
            }
          },
          child: Container(
            height: buttonHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFF091E3E),
                  Color(0xFF0F2F60),
                  Color(0xFF0A2246),
                ],
              ),
              borderRadius: BorderRadius.circular(buttonHeight / 2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF091E3E).withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                // Center Label
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 13 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
                // Draggable Thumb Slider
                Positioned(
                  left: thumbPadding + _dragPosition,
                  child: Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF00B4D8),
                          Color(0xFF0077B6),
                          Color(0xFF03045E),
                        ],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0077B6).withValues(alpha: 0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.8),
                            width: 1.5,
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
