import 'employee_model.dart';

/// Aggregated workforce KPI counts displayed on the Employee Dashboard.
class EmployeeStats {
  const EmployeeStats({
    required this.totalEmployees,
    required this.activeEmployees,
    required this.inactiveEmployees,
    required this.experiencedActiveEmployees,
  });

  final int totalEmployees;
  final int activeEmployees;
  final int inactiveEmployees;

  /// Active employees with strictly more than 5 calendar years of service.
  final int experiencedActiveEmployees;

  const EmployeeStats.empty()
      : totalEmployees = 0,
        activeEmployees = 0,
        inactiveEmployees = 0,
        experiencedActiveEmployees = 0;

  factory EmployeeStats.fromEmployees(
    List<Employee> employees, {
    int? overrideTotal,
    DateTime? asOf,
  }) {
    var active = 0;
    var inactive = 0;
    var experiencedActive = 0;

    for (final emp in employees) {
      if (emp.status.isActive) {
        active += 1;
        if (emp.hasMoreThanFiveYears(asOf: asOf)) {
          experiencedActive += 1;
        }
      } else {
        inactive += 1;
      }
    }

    return EmployeeStats(
      totalEmployees: overrideTotal ?? employees.length,
      activeEmployees: active,
      inactiveEmployees: inactive,
      experiencedActiveEmployees: experiencedActive,
    );
  }

  factory EmployeeStats.fromJson(Map<String, dynamic> json) {
    int parseInt(Object? v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    return EmployeeStats(
      totalEmployees: parseInt(json['total'] ?? json['total_employees']),
      activeEmployees: parseInt(json['active'] ?? json['active_employees']),
      inactiveEmployees:
          parseInt(json['inactive'] ?? json['inactive_employees']),
      experiencedActiveEmployees: parseInt(
        json['veteran_active'] ??
            json['more_than_five_years'] ??
            json['experienced_active'] ??
            json['five_plus_years'],
      ),
    );
  }
}

/// Laravel-compatible pagination metadata.
class PaginationMeta {
  const PaginationMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.from,
    this.to,
  });

  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int? from;
  final int? to;

  bool get hasNextPage => currentPage < lastPage;
  bool get hasPreviousPage => currentPage > 1;
  int get safeLastPage => lastPage < 1 ? 1 : lastPage;

  factory PaginationMeta.empty({int perPage = 10}) => PaginationMeta(
        currentPage: 1,
        lastPage: 1,
        perPage: perPage,
        total: 0,
        from: 0,
        to: 0,
      );

  factory PaginationMeta.fromMap(
    Map<String, dynamic> map, {
    required int fallbackCount,
    required int requestedPage,
    required int requestedPerPage,
  }) {
    int parseInt(Object? v, int fallback) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? fallback;
    }

    int? parseNullableInt(Object? v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString());
    }

    final total = parseInt(map['total'], fallbackCount);
    final perPage = parseInt(map['per_page'], requestedPerPage);
    final safePerPage = perPage < 1 ? requestedPerPage : perPage;
    final computedLastPage = total == 0 ? 1 : (total / safePerPage).ceil();
    final lastPage = parseInt(map['last_page'], computedLastPage);
    final currentPage = parseInt(map['current_page'], requestedPage);

    return PaginationMeta(
      currentPage: currentPage < 1 ? 1 : currentPage,
      lastPage: lastPage < 1 ? 1 : lastPage,
      perPage: safePerPage,
      total: total < 0 ? 0 : total,
      from: parseNullableInt(map['from']),
      to: parseNullableInt(map['to']),
    );
  }
}

/// Flexible parser for Laravel paginated employee API responses.
///
/// Supports:
/// 1. Standard Laravel `LengthAwarePaginator` JSON (`{ data, current_page, last_page, per_page, total, ... }`)
/// 2. Laravel API Resource Collection (`{ data, meta: { current_page, ... }, links: { ... } }`)
/// 3. Wrapped envelope (`{ success: true, data: { data: [...], current_page: ... }, stats: {...} }`)
/// 4. Plain list response (`[ { ... }, { ... } ]`)
class EmployeeListResponse {
  const EmployeeListResponse({
    required this.employees,
    required this.meta,
    this.stats,
    this.isFallbackData = false,
  });

  final List<Employee> employees;
  final PaginationMeta meta;
  final EmployeeStats? stats;

  /// True when data came from the development fallback dataset (API unavailable).
  final bool isFallbackData;

  factory EmployeeListResponse.fromDynamic(
    Object? raw, {
    int requestedPage = 1,
    int requestedPerPage = 10,
  }) {
    if (raw is List) {
      final employees = _parseEmployeeList(raw);
      return EmployeeListResponse(
        employees: employees,
        meta: PaginationMeta(
          currentPage: 1,
          lastPage: 1,
          perPage: employees.isEmpty ? requestedPerPage : employees.length,
          total: employees.length,
          from: employees.isEmpty ? 0 : 1,
          to: employees.length,
        ),
        stats: EmployeeStats.fromEmployees(employees),
      );
    }

    if (raw is! Map) {
      return EmployeeListResponse(
        employees: const [],
        meta: PaginationMeta.empty(perPage: requestedPerPage),
        stats: const EmployeeStats.empty(),
      );
    }

    final map = Map<String, dynamic>.from(raw);

    // Extract optional server-computed dashboard stats
    final rawStats = map['stats'] ?? map['summary'] ?? map['counts'];
    EmployeeStats? stats = rawStats is Map
        ? EmployeeStats.fromJson(Map<String, dynamic>.from(rawStats))
        : null;

    // Unwrap `{ success, data: { data: [...], current_page: ... } }` envelope
    Map<String, dynamic> paginatorRoot = map;
    final dataNode = map['data'];
    if (dataNode is Map) {
      paginatorRoot = Map<String, dynamic>.from(dataNode);
      if (stats == null) {
        final nestedStats = paginatorRoot['stats'] ?? paginatorRoot['summary'];
        if (nestedStats is Map) {
          stats = EmployeeStats.fromJson(
            Map<String, dynamic>.from(nestedStats),
          );
        }
      }
    }

    final listNode = paginatorRoot['data'] ??
        paginatorRoot['employees'] ??
        paginatorRoot['items'] ??
        const [];
    final employees = listNode is List ? _parseEmployeeList(listNode) : <Employee>[];

    // Prefer Laravel Resource `meta` or custom `pagination` block when present
    final metaMap = paginatorRoot['pagination'] is Map
        ? Map<String, dynamic>.from(paginatorRoot['pagination'] as Map)
        : (map['pagination'] is Map
            ? Map<String, dynamic>.from(map['pagination'] as Map)
            : (paginatorRoot['meta'] is Map
                ? Map<String, dynamic>.from(paginatorRoot['meta'] as Map)
                : (map['meta'] is Map
                    ? Map<String, dynamic>.from(map['meta'] as Map)
                    : paginatorRoot)));

    final meta = PaginationMeta.fromMap(
      metaMap,
      fallbackCount: employees.length,
      requestedPage: requestedPage,
      requestedPerPage: requestedPerPage,
    );

    return EmployeeListResponse(
      employees: employees,
      meta: meta,
      stats: stats,
    );
  }

  /// Parses a single employee response (`{ data: {...} }` or bare `{...}`).
  static Employee parseSingleEmployee(Object? raw) {
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      final data = map['data'] ?? map['employee'];
      if (data is Map) {
        return Employee.fromJson(Map<String, dynamic>.from(data));
      }
      return Employee.fromJson(map);
    }
    throw const FormatException('Unexpected employee response format.');
  }

  static List<Employee> _parseEmployeeList(List<dynamic> list) {
    return list
        .whereType<Map>()
        .map((item) => Employee.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
