import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/network_provider.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_confirmation_dialog.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../shared/extensions/context_extensions.dart';
import '../../../shared/extensions/string_extensions.dart';
import '../../../shared/widgets/responsive_container.dart';
import '../models/employee_model.dart';
import '../providers/employee_provider.dart';
import '../widgets/employee_status_badge.dart';

/// Displays complete details for a single employee with Edit and Delete actions.
class EmployeeDetailsScreen extends StatefulWidget {
  const EmployeeDetailsScreen({super.key, required this.employeeId});

  final String employeeId;

  @override
  State<EmployeeDetailsScreen> createState() => _EmployeeDetailsScreenState();
}

class _EmployeeDetailsScreenState extends State<EmployeeDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<EmployeeProvider>().loadEmployeeDetails(widget.employeeId);
    });
  }

  Future<void> _confirmAndDelete(Employee employee) async {
    final confirmed = await AppConfirmationDialog.show(
      context,
      title: 'Delete Employee',
      message:
          'Are you sure you want to permanently remove this employee from Zylu EMS? This action cannot be undone.',
      highlightedText: '${employee.name} (${employee.employeeCode})',
      confirmLabel: 'Delete',
      cancelLabel: 'Keep Employee',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
    );

    if (!confirmed || !mounted) return;

    final provider = context.read<EmployeeProvider>();
    final result = await provider.deleteEmployee(employee.id);
    if (!mounted) return;

    if (result.isSuccess) {
      context.showSuccessSnackBar('${employee.name} has been deleted.');
      context.goNamed(RouteNames.dashboard);
    } else {
      context.showErrorSnackBar(
        result.errorMessage ?? 'Failed to delete employee.',
      );
    }
  }

  void _openEdit(Employee employee) {
    context.pushNamed(
      RouteNames.editEmployee,
      pathParameters: {'id': employee.id},
    );
  }

  Future<void> _toggleStatus(Employee employee, bool isActive) async {
    final newStatus = isActive ? EmployeeStatus.active : EmployeeStatus.inactive;
    final provider = context.read<EmployeeProvider>();
    final result = await provider.updateEmployee(
      employee.id,
      EmployeeUpdateData(status: newStatus),
    );
    if (!mounted) return;

    if (result.isSuccess) {
      context.showSuccessSnackBar(
        '${employee.name} is now ${newStatus.label}.',
      );
    } else {
      context.showErrorSnackBar(
        result.errorMessage ?? 'Failed to update employee status.',
      );
    }
  }

  Future<void> _handleFullRefresh() async {
    final networkProvider = context.read<NetworkProvider>();
    final employeeProvider = context.read<EmployeeProvider>();
    await Future.wait([
      networkProvider.checkConnection(),
      employeeProvider.loadEmployeeDetails(
        widget.employeeId,
        forceRefresh: true,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Details'),
        actions: [
          Consumer<EmployeeProvider>(
            builder: (context, provider, _) {
              final emp = provider.selectedEmployee;
              if (emp == null || emp.id != widget.employeeId) {
                return const SizedBox.shrink();
              }
              return IconButton(
                tooltip: 'Edit employee',
                icon: const Icon(Icons.edit_outlined),
                onPressed: provider.isDeleting ? null : () => _openEdit(emp),
              );
            },
          ),
        ],
      ),
      body: Consumer<EmployeeProvider>(
        builder: (context, provider, _) {
          final employee = provider.selectedEmployee?.id == widget.employeeId
              ? provider.selectedEmployee
              : null;

          if (provider.isLoadingDetails && employee == null) {
            return const AppLoader(message: 'Loading employee profile...');
          }

          if (employee == null) {
            return RefreshIndicator(
              color: AppColors.obsidian,
              backgroundColor: AppColors.surface,
              onRefresh: _handleFullRefresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.72,
                  child: AppErrorWidget(
                    title: 'Employee unavailable',
                    message: provider.detailsErrorMessage ??
                        'We could not find this employee record.',
                    onRetry: _handleFullRefresh,
                  ),
                ),
              ),
            );
          }

          final isHighlighted = employee.isEligibleForGreenHighlight();
          final duration = employee.serviceDuration();
          final completedYears = employee.completedYears();
          final progressToFiveYears = (completedYears + duration.months / 12) /
              AppConstants.tenureHighlightThresholdYears;

          return RefreshIndicator(
            color: AppColors.obsidian,
            backgroundColor: AppColors.surface,
            onRefresh: _handleFullRefresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: ResponsiveContainer(
                maxWidth: 780,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (provider.isLoadingDetails)
                      const Padding(
                        padding: EdgeInsets.only(bottom: AppSpacing.sm),
                        child: ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(2)),
                          child: LinearProgressIndicator(
                            minHeight: 3,
                            color: AppColors.obsidian,
                            backgroundColor: AppColors.border,
                          ),
                        ),
                      ),
                  // Hero Profile Card
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: isHighlighted
                          ? AppColors.tenureGreenDark
                          : AppColors.obsidian,
                      borderRadius: AppRadii.xlAll,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.16),
                                borderRadius: AppRadii.lgAll,
                                border: Border.all(
                                  color:
                                      AppColors.white.withValues(alpha: 0.25),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                employee.name.initials,
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    employee.name,
                                    style:
                                        AppTextStyles.headlineMedium.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    employee.designation,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: AppColors.white
                                          .withValues(alpha: 0.8),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'ID: ${employee.employeeCode}',
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: AppColors.white
                                          .withValues(alpha: 0.7),
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            EmployeeStatusBadge(
                              status: employee.status,
                              isVeteranHighlighted: isHighlighted,
                            ),
                            if (isHighlighted)
                              const TenureVeteranBadge(
                                label: '5+ Years Active Highlight',
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  // Service Tenure Card
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: isHighlighted
                          ? AppColors.tenureGreenSurface
                          : AppColors.surface,
                      borderRadius: AppRadii.lgAll,
                      border: Border.all(
                        color: isHighlighted
                            ? AppColors.tenureGreenBorder
                            : AppColors.border,
                        width: isHighlighted ? 1.3 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isHighlighted
                                  ? Icons.workspace_premium_rounded
                                  : Icons.timeline_rounded,
                              size: 20,
                              color: isHighlighted
                                  ? AppColors.tenureGreenDark
                                  : AppColors.obsidian,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              'Service Tenure',
                              style: AppTextStyles.titleMedium.copyWith(
                                color: isHighlighted
                                    ? AppColors.tenureGreenDark
                                    : AppColors.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '$completedYears ${completedYears == 1 ? 'yr' : 'yrs'} completed',
                              style: AppTextStyles.labelMedium.copyWith(
                                color: isHighlighted
                                    ? AppColors.tenureGreenDark
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          duration.toDetailedString(),
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: isHighlighted
                                ? AppColors.tenureGreenDark
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Joined on ${AppDateUtils.formatDisplay(employee.joiningDate)}',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: isHighlighted
                                ? AppColors.tenureGreenDark
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ClipRRect(
                          borderRadius: AppRadii.pillAll,
                          child: LinearProgressIndicator(
                            value: progressToFiveYears.clamp(0.0, 1.0),
                            minHeight: 8,
                            backgroundColor: isHighlighted
                                ? AppColors.tenureGreenSurfaceStrong
                                : AppColors.surfaceMuted,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isHighlighted
                                  ? AppColors.tenureGreenPrimary
                                  : AppColors.obsidian,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isHighlighted
                              ? 'Eligible for green highlight: Active with strictly more than 5 completed calendar years.'
                              : employee.status.isActive
                                  ? 'Standard styling: Highlight activates once strictly more than 5 calendar years are completed.'
                                  : 'Standard styling: Employee is currently Inactive.',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: isHighlighted
                                ? AppColors.tenureGreenDark
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  // Complete Info Card
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadii.lgAll,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Employee Information',
                          style: AppTextStyles.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _DetailRow(
                          icon: Icons.badge_outlined,
                          label: 'Employee ID',
                          value: employee.employeeCode,
                        ),
                        const Divider(height: AppSpacing.lg),
                        _DetailRow(
                          icon: Icons.mail_outline_rounded,
                          label: 'Email Address',
                          value: employee.email,
                        ),
                        const Divider(height: AppSpacing.lg),
                        _DetailRow(
                          icon: Icons.phone_outlined,
                          label: 'Phone Number',
                          value: employee.phone,
                        ),
                        const Divider(height: AppSpacing.lg),
                        _DetailRow(
                          icon: Icons.work_outline_rounded,
                          label: 'Designation',
                          value: employee.designation,
                        ),
                        const Divider(height: AppSpacing.lg),
                        _DetailRow(
                          icon: Icons.location_on_outlined,
                          label: 'Address',
                          value: employee.address,
                        ),
                        const Divider(height: AppSpacing.lg),
                        _DetailRow(
                          icon: Icons.calendar_today_outlined,
                          label: 'Joining Date',
                          value: AppDateUtils.formatDisplay(
                            employee.joiningDate,
                          ),
                        ),
                        const Divider(height: AppSpacing.lg),
                        _StatusToggleRow(
                          status: employee.status,
                          isUpdating: provider.isSubmitting,
                          enabled: !provider.isSubmitting && !provider.isDeleting,
                          onChanged: (value) => _toggleStatus(employee, value),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Edit & Delete Action Bar
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Edit Employee',
                          icon: Icons.edit_outlined,
                          onPressed: provider.isDeleting
                              ? null
                              : () => _openEdit(employee),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppButton(
                          label: 'Delete',
                          icon: Icons.delete_outline_rounded,
                          variant: AppButtonVariant.destructive,
                          isLoading: provider.isDeleting,
                          onPressed: () => _confirmAndDelete(employee),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
            ),
          );
        },
      ),
    );
  }
}

class _StatusToggleRow extends StatelessWidget {
  const _StatusToggleRow({
    required this.status,
    required this.isUpdating,
    required this.enabled,
    required this.onChanged,
  });

  final EmployeeStatus status;
  final bool isUpdating;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final isActive = status.isActive;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.tenureGreenSurfaceStrong
                : AppColors.surfaceMuted,
            borderRadius: AppRadii.smAll,
          ),
          child: Icon(
            isActive
                ? Icons.verified_user_outlined
                : Icons.person_off_outlined,
            size: 18,
            color: isActive
                ? AppColors.tenureGreenDark
                : AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Employment Status', style: AppTextStyles.bodySmall),
              const SizedBox(height: 2),
              Text(
                status.label,
                style: AppTextStyles.titleMedium.copyWith(
                  fontSize: 15,
                  color: isActive
                      ? AppColors.tenureGreenDark
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (isUpdating)
          const Padding(
            padding: EdgeInsets.only(right: AppSpacing.sm),
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.obsidian,
              ),
            ),
          ),
        Switch.adaptive(
          value: isActive,
          onChanged: enabled ? onChanged : null,
          activeTrackColor: AppColors.tenureGreenPrimary,
          activeThumbColor: AppColors.white,
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: AppRadii.smAll,
          ),
          child: Icon(icon, size: 18, color: AppColors.textSecondary),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.bodySmall),
              const SizedBox(height: 2),
              SelectableText(
                value,
                style: AppTextStyles.titleMedium.copyWith(fontSize: 15),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
