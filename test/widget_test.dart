import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zylu_ems/app/app.dart';
import 'package:zylu_ems/app/theme/app_colors.dart';
import 'package:zylu_ems/app/theme/app_theme.dart';
import 'package:zylu_ems/core/api/api_client.dart';
import 'package:zylu_ems/core/network/connectivity_service.dart';
import 'package:zylu_ems/core/network/network_provider.dart';
import 'package:zylu_ems/features/employees/models/employee_model.dart';
import 'package:zylu_ems/features/employees/providers/employee_provider.dart';
import 'package:zylu_ems/features/employees/repositories/employee_repository.dart';
import 'package:zylu_ems/features/employees/services/employee_api_service.dart';
import 'package:zylu_ems/features/employees/widgets/employee_card.dart';
import 'package:zylu_ems/features/employees/widgets/employee_form.dart';

class _FakeConnectivityService extends ConnectivityService {
  _FakeConnectivityService({required this.online})
      : super(
          connectivity: Connectivity(),
          internetProbe: () async => online,
        );

  final bool online;

  @override
  Future<bool> hasInternetAccess() async => online;

  @override
  Future<ConnectionStatus> checkStatus() async =>
      online ? ConnectionStatus.online : ConnectionStatus.offline;

  @override
  Stream<ConnectionStatus> get onStatusChanged => const Stream.empty();
}

void main() {
  group('EmployeeCard highlight widget tests', () {
    final asOf = DateTime(2026, 12, 30);

    testWidgets('highlights Active > 5 years employee card in GREEN',
        (tester) async {
      final employee = Employee(
        id: '1',
        employeeCode: 'ZYL-001',
        name: 'Aarav Sharma',
        email: 'aarav@zylu.io',
        phone: '+91 98765 43210',
        address: 'Indiranagar, Bengaluru',
        designation: 'Architect',
        joiningDate: DateTime(2019, 3, 18),
        status: EmployeeStatus.active,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: EmployeeCard(
              employee: employee,
              asOf: asOf,
              onTap: () {},
            ),
          ),
        ),
      );

      final banner = tester.widget<Banner>(
        find.descendant(
          of: find.byType(EmployeeCard),
          matching: find.byType(Banner),
        ),
      );
      expect(banner.message, '5+ YRS');
      expect(banner.location, BannerLocation.topEnd);
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(EmployeeCard),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(material.color, AppColors.tenureGreenSurface);
    });

    testWidgets('does NOT highlight Inactive > 5 years employee card',
        (tester) async {
      final employee = Employee(
        id: '2',
        employeeCode: 'ZYL-002',
        name: 'Vikram Patel',
        email: 'vikram@zylu.io',
        phone: '+91 98201 33445',
        address: 'Navrangpura, Ahmedabad',
        designation: 'Controller',
        joiningDate: DateTime(2017, 1, 9),
        status: EmployeeStatus.inactive,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: EmployeeCard(
              employee: employee,
              asOf: asOf,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(EmployeeCard),
          matching: find.byType(Banner),
        ),
        findsNothing,
      );
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(EmployeeCard),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(material.color, AppColors.surface);
    });
  });

  group('EmployeeForm validation widget tests', () {
    testWidgets('shows validation errors when submitted empty', (tester) async {
      EmployeeFormData? submitted;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: EmployeeForm(
                submitLabel: 'Add Employee',
                isSubmitting: false,
                onSubmit: (data) => submitted = data,
              ),
            ),
          ),
        ),
      );

      await tester.ensureVisible(find.text('Add Employee'));
      await tester.tap(find.text('Add Employee'));
      await tester.pumpAndSettle();

      expect(submitted, isNull);
      expect(find.text('Employee name is required.'), findsOneWidget);
      expect(find.text('Email address is required.'), findsOneWidget);
      expect(find.text('Phone number is required.'), findsOneWidget);
      expect(find.text('Address is required.'), findsOneWidget);
      expect(find.text('Designation is required.'), findsOneWidget);
      expect(find.text('Joining date is required.'), findsOneWidget);
      expect(find.text('Department *'), findsNothing);
      expect(find.text('Employment Status *'), findsNothing);
    });
  });

  group('ZyluEmsApp splash & dashboard smoke test', () {
    testWidgets(
        'shows splash logo with loader, hides debug banner, and opens dashboard',
        (tester) async {
      final fakeConnectivity = _FakeConnectivityService(online: false);
      final networkProvider = NetworkProvider(
        connectivityService: fakeConnectivity,
      );
      final employeeProvider = EmployeeProvider(
        repository: EmployeeRepository(
          apiService: EmployeeApiService(
            apiClient: ApiClient(
              baseUrl: 'https://test.local/api',
              enableLogging: false,
              dio: Dio(),
            ),
          ),
          connectivityService: fakeConnectivity,
          enableMockFallback: true,
        ),
      );

      await tester.pumpWidget(
        ZyluEmsApp(
          networkProvider: networkProvider,
          employeeProvider: employeeProvider,
        ),
      );

      // Debug banner disabled even in dev flavor
      final appWidget = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(appWidget.debugShowCheckedModeBanner, false);

      // Splash screen shown with logo & loading indicator while API loads
      expect(find.text('EMPLOYEE MANAGEMENT SYSTEM'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Advance past splash minimum duration and settle transitions
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pumpAndSettle();

      // Transitions into Employee Directory dashboard with loaded records
      expect(find.text('Employee Directory'), findsOneWidget);
      expect(find.text('Total Employees'), findsOneWidget);
      expect(find.text('5+ Yrs Active'), findsOneWidget);
      expect(find.text('Aarav Sharma'), findsOneWidget);
      expect(find.text('Page 1 of 2'), findsOneWidget);

      networkProvider.dispose();
      employeeProvider.dispose();
    });
  });
}
