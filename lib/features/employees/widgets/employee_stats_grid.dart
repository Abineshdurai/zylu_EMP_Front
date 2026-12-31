import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../models/employee_response.dart';

/// Compact responsive KPI summary cards displayed at the top of the dashboard.
class EmployeeStatsGrid extends StatelessWidget {
  const EmployeeStatsGrid({
    super.key,
    required this.stats,
    this.isLoading = false,
  });

  final EmployeeStats stats;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final items = [
      _StatCardData(
        label: 'Total Employees',
        value: stats.totalEmployees,
        icon: Icons.groups_outlined,
        isHighlighted: false,
      ),
      _StatCardData(
        label: 'Active',
        value: stats.activeEmployees,
        icon: Icons.verified_user_outlined,
        isHighlighted: false,
      ),
      _StatCardData(
        label: 'Inactive',
        value: stats.inactiveEmployees,
        icon: Icons.person_off_outlined,
        isHighlighted: false,
      ),
      _StatCardData(
        label: '5+ Yrs Active',
        value: stats.experiencedActiveEmployees,
        icon: Icons.workspace_premium_outlined,
        isHighlighted: true,
        showDot: true,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= AppConstants.tabletBreakpoint;
        if (isWide) {
          return Row(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                Expanded(
                  child: _StatCard(data: items[i], isLoading: isLoading),
                ),
                if (i < items.length - 1) const SizedBox(width: AppSpacing.xs),
              ],
            ],
          );
        }

        return Column(
          children: [
            Row(
              children: [
                Expanded(child: _StatCard(data: items[0], isLoading: isLoading)),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: _StatCard(data: items[1], isLoading: isLoading)),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(child: _StatCard(data: items[2], isLoading: isLoading)),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: _StatCard(data: items[3], isLoading: isLoading)),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _StatCardData {
  const _StatCardData({
    required this.label,
    required this.value,
    required this.icon,
    required this.isHighlighted,
    this.showDot = false,
  });

  final String label;
  final int value;
  final IconData icon;
  final bool isHighlighted;
  final bool showDot;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.data, required this.isLoading});

  final _StatCardData data;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final bgColor =
        data.isHighlighted ? AppColors.tenureGreenSurface : AppColors.surface;
    final borderColor =
        data.isHighlighted ? AppColors.tenureGreenBorder : AppColors.border;
    final iconBg = data.isHighlighted
        ? AppColors.tenureGreenSurfaceStrong
        : AppColors.surfaceMuted;
    final iconColor =
        data.isHighlighted ? AppColors.tenureGreenDark : AppColors.obsidian;
    final valueColor =
        data.isHighlighted ? AppColors.tenureGreenDark : AppColors.textPrimary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadii.mdAll,
        border: Border.all(
          color: borderColor,
          width: data.isHighlighted ? 1.2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: AppRadii.smAll,
            ),
            child: Icon(data.icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    isLoading && data.value == 0 ? '—' : '${data.value}',
                    key: ValueKey(data.value),
                    style: AppTextStyles.titleLarge.copyWith(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                      color: valueColor,
                    ),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSmall.copyWith(
                    fontSize: 11,
                    color: data.isHighlighted
                        ? AppColors.tenureGreenDark
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.1,
                  ),
                ),
              ],
            ),
          ),
          if (data.showDot) ...[
            const SizedBox(width: 4),
            Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: AppColors.tenureGreenPrimary,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
