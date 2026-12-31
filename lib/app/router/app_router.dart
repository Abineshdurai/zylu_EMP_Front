import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_error_widget.dart';
import '../../features/employees/screens/add_employee_screen.dart';
import '../../features/employees/screens/edit_employee_screen.dart';
import '../../features/employees/screens/employee_dashboard_screen.dart';
import '../../features/employees/screens/employee_details_screen.dart';
import '../../features/splash/screens/splash_screen.dart';
import 'route_names.dart';

/// Centralized GoRouter configuration for Zylu EMS.
///
/// Always navigate via [RouteNames] instead of hardcoded path strings in widgets.
abstract final class AppRouter {
  static GoRouter createRouter({
    String initialLocation = RoutePaths.splash,
  }) {
    return GoRouter(
      initialLocation: initialLocation,
      debugLogDiagnostics: false,
      routes: [
        GoRoute(
          name: RouteNames.splash,
          path: RoutePaths.splash,
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          name: RouteNames.dashboard,
          path: RoutePaths.dashboard,
          builder: (context, state) => const EmployeeDashboardScreen(),
        ),
        GoRoute(
          name: RouteNames.addEmployee,
          path: RoutePaths.addEmployee,
          builder: (context, state) => const AddEmployeeScreen(),
        ),
        GoRoute(
          name: RouteNames.employeeDetails,
          path: RoutePaths.employeeDetails,
          builder: (context, state) {
            final employeeId = state.pathParameters['id'] ?? '';
            return EmployeeDetailsScreen(employeeId: employeeId);
          },
        ),
        GoRoute(
          name: RouteNames.editEmployee,
          path: RoutePaths.editEmployee,
          builder: (context, state) {
            final employeeId = state.pathParameters['id'] ?? '';
            return EditEmployeeScreen(employeeId: employeeId);
          },
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Page Not Found')),
        body: AppErrorWidget(
          title: 'Route not found',
          message: 'The requested page "${state.uri}" does not exist.',
          retryLabel: 'Go to Dashboard',
          onRetry: () => context.goNamed(RouteNames.dashboard),
        ),
      ),
    );
  }
}
