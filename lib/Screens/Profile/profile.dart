import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji_partner_service/Constant/api.dart';
import 'package:okji_partner_service/Constant/appLocale.dart';
import 'package:okji_partner_service/Constant/colors.dart';
import 'package:okji_partner_service/Constant/constants.dart';
import 'package:okji_partner_service/Model/ProfileModel.dart';
import 'package:okji_partner_service/Screens/Auth/Login/login.dart';
import 'package:okji_partner_service/Screens/Auth/ProfileSetup/profileSetup.dart';
import 'package:okji_partner_service/Screens/Profile/Language/language.dart';
// import 'package:okji_partner_service/Screens/Profile/ProfileSetting/profileSetting.dart';
import 'package:okji_partner_service/Screens/Profile/Subscription/subscription.dart';
import 'package:okji_partner_service/Screens/Profile/profileBloc.dart';
import 'package:okji_partner_service/Widgets/appWebViewScreen.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  bool isHireMode = false;
  bool isLoading = false;

  ProfileModel profileModel = ProfileModel.object();

  ProfileBloc profileBloc = ProfileBloc();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    profileBloc.add(ProfileLoadEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => profileBloc,
      child: BlocListener<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileLoadingState) {
            isLoading = true;
          }

          if (state is ProfileLoadedState) {
            isLoading = false;
            profileModel = state.profileModel;
          }

          if (state is ProfileNavigateToWebViewState) {
            Navigator.push(
              context,
              PageTransition(
                type: PageTransitionType.fade,
                child: AppWebViewScreen(
                  title: state.title,
                  url: state.url,
                ),
              ),
            );
          }
        },
        child: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: Colors.white,
              body: Stack(
                children: [
                  // Background Gradient
                  Container(
                    height: MediaQuery.of(context).size.height * 0.4,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFFFF0E5), Colors.white],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  SafeArea(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          // App Bar equivalent
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const SizedBox(
                                  width: 48,
                                ), // to balance the bell icon
                                Text(
                                  context.formatString(
                                    AppLocale.profileTitle,
                                    [],
                                  ),
                                  style: GoogleFonts.poppins(
                                    fontSize:
                                        20 / Constant.getTextScale(context),
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: const BoxDecoration(
                                    color: Colors.transparent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.notifications_none,
                                    color: Colors.transparent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),

                          // ─── Profile Image ───────────────────
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 15,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 46,
                              backgroundColor: const Color(0xFFE2D3C4),
                              child: profileModel.avatar.isNotEmpty
                                  ? ClipOval(
                                      child: Image.network(
                                        profileModel.avatar,
                                        width: 92,
                                        height: 92,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            _buildAvatarFallback(),
                                        loadingBuilder: (_, child, progress) {
                                          if (progress == null) return child;
                                          return const CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          );
                                        },
                                      ),
                                    )
                                  : _buildAvatarFallback(),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Name
                          Text(
                            profileModel.name.isNotEmpty
                                ? profileModel.name
                                : "Partner",
                            style: GoogleFonts.poppins(
                              fontSize: 22 / Constant.getTextScale(context),
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          if (profileModel.categoryName.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              profileModel.categoryName,
                              style: GoogleFonts.poppins(
                                fontSize: 14 / Constant.getTextScale(context),
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFD94B58),
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),

                          // Phone Number
                          if (profileModel.phone.isNotEmpty)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.phone_outlined,
                                  size: 15,
                                  color: Colors.grey.shade500,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  profileModel.phone.startsWith("+91")
                                      ? profileModel.phone
                                      : "+91 ${profileModel.phone}",
                                  style: GoogleFonts.poppins(
                                    fontSize:
                                        13 / Constant.getTextScale(context),
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 20),

                          // General Settings
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.formatString(AppLocale.general, []),
                                  style: GoogleFonts.poppins(
                                    fontSize:
                                        13 / Constant.getTextScale(context),
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                // _buildSettingsRow(
                                //   icon: Icons.person_outline,
                                //   title: context.formatString(
                                //     AppLocale.profileSetting,
                                //     [],
                                //   ),
                                //   onTap: () {
                                //     Navigator.push(
                                //       context,
                                //       PageTransition(
                                //         type: PageTransitionType.fade,
                                //         child: const ProfileSetting(),
                                //       ),
                                //     );
                                //   },
                                // ),
                                _buildSettingsRow(
                                  icon: Icons.subscriptions_outlined,
                                  title: context.formatString(
                                    AppLocale.subscription,
                                    [],
                                  ),
                                  isHighlighted: true,
                                  onTap: () {
                                    _handleSubscriptionTap();
                                  },
                                ),
                                _buildSettingsRow(
                                  icon: Icons.language,
                                  title: context.formatString(
                                    AppLocale.language,
                                    [],
                                  ),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      PageTransition(
                                        type: PageTransitionType.fade,
                                        child: const Language(),
                                      ),
                                    );
                                  },
                                ),
                                _buildSettingsRow(
                                  icon: Icons.description_outlined,
                                  title: context.formatString(
                                    AppLocale.termsAndConditions,
                                    [],
                                  ),
                                  onTap: () {
                                    profileBloc.add(
                                      ProfileOpenWebViewEvent(
                                        title: context.formatString(
                                          AppLocale.termsAndConditions,
                                          [],
                                        ),
                                        url: AppConstants.termsAndConditionsUrl,
                                      ),
                                    );
                                  },
                                ),
                                _buildSettingsRow(
                                  icon: Icons.privacy_tip_outlined,
                                  title: context.formatString(
                                    AppLocale.privacyPolicy,
                                    [],
                                  ),
                                  onTap: () {
                                    profileBloc.add(
                                      ProfileOpenWebViewEvent(
                                        title: context.formatString(
                                          AppLocale.privacyPolicy,
                                          [],
                                        ),
                                        url: AppConstants.privacyPolicyUrl,
                                      ),
                                    );
                                  },
                                ),
                                // _buildSettingsRow(
                                //   icon: Icons.account_balance_wallet_outlined,
                                //   title: context.formatString(
                                //     AppLocale.manageWithdrawals,
                                //     [],
                                //   ),
                                // ),
                                _buildSettingsRow(
                                  icon: Icons.logout,
                                  title: context.formatString(
                                    AppLocale.logoutLabel,
                                    [],
                                  ),
                                  onTap: () {
                                    _showLogoutConfirmationDialog(context);
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
  // ─── Avatar Fallback ─────────────────────────────────────────
  Widget _buildAvatarFallback() {
    final String initial = profileModel.name.isNotEmpty
        ? profileModel.name[0].toUpperCase()
        : '';
    return initial.isNotEmpty
        ? Text(
            initial,
            style: GoogleFonts.poppins(
              fontSize: 36 / Constant.getTextScale(context),
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          )
        : const Icon(Icons.person, size: 50, color: Colors.white);
  }

  Widget _buildSettingsRow({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
    bool isHighlighted = false,
  }) {
    final Color highlightColor = Colors.pink;

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Container(
          padding: isHighlighted
              ? const EdgeInsets.symmetric(horizontal: 16, vertical: 12)
              : const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: isHighlighted ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isHighlighted
                ? [
                    BoxShadow(
                      color: highlightColor.withOpacity(0.15),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 22,
                color: isHighlighted ? highlightColor : Colors.black87,
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 15 / Constant.getTextScale(context),
                  fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
                  color: isHighlighted ? highlightColor : Colors.black87,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_forward_ios,
                size: 15,
                color: isHighlighted ? highlightColor : Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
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
                    color: appRedColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.logout, color: appRedColor, size: 28),
                ),
                const SizedBox(height: 16),
                Text(
                  context.formatString(AppLocale.logoutLabel, []),
                  style: GoogleFonts.poppins(
                    fontSize: 18 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w600,
                    color: blackText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.formatString(AppLocale.logoutConfirm, []),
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
                        onPressed: () async {
                          Navigator.pop(context);

                          // 1️⃣ Clear local user session data (preserve fcmToken & language)
                          final prefs = await SharedPreferences.getInstance();
                          final fcmToken = prefs.getString('fcmToken');
                          final language = prefs.getString('language');
                          await prefs.clear();
                          if (fcmToken != null)
                            await prefs.setString('fcmToken', fcmToken);
                          if (language != null)
                            await prefs.setString('language', language);

                          if (!context.mounted) return;

                          // 2️⃣ Navigate to login screen and remove all routes
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const Login(),
                            ),
                            (route) => false,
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
                          context.formatString(AppLocale.logoutLabel, []),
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

  void _handleSubscriptionTap() async {
    if (isLoading) return;

    final status = profileModel.onboardingStatus.trim().toLowerCase();
    bool isCompleted = (status == 'step_5' || status == 'completed');

    if (!isCompleted) {
      final prefs = await SharedPreferences.getInstance();
      final savedStep = prefs.getString('stepFive')?.trim().toLowerCase();
      if (savedStep == 'step_5' || savedStep == 'completed') {
        isCompleted = true;
      }
    }

    if (!mounted) return;

    if (isCompleted) {
      Navigator.push(
        context,
        PageTransition(
          type: PageTransitionType.fade,
          child: Subscription(
            subscriptionId: profileModel.categoryId,
          ),
        ),
      );
    } else {
      _showProfileIncompleteDialog(context);
    }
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
