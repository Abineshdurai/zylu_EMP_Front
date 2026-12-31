import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/extensions/context_extensions.dart';
import '../../../shared/widgets/responsive_container.dart';
import '../models/employee_model.dart';
import '../providers/employee_provider.dart';
import '../widgets/employee_form.dart';

/// Screen for creating a new employee record via the shared [EmployeeForm].
class AddEmployeeScreen extends StatefulWidget {
  const AddEmployeeScreen({super.key});

  @override
  State<AddEmployeeScreen> createState() => _AddEmployeeScreenState();
}

class _AddEmployeeScreenState extends State<AddEmployeeScreen> {
  Map<String, List<String>> _serverFieldErrors = const {};

  Future<void> _handleCreate(EmployeeFormData data) async {
    final provider = context.read<EmployeeProvider>();
    final result = await provider.createEmployee(data);
    if (!mounted) return;

    if (result.isSuccess) {
      context.showSuccessSnackBar(
        '${result.employee?.name ?? data.name} added successfully.',
      );
      context.goNamed(RouteNames.dashboard);
    } else {
      setState(() => _serverFieldErrors = result.fieldErrors);
      context.showErrorSnackBar(
        result.errorMessage ?? 'Could not add employee.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting =
        context.select<EmployeeProvider, bool>((p) => p.isSubmitting);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Employee')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: ResponsiveContainer(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('New Employee Record', style: AppTextStyles.headlineMedium),
              const SizedBox(height: 2),
              Text(
                'Enter employee details below to add them to the Zylu directory.',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              EmployeeForm(
                submitLabel: 'Add Employee',
                isSubmitting: isSubmitting,
                serverFieldErrors: _serverFieldErrors,
                onSubmit: _handleCreate,
                onCancel: () => context.pop(),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
