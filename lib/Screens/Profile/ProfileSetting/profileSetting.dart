import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji_partner_service/Constant/appLocale.dart';
import 'package:okji_partner_service/Constant/colors.dart';
import 'package:okji_partner_service/Constant/constants.dart';
import 'package:okji_partner_service/Screens/Profile/ProfileSetting/profileSettingBloc.dart';

class ProfileSetting extends StatefulWidget {
  const ProfileSetting({super.key});

  @override
  State<ProfileSetting> createState() => _ProfileSettingState();
}

class _ProfileSettingState extends State<ProfileSetting> {
  final ProfileSettingBloc _profileSettingBloc = ProfileSettingBloc();

  @override
  void initState() {
    super.initState();
    _profileSettingBloc.add(ProfileSettingLoadEvent());
  }

  @override
  void dispose() {
    _profileSettingBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _profileSettingBloc,
      child: BlocListener<ProfileSettingBloc, ProfileSettingState>(
        listener: (context, state) {},
        child: BlocBuilder<ProfileSettingBloc, ProfileSettingState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: Colors.white,
              appBar: AppBar(
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.white,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(
                    Icons.chevron_left,
                    color: Colors.black87,
                    size: 28,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  context.formatString(AppLocale.profileSetting, []),
                  style: GoogleFonts.poppins(
                    fontSize: 18 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w600,
                    color: blackText,
                  ),
                ),
              ),
              body: SafeArea(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No settings available',
                        style: GoogleFonts.poppins(
                          fontSize: 14 / Constant.getTextScale(context),
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
