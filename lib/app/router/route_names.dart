/// Centralized route names and path definitions for GoRouter.
abstract final class RouteNames {
  static const String splash = 'splash';
  static const String dashboard = 'employee-dashboard';
  static const String employeeDetails = 'employee-details';
  static const String addEmployee = 'add-employee';
  static const String editEmployee = 'edit-employee';
}

abstract final class RoutePaths {
  static const String splash = '/splash';
  static const String dashboard = '/';
  static const String addEmployee = '/employees/new';
  static const String employeeDetails = '/employees/:id';
  static const String editEmployee = '/employees/:id/edit';
}
