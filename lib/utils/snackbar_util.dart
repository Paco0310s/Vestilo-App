import 'package:flutter/material.dart';
import 'package:vestilo_app/widgets/app_colors.dart';

class SnackbarUtil {
  static void showSuccess(BuildContext context, String message) {
    _showSnackbar(context, message, backgroundColor: AppColors.kSuccess, icon: Icons.check_circle_outline);
  }

  static void showError(BuildContext context, String message) {
    _showSnackbar(context, message, backgroundColor: AppColors.kError, icon: Icons.error_outline);
  }

  static void showWarning(BuildContext context, String message) {
    _showSnackbar(context, message, backgroundColor: AppColors.kWarning, icon: Icons.warning_amber_rounded);
  }

  static void showInfo(BuildContext context, String message) {
    _showSnackbar(context, message, backgroundColor: AppColors.kInfo, icon: Icons.info_outline);
  }

  static void _showSnackbar(BuildContext context, String message, {required Color backgroundColor, required IconData icon}) {
    ScaffoldMessenger.of(context).clearSnackBars(); // Limpia snackbars anteriores
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        backgroundColor: backgroundColor,
        content: Row(
          children: [
            Icon(icon, color: AppColors.kWhite),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: const TextStyle(color: AppColors.kWhite)),
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
