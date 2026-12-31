import 'package:dio/dio.dart';

import '../../../core/api/api_exceptions.dart';
import '../../../core/network/connectivity_service.dart';
import '../data/dummy_employees.dart';
import '../models/employee_model.dart';
import '../models/employee_response.dart';
import '../services/employee_api_service.dart';

/// Abstracts employee data retrieval and mutations between the Laravel API
/// service and an optional development-only fallback store.
///
/// In production (`enableMockFallback == false`), fallback data is never used.
class EmployeeRepository {
  EmployeeRepository({
    required this._apiService,
    required this._connectivityService,
    required this.enableMockFallback,
  });

  final EmployeeApiService _apiService;
  final ConnectivityService _connectivityService;
  final bool enableMockFallback;

  // In-memory store initialized lazily only in development fallback mode.
  List<Employee>? _fallbackStore;
  int _nextFallbackId = 15;

  List<Employee> get _store => _fallbackStore ??= DummyEmployees.seed();

  Future<EmployeeListResponse> fetchEmployees({
    required int page,
    required int perPage,
    String? search,
    EmployeeStatusFilter statusFilter = EmployeeStatusFilter.all,
    CancelToken? cancelToken,
  }) async {
    final hasInternet = await _connectivityService.hasInternetAccess();
    if (!hasInternet) {
      if (enableMockFallback) {
        return _fetchFromFallback(
          page: page,
          perPage: perPage,
          search: search,
          statusFilter: statusFilter,
        );
      }
      throw const NoInternetException();
    }

    try {
      return await _apiService.getEmployees(
        page: page,
        perPage: perPage,
        search: search,
        statusFilter: statusFilter,
        cancelToken: cancelToken,
      );
    } on ApiException catch (error) {
      if (error.isCancelled) rethrow;
      if (enableMockFallback && error.isNetworkError) {
        return _fetchFromFallback(
          page: page,
          perPage: perPage,
          search: search,
          statusFilter: statusFilter,
        );
      }
      rethrow;
    }
  }

  Future<Employee> fetchEmployeeById(
    String id, {
    CancelToken? cancelToken,
  }) async {
    final hasInternet = await _connectivityService.hasInternetAccess();
    if (!hasInternet) {
      if (enableMockFallback) {
        return _findInFallback(id);
      }
      throw const NoInternetException();
    }

    try {
      return await _apiService.getEmployeeById(id, cancelToken: cancelToken);
    } on ApiException catch (error) {
      if (error.isCancelled) rethrow;
      if (enableMockFallback && error.isNetworkError) {
        return _findInFallback(id);
      }
      rethrow;
    }
  }

  Future<Employee> createEmployee(EmployeeFormData data) async {
    final hasInternet = await _connectivityService.hasInternetAccess();
    if (!hasInternet) {
      if (enableMockFallback) {
        return _createInFallback(data);
      }
      throw const NoInternetException();
    }

    try {
      return await _apiService.createEmployee(data);
    } on ApiException catch (error) {
      if (enableMockFallback && error.isNetworkError) {
        return _createInFallback(data);
      }
      rethrow;
    }
  }

  Future<Employee> updateEmployee(String id, EmployeeUpdateData data) async {
    final hasInternet = await _connectivityService.hasInternetAccess();
    if (!hasInternet) {
      if (enableMockFallback) {
        return _updateInFallback(id, data);
      }
      throw const NoInternetException();
    }

    try {
      return await _apiService.updateEmployee(id, data);
    } on ApiException catch (error) {
      if (enableMockFallback && error.isNetworkError) {
        return _updateInFallback(id, data);
      }
      rethrow;
    }
  }

  Future<void> deleteEmployee(String id) async {
    final hasInternet = await _connectivityService.hasInternetAccess();
    if (!hasInternet) {
      if (enableMockFallback) {
        _deleteInFallback(id);
        return;
      }
      throw const NoInternetException();
    }

    try {
      await _apiService.deleteEmployee(id);
    } on ApiException catch (error) {
      if (enableMockFallback && error.isNetworkError) {
        _deleteInFallback(id);
        return;
      }
      rethrow;
    }
  }

  // ---- Development-only fallback helpers ----

  EmployeeListResponse _fetchFromFallback({
    required int page,
    required int perPage,
    String? search,
    required EmployeeStatusFilter statusFilter,
  }) {
    final all = _store;
    final globalStats = EmployeeStats.fromEmployees(all);

    final query = search?.trim().toLowerCase() ?? '';
    final filtered = all.where((employee) {
      final matchesStatus = switch (statusFilter) {
        EmployeeStatusFilter.all => true,
        EmployeeStatusFilter.active => employee.status.isActive,
        EmployeeStatusFilter.inactive => !employee.status.isActive,
      };
      if (!matchesStatus) return false;
      if (query.isEmpty) return true;

      return employee.name.toLowerCase().contains(query) ||
          employee.email.toLowerCase().contains(query) ||
          employee.employeeCode.toLowerCase().contains(query) ||
          employee.designation.toLowerCase().contains(query) ||
          employee.address.toLowerCase().contains(query) ||
          employee.phone.toLowerCase().contains(query);
    }).toList();

    final safePerPage = perPage < 1 ? 10 : perPage;
    final total = filtered.length;
    final lastPage = total == 0 ? 1 : (total / safePerPage).ceil();
    final safePage = page.clamp(1, lastPage);

    final startIndex = (safePage - 1) * safePerPage;
    final endIndex = (startIndex + safePerPage).clamp(0, total);
    final slice = startIndex >= total
        ? <Employee>[]
        : filtered.sublist(startIndex, endIndex);

    return EmployeeListResponse(
      employees: slice,
      meta: PaginationMeta(
        currentPage: safePage,
        lastPage: lastPage,
        perPage: safePerPage,
        total: total,
        from: total == 0 ? 0 : startIndex + 1,
        to: total == 0 ? 0 : endIndex,
      ),
      stats: globalStats,
      isFallbackData: true,
    );
  }

  Employee _findInFallback(String id) {
    final match = _store.where((e) => e.id == id);
    if (match.isEmpty) {
      throw const ApiException(
        statusCode: 404,
        message: 'The requested employee record could not be found.',
      );
    }
    return match.first;
  }

  Employee _createInFallback(EmployeeFormData data) {
    final newId = '${_nextFallbackId++}';
    final employee = Employee(
      id: newId,
      employeeCode: 'ZYL-${newId.padLeft(3, '0')}',
      name: data.name.trim(),
      email: data.email.trim(),
      phone: data.phone.trim(),
      address: data.address.trim(),
      designation: data.designation.trim(),
      joiningDate: data.joiningDate,
      status: EmployeeStatus.active,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _store.insert(0, employee);
    return employee;
  }

  Employee _updateInFallback(String id, EmployeeUpdateData data) {
    final index = _store.indexWhere((e) => e.id == id);
    if (index == -1) {
      throw const ApiException(
        statusCode: 404,
        message: 'Employee not found for update.',
      );
    }
    final existing = _store[index];
    final updated = existing.copyWith(
      name: data.name?.trim(),
      email: data.email?.trim(),
      phone: data.phone?.trim(),
      address: data.address?.trim(),
      designation: data.designation?.trim(),
      joiningDate: data.joiningDate,
      status: data.status,
      updatedAt: DateTime.now(),
    );
    _store[index] = updated;
    return updated;
  }

  void _deleteInFallback(String id) {
    _store.removeWhere((e) => e.id == id);
  }
}
