import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../app/theme/app_theme.dart';
import 'app_button.dart';

/// Reusable confirmation modal dialog (e.g., for deleting an employee).
class AppConfirmationDialog extends StatelessWidget {
  const AppConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    this.highlightedText,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Cancel',
    this.isDestructive = false,
    this.icon,
  });

  final String title;
  final String message;
  final String? highlightedText;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;
  final IconData? icon;

  /// Displays the dialog and resolves to `true` only if the user confirms.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String? highlightedText,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool isDestructive = false,
    IconData? icon,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => AppConfirmationDialog(
        title: title,
        message: message,
        highlightedText: highlightedText,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        isDestructive: isDestructive,
        icon: icon,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = isDestructive ? AppColors.error : AppColors.obsidian;
    final accentSurface =
        isDestructive ? AppColors.errorSurface : AppColors.surfaceMuted;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon != null) ...[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accentSurface,
                    borderRadius: AppRadii.mdAll,
                  ),
                  child: Icon(icon, color: accentColor, size: 22),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              Text(title, style: AppTextStyles.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(message, style: AppTextStyles.bodyMedium),
              if (highlightedText != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: accentSurface,
                    borderRadius: AppRadii.smAll,
                    border: Border.all(
                      color: isDestructive
                          ? AppColors.errorBorder
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    highlightedText!,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: accentColor,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: cancelLabel,
                      variant: AppButtonVariant.outlined,
                      height: 44,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      label: confirmLabel,
                      variant: isDestructive
                          ? AppButtonVariant.destructive
                          : AppButtonVariant.primary,
                      height: 44,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
