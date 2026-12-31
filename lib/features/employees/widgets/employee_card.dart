import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/extensions/string_extensions.dart';
import '../models/employee_model.dart';

/// Displays a clean employee summary card on the dashboard showing:
/// `emp_name`, `emp_designation`, `emp_joining_date` (`Y.m.d`), and a
/// diagonal corner ribbon (`5+ YRS`) styled like Flutter's debug banner.
///
/// Renders in GREEN highlight styling ONLY when BOTH:
/// 1. `employee.status == EmployeeStatus.active`
/// 2. `employee.joiningDate` reflects strictly > 5 completed calendar years.
class EmployeeCard extends StatelessWidget {
  const EmployeeCard({
    super.key,
    required this.employee,
    required this.onTap,
    this.asOf,
  });

  final Employee employee;
  final VoidCallback onTap;
  final DateTime? asOf;

  @override
  Widget build(BuildContext context) {
    final isHighlighted = employee.isEligibleForGreenHighlight(asOf: asOf);

    final cardColor =
        isHighlighted ? AppColors.tenureGreenSurface : AppColors.surface;
    final borderColor =
        isHighlighted ? AppColors.tenureGreenBorder : AppColors.border;
    final avatarBg =
        isHighlighted ? AppColors.tenureGreenPrimary : AppColors.obsidian;
    final metaTextColor =
        isHighlighted ? AppColors.tenureGreenDark : AppColors.textSecondary;

    final cardBody = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isHighlighted)
            Container(
              width: 5,
              color: AppColors.tenureGreenAccentBar,
            ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                isHighlighted ? AppSpacing.lg + 8 : AppSpacing.md,
                AppSpacing.md,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: avatarBg,
                      borderRadius: AppRadii.mdAll,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      employee.name.initials,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // emp_name
                        Text(
                          employee.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isHighlighted
                                ? AppColors.tenureGreenDark
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        // emp_designation
                        Text(
                          employee.designation,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: metaTextColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // emp_joining_date (Y.m.d)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 13.5,
                              color: metaTextColor,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              AppDateUtils.formatDisplay(
                                employee.joiningDate,
                              ),
                              style: AppTextStyles.bodySmall.copyWith(
                                color: metaTextColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: isHighlighted
                        ? AppColors.tenureGreenPrimary
                        : AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    final innerContent = isHighlighted
        ? Banner(
            message: '5+ YRS',
            location: BannerLocation.topEnd,
            color: AppColors.tenureGreenPrimary,
            textStyle: const TextStyle(
              color: AppColors.white,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              height: 1.0,
            ),
            child: cardBody,
          )
        : cardBody;

    return Semantics(
      button: true,
      label:
          '${employee.name}, ${employee.designation}, '
          'joined ${AppDateUtils.formatDisplay(employee.joiningDate)}'
          '${isHighlighted ? ', 5+ years active' : ''}',
      child: Material(
        color: cardColor,
        borderRadius: AppRadii.lgAll,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.lgAll,
          child: ClipRRect(
            borderRadius: AppRadii.lgAll,
            child: Container(
              foregroundDecoration: BoxDecoration(
                borderRadius: AppRadii.lgAll,
                border: Border.all(
                  color: borderColor,
                  width: isHighlighted ? 1.4 : 1,
                ),
              ),
              child: innerContent,
            ),
          ),
        ),
      ),
    );
  }
}
