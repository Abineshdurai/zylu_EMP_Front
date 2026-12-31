import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';

/// Convenience UI and responsive helpers on [BuildContext].
extension ContextExtensions on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  bool get isCompact => screenWidth < AppConstants.tabletBreakpoint;
  bool get isTablet =>
      screenWidth >= AppConstants.tabletBreakpoint &&
      screenWidth < AppConstants.desktopBreakpoint;
  bool get isDesktop => screenWidth >= AppConstants.desktopBreakpoint;

  void showSuccessSnackBar(String message) {
    _showSnackBar(
      message: message,
      backgroundColor: AppColors.tenureGreenDark,
      icon: Icons.check_circle_outline_rounded,
    );
  }

  void showErrorSnackBar(String message) {
    _showSnackBar(
      message: message,
      backgroundColor: AppColors.error,
      icon: Icons.error_outline_rounded,
    );
  }

  void showInfoSnackBar(String message) {
    _showSnackBar(
      message: message,
      backgroundColor: AppColors.obsidian,
      icon: Icons.info_outline_rounded,
    );
  }

  void _showSnackBar({
    required String message,
    required Color backgroundColor,
    required IconData icon,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(this);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(AppSpacing.md),
          duration: const Duration(seconds: 3),
          content: Row(
            children: [
              Icon(icon, color: AppColors.white, size: 19),
              const SizedBox(width: AppSpacing.xs + 2),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
