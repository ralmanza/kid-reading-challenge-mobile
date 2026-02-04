import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../services/top_banner_service.dart';

class AppSnackBar {
  static const duration = Duration(seconds: 3);

  static void showError(BuildContext context, String message) {
    TopBannerService.show(
      context: context,
      message: message,
      backgroundColor: AppColors.error,
      icon: Icons.error_outline,
      duration: duration,
    );
  }

  static void showSuccess(BuildContext context, String message) {
    TopBannerService.show(
      context: context,
      message: message,
      backgroundColor: AppColors.success,
      icon: Icons.check_circle_outline,
      duration: duration,
    );
  }

  static void showInfo(BuildContext context, String message) {
    TopBannerService.show(
      context: context,
      message: message,
      backgroundColor: AppColors.brightBlue,
      icon: Icons.info_outline,
      duration: duration,
    );
  }

  static void showWarning(BuildContext context, String message) {
    TopBannerService.show(
      context: context,
      message: message,
      backgroundColor: AppColors.warning,
      icon: Icons.warning_amber_outlined,
      duration: duration,
    );
  }
}
