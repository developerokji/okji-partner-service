import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:okji_partner_service/Screens/Auth/Login/login.dart';
import 'package:okji_partner_service/Screens/Auth/ProfileSetup/profileSetup.dart';
import 'package:okji_partner_service/Screens/BottomNavBar/bottomNavBar.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreenDesign extends StatefulWidget {
  const SplashScreenDesign({super.key});

  @override
  State<SplashScreenDesign> createState() => _SplashScreenDesignState();
}

class _SplashScreenDesignState extends State<SplashScreenDesign> {
  @override
  void initState() {
    super.initState();
    _initAndNavigate();
  }

  Future<void> _initAndNavigate() async {
    // Await both the splash delay and prefs load in parallel
    final results = await Future.wait([
      Future.delayed(const Duration(seconds: 3)),
      SharedPreferences.getInstance(),
    ]);

    final SharedPreferences prefs = results[1] as SharedPreferences;

    if (!mounted) return;

    final String? token = prefs.getString('token');
    final String? onboardingStatus = prefs.getString('stepFive');

    Widget nextScreen;

    // Case 1: User is not logged in
    if (token == null || token.isEmpty) {
      nextScreen = Login();
    }
    // Case 2: Logged in + Onboarding completed
    else if (onboardingStatus == 'step_5') {
      nextScreen = BottomNavBar(selectedIndex: 0);
    }
    // Case 3: Logged in but onboarding not completed → resume from saved step
    else {
      nextScreen = const ProfileSetup();
    }

    Navigator.pushReplacement(
      context,
      PageTransition(
        type: PageTransitionType.fade,
        duration: const Duration(milliseconds: 900),
        child: nextScreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent, // 🔥 removes color
        statusBarIconBrightness: Brightness.dark, // or light
      ),
    );
    return Scaffold(body: header(context));
  }

  Widget header(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(color: Colors.white),
      child: Center(child: Image.asset('Images/okjipart.png', scale: 40)),
    );
  }
}
