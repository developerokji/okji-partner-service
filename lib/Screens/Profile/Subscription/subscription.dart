import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji_partner_service/Constant/appLocale.dart';
import 'package:okji_partner_service/Constant/colors.dart';
import 'package:okji_partner_service/Constant/constants.dart';
import 'package:okji_partner_service/Model/SubscriptionOptionModel.dart';
import 'package:okji_partner_service/Screens/Auth/ProfileSetup/profileSetup.dart';
import 'package:okji_partner_service/Screens/Profile/Subscription/subscriptionBloc.dart';
import 'package:okji_partner_service/Services/cashfreeService.dart';
import 'package:okji_partner_service/Widgets/appSnackBar.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

class Subscription extends StatefulWidget {
  final int subscriptionId;
  const Subscription({super.key, required this.subscriptionId});

  @override
  State<Subscription> createState() => _SubscriptionState();
}

class _SubscriptionState extends State<Subscription> {
  // ─── State Variables ──────────────────────────────────────────
  final SubscriptionBloc _subscriptionBloc = SubscriptionBloc();
  bool _isLoading = true;
  bool _isButtonLoading = false;
  bool _isVerifying = false;
  int _selectedIndex = 0;
  SubscriptionOptionModel? _subscriptionData;

  @override
  void initState() {
    super.initState();
    _subscriptionBloc.add(SubscriptionLoadEvent(widget.subscriptionId));
  }

  @override
  void dispose() {
    _subscriptionBloc.close();
    super.dispose();
  }

  // ─── Main Build ───────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _subscriptionBloc,
      child: BlocListener<SubscriptionBloc, SubscriptionState>(
        listener: (context, state) {
          // ─── Payment States ───────────────────────────────────
          if (state is PaymentSessionLoadedState) {
            setState(() => _isButtonLoading = false);
            CashfreeService.openPayment(
              session: state.paymentSession,
              onAnyResult: (orderId) {
                _subscriptionBloc.add(VerifyPaymentEvent(orderId));
              },
            );
          }

          // ─── Verification States ──────────────────────────────
          if (state is VerifyPaymentLoadingState) {
            setState(() => _isVerifying = true);
          }

          if (state is PaymentVerifiedState) {
            setState(() => _isVerifying = false);
            AppSnackBar.showSuccess(
              context,
              message: context.formatString(AppLocale.paymentConfirmed, []),
            );
            Navigator.pop(context);
          }

          if (state is PaymentVerifyErrorState) {
            setState(() => _isVerifying = false);
            AppSnackBar.showError(
              context,
              message: context.formatString(AppLocale.errorTryAgain, []),
            );
          }

          // ─── Subscription Loaded / Error ──────────────────────
          if (state is SubscriptionLoadingState) {
            setState(() => _isLoading = true);
          }

          if (state is SubscriptionLoadedState) {
            setState(() {
              _isLoading = false;
              _subscriptionData = state.subscriptionOption;
              _selectedIndex = 0;
            });
          }

          if (state is SubscriptionErrorState) {
            setState(() {
              _isLoading = false;
              _isButtonLoading = false;
            });
            AppSnackBar.showError(
              context,
              message: state.error.isNotEmpty
                  ? state.error
                  : context.formatString(AppLocale.failedInitPayment, []),
            );
          }
        },
        child: BlocBuilder<SubscriptionBloc, SubscriptionState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: Colors.white,
              body: SafeArea(
                child: _isVerifying
                    ? _buildVerifyingIndicator(context)
                    : Column(
                        children: [
                          _buildHeader(context),
                          Expanded(child: _buildBody(context)),
                          if (!_isLoading &&
                              _subscriptionData != null &&
                              _subscriptionData!.items.isNotEmpty)
                            _buildBottomBar(context),
                        ],
                      ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ─── Header ───────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: appWhiteContainer,
                shape: BoxShape.circle,
                border: Border.all(color: appGreyBorderColor),
              ),
              child: const Icon(
                Icons.chevron_left,
                color: Colors.black87,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            context.formatString(AppLocale.subscriptionTitle, []),
            style: GoogleFonts.poppins(
              fontSize: 18 / Constant.getTextScale(context),
              fontWeight: FontWeight.w600,
              color: blackText,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Body ─────────────────────────────────────────────────────
  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return _buildShimmer(context);
    }

    if (_subscriptionData == null) {
      return _buildEmptyState(context);
    }

    return _buildContent(context, _subscriptionData!);
  }

  // ─── Content ──────────────────────────────────────────────────
  Widget _buildContent(BuildContext context, SubscriptionOptionModel data) {
    final activeSubscription = data.subscription;
    final hasActivePlan =
        activeSubscription != null && activeSubscription.hasActivePlan;
    final packages = data.items;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Top Subscribed Package Section ───────────────────
          if (hasActivePlan) ...[
            _buildActivePlanCard(context, activeSubscription),
            const SizedBox(height: 20),
          ] else ...[
            if (activeSubscription != null &&
                activeSubscription.status.toLowerCase() == 'expired') ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: softPinkBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: appRedColor.withValues(alpha: 0.4)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: appRedColor,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Subscription Expired",
                            style: GoogleFonts.poppins(
                              fontSize: 14 / Constant.getTextScale(context),
                              fontWeight: FontWeight.w700,
                              color: appRedColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            activeSubscription.planEndDate.isNotEmpty
                                ? "Your previous plan ended on ${activeSubscription.planEndDate}. Select a package below to renew and continue receiving leads."
                                : "Your subscription has expired. Select a package below to renew and continue receiving leads.",
                            style: GoogleFonts.poppins(
                              fontSize: 12 / Constant.getTextScale(context),
                              color: blackText,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            _buildPromoBanner(context),
            const SizedBox(height: 20),
          ],

          // ─── Packages Section Header ──────────────────────────
          Row(
            children: [
              Text(
                "Available Packages",
                style: GoogleFonts.poppins(
                  fontSize: 16 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w700,
                  color: blackText,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: softPinkContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "${packages.length}",
                  style: GoogleFonts.poppins(
                    fontSize: 12 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w600,
                    color: appRedColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ─── Packages List ────────────────────────────────────
          if (packages.isEmpty)
            _buildEmptyState(context)
          else
            _buildPackageList(context, packages),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ─── Active Subscribed Plan Card (Top) ────────────────────────
  Widget _buildActivePlanCard(
    BuildContext context,
    ActiveSubscriptionModel subscription,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: appLightGreenContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: appDarkGreenContainer.withValues(alpha: 0.3),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Status Badge + Expiry Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: appDarkGreenContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: Colors.white,
                      size: 13,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      subscription.status.isNotEmpty
                          ? subscription.status.toUpperCase()
                          : "ACTIVE",
                      style: GoogleFonts.poppins(
                        fontSize: 10 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: subscription.expiringSoon ? softPinkBg : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: subscription.expiringSoon
                        ? appRedColor
                        : appGreyBorderColor,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 12,
                      color: subscription.expiringSoon ? appRedColor : textGrey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      subscription.expiringSoon
                          ? "Expiring Soon (${subscription.daysUntilExpiry}d)"
                          : "${subscription.daysUntilExpiry} days left",
                      style: GoogleFonts.poppins(
                        fontSize: 11 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w600,
                        color: subscription.expiringSoon
                            ? appRedColor
                            : appNeutralGrey800TextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Message directly from API response
          Text(
            subscription.message.isNotEmpty
                ? subscription.message
                : "Active Subscription",
            style: GoogleFonts.poppins(
              fontSize: 16 / Constant.getTextScale(context),
              fontWeight: FontWeight.w700,
              color: blackText,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFD6E8D8)),
          const SizedBox(height: 10),

          // Validity Dates Row
          Row(
            children: [
              const Icon(
                Icons.date_range_outlined,
                size: 14,
                color: Colors.black54,
              ),
              const SizedBox(width: 6),
              Text(
                "Valid: ${subscription.planStartDate} to ${subscription.planEndDate}",
                style: GoogleFonts.poppins(
                  fontSize: 12 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w500,
                  color: textGrey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Promo Banner (When No Active Plan) ───────────────────────
  Widget _buildPromoBanner(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: GoogleFonts.poppins(
              fontSize: 22 / Constant.getTextScale(context),
              fontWeight: FontWeight.bold,
              color: blackText,
              height: 1.25,
            ),
            children: [
              TextSpan(text: context.formatString(AppLocale.joinLabel, [])),
              TextSpan(
                text: " ${context.formatString(AppLocale.premiumLabel, [])} ",
                style: GoogleFonts.poppins(color: appRedColor),
              ),
              TextSpan(text: context.formatString(AppLocale.nowLabel, [])),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          context.formatString(AppLocale.subscriptionDesc, []),
          style: GoogleFonts.poppins(
            fontSize: 13 / Constant.getTextScale(context),
            fontWeight: FontWeight.w400,
            color: textGrey,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  // ─── Package List ─────────────────────────────────────────────
  Widget _buildPackageList(
    BuildContext context,
    List<SubscriptionPackageModel> packages,
  ) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: packages.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final package = packages[index];
        final isSelected = _selectedIndex == index;

        return _buildPackageCard(
          context: context,
          package: package,
          index: index,
          isSelected: isSelected,
        );
      },
    );
  }

  // ─── Package Card ─────────────────────────────────────────────
  Widget _buildPackageCard({
    required BuildContext context,
    required SubscriptionPackageModel package,
    required int index,
    required bool isSelected,
  }) {
    final priceStr =
        package.packagePrice.truncateToDouble() == package.packagePrice
        ? package.packagePrice.toInt().toString()
        : package.packagePrice.toStringAsFixed(2);

    return InkWell(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? softPinkBg : appWhiteContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? appRedColor : borderGrey,
            width: isSelected ? 1.8 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Title + Radio Button
            Row(
              children: [
                Expanded(
                  child: Text(
                    package.packageName,
                    style: GoogleFonts.poppins(
                      fontSize: 16 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w700,
                      color: blackText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),

                // Selection Radio Circle
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? appRedColor : Colors.transparent,
                    border: Border.all(
                      color: isSelected ? appRedColor : appGreyBorderColor,
                      width: isSelected ? 2 : 1.5,
                    ),
                  ),
                  child: isSelected
                      ? const Center(
                          child: Icon(
                            Icons.check,
                            size: 14,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 2: Leads Details
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? softPinkContainer : appLightGreyContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt_rounded, size: 16, color: appRedColor),
                  const SizedBox(width: 4),
                  Text(
                    "${package.noOfLead} Leads",
                    style: GoogleFonts.poppins(
                      fontSize: 12 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w600,
                      color: appNeutralGrey800TextColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Row 3: Price & Category Tag
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      "₹$priceStr",
                      style: GoogleFonts.poppins(
                        fontSize: 20 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w700,
                        color: appRedColor,
                      ),
                    ),
                    if (package.noOfLead > 0) ...[
                      const SizedBox(width: 6),
                      Text(
                        "(₹${(package.packagePrice / package.noOfLead).toStringAsFixed(0)}/lead)",
                        style: GoogleFonts.poppins(
                          fontSize: 11 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w500,
                          color: textGrey,
                        ),
                      ),
                    ],
                  ],
                ),
                if (package.categoryName.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: appWhiteContainer,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: appGreyBorderColor),
                    ),
                    child: Text(
                      package.categoryName,
                      style: GoogleFonts.poppins(
                        fontSize: 11 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w500,
                        color: appNeutralGrey800TextColor,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Bottom Action Bar ────────────────────────────────────────
  Widget _buildBottomBar(BuildContext context) {
    final packages = _subscriptionData?.items ?? [];
    final selectedPkg = packages.isNotEmpty && _selectedIndex < packages.length
        ? packages[_selectedIndex]
        : null;

    final isAlreadySubscribed =
        _subscriptionData?.subscription != null &&
        _subscriptionData!.subscription!.hasActivePlan;

    final priceStr = selectedPkg != null
        ? selectedPkg.packagePrice.truncateToDouble() ==
                  selectedPkg.packagePrice
              ? selectedPkg.packagePrice.toInt().toString()
              : selectedPkg.packagePrice.toStringAsFixed(2)
        : "0";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: appWhiteContainer,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: (isAlreadySubscribed || _isButtonLoading)
              ? null
              : () async {
                  final prefs = await SharedPreferences.getInstance();
                  final savedStep =
                      prefs.getString('stepFive')?.trim().toLowerCase();
                  final isCompleted =
                      (savedStep == 'step_5' || savedStep == 'completed');
                  if (!isCompleted) {
                    if (!context.mounted) return;
                    _showProfileIncompleteDialog(context);
                    return;
                  }

                  if (!context.mounted) return;

                  if (selectedPkg != null && selectedPkg.id != 0) {
                    setState(() => _isButtonLoading = true);
                    _subscriptionBloc.add(PaymentEvent(selectedPkg.id));
                  } else {
                    AppSnackBar.showWarning(
                      context,
                      message: context.formatString(
                        AppLocale.pleaseSelectPackage,
                        [],
                      ),
                    );
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: appRedColor,
            disabledBackgroundColor: isAlreadySubscribed
                ? Colors.grey.shade400
                : appRedColor.withValues(alpha: 0.6),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: _isButtonLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : isAlreadySubscribed
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Already Subscribed",
                      style: GoogleFonts.poppins(
                        fontSize: 15 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "${context.formatString(AppLocale.payNow, [])}  •  ₹$priceStr",
                      style: GoogleFonts.poppins(
                        fontSize: 15 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // ─── Verifying Indicator ──────────────────────────────────────
  Widget _buildVerifyingIndicator(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: appRedColor),
          const SizedBox(height: 16),
          Text(
            context.formatString(AppLocale.confirmingPayment, []),
            style: GoogleFonts.poppins(
              fontSize: 14 / Constant.getTextScale(context),
              fontWeight: FontWeight.w500,
              color: textGrey,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Shimmer Loading Skeleton ─────────────────────────────────
  Widget _buildShimmer(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // Top active card shimmer
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 20),

          // Section title shimmer
          Container(
            width: 140,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 14),

          // Package cards shimmer
          for (int i = 0; i < 3; i++) ...[
            Container(
              height: 110,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  // ─── Empty State ──────────────────────────────────────────────
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              "No subscription packages available",
              style: GoogleFonts.poppins(
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w500,
                color: textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileIncompleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
          backgroundColor: appWhiteContainer,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: appRedColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.assignment_late_outlined,
                    color: appRedColor,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  context.formatString(AppLocale.profileIncompleteTitle, []),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 18 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w600,
                    color: blackText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.formatString(AppLocale.profileIncompleteDesc, []),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w400,
                    color: textGrey,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: borderGrey),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          context.formatString(AppLocale.cancelLabel, []),
                          style: GoogleFonts.poppins(
                            fontSize: 14 / Constant.getTextScale(context),
                            fontWeight: FontWeight.w500,
                            color: blackText,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            PageTransition(
                              type: PageTransitionType.fade,
                              child: const ProfileSetup(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: appRedColor,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          context.formatString(AppLocale.completeProfile, []),
                          style: GoogleFonts.poppins(
                            fontSize: 14 / Constant.getTextScale(context),
                            fontWeight: FontWeight.w600,
                            color: whiteText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
