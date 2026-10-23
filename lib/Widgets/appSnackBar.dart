import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji_partner_service/Constant/colors.dart';
import 'package:okji_partner_service/Constant/constants.dart';

enum SnackBarType { success, error, info, warning }

class AppSnackBar {
  static SnackBar create({
    required BuildContext context,
    required SnackBarType type,
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    Color backgroundColor;
    IconData iconData;
    String defaultTitle;

    switch (type) {
      case SnackBarType.success:
        backgroundColor = const Color(0xFF2E7D32);
        iconData = Icons.check_circle_rounded;
        defaultTitle = "Success";
        break;
      case SnackBarType.error:
        backgroundColor = appRedColor;
        iconData = Icons.error_outline_rounded;
        defaultTitle = "Oops! An Error Occurred";
        break;
      case SnackBarType.info:
        backgroundColor = const Color(0xFF3F63A8);
        iconData = Icons.info_outline_rounded;
        defaultTitle = "Info";
        break;
      case SnackBarType.warning:
        backgroundColor = const Color(0xFFD97706);
        iconData = Icons.warning_amber_rounded;
        defaultTitle = "Warning";
        break;
    }

    final resolvedTitle = title ?? defaultTitle;

    return SnackBar(
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      duration: duration,
      content: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: Icon(
                iconData,
                color: backgroundColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resolvedTitle,
                    style: GoogleFonts.poppins(
                      fontSize: 14.5 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.95),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void showSuccess(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      create(
        context: context,
        type: SnackBarType.success,
        title: title,
        message: message,
        duration: duration,
      ),
    );
  }

  static void showError(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 4),
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      create(
        context: context,
        type: SnackBarType.error,
        title: title,
        message: message,
        duration: duration,
      ),
    );
  }

  static void showInfo(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      create(
        context: context,
        type: SnackBarType.info,
        title: title,
        message: message,
        duration: duration,
      ),
    );
  }

  static void showWarning(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      create(
        context: context,
        type: SnackBarType.warning,
        title: title,
        message: message,
        duration: duration,
      ),
    );
  }
}
