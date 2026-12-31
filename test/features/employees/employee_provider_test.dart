import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zylu_ems/core/api/api_client.dart';
import 'package:zylu_ems/core/network/connectivity_service.dart';
import 'package:zylu_ems/features/employees/models/employee_model.dart';
import 'package:zylu_ems/features/employees/providers/employee_provider.dart';
import 'package:zylu_ems/features/employees/repositories/employee_repository.dart';
import 'package:zylu_ems/features/employees/services/employee_api_service.dart';

class _OfflineConnectivityService extends ConnectivityService {
  _OfflineConnectivityService()
      : super(
          connectivity: Connectivity(),
          internetProbe: () async => false,
        );

  @override
  Future<bool> hasInternetAccess() async => false;

  @override
  Future<ConnectionStatus> checkStatus() async => ConnectionStatus.offline;
}

EmployeeRepository _createFallbackRepository() {
  final apiService = EmployeeApiService(
    apiClient: ApiClient(
      baseUrl: 'https://test.local/api',
      enableLogging: false,
      dio: Dio(),
    ),
  );
  return EmployeeRepository(
    apiService: apiService,
    connectivityService: _OfflineConnectivityService(),
    enableMockFallback: true,
  );
}

void main() {
  test('paginates, preserves search/filter across pages, and supports CRUD', () async {
    final provider = EmployeeProvider(repository: _createFallbackRepository());

    await provider.loadEmployees(page: 1, perPage: 5);
    expect(provider.employees, hasLength(5));
    expect(provider.currentPage, 1);
    expect(provider.totalCount, 14);
    expect(provider.totalPages, 3);
    expect(provider.hasNextPage, true);
    expect(provider.isUsingFallbackData, true);

    await provider.nextPage();
    expect(provider.currentPage, 2);
    expect(provider.employees, hasLength(5));

    // Apply status filter -> resets to page 1
    await provider.setStatusFilter(EmployeeStatusFilter.inactive);
    expect(provider.currentPage, 1);
    expect(provider.employees.every((e) => !e.status.isActive), true);

    // Clear filter and add new employee
    await provider.clearFilters();
    final createResult = await provider.createEmployee(
      EmployeeFormData(
        name: 'Test New Hire',
        email: 'newhire@zylu.io',
        phone: '+91 90000 11111',
        address: 'Indiranagar, Bengaluru',
        designation: 'Flutter Developer',
        joiningDate: DateTime(2024, 1, 10),
      ),
    );
    expect(createResult.isSuccess, true);
    expect(provider.totalCount, 15);
    expect(provider.employees.first.name, 'Test New Hire');

    // Partial update: send ONLY the changed field(s)
    final createdId = createResult.employee!.id;
    final updateResult = await provider.updateEmployee(
      createdId,
      const EmployeeUpdateData(
        name: 'Test Updated Hire',
        designation: 'Senior Flutter Developer',
      ),
    );
    expect(updateResult.isSuccess, true);
    expect(provider.selectedEmployee?.name, 'Test Updated Hire');
    expect(provider.selectedEmployee?.designation, 'Senior Flutter Developer');
    // Unchanged fields remain intact
    expect(provider.selectedEmployee?.email, 'newhire@zylu.io');
    expect(provider.selectedEmployee?.address, 'Indiranagar, Bengaluru');

    // Toggle status only (sends {"emp_status": "inactive"})
    final statusResult = await provider.updateEmployee(
      createdId,
      const EmployeeUpdateData(status: EmployeeStatus.inactive),
    );
    expect(statusResult.isSuccess, true);
    expect(provider.selectedEmployee?.status, EmployeeStatus.inactive);
    expect(provider.selectedEmployee?.name, 'Test Updated Hire');

    // Delete employee
    final deleteResult = await provider.deleteEmployee(createdId);
    expect(deleteResult.isSuccess, true);
    expect(provider.totalCount, 14);

    provider.dispose();
  });
}
