import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/network/network_provider.dart';
import '../../../core/widgets/app_button.dart';
import '../../../shared/extensions/context_extensions.dart';
import '../../../shared/widgets/responsive_container.dart';
import '../../../shared/widgets/zylu_brand_logo.dart';
import '../models/employee_model.dart';
import '../providers/employee_provider.dart';
import '../widgets/employee_list.dart';
import '../widgets/employee_pagination.dart';
import '../widgets/employee_search_bar.dart';
import '../widgets/employee_stats_grid.dart';

/// Main dashboard screen showing KPI metrics, search, status filters,
/// paginated employee cards (with green highlight for Active > 5 yrs),
/// pull-to-refresh, and Add Employee actions.
class EmployeeDashboardScreen extends StatefulWidget {
  const EmployeeDashboardScreen({super.key});

  @override
  State<EmployeeDashboardScreen> createState() =>
      _EmployeeDashboardScreenState();
}

class _EmployeeDashboardScreenState extends State<EmployeeDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<EmployeeProvider>();
      // Skip duplicate startup fetch if SplashScreen already loaded the directory.
      if (provider.employees.isEmpty &&
          !provider.isLoading &&
          provider.errorMessage == null) {
        provider.loadEmployees(page: 1);
      }
    });
  }

  void _openAddEmployee() {
    context.pushNamed(RouteNames.addEmployee);
  }

  void _openEmployeeDetails(Employee employee) {
    context.pushNamed(
      RouteNames.employeeDetails,
      pathParameters: {'id': employee.id},
    );
  }

  Future<void> _handleFullRefresh() async {
    final networkProvider = context.read<NetworkProvider>();
    final employeeProvider = context.read<EmployeeProvider>();
    await Future.wait([
      networkProvider.checkConnection(),
      employeeProvider.reloadPage(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = !context.isCompact;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: AppSpacing.md,
        title: const ZyluBrandLogo(height: 24, subtitle: 'EMS'),
        actions: [
          IconButton(
            tooltip: 'Refresh directory',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _handleFullRefresh,
          ),
          if (isWide)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md, left: 4),
              child: FilledButton.icon(
                onPressed: _openAddEmployee,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Employee'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.white,
                  foregroundColor: AppColors.obsidian,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
                  textStyle: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            )
          else
            const SizedBox(width: AppSpacing.xs),
        ],
      ),
      floatingActionButton: isWide
          ? null
          : FloatingActionButton.extended(
              onPressed: _openAddEmployee,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text(
                'Add Employee',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
      body: RefreshIndicator(
        color: AppColors.obsidian,
        backgroundColor: AppColors.surface,
        onRefresh: _handleFullRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(
            top: AppSpacing.md,
            bottom: isWide ? AppSpacing.xxl : 96,
          ),
          child: ResponsiveContainer(
            child: Consumer<EmployeeProvider>(
              builder: (context, provider, _) {
                final hasActiveFilters =
                    provider.searchQuery.trim().isNotEmpty ||
                        provider.statusFilter != EmployeeStatusFilter.all;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Employee Directory',
                                style: AppTextStyles.headlineMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Manage workforce records, status, and service tenure.',
                                style: AppTextStyles.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        if (isWide)
                          AppButton(
                            label: 'Refresh',
                            icon: Icons.sync_rounded,
                            variant: AppButtonVariant.outlined,
                            height: 40,
                            isLoading: provider.isLoading || provider.isRefreshing,
                            onPressed: _handleFullRefresh,
                          ),
                      ],
                    ),
                    // Subtle dev-only fallback notice when Laravel API is unreachable
                    if (provider.isUsingFallbackData) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm + 2,
                          vertical: AppSpacing.xs + 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warningSurface,
                          borderRadius: AppRadii.mdAll,
                          border: Border.all(color: AppColors.warningBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 16,
                              color: AppColors.warning,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                'Development preview mode: Laravel API unreachable, showing local sample records.',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    // KPI stat cards
                    EmployeeStatsGrid(
                      stats: provider.stats,
                      isLoading: provider.isLoading,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Search & status filters
                    EmployeeSearchBar(
                      initialQuery: provider.searchQuery,
                      selectedFilter: provider.statusFilter,
                      onSearchChanged: provider.updateSearchQuery,
                      onSearchSubmitted: provider.submitSearch,
                      onFilterChanged: provider.setStatusFilter,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    // Highlight rule legend
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: AppColors.tenureGreenPrimary,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            'Green highlight indicates Active employees with more than 5 completed calendar years.',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    // Paginated employee list
                    EmployeeList(
                      employees: provider.employees,
                      isLoading: provider.isLoading,
                      errorMessage: provider.errorMessage,
                      hasActiveFilters: hasActiveFilters,
                      onEmployeeTap: _openEmployeeDetails,
                      onRetry: () => provider.loadEmployees(force: true),
                      onClearFilters: provider.clearFilters,
                      onAddEmployee: _openAddEmployee,
                    ),
                    if (provider.employees.isNotEmpty ||
                        provider.totalCount > 0) ...[
                      const SizedBox(height: AppSpacing.md),
                      EmployeePagination(
                        pagination: provider.pagination,
                        isLoading: provider.isLoading,
                        onPrevious: provider.previousPage,
                        onNext: provider.nextPage,
                        onPerPageChanged: provider.setPerPage,
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
