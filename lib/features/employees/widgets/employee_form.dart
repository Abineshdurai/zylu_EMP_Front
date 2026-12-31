import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../models/employee_model.dart';

/// Shared Add / Edit Employee form containing only the backend fields:
/// `emp_name`, `emp_email`, `emp_phone`, `emp_address`, `emp_designation`,
/// and `emp_joining_date`.
class EmployeeForm extends StatefulWidget {
  const EmployeeForm({
    super.key,
    this.initialEmployee,
    required this.submitLabel,
    required this.isSubmitting,
    required this.onSubmit,
    this.serverFieldErrors = const {},
    this.onCancel,
  });

  final Employee? initialEmployee;
  final String submitLabel;
  final bool isSubmitting;
  final ValueChanged<EmployeeFormData> onSubmit;
  final Map<String, List<String>> serverFieldErrors;
  final VoidCallback? onCancel;

  @override
  State<EmployeeForm> createState() => _EmployeeFormState();
}

class _EmployeeFormState extends State<EmployeeForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _designationController;
  late final TextEditingController _joiningDateController;

  DateTime? _joiningDate;
  String? _dateError;

  @override
  void initState() {
    super.initState();
    final emp = widget.initialEmployee;
    _nameController = TextEditingController(text: emp?.name ?? '');
    _emailController = TextEditingController(text: emp?.email ?? '');
    _phoneController = TextEditingController(text: emp?.phone ?? '');
    _addressController = TextEditingController(text: emp?.address ?? '');
    _designationController =
        TextEditingController(text: emp?.designation ?? '');
    _joiningDate = emp?.joiningDate;
    _joiningDateController = TextEditingController(
      text: _joiningDate != null ? AppDateUtils.formatDisplay(_joiningDate!) : '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _designationController.dispose();
    _joiningDateController.dispose();
    super.dispose();
  }

  String? _serverError(String field) {
    final list = widget.serverFieldErrors[field];
    if (list == null || list.isEmpty) return null;
    return list.first;
  }

  Future<void> _pickJoiningDate() async {
    final now = DateTime.now();
    final initial = _joiningDate ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(1950, 1, 1),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: 'Select Joining Date',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.obsidian,
              onPrimary: AppColors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _joiningDate = AppDateUtils.dateOnly(picked);
        _joiningDateController.text = AppDateUtils.formatDisplay(_joiningDate!);
        _dateError = Validators.joiningDate(_joiningDate);
      });
    }
  }

  void _handleSubmit() {
    FocusScope.of(context).unfocus();
    final dateValidation = Validators.joiningDate(_joiningDate);
    setState(() => _dateError = dateValidation);

    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || dateValidation != null || _joiningDate == null) {
      return;
    }

    widget.onSubmit(
      EmployeeFormData(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        designation: _designationController.text.trim(),
        joiningDate: _joiningDate!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasJoined = _joiningDate != null;
    final isActive = widget.initialEmployee?.status.isActive ?? true;
    final isVeteranEligible = hasJoined &&
        isActive &&
        AppDateUtils.hasMoreThanYearsOfService(
          _joiningDate!,
          AppConstants.tenureHighlightThresholdYears,
        );
    final duration =
        hasJoined ? AppDateUtils.serviceDuration(_joiningDate!) : null;

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FormSectionCard(
            title: 'Employee Details',
            subtitle: 'Enter the required information to save the employee record.',
            children: [
              AppTextField(
                label: 'Employee Name *',
                controller: _nameController,
                hintText: 'e.g., Aarav Sharma',
                prefixIcon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: Validators.name,
                errorText: _serverError('emp_name'),
                enabled: !widget.isSubmitting,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Email Address *',
                controller: _emailController,
                hintText: 'name@company.com',
                prefixIcon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: Validators.email,
                errorText: _serverError('emp_email'),
                enabled: !widget.isSubmitting,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Phone Number *',
                controller: _phoneController,
                hintText: '+91 98765 43210',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: Validators.phone,
                errorText: _serverError('emp_phone'),
                enabled: !widget.isSubmitting,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Address *',
                controller: _addressController,
                hintText: 'Street, city, state',
                prefixIcon: Icons.location_on_outlined,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                maxLines: 2,
                validator: Validators.address,
                errorText: _serverError('emp_address'),
                enabled: !widget.isSubmitting,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Designation *',
                controller: _designationController,
                hintText: 'e.g., Senior Flutter Developer',
                prefixIcon: Icons.badge_outlined,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: Validators.designation,
                errorText: _serverError('emp_designation'),
                enabled: !widget.isSubmitting,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Joining Date *',
                controller: _joiningDateController,
                hintText: 'YYYY.MM.DD',
                prefixIcon: Icons.calendar_today_outlined,
                suffixIcon: IconButton(
                  icon: const Icon(
                    Icons.date_range_rounded,
                    color: AppColors.obsidian,
                    size: 20,
                  ),
                  onPressed: widget.isSubmitting ? null : _pickJoiningDate,
                ),
                readOnly: true,
                enabled: !widget.isSubmitting,
                onTap: widget.isSubmitting ? null : _pickJoiningDate,
                errorText: _dateError ?? _serverError('emp_joining_date'),
                validator: (_) => Validators.joiningDate(_joiningDate),
              ),
              if (hasJoined && duration != null) ...[
                const SizedBox(height: AppSpacing.md),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: isVeteranEligible
                        ? AppColors.tenureGreenSurface
                        : AppColors.surfaceMuted,
                    borderRadius: AppRadii.mdAll,
                    border: Border.all(
                      color: isVeteranEligible
                          ? AppColors.tenureGreenBorder
                          : AppColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isVeteranEligible
                            ? Icons.workspace_premium_rounded
                            : Icons.schedule_rounded,
                        size: 20,
                        color: isVeteranEligible
                            ? AppColors.tenureGreenDark
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.xs + 2),
                      Expanded(
                        child: Text(
                          isVeteranEligible
                              ? 'Service duration: ${duration.toDetailedString()}. This employee will be highlighted in GREEN on the dashboard.'
                              : 'Service duration: ${duration.toDetailedString()}. Standard card styling applies.',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: isVeteranEligible
                                ? AppColors.tenureGreenDark
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              if (widget.onCancel != null) ...[
                Expanded(
                  child: AppButton(
                    label: 'Cancel',
                    variant: AppButtonVariant.outlined,
                    onPressed: widget.isSubmitting ? null : widget.onCancel,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                flex: 2,
                child: AppButton(
                  label: widget.submitLabel,
                  icon: Icons.check_rounded,
                  isLoading: widget.isSubmitting,
                  onPressed: _handleSubmit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.titleLarge),
          const SizedBox(height: 2),
          Text(subtitle, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.md),
          ...children,
        ],
      ),
    );
  }
}
