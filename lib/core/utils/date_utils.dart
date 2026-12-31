import 'package:intl/intl.dart';

/// Exact calendar-based service duration breakdown.
class ServiceDuration {
  const ServiceDuration({
    required this.years,
    required this.months,
    required this.days,
  });

  final int years;
  final int months;
  final int days;

  /// Returns true when duration is strictly greater than [thresholdYears]
  /// full calendar years (e.g. 5 years 1 day > 5, while exactly 5 years 0 days is false).
  bool isMoreThanYears(int thresholdYears) {
    if (years > thresholdYears) return true;
    if (years == thresholdYears) return months > 0 || days > 0;
    return false;
  }

  /// Concise human-readable tenure string (e.g., "6 yrs 3 mos", "5 yrs", "8 mos").
  String toCompactString() {
    if (years == 0 && months == 0) {
      return days <= 1 ? '$days day' : '$days days';
    }
    final parts = <String>[];
    if (years > 0) {
      parts.add(years == 1 ? '1 yr' : '$years yrs');
    }
    if (months > 0) {
      parts.add(months == 1 ? '1 mo' : '$months mos');
    }
    return parts.join(' ');
  }

  /// Detailed human-readable tenure string (e.g., "6 years, 3 months, 12 days").
  String toDetailedString() {
    final parts = <String>[];
    if (years > 0) {
      parts.add(years == 1 ? '1 year' : '$years years');
    }
    if (months > 0) {
      parts.add(months == 1 ? '1 month' : '$months months');
    }
    if (days > 0 || parts.isEmpty) {
      parts.add(days == 1 ? '1 day' : '$days days');
    }
    return parts.join(', ');
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ServiceDuration &&
            other.years == years &&
            other.months == months &&
            other.days == days;
  }

  @override
  int get hashCode => Object.hash(years, months, days);
}

/// Date parsing, formatting, and exact calendar tenure utilities.
///
/// IMPORTANT: Never uses fixed day counts (like `365` or `365.25`) to determine
/// completed years of service. All calculations use calendar dates and leap years.
abstract final class AppDateUtils {
  static final DateFormat _displayFormat = DateFormat('yyyy.MM.dd');
  static final DateFormat _apiDateFormat = DateFormat('yyyy.MM.dd');

  /// Normalizes a [DateTime] to midnight calendar date (strips time/zone skew).
  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Formats a date for display in `Y.m.d` format (e.g., `2020.05.14`).
  static String formatDisplay(DateTime date) => _displayFormat.format(date);

  /// Formats a date for Laravel API payloads in `Y.m.d` format (e.g., `2020.05.14`).
  static String formatForApi(DateTime date) => _apiDateFormat.format(date);

  /// Parses an API date string safely (`YYYY.MM.DD`, ISO-8601, `YYYY-MM-DD`, etc.).
  static DateTime? parseApiDate(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return dateOnly(value);
    final raw = value.toString().trim();
    if (raw.isEmpty) return null;

    // Support dot-separated `Y.m.d` format (e.g. `2020.05.14`).
    final dotMatch = RegExp(r'^(\d{4})\.(\d{1,2})\.(\d{1,2})$').firstMatch(raw);
    if (dotMatch != null) {
      final year = int.parse(dotMatch.group(1)!);
      final month = int.parse(dotMatch.group(2)!);
      final day = int.parse(dotMatch.group(3)!);
      if (month >= 1 && month <= 12 && day >= 1 && day <= daysInMonth(year, month)) {
        return DateTime(year, month, day);
      }
      return null;
    }

    final parsed = DateTime.tryParse(raw);
    if (parsed != null) {
      return DateTime(parsed.year, parsed.month, parsed.day);
    }
    return null;
  }

  /// Checks whether [year] is a Gregorian leap year.
  static bool isLeapYear(int year) {
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
  }

  /// Number of days in the specified calendar [month] (1-12) of [year].
  static int daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  /// Computes exact completed calendar years between [joiningDate] and [asOf].
  static int completedCalendarYears(DateTime joiningDate, {DateTime? asOf}) {
    final start = dateOnly(joiningDate);
    final end = dateOnly(asOf ?? DateTime.now());
    if (end.isBefore(start)) return 0;

    var years = end.year - start.year;
    if (end.month < start.month ||
        (end.month == start.month && end.day < start.day)) {
      years -= 1;
    }
    return years < 0 ? 0 : years;
  }

  /// Computes exact calendar `(years, months, days)` between [joiningDate] and [asOf].
  static ServiceDuration serviceDuration(
    DateTime joiningDate, {
    DateTime? asOf,
  }) {
    final start = dateOnly(joiningDate);
    final end = dateOnly(asOf ?? DateTime.now());

    if (end.isBefore(start)) {
      return const ServiceDuration(years: 0, months: 0, days: 0);
    }

    var years = end.year - start.year;
    var months = end.month - start.month;
    var days = end.day - start.day;

    if (days < 0) {
      final prevMonthYear = end.month == 1 ? end.year - 1 : end.year;
      final prevMonth = end.month == 1 ? 12 : end.month - 1;
      days += daysInMonth(prevMonthYear, prevMonth);
      months -= 1;
    }

    if (months < 0) {
      months += 12;
      years -= 1;
    }

    return ServiceDuration(
      years: years < 0 ? 0 : years,
      months: months < 0 ? 0 : months,
      days: days < 0 ? 0 : days,
    );
  }

  /// Returns true when the employee has strictly more than [thresholdYears]
  /// of calendar service relative to [asOf] (defaults to today).
  ///
  /// Leap-year example: Joining on `2020-02-29` reaches 5 exact calendar years
  /// on `2025-03-01` (not `2025-02-28`). Strictly more than 5 years starts on
  /// `2025-03-02`.
  static bool hasMoreThanYearsOfService(
    DateTime joiningDate,
    int thresholdYears, {
    DateTime? asOf,
  }) {
    final start = dateOnly(joiningDate);
    final end = dateOnly(asOf ?? DateTime.now());
    if (end.isBefore(start)) return false;

    final anniversaryYear = start.year + thresholdYears;
    // Clamp Feb 29 anniversary to Mar 1 in non-leap years via DateTime rollover.
    final anniversaryDate = DateTime(anniversaryYear, start.month, start.day);
    return end.isAfter(anniversaryDate);
  }
}
