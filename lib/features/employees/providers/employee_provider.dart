import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/api/api_exceptions.dart';
import '../../../core/constants/app_constants.dart';
import '../models/employee_model.dart';
import '../models/employee_response.dart';
import '../repositories/employee_repository.dart';

/// Result wrapper for CRUD mutations so UI screens can display accurate feedback.
class EmployeeActionResult {
  const EmployeeActionResult.success({this.employee})
      : isSuccess = true,
        errorMessage = null,
        fieldErrors = const {};

  const EmployeeActionResult.failure({
    required this.errorMessage,
    this.fieldErrors = const {},
  })  : isSuccess = false,
        employee = null;

  final bool isSuccess;
  final Employee? employee;
  final String? errorMessage;
  final Map<String, List<String>> fieldErrors;
}

/// Manages employee list, server-side pagination, search, filters, details,
/// and CRUD operations with duplicate-request protection.
class EmployeeProvider extends ChangeNotifier {
  EmployeeProvider({required this._repository});

  final EmployeeRepository _repository;

  // List & pagination state
  List<Employee> _employees = const [];
  PaginationMeta _pagination = PaginationMeta.empty(
    perPage: AppConstants.defaultPerPage,
  );
  EmployeeStats _stats = const EmployeeStats.empty();
  String _searchQuery = '';
  EmployeeStatusFilter _statusFilter = EmployeeStatusFilter.all;
  bool _isUsingFallbackData = false;

  // Loading & error flags
  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _isLoadingDetails = false;
  bool _isSubmitting = false;
  bool _isDeleting = false;
  String? _errorMessage;
  String? _detailsErrorMessage;
  Employee? _selectedEmployee;

  // Duplicate-request guard key
  String? _activeRequestKey;
  int _requestSequence = 0;
  Timer? _searchDebounce;
  bool _disposed = false;

  // Public getters
  List<Employee> get employees => _employees;
  PaginationMeta get pagination => _pagination;
  EmployeeStats get stats => _stats;
  String get searchQuery => _searchQuery;
  EmployeeStatusFilter get statusFilter => _statusFilter;
  bool get isUsingFallbackData => _isUsingFallbackData;

  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get isLoadingDetails => _isLoadingDetails;
  bool get isSubmitting => _isSubmitting;
  bool get isDeleting => _isDeleting;
  String? get errorMessage => _errorMessage;
  String? get detailsErrorMessage => _detailsErrorMessage;
  Employee? get selectedEmployee => _selectedEmployee;

  int get currentPage => _pagination.currentPage;
  int get totalPages => _pagination.safeLastPage;
  int get perPage => _pagination.perPage;
  int get totalCount => _pagination.total;
  bool get hasNextPage => _pagination.hasNextPage;
  bool get hasPreviousPage => _pagination.hasPreviousPage;

  /// Loads employees for the specified page while preserving search and filter.
  Future<void> loadEmployees({
    int? page,
    int? perPage,
    bool isRefresh = false,
    bool force = false,
  }) async {
    final targetPage = page ?? _pagination.currentPage;
    final targetPerPage = perPage ?? _pagination.perPage;
    final requestKey =
        'p=$targetPage|pp=$targetPerPage|s=$_searchQuery|f=${_statusFilter.apiValue}';

    // Prevent duplicate concurrent requests for the exact same query.
    if (!force && !isRefresh && _isLoading && _activeRequestKey == requestKey) {
      return;
    }

    final seq = ++_requestSequence;
    _activeRequestKey = requestKey;
    _errorMessage = null;

    if (isRefresh) {
      _isRefreshing = true;
    } else {
      _isLoading = true;
    }
    _safeNotify();

    try {
      final response = await _repository.fetchEmployees(
        page: targetPage,
        perPage: targetPerPage,
        search: _searchQuery,
        statusFilter: _statusFilter,
      );

      // Ignore stale responses if a newer query has already started.
      if (seq != _requestSequence || _disposed) return;

      _employees = response.employees;
      _pagination = response.meta;
      _isUsingFallbackData = response.isFallbackData;
      _stats = response.stats ??
          EmployeeStats.fromEmployees(
            response.employees,
            overrideTotal: _statusFilter == EmployeeStatusFilter.all &&
                    _searchQuery.trim().isEmpty
                ? response.meta.total
                : null,
          );
    } on ApiException catch (error) {
      if (seq != _requestSequence || _disposed) return;
      _errorMessage = error.message;
    } catch (_) {
      if (seq != _requestSequence || _disposed) return;
      _errorMessage = 'Unable to load employees. Please try again.';
    } finally {
      if (seq == _requestSequence && !_disposed) {
        _isLoading = false;
        _isRefreshing = false;
        _activeRequestKey = null;
        _safeNotify();
      }
    }
  }

  /// Pull-to-refresh helper keeping active search and filter intact.
  Future<void> refresh() => loadEmployees(
        page: _pagination.currentPage,
        isRefresh: true,
        force: true,
      );

  /// Full-page reload triggered by pull-down-to-refresh on the dashboard:
  /// resets search, filter, and page back to initial state and reloads everything
  /// fresh from the backend API.
  Future<void> reloadPage() async {
    _searchDebounce?.cancel();
    _searchQuery = '';
    _statusFilter = EmployeeStatusFilter.all;
    _employees = const [];
    _stats = const EmployeeStats.empty();
    _errorMessage = null;
    _pagination = PaginationMeta.empty(perPage: _pagination.perPage);
    _safeNotify();

    await loadEmployees(page: 1, force: true);
  }

  /// Updates search query with debounce and resets pagination to page 1.
  void updateSearchQuery(String query) {
    final normalized = query;
    if (_searchQuery == normalized) return;
    _searchQuery = normalized;
    _safeNotify();

    _searchDebounce?.cancel();
    _searchDebounce = Timer(AppConstants.searchDebounceDuration, () {
      loadEmployees(page: 1, force: true);
    });
  }

  /// Applies search immediately (e.g., on keyboard submit or clear button).
  void submitSearch(String query) {
    _searchDebounce?.cancel();
    _searchQuery = query;
    loadEmployees(page: 1, force: true);
  }

  /// Changes the status filter (All / Active / Inactive) and resets to page 1.
  Future<void> setStatusFilter(EmployeeStatusFilter filter) async {
    if (_statusFilter == filter) return;
    _statusFilter = filter;
    await loadEmployees(page: 1, force: true);
  }

  /// Clears search and resets filter back to All.
  Future<void> clearFilters() async {
    _searchDebounce?.cancel();
    _searchQuery = '';
    _statusFilter = EmployeeStatusFilter.all;
    await loadEmployees(page: 1, force: true);
  }

  /// Changes page size and returns to page 1.
  Future<void> setPerPage(int newPerPage) async {
    if (_pagination.perPage == newPerPage) return;
    await loadEmployees(page: 1, perPage: newPerPage, force: true);
  }

  Future<void> nextPage() async {
    if (!hasNextPage || _isLoading) return;
    await loadEmployees(page: currentPage + 1);
  }

  Future<void> previousPage() async {
    if (!hasPreviousPage || _isLoading) return;
    await loadEmployees(page: currentPage - 1);
  }

  Future<void> goToPage(int page) async {
    final clamped = page.clamp(1, totalPages);
    if (clamped == currentPage && _employees.isNotEmpty) return;
    await loadEmployees(page: clamped);
  }

  /// Finds an employee in memory first or fetches complete details by [id].
  Future<void> loadEmployeeDetails(String id, {bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = _findInCurrentList(id);
      if (cached != null) {
        _selectedEmployee = cached;
      }
    }

    _detailsErrorMessage = null;
    _isLoadingDetails = true;
    _safeNotify();

    try {
      final employee = await _repository.fetchEmployeeById(id);
      if (_disposed) return;
      _selectedEmployee = employee;
      _replaceInCurrentList(employee);
    } on ApiException catch (error) {
      if (_disposed) return;
      _detailsErrorMessage = error.message;
    } catch (_) {
      if (_disposed) return;
      _detailsErrorMessage = 'Failed to load employee details.';
    } finally {
      if (!_disposed) {
        _isLoadingDetails = false;
        _safeNotify();
      }
    }
  }

  /// Adds a new employee and refreshes the paginated list.
  Future<EmployeeActionResult> createEmployee(EmployeeFormData data) async {
    if (_isSubmitting) {
      return const EmployeeActionResult.failure(
        errorMessage: 'A request is already in progress.',
      );
    }

    _isSubmitting = true;
    _safeNotify();

    try {
      final created = await _repository.createEmployee(data);
      _selectedEmployee = created;
      await loadEmployees(page: 1, force: true);
      return EmployeeActionResult.success(employee: created);
    } on ApiException catch (error) {
      return EmployeeActionResult.failure(
        errorMessage: error.message,
        fieldErrors: error.fieldErrors,
      );
    } catch (_) {
      return const EmployeeActionResult.failure(
        errorMessage: 'Could not add employee. Please try again.',
      );
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  /// Updates one or more fields of an existing employee and refreshes list + details.
  Future<EmployeeActionResult> updateEmployee(
    String id,
    EmployeeUpdateData data,
  ) async {
    if (data.isEmpty) {
      return const EmployeeActionResult.failure(
        errorMessage: 'No changes to update.',
      );
    }
    if (_isSubmitting) {
      return const EmployeeActionResult.failure(
        errorMessage: 'A request is already in progress.',
      );
    }

    _isSubmitting = true;
    _safeNotify();

    try {
      final updated = await _repository.updateEmployee(id, data);
      _selectedEmployee = updated;
      _replaceInCurrentList(updated);
      await loadEmployees(page: currentPage, force: true);
      return EmployeeActionResult.success(employee: updated);
    } on ApiException catch (error) {
      return EmployeeActionResult.failure(
        errorMessage: error.message,
        fieldErrors: error.fieldErrors,
      );
    } catch (_) {
      return const EmployeeActionResult.failure(
        errorMessage: 'Could not update employee. Please try again.',
      );
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  /// Deletes an employee and refreshes the current page (stepping back if empty).
  Future<EmployeeActionResult> deleteEmployee(String id) async {
    if (_isDeleting) {
      return const EmployeeActionResult.failure(
        errorMessage: 'A delete operation is already in progress.',
      );
    }

    _isDeleting = true;
    _safeNotify();

    try {
      await _repository.deleteEmployee(id);
      if (_selectedEmployee?.id == id) {
        _selectedEmployee = null;
      }

      // If deleting the last remaining item on a page > 1, step back one page.
      final shouldStepBack = _employees.length == 1 && currentPage > 1;
      final targetPage = shouldStepBack ? currentPage - 1 : currentPage;
      await loadEmployees(page: targetPage, force: true);
      return const EmployeeActionResult.success();
    } on ApiException catch (error) {
      return EmployeeActionResult.failure(errorMessage: error.message);
    } catch (_) {
      return const EmployeeActionResult.failure(
        errorMessage: 'Could not delete employee. Please try again.',
      );
    } finally {
      _isDeleting = false;
      _safeNotify();
    }
  }

  Employee? _findInCurrentList(String id) {
    for (final emp in _employees) {
      if (emp.id == id) return emp;
    }
    return null;
  }

  void _replaceInCurrentList(Employee updated) {
    final index = _employees.indexWhere((e) => e.id == updated.id);
    if (index != -1) {
      final copy = List<Employee>.from(_employees);
      copy[index] = updated;
      _employees = copy;
    }
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _searchDebounce?.cancel();
    super.dispose();
  }
}
