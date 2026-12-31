import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_empty_widget.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/app_loader.dart';
import '../models/employee_model.dart';
import 'employee_card.dart';

/// Displays the animated employee list along with loading, error, and empty states.
class EmployeeList extends StatelessWidget {
  const EmployeeList({
    super.key,
    required this.employees,
    required this.isLoading,
    required this.errorMessage,
    required this.hasActiveFilters,
    required this.onEmployeeTap,
    required this.onRetry,
    required this.onClearFilters,
    required this.onAddEmployee,
  });

  final List<Employee> employees;
  final bool isLoading;
  final String? errorMessage;
  final bool hasActiveFilters;
  final ValueChanged<Employee> onEmployeeTap;
  final VoidCallback onRetry;
  final VoidCallback onClearFilters;
  final VoidCallback onAddEmployee;

  @override
  Widget build(BuildContext context) {
    if (isLoading && employees.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: AppLoader(message: 'Loading employees...'),
      );
    }

    if (errorMessage != null && employees.isEmpty) {
      return AppErrorWidget(
        title: 'Unable to load employees',
        message: errorMessage!,
        onRetry: onRetry,
      );
    }

    if (employees.isEmpty) {
      if (hasActiveFilters) {
        return AppEmptyWidget(
          icon: Icons.search_off_rounded,
          title: 'No matching employees',
          message:
              'Try adjusting your search query or switching the status filter.',
          actionLabel: 'Clear Filters',
          actionIcon: Icons.filter_alt_off_outlined,
          onAction: onClearFilters,
        );
      }

      return AppEmptyWidget(
        icon: Icons.people_outline_rounded,
        title: 'No employees yet',
        message:
            'Add your first employee to start tracking workforce records and tenure.',
        actionLabel: 'Add Employee',
        actionIcon: Icons.person_add_outlined,
        onAction: onAddEmployee,
      );
    }

    return Stack(
      children: [
        Column(
          children: [
            if (errorMessage != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs + 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.errorSurface,
                  borderRadius: AppRadii.mdAll,
                  border: Border.all(color: AppColors.errorBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.error,
                      size: 18,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        errorMessage!,
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.error),
                      ),
                    ),
                    TextButton(
                      onPressed: onRetry,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: isLoading ? 0.55 : 1.0,
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: employees.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final employee = employees[index];
                  return TweenAnimationBuilder<double>(
                    key: ValueKey('${employee.id}-${employee.status.apiValue}'),
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(
                      milliseconds: (180 + (index * 30)).clamp(180, 360),
                    ),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, (1 - value) * 10),
                          child: child,
                        ),
                      );
                    },
                    child: EmployeeCard(
                      employee: employee,
                      onTap: () => onEmployeeTap(employee),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        if (isLoading && employees.isNotEmpty)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(2)),
              child: LinearProgressIndicator(
                minHeight: 3,
                color: AppColors.obsidian,
                backgroundColor: AppColors.border,
              ),
            ),
          ),
      ],
    );
  }
}
