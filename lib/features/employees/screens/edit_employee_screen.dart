import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../shared/extensions/context_extensions.dart';
import '../../../shared/widgets/responsive_container.dart';
import '../models/employee_model.dart';
import '../providers/employee_provider.dart';
import '../widgets/employee_form.dart';

/// Screen for editing an existing employee by reusing [EmployeeForm].
class EditEmployeeScreen extends StatefulWidget {
  const EditEmployeeScreen({super.key, required this.employeeId});

  final String employeeId;

  @override
  State<EditEmployeeScreen> createState() => _EditEmployeeScreenState();
}

class _EditEmployeeScreenState extends State<EditEmployeeScreen> {
  Map<String, List<String>> _serverFieldErrors = const {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<EmployeeProvider>();
      if (provider.selectedEmployee?.id != widget.employeeId) {
        provider.loadEmployeeDetails(widget.employeeId);
      }
    });
  }

  Future<void> _handleUpdate(Employee employee, EmployeeFormData data) async {
    final patch = data.diffFrom(employee);
    if (patch.isEmpty) {
      context.showInfoSnackBar('No changes to save.');
      return;
    }

    final provider = context.read<EmployeeProvider>();
    final result = await provider.updateEmployee(widget.employeeId, patch);
    if (!mounted) return;

    if (result.isSuccess) {
      context.showSuccessSnackBar(
        '${result.employee?.name ?? data.name} updated successfully.',
      );
      context.pop();
    } else {
      setState(() => _serverFieldErrors = result.fieldErrors);
      context.showErrorSnackBar(
        result.errorMessage ?? 'Could not update employee.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Employee')),
      body: Consumer<EmployeeProvider>(
        builder: (context, provider, _) {
          final employee = provider.selectedEmployee?.id == widget.employeeId
              ? provider.selectedEmployee
              : null;

          if (provider.isLoadingDetails && employee == null) {
            return const AppLoader(message: 'Loading employee details...');
          }

          if (employee == null) {
            return AppErrorWidget(
              title: 'Unable to edit employee',
              message: provider.detailsErrorMessage ??
                  'Employee record could not be loaded.',
              onRetry: () => provider.loadEmployeeDetails(
                widget.employeeId,
                forceRefresh: true,
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: ResponsiveContainer(
              maxWidth: 720,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Update Profile', style: AppTextStyles.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Editing ${employee.name} (${employee.employeeCode}).',
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  EmployeeForm(
                    key: ValueKey('edit-${employee.id}-${employee.updatedAt}'),
                    initialEmployee: employee,
                    submitLabel: 'Save Changes',
                    isSubmitting: provider.isSubmitting,
                    serverFieldErrors: _serverFieldErrors,
                    onSubmit: (data) => _handleUpdate(employee, data),
                    onCancel: () => context.pop(),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
