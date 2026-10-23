import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:okji_partner_service/Constant/api.dart';
import 'package:okji_partner_service/Constant/appLocale.dart';
import 'package:okji_partner_service/Widgets/appWebViewScreen.dart';

class PrivacyPolicy extends StatelessWidget {
  const PrivacyPolicy({super.key});

  @override
  Widget build(BuildContext context) {
    return AppWebViewScreen(
      title: context.formatString(AppLocale.privacyPolicy, []),
      url: AppConstants.privacyPolicyUrl,
    );
  }
}
