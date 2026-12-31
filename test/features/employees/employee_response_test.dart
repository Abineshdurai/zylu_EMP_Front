import 'package:flutter_test/flutter_test.dart';
import 'package:zylu_ems/features/employees/models/employee_model.dart';
import 'package:zylu_ems/features/employees/models/employee_response.dart';

void main() {
  group('Employee highlighting rule', () {
    final asOf = DateTime(2026, 12, 30);

    test('Active with > 5 years is eligible for green highlight', () {
      final emp = Employee(
        id: '1',
        employeeCode: 'ZYL-001',
        name: 'Aarav Sharma',
        email: 'aarav@zylu.io',
        phone: '+91 98765 43210',
        address: 'Indiranagar, Bengaluru',
        designation: 'Architect',
        joiningDate: DateTime(2020, 1, 1),
        status: EmployeeStatus.active,
      );

      expect(emp.isEligibleForGreenHighlight(asOf: asOf), true);
    });

    test('Inactive with > 5 years is NOT eligible for green highlight', () {
      final emp = Employee(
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

      expect(emp.isEligibleForGreenHighlight(asOf: asOf), false);
    });

    test('Active with <= 5 years is NOT eligible for green highlight', () {
      final emp = Employee(
        id: '3',
        employeeCode: 'ZYL-003',
        name: 'Ananya Verma',
        email: 'ananya@zylu.io',
        phone: '+91 97400 77889',
        address: 'Bandra West, Mumbai',
        designation: 'Designer',
        joiningDate: DateTime(2021, 12, 30),
        status: EmployeeStatus.active,
      );

      expect(emp.isEligibleForGreenHighlight(asOf: asOf), false);
    });
  });

  group('EmployeeFormData createEmployee payload', () {
    test('serializes strictly the 6 required emp_* fields', () {
      final payload = EmployeeFormData(
        name: 'Aarav Sharma',
        email: 'aarav@zylu.io',
        phone: '+91 98765 43210',
        address: 'Indiranagar, Bengaluru',
        designation: 'Senior Engineer',
        joiningDate: DateTime(2020, 5, 14),
      ).toJson();

      expect(payload, {
        'emp_name': 'Aarav Sharma',
        'emp_email': 'aarav@zylu.io',
        'emp_phone': '+91 98765 43210',
        'emp_address': 'Indiranagar, Bengaluru',
        'emp_designation': 'Senior Engineer',
        'emp_joining_date': '2020.05.14',
      });
      expect(payload.keys, hasLength(6));
    });

    test('EmployeeUpdateData serializes only the provided field(s)', () {
      const singleField = EmployeeUpdateData(designation: 'Staff Engineer');
      expect(singleField.isEmpty, false);
      expect(singleField.toJson(), {'emp_designation': 'Staff Engineer'});

      const statusOnlyInactive =
          EmployeeUpdateData(status: EmployeeStatus.inactive);
      expect(statusOnlyInactive.toJson(), {'emp_status': 'inactive'});

      const statusOnlyActive =
          EmployeeUpdateData(status: EmployeeStatus.active);
      expect(statusOnlyActive.toJson(), {'emp_status': 'active'});

      const empty = EmployeeUpdateData();
      expect(empty.isEmpty, true);
      expect(empty.toJson(), isEmpty);
    });

    test('EmployeeFormData.diffFrom includes only changed fields', () {
      final original = Employee(
        id: '1',
        employeeCode: 'ZYL-001',
        name: 'Aarav Sharma',
        email: 'aarav@zylu.io',
        phone: '+91 98765 43210',
        address: 'Indiranagar, Bengaluru',
        designation: 'Senior Engineer',
        joiningDate: DateTime(2020, 5, 14),
      );

      final edited = EmployeeFormData(
        name: 'Aarav Sharma',
        email: 'aarav@zylu.io',
        phone: '+91 90000 11111',
        address: 'Indiranagar, Bengaluru',
        designation: 'Senior Engineer',
        joiningDate: DateTime(2020, 5, 14),
      );

      final diff = edited.diffFrom(original);
      expect(diff.toJson(), {'emp_phone': '+91 90000 11111'});
    });
  });

  group('EmployeeListResponse Laravel parser', () {
    test('parses emp_* Laravel LengthAwarePaginator JSON', () {
      final json = {
        'current_page': 2,
        'last_page': 4,
        'per_page': 10,
        'total': 35,
        'from': 11,
        'to': 20,
        'data': [
          {
            'id': 11,
            'employee_code': 'ZYL-011',
            'emp_name': 'Jane Doe',
            'emp_email': 'jane@zylu.io',
            'emp_phone': '+1 555 0100',
            'emp_address': 'MG Road, Kochi',
            'emp_designation': 'Engineer',
            'emp_joining_date': '2019.06.15',
            'status': 'active',
          },
        ],
      };

      final parsed = EmployeeListResponse.fromDynamic(json);
      expect(parsed.employees, hasLength(1));
      expect(parsed.employees.first.name, 'Jane Doe');
      expect(parsed.employees.first.address, 'MG Road, Kochi');
      expect(parsed.employees.first.designation, 'Engineer');
      expect(parsed.meta.currentPage, 2);
      expect(parsed.meta.lastPage, 4);
      expect(parsed.meta.perPage, 10);
      expect(parsed.meta.total, 35);
      expect(parsed.meta.from, 11);
      expect(parsed.meta.to, 20);
      expect(parsed.meta.hasNextPage, true);
      expect(parsed.meta.hasPreviousPage, true);
    });

    test('parses Laravel API Resource Collection with meta and stats', () {
      final json = {
        'data': [
          {
            'id': 1,
            'name': 'John Smith',
            'email': 'john@zylu.io',
            'phone': '+1 555 0199',
            'address': 'Koramangala, Bengaluru',
            'designation': 'Lead',
            'joining_date': '2018-04-01',
            'status': 1,
          },
        ],
        'meta': {
          'current_page': 1,
          'last_page': 2,
          'per_page': 5,
          'total': 8,
          'from': 1,
          'to': 5,
        },
        'stats': {
          'total': 8,
          'active': 6,
          'inactive': 2,
          'veteran_active': 3,
        },
      };

      final parsed = EmployeeListResponse.fromDynamic(json);
      expect(parsed.employees.single.status, EmployeeStatus.active);
      expect(parsed.meta.lastPage, 2);
      expect(parsed.stats?.totalEmployees, 8);
      expect(parsed.stats?.activeEmployees, 6);
      expect(parsed.stats?.inactiveEmployees, 2);
      expect(parsed.stats?.experiencedActiveEmployees, 3);
    });

    test('parses custom pagination block returned by Laravel backend', () {
      final json = {
        'message': 'Employees retrieved successfully',
        'success': true,
        'data': [
          {
            'id': 1,
            'emp_name': 'Abinesh Durai',
            'emp_email': 'abi@gmail.com',
            'emp_phone': '9638527410',
            'emp_address': 'chennai',
            'emp_designation': 'Software developer',
            'emp_joining_date': '2020-03-22',
            'emp_status': 'active',
          },
        ],
        'pagination': {
          'current_page': 1,
          'per_page': 10,
          'total': 4,
          'last_page': 1,
          'next_page_url': null,
          'prev_page_url': null,
        },
      };

      final parsed = EmployeeListResponse.fromDynamic(json);
      expect(parsed.employees.single.name, 'Abinesh Durai');
      expect(parsed.meta.currentPage, 1);
      expect(parsed.meta.perPage, 10);
      expect(parsed.meta.total, 4);
      expect(parsed.meta.lastPage, 1);
    });
  });
}
