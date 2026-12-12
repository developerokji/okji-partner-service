// import 'dart:async';
// import 'dart:io';
//
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:okji_partner_service/Constant/colors.dart';
// import 'package:okji_partner_service/Constant/constants.dart';
// import 'package:okji_partner_service/Screens/Auth/ProfileSetup/profileSetup.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:okji_partner_service/Screens/BottomNavBar/bottomNavBar.dart';
// import 'package:page_transition/page_transition.dart';
// import 'package:pinput/pinput.dart';
//
// import 'otpBloc.dart';
//
// class Otp extends StatefulWidget {
//   final String number;
//   const Otp({super.key, required this.number});
//
//   @override
//   State<Otp> createState() => _OtpState();
// }
//
// class _OtpState extends State<Otp> {
//   final Color appPrimaryColor = const Color(0xFF1A1A1A);
//   final Color appGreyBorderColor = const Color(0xFFE5E7EB);
//   final Color appRedColor = const Color(0xFFD94B58);
//   final Color appLightGreyBg = const Color(0xFFF5F6F8);
//   final Color appButtonColor = const Color(0xFF000D1D);
//
//   String role = "partner";
//
//   int secondsRemaining = 15;
//   bool canResend = false;
//   Timer? timer;
//
//   final TextEditingController otpController = TextEditingController();
//
//   String otpError = '';
//
//   bool isLoading = false;
//   bool isResentLoading = false;
//
//   OtpBloc otpBloc = OtpBloc();
//
//   void startTimer() {
//     setState(() {
//       secondsRemaining = 15;
//       canResend = false;
//     });
//
//     timer?.cancel();
//
//     timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (secondsRemaining == 0) {
//         setState(() {
//           canResend = true;
//         });
//         timer.cancel();
//       } else {
//         setState(() {
//           secondsRemaining--;
//         });
//       }
//     });
//   }
//
//   Future<String> getDeviceId() async {
//     DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
//
//     if (Platform.isAndroid) {
//       AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
//
//       // Unique Android Device ID
//       return androidInfo.id;
//     } else if (Platform.isIOS) {
//       IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
//
//       // Unique iOS Device ID
//       return iosInfo.identifierForVendor ?? "";
//     }
//
//     return "";
//   }
//
//   @override
//   void dispose() {
//     timer?.cancel();
//     otpController.dispose();
//     super.dispose();
//   }
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     startTimer();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => otpBloc,
//       child: BlocListener<OtpBloc, OtpState>(
//         listener: (context, state) {
//           if (state is OtpLoadingState) {
//             isLoading = true;
//           }
//
//           if (state is OtpResendLoadingState) {
//             isResentLoading = true;
//           }
//
//           if (state is OtpSubmitSuccessState) {
//             isLoading = false;
//             successPopUpMessage(context);
//           }
//
//           if (state is OtpSubmitErrorState) {
//             isLoading = false;
//             otpError = state.otpError;
//           }
//
//           if (state is OtpResendSuccessState) {
//             isLoading = false;
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: Text(
//                   "Otp send to your number : ${widget.number}",
//                   style: TextStyle(fontWeight: FontWeight.w500),
//                 ),
//                 backgroundColor: Colors.green,
//               ),
//             );
//           }
//
//           if (state is OtpResendErrorState) {
//             isLoading = false;
//             SnackBar(
//               content: Text("Something went wrong."),
//               backgroundColor: Colors.green,
//             );
//           }
//         },
//         child: BlocBuilder<OtpBloc, OtpState>(
//           builder: (context, state) {
//             return Scaffold(
//               backgroundColor: Colors.white,
//               appBar: AppBar(
//                 backgroundColor: Colors.transparent,
//                 elevation: 0,
//                 leading: IconButton(
//                   icon: const Icon(Icons.arrow_back, color: Colors.black),
//                   onPressed: () => Navigator.pop(context),
//                 ),
//               ),
//               // Removed complex height calculations to prevent layout breakage
//               body: SafeArea(
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 20.0),
//                   child: SingleChildScrollView(
//                     physics: const BouncingScrollPhysics(),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const SizedBox(height: 20),
//                         header(context),
//                         const SizedBox(height: 36),
//                         form(context),
//                         const SizedBox(height: 20),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//               bottomNavigationBar: SafeArea(
//                 child: Padding(
//                   padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
//                   child: button(context),
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   Widget header(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Text(
//               "Verify Your ",
//               style: GoogleFonts.poppins(
//                 fontSize: 24 / Constant.getTextScale(context),
//                 fontWeight: FontWeight.w700,
//                 color: appPrimaryColor,
//               ),
//             ),
//             Text(
//               "Number.",
//               style: GoogleFonts.poppins(
//                 fontSize: 24 / Constant.getTextScale(context),
//                 fontWeight: FontWeight.w700,
//                 color: appRedColor,
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 10),
//         RichText(
//           text: TextSpan(
//             style: GoogleFonts.poppins(
//               fontSize: 12 / Constant.getTextScale(context),
//               color: Colors.grey.shade500,
//               height: 1.4,
//             ),
//             children: [
//               const TextSpan(text: "Enter the 4-digit code sent to "),
//               TextSpan(
//                 text: "+91 ${widget.number}",
//                 style: GoogleFonts.albertSans(
//                   color: appPrimaryColor,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget form(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         otpTextField(context),
//         const SizedBox(height: 20),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           decoration: BoxDecoration(
//             color: appLightGreyBg,
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Row(
//             children: [
//               Icon(Icons.info_outline, color: appPrimaryColor, size: 20),
//
//               const SizedBox(width: 10),
//
//               Expanded(
//                 child: canResend
//                     ? InkWell(
//                         onTap: () {
//                           otpError = '';
//
//                           otpBloc.add(OtpResendSubmitEvent(widget.number));
//
//                           startTimer();
//                         },
//                         child: RichText(
//                           text: TextSpan(
//                             style: GoogleFonts.albertSans(
//                               fontSize: 12 / Constant.getTextScale(context),
//                               color: appPrimaryColor,
//                             ),
//                             children: [
//                               const TextSpan(
//                                 text: "Didn’t receive the code?  ",
//                               ),
//                               TextSpan(
//                                 text: "Resend Code",
//                                 style: GoogleFonts.albertSans(
//                                   color: appRedColor,
//                                   fontSize: 14 / Constant.getTextScale(context),
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       )
//                     : Text(
//                         "Resend OTP in $secondsRemaining sec",
//                         style: GoogleFonts.albertSans(
//                           color: Colors.grey.shade700,
//                           fontSize: 13 / Constant.getTextScale(context),
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget otpTextField(BuildContext context) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Pinput(
//           length: 4,
//           controller: otpController,
//           defaultPinTheme: PinTheme(
//             width: 55,
//             height: 55,
//             textStyle: GoogleFonts.albertSans(
//               fontSize: 22 / Constant.getTextScale(context),
//               fontWeight: FontWeight.w700,
//               color: appPrimaryColor,
//             ),
//             decoration: BoxDecoration(
//               color: appLightGreyBg.withOpacity(0.5),
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: appGreyBorderColor),
//             ),
//           ),
//           focusedPinTheme: PinTheme(
//             width: 55,
//             height: 55,
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: appPrimaryColor, width: 1.5),
//             ),
//           ),
//         ),
//         if (otpError.isEmpty) const SizedBox(height: 8),
//         Text(
//           otpError,
//           style: GoogleFonts.plusJakartaSans(
//             color: redText,
//             fontSize: 12 / Constant.getTextScale(context),
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget button(BuildContext context) {
//     return SizedBox(
//       height: 52,
//       width: double.infinity,
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: const Color(0xFF001A2C),
//           elevation: 0,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//         ),
//         onPressed: () async {
//           otpError = '';
//           String deviceId = await getDeviceId();
//           otpBloc.add(
//             OtpSubmitEvent(widget.number, otpController.text, role, deviceId),
//           );
//         },
//         child: isLoading
//             ? const SizedBox(
//                 height: 20,
//                 width: 20,
//                 child: CircularProgressIndicator(
//                   color: Colors.white,
//                   strokeWidth: 2,
//                 ),
//               )
//             : Text(
//                 "Verify OTP",
//                 style: GoogleFonts.albertSans(
//                   fontSize: 16 / Constant.getTextScale(context),
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//       ),
//     );
//   }
//
//   successPopUpMessage(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           insetPadding: EdgeInsets.only(left: 25, right: 25),
//           backgroundColor: Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(18),
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Image.asset(
//                 'Images/Sticker.png',
//                 height: MediaQuery.of(context).size.height * 0.1,
//                 width: MediaQuery.of(context).size.height * 0.1,
//               ),
//               const SizedBox(height: 10),
//               Text(
//                 "Login Successful",
//                 style: TextStyle(
//                   color: Colors.green,
//                   fontSize: 20 / Constant.getTextScale(context),
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//               const SizedBox(height: 10),
//               Text(
//                 'You’ve been successfully logged in.',
//                 style: TextStyle(
//                   color: Colors.grey,
//                   fontSize: 14 / Constant.getTextScale(context),
//                   fontWeight: FontWeight.w600,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//         );
//       },
//     );
//
//     Future.delayed(const Duration(seconds: 2), () {
//       if (Navigator.canPop(context)) {
//         Navigator.pushAndRemoveUntil(
//           context,
//           PageTransition(
//             // child: BottomNavBar(selectedIndex: 0),
//             child: ProfileSetup(),
//             type: PageTransitionType.fade,
//           ),
//           (route) => false,
//         );
//       }
//     });
//   }
// }

import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji_partner_service/Constant/appLocale.dart';
import 'package:okji_partner_service/Constant/colors.dart';
import 'package:okji_partner_service/Constant/constants.dart';
import 'package:okji_partner_service/Screens/Auth/ProfileSetup/profileSetup.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:okji_partner_service/Screens/BottomNavBar/bottomNavBar.dart';
import 'package:okji_partner_service/Widgets/appSnackBar.dart';
import 'package:page_transition/page_transition.dart';
import 'package:pinput/pinput.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'otpBloc.dart';

class Otp extends StatefulWidget {
  final String number;
  const Otp({super.key, required this.number});

  @override
  State<Otp> createState() => _OtpState();
}

class _OtpState extends State<Otp> {
  final Color appPrimaryColor = const Color(0xFF1A1A1A);
  final Color appGreyBorderColor = const Color(0xFFE5E7EB);
  final Color appRedColor = const Color(0xFFD94B58);
  final Color appLightGreyBg = const Color(0xFFF5F6F8);

  String role = "partner";

  int secondsRemaining = 15;
  bool canResend = false;
  Timer? timer;

  final TextEditingController otpController = TextEditingController();

  String otpError = '';

  bool isLoading = false;
  bool isResentLoading = false;

  OtpBloc otpBloc = OtpBloc();

  void startTimer() {
    setState(() {
      secondsRemaining = 15;
      canResend = false;
    });

    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining == 0) {
        setState(() {
          canResend = true;
        });
        timer.cancel();
      } else {
        setState(() {
          secondsRemaining--;
        });
      }
    });
  }

  Future<String> getDeviceId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id;
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor ?? "";
    }

    return "";
  }

  Future<void> sendFcmTokenEvent() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String fcmToken = prefs.getString("fcmToken") ?? "";
    if (fcmToken.isEmpty) {
      try {
        fcmToken = await FirebaseMessaging.instance.getToken() ?? "";
        if (fcmToken.isNotEmpty) {
          await prefs.setString("fcmToken", fcmToken);
        }
      } catch (e) {
        debugPrint("Error fetching FCM token in OTP: $e");
      }
    }
    String deviceType = Platform.isAndroid ? "android" : "ios";

    debugPrint("Device Type: $deviceType");
    debugPrint("FCM Token: $fcmToken");

    String deviceId = await getDeviceId();

    if (fcmToken.isNotEmpty) {
      otpBloc.add(
        OtpTokenSubmitEvent(
          fcmToken: fcmToken,
          deviceType: deviceType,
          deviceId: deviceId,
        ),
      );
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    otpController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => otpBloc,
      child: BlocListener<OtpBloc, OtpState>(
        listener: (context, state) async {
          if (state is OtpLoadingState) {
            setState(() {
              isLoading = true;
            });
          }

          if (state is OtpResendLoadingState) {
            setState(() {
              isResentLoading = true;
            });
          }

          if (state is OtpSubmitSuccessState) {
            setState(() {
              isLoading = false;
            });

            await sendFcmTokenEvent();

            successPopUpMessage(context, state.onboardingStatus);
          }

          if (state is OtpSubmitErrorState) {
            setState(() {
              isLoading = false;
              otpError = state.otpError;
            });
          }

          if (state is OtpResendSuccessState) {
            setState(() {
              isResentLoading = false;
            });

            AppSnackBar.showSuccess(
              context,
              message:
                  '${context.formatString(AppLocale.otpSentTo, [])}: ${widget.number}',
            );
          }

          if (state is OtpResendErrorState) {
            setState(() {
              isResentLoading = false;
            });

            AppSnackBar.showError(
              context,
              message:
                  context.formatString(AppLocale.somethingWentWrong, []),
            );
          }
        },
        child: BlocBuilder<OtpBloc, OtpState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: Colors.white,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        header(context),
                        const SizedBox(height: 36),
                        form(context),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
              bottomNavigationBar: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  child: button(context),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget header(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              context.formatString(AppLocale.verifyYour, []),
              style: GoogleFonts.poppins(
                fontSize: 24 / Constant.getTextScale(context),
                fontWeight: FontWeight.w700,
                color: appPrimaryColor,
              ),
            ),
            Text(
              context.formatString(AppLocale.numberLabel, []),
              style: GoogleFonts.poppins(
                fontSize: 24 / Constant.getTextScale(context),
                fontWeight: FontWeight.w700,
                color: appRedColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        RichText(
          text: TextSpan(
            style: GoogleFonts.poppins(
              fontSize: 12 / Constant.getTextScale(context),
              color: Colors.grey.shade500,
              height: 1.4,
            ),
            children: [
              TextSpan(
                text: '${context.formatString(AppLocale.enterCodeSentTo, [])} ',
              ),
              TextSpan(
                text: "+91 ${widget.number}",
                style: GoogleFonts.albertSans(
                  color: appPrimaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget form(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        otpTextField(context),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: appLightGreyBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: appPrimaryColor, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: canResend
                    ? InkWell(
                        onTap: () {
                          setState(() {
                            otpError = '';
                          });
                          otpBloc.add(OtpResendSubmitEvent(widget.number));
                          startTimer();
                        },
                        child: RichText(
                          text: TextSpan(
                            style: GoogleFonts.albertSans(
                              fontSize: 12 / Constant.getTextScale(context),
                              color: appPrimaryColor,
                            ),
                            children: [
                              TextSpan(
                                text: context.formatString(
                                  AppLocale.didntReceiveCode,
                                  [],
                                ),
                              ),
                              TextSpan(
                                text: context.formatString(
                                  AppLocale.resendCode,
                                  [],
                                ),
                                style: GoogleFonts.albertSans(
                                  color: appRedColor,
                                  fontSize: 14 / Constant.getTextScale(context),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Text(
                        '${context.formatString(AppLocale.resendOtpIn, [])} $secondsRemaining ${context.formatString(AppLocale.secLabel, [])}',
                        style: GoogleFonts.albertSans(
                          color: Colors.grey.shade700,
                          fontSize: 13 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget otpTextField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Pinput(
          length: 4,
          controller: otpController,
          defaultPinTheme: PinTheme(
            width: 55,
            height: 55,
            textStyle: GoogleFonts.albertSans(
              fontSize: 22 / Constant.getTextScale(context),
              fontWeight: FontWeight.w700,
              color: appPrimaryColor,
            ),
            decoration: BoxDecoration(
              color: appLightGreyBg.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: appGreyBorderColor),
            ),
          ),
          focusedPinTheme: PinTheme(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: appPrimaryColor, width: 1.5),
            ),
          ),
        ),
        if (otpError.isEmpty) const SizedBox(height: 8),
        Text(
          otpError,
          style: GoogleFonts.plusJakartaSans(
            color: redText,
            fontSize: 12 / Constant.getTextScale(context),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget button(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF001A2C),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () async {
          setState(() {
            otpError = '';
          });

          String deviceId = await getDeviceId();

          otpBloc.add(
            OtpSubmitEvent(widget.number, otpController.text, role, deviceId),
          );
        },
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                context.formatString(AppLocale.verifyOtp, []),
                style: GoogleFonts.albertSans(
                  fontSize: 16 / Constant.getTextScale(context),
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  successPopUpMessage(BuildContext context, String onboardingStatus) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          insetPadding: const EdgeInsets.only(left: 25, right: 25),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'Images/Sticker.png',
                height: MediaQuery.of(context).size.height * 0.1,
                width: MediaQuery.of(context).size.height * 0.1,
              ),
              const SizedBox(height: 10),
              Text(
                context.formatString(AppLocale.loginSuccessful, []),
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 20 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                context.formatString(AppLocale.loggedInSuccessfully, []),
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );

    Future.delayed(const Duration(seconds: 2), () {
      if (Navigator.canPop(context)) {
        if (onboardingStatus == 'step_5') {
          Navigator.pushAndRemoveUntil(
            context,
            PageTransition(
              child: BottomNavBar(selectedIndex: 0),
              type: PageTransitionType.fade,
            ),
            (route) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            PageTransition(
              child: const ProfileSetup(),
              type: PageTransitionType.fade,
            ),
            (route) => false,
          );
        }
      }
    });
  }
}
