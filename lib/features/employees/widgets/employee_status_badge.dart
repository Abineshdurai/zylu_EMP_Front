import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../models/employee_model.dart';

/// Displays an employee's Active/Inactive employment status pill.
class EmployeeStatusBadge extends StatelessWidget {
  const EmployeeStatusBadge({
    super.key,
    required this.status,
    this.isVeteranHighlighted = false,
  });

  final EmployeeStatus status;
  final bool isVeteranHighlighted;

  @override
  Widget build(BuildContext context) {
    final (bgColor, borderColor, textColor, dotColor) = status.isActive
        ? (isVeteranHighlighted
            ? (
                AppColors.tenureGreenSurfaceStrong,
                AppColors.tenureGreenBorder,
                AppColors.tenureGreenDark,
                AppColors.tenureGreenPrimary,
              )
            : (
                AppColors.activeNeutralBg,
                AppColors.activeNeutralBorder,
                AppColors.activeNeutralText,
                AppColors.obsidian,
              ))
        : (
            AppColors.inactiveBg,
            AppColors.inactiveBorder,
            AppColors.inactiveText,
            AppColors.textMuted,
          );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadii.pillAll,
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: TextStyle(
              color: textColor,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Emerald badge shown exclusively when Active + > 5 completed years.
class TenureVeteranBadge extends StatelessWidget {
  const TenureVeteranBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.tenureGreenPrimary,
        borderRadius: AppRadii.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.workspace_premium_rounded,
            size: 13,
            color: AppColors.white,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
