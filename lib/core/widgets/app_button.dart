import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';

/// Visual variants for [AppButton].
enum AppButtonVariant { primary, secondary, outlined, destructive }

/// Reusable, customizable button component with built-in loading state.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.height = 48,
    this.padding,
    this.borderRadius,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final double height;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;
    final radius = borderRadius ?? AppRadii.mdAll;

    final (backgroundColor, foregroundColor, borderSide) = switch (variant) {
      AppButtonVariant.primary => (
          AppColors.obsidian,
          AppColors.white,
          BorderSide.none,
        ),
      AppButtonVariant.secondary => (
          AppColors.surfaceMuted,
          AppColors.obsidian,
          const BorderSide(color: AppColors.border),
        ),
      AppButtonVariant.outlined => (
          Colors.transparent,
          AppColors.obsidian,
          const BorderSide(color: AppColors.borderStrong),
        ),
      AppButtonVariant.destructive => (
          AppColors.error,
          AppColors.white,
          BorderSide.none,
        ),
    };

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: foregroundColor),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.1,
                    color: foregroundColor,
                  ),
                ),
              ),
            ],
          );

    final button = ElevatedButton(
      onPressed: effectiveOnPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        disabledBackgroundColor: backgroundColor.withValues(alpha: 0.55),
        disabledForegroundColor: foregroundColor.withValues(alpha: 0.8),
        elevation: 0,
        shadowColor: Colors.transparent,
        minimumSize: Size(isFullWidth ? double.infinity : 0, height),
        padding: padding ??
            const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: borderSide,
        ),
      ),
      child: child,
    );

    if (isFullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}
