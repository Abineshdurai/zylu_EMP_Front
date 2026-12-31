/// Centralized REST API endpoints for the Laravel/PHP backend.
///
/// Combined with `AppConfig.baseUrl` (loaded from `.env`),
/// these resolve to:
/// - `GET    /api/getAllEmployees`
/// - `GET    /api/getEmployeeById/{id}`
/// - `POST   /api/createEmployee`
/// - `PUT    /api/updateEmployee/?employeeId={id}`
/// - `DELETE /api/deleteEmployee/?employeeId={id}`
abstract final class ApiEndpoints {
  static const String employees = '/getAllEmployees';
  static const String createEmployee = '/createEmployee';
  static const String updateEmployee = '/updateEmployee/';
  static const String deleteEmployee = '/deleteEmployee/';

  static String employeeById(String id) => '/getEmployeeById/$id';
}
