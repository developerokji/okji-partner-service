import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:okji_partner_service/Constant/appLocale.dart';
import 'package:okji_partner_service/Design/LoginFlow/splashScreenDesign.dart';
import 'package:okji_partner_service/Design/TransactionDesign/transactionDesign.dart';
import 'package:okji_partner_service/Services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// Initialize localization BEFORE runApp so saved language is applied.
  await FlutterLocalization.instance.ensureInitialized();

  await Firebase.initializeApp();

  /// IMPORTANT: Background handler from notification_service.dart
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await NotificationService.init();

  runApp(const MyApp());
}

// ─── MyApp ────────────────────────────────────────────────────────────────────
/// StatefulWidget so we can call setState() when language changes,
/// which triggers a full rebuild of MaterialApp and all its children.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final FlutterLocalization _localization = FlutterLocalization.instance;

  @override
  void initState() {
    super.initState();

    // ─── Configure supported locales & initial language ────────────────────
    _localization.init(
      mapLocales: [
        MapLocale('en', AppLocale.EN),
        MapLocale('hi', AppLocale.HI),
        MapLocale('mr', AppLocale.MR),
      ],
      initLanguageCode:
          'en', // default; overridden below from SharedPreferences
    );

    // ─── Rebuild the entire app whenever language is changed ───────────────
    _localization.onTranslatedLanguage = _onTranslatedLanguage;

    // ─── Restore last-saved language from SharedPreferences ───────────────
    _restoreSavedLanguage();
  }

  /// Called every time FlutterLocalization.instance.translate() is called.
  void _onTranslatedLanguage(Locale? locale) {
    setState(() {});
  }

  /// Reads the saved language code from SharedPreferences and applies it.
  Future<void> _restoreSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString('language') ?? 'en';
    if (savedCode != _localization.currentLocale?.languageCode) {
      _localization.translate(savedCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'OKJI PARTNER',

      // ─── Localization delegates & supported locales ────────────────────
      supportedLocales: _localization.supportedLocales,
      localizationsDelegates: _localization.localizationsDelegates,

      home: const SplashScreenDesign(),
      routes: {'/order-details': (context) => const TransactionDesign()},
    );
  }
}
