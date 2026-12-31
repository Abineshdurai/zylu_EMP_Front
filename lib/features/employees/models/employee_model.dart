import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';

/// Employment status supported by the backend and UI filters.
enum EmployeeStatus {
  active('active', 'Active'),
  inactive('inactive', 'Inactive');

  const EmployeeStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  bool get isActive => this == EmployeeStatus.active;

  /// Parses status values flexibly from Laravel JSON payloads.
  static EmployeeStatus fromJson(Object? raw) {
    if (raw is bool) {
      return raw ? EmployeeStatus.active : EmployeeStatus.inactive;
    }
    if (raw is num) {
      return raw == 1 ? EmployeeStatus.active : EmployeeStatus.inactive;
    }
    final normalized = raw?.toString().trim().toLowerCase() ?? '';
    return switch (normalized) {
      'active' || '1' || 'true' || 'enabled' => EmployeeStatus.active,
      'inactive' || '0' || 'false' || 'disabled' || 'terminated' =>
        EmployeeStatus.inactive,
      _ => EmployeeStatus.active,
    };
  }
}

/// Filter options for employee dashboard status segmentation.
enum EmployeeStatusFilter {
  all('all', 'All'),
  active('active', 'Active'),
  inactive('inactive', 'Inactive');

  const EmployeeStatusFilter(this.apiValue, this.label);

  final String apiValue;
  final String label;

  /// Returns the query parameter sent to Laravel (`null` omits filter).
  String? get queryValue => this == EmployeeStatusFilter.all ? null : apiValue;
}

/// Immutable Employee domain model with flexible Laravel JSON deserialization.
class Employee {
  const Employee({
    required this.id,
    required this.employeeCode,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.designation,
    required this.joiningDate,
    this.status = EmployeeStatus.active,
    this.avatarUrl,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String employeeCode;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String designation;
  final DateTime joiningDate;
  final EmployeeStatus status;
  final String? avatarUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Exact completed calendar years of service as of [asOf] (defaults to today).
  int completedYears({DateTime? asOf}) =>
      AppDateUtils.completedCalendarYears(joiningDate, asOf: asOf);

  /// Exact `(years, months, days)` calendar tenure breakdown.
  ServiceDuration serviceDuration({DateTime? asOf}) =>
      AppDateUtils.serviceDuration(joiningDate, asOf: asOf);

  /// True strictly when the employee has more than 5 calendar years of service.
  bool hasMoreThanFiveYears({DateTime? asOf}) =>
      AppDateUtils.hasMoreThanYearsOfService(
        joiningDate,
        AppConstants.tenureHighlightThresholdYears,
        asOf: asOf,
      );

  /// Highlighting rule: GREEN highlight applies ONLY when BOTH conditions hold:
  /// 1. Employee status is Active.
  /// 2. Joining date indicates strictly more than 5 completed calendar years.
  bool isEligibleForGreenHighlight({DateTime? asOf}) =>
      status.isActive && hasMoreThanFiveYears(asOf: asOf);

  factory Employee.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['emp_id'] ?? json['employee_id'] ?? '';
    final id = rawId.toString();

    final rawCode = json['employee_code'] ??
        json['emp_code'] ??
        json['code'] ??
        (id.isNotEmpty ? 'EMP-${id.padLeft(3, '0')}' : 'EMP-NEW');

    final rawName = (json['emp_name'] ??
            json['name'] ??
            json['full_name'] ??
            '${json['first_name'] ?? ''} ${json['last_name'] ?? ''}')
        .toString()
        .trim();

    final joiningDate = AppDateUtils.parseApiDate(
          json['emp_joining_date'] ??
              json['joining_date'] ??
              json['date_of_joining'] ??
              json['hire_date'] ??
              json['joined_at'],
        ) ??
        AppDateUtils.dateOnly(DateTime.now());

    return Employee(
      id: id,
      employeeCode: rawCode.toString(),
      name: rawName.isEmpty ? 'Unnamed Employee' : rawName,
      email: (json['emp_email'] ?? json['email'] ?? '').toString(),
      phone: (json['emp_phone'] ??
              json['phone'] ??
              json['phone_number'] ??
              json['mobile'] ??
              '')
          .toString(),
      address: (json['emp_address'] ?? json['address'] ?? '').toString(),
      designation: (json['emp_designation'] ??
              json['designation'] ??
              json['job_title'] ??
              json['role'] ??
              '')
          .toString(),
      joiningDate: joiningDate,
      status: EmployeeStatus.fromJson(
        json['emp_status'] ?? json['status'] ?? json['is_active'],
      ),
      avatarUrl: json['avatar_url']?.toString(),
      createdAt: AppDateUtils.parseApiDate(json['created_at']),
      updatedAt: AppDateUtils.parseApiDate(json['updated_at']),
    );
  }

  /// Serializes the employee into the Laravel API payload.
  Map<String, dynamic> toPayload() {
    return {
      'emp_name': name.trim(),
      'emp_email': email.trim(),
      'emp_phone': phone.trim(),
      'emp_address': address.trim(),
      'emp_designation': designation.trim(),
      'emp_joining_date': AppDateUtils.formatForApi(joiningDate),
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_code': employeeCode,
      ...toPayload(),
      'status': status.apiValue,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (createdAt != null) 'created_at': AppDateUtils.formatForApi(createdAt!),
      if (updatedAt != null) 'updated_at': AppDateUtils.formatForApi(updatedAt!),
    };
  }

  Employee copyWith({
    String? id,
    String? employeeCode,
    String? name,
    String? email,
    String? phone,
    String? address,
    String? designation,
    DateTime? joiningDate,
    EmployeeStatus? status,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Employee(
      id: id ?? this.id,
      employeeCode: employeeCode ?? this.employeeCode,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      designation: designation ?? this.designation,
      joiningDate: joiningDate ?? this.joiningDate,
      status: status ?? this.status,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Employee &&
            other.id == id &&
            other.employeeCode == employeeCode &&
            other.name == name &&
            other.email == email &&
            other.phone == phone &&
            other.address == address &&
            other.designation == designation &&
            other.joiningDate == joiningDate &&
            other.status == status;
  }

  @override
  int get hashCode => Object.hash(
        id,
        employeeCode,
        name,
        email,
        phone,
        address,
        designation,
        joiningDate,
        status,
      );
}

/// Request DTO matching the exact fields accepted by `POST /api/createEmployee`:
/// `emp_name`, `emp_email`, `emp_phone`, `emp_address`, `emp_designation`, `emp_joining_date`.
class EmployeeFormData {
  const EmployeeFormData({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.designation,
    required this.joiningDate,
  });

  final String name;
  final String email;
  final String phone;
  final String address;
  final String designation;
  final DateTime joiningDate;

  Map<String, dynamic> toJson() {
    return {
      'emp_name': name.trim(),
      'emp_email': email.trim(),
      'emp_phone': phone.trim(),
      'emp_address': address.trim(),
      'emp_designation': designation.trim(),
      'emp_joining_date': AppDateUtils.formatForApi(joiningDate),
    };
  }

  /// Computes a partial update DTO containing only the field(s) that changed
  /// relative to [original].
  EmployeeUpdateData diffFrom(Employee original) {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    final trimmedPhone = phone.trim();
    final trimmedAddress = address.trim();
    final trimmedDesignation = designation.trim();
    final normalizedDate = AppDateUtils.dateOnly(joiningDate);
    final originalDate = AppDateUtils.dateOnly(original.joiningDate);

    return EmployeeUpdateData(
      name: trimmedName != original.name.trim() ? trimmedName : null,
      email: trimmedEmail != original.email.trim() ? trimmedEmail : null,
      phone: trimmedPhone != original.phone.trim() ? trimmedPhone : null,
      address:
          trimmedAddress != original.address.trim() ? trimmedAddress : null,
      designation: trimmedDesignation != original.designation.trim()
          ? trimmedDesignation
          : null,
      joiningDate: normalizedDate != originalDate ? normalizedDate : null,
    );
  }
}

/// Partial update DTO for `PUT /api/updateEmployee/?employeeId={id}`.
///
/// Pass any one or more fields; only non-null fields are serialized into the
/// request body.
class EmployeeUpdateData {
  const EmployeeUpdateData({
    this.name,
    this.email,
    this.phone,
    this.address,
    this.designation,
    this.joiningDate,
    this.status,
  });

  final String? name;
  final String? email;
  final String? phone;
  final String? address;
  final String? designation;
  final DateTime? joiningDate;
  final EmployeeStatus? status;

  bool get isEmpty =>
      name == null &&
      email == null &&
      phone == null &&
      address == null &&
      designation == null &&
      joiningDate == null &&
      status == null;

  /// Serializes ONLY the provided (non-null) fields.
  Map<String, dynamic> toJson() {
    return {
      if (name != null) 'emp_name': name!.trim(),
      if (email != null) 'emp_email': email!.trim(),
      if (phone != null) 'emp_phone': phone!.trim(),
      if (address != null) 'emp_address': address!.trim(),
      if (designation != null) 'emp_designation': designation!.trim(),
      if (joiningDate != null)
        'emp_joining_date': AppDateUtils.formatForApi(joiningDate!),
      if (status != null) 'emp_status': status!.apiValue,
    };
  }
}
