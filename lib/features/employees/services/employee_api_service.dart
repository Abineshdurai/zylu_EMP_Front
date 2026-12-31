import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/employee_model.dart';
import '../models/employee_response.dart';

/// Pure REST API service communicating with the Laravel/PHP backend via [ApiClient].
class EmployeeApiService {
  EmployeeApiService({required this._apiClient});

  final ApiClient _apiClient;

  /// `GET /api/getAllEmployees?page=1&per_page=10&search=john&isActive=active`
  ///
  /// Omits `isActive` when [statusFilter] is [EmployeeStatusFilter.all].
  Future<EmployeeListResponse> getEmployees({
    required int page,
    required int perPage,
    String? search,
    EmployeeStatusFilter statusFilter = EmployeeStatusFilter.all,
    CancelToken? cancelToken,
  }) async {
    final trimmedSearch = search?.trim() ?? '';
    final queryParams = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      if (trimmedSearch.isNotEmpty) 'search': trimmedSearch,
      if (statusFilter.queryValue != null) 'isActive': statusFilter.queryValue,
    };

    final response = await _apiClient.get<dynamic>(
      ApiEndpoints.employees,
      queryParameters: queryParams,
      cancelToken: cancelToken,
    );

    return EmployeeListResponse.fromDynamic(
      response.data,
      requestedPage: page,
      requestedPerPage: perPage,
    );
  }

  /// `GET /api/employees/{id}`
  Future<Employee> getEmployeeById(
    String id, {
    CancelToken? cancelToken,
  }) async {
    final response = await _apiClient.get<dynamic>(
      ApiEndpoints.employeeById(id),
      cancelToken: cancelToken,
    );
    return EmployeeListResponse.parseSingleEmployee(response.data);
  }

  /// `POST /api/createEmployee`
  Future<Employee> createEmployee(EmployeeFormData data) async {
    final response = await _apiClient.post<dynamic>(
      ApiEndpoints.createEmployee,
      data: data.toJson(),
    );
    return EmployeeListResponse.parseSingleEmployee(response.data);
  }

  /// `PUT /api/updateEmployee/?employeeId={id}`
  ///
  /// Sends only the non-null field(s) provided in [data].
  Future<Employee> updateEmployee(String id, EmployeeUpdateData data) async {
    final response = await _apiClient.put<dynamic>(
      ApiEndpoints.updateEmployee,
      queryParameters: {'employeeId': id},
      data: data.toJson(),
    );
    return EmployeeListResponse.parseSingleEmployee(response.data);
  }

  /// `DELETE /api/deleteEmployee/?employeeId={id}`
  Future<void> deleteEmployee(String id) async {
    await _apiClient.delete<dynamic>(
      ApiEndpoints.deleteEmployee,
      queryParameters: {'employeeId': id},
    );
  }
}
