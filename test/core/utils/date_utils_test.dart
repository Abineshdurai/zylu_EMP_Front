import 'package:flutter_test/flutter_test.dart';
import 'package:zylu_ems/core/utils/date_utils.dart';

void main() {
  group('AppDateUtils calendar tenure calculations', () {
    test('returns 0 for future joining date', () {
      final asOf = DateTime(2026, 12, 30);
      final joining = DateTime(2027, 1, 5);

      expect(AppDateUtils.completedCalendarYears(joining, asOf: asOf), 0);
      expect(AppDateUtils.hasMoreThanYearsOfService(joining, 5, asOf: asOf), false);
    });

    test('exact 5-year anniversary is NOT more than 5 years', () {
      final joining = DateTime(2021, 12, 30);
      final exactFifth = DateTime(2026, 12, 30);

      expect(AppDateUtils.completedCalendarYears(joining, asOf: exactFifth), 5);
      expect(
        AppDateUtils.hasMoreThanYearsOfService(joining, 5, asOf: exactFifth),
        false,
      );
      expect(
        AppDateUtils.serviceDuration(joining, asOf: exactFifth),
        const ServiceDuration(years: 5, months: 0, days: 0),
      );
    });

    test('one day after 5-year anniversary IS more than 5 years', () {
      final joining = DateTime(2021, 12, 29);
      final asOf = DateTime(2026, 12, 30);

      expect(AppDateUtils.completedCalendarYears(joining, asOf: asOf), 5);
      expect(AppDateUtils.hasMoreThanYearsOfService(joining, 5, asOf: asOf), true);
      expect(
        AppDateUtils.serviceDuration(joining, asOf: asOf),
        const ServiceDuration(years: 5, months: 0, days: 1),
      );
    });

    test('one day before 5-year anniversary is 4 completed years', () {
      final joining = DateTime(2021, 12, 31);
      final asOf = DateTime(2026, 12, 30);

      expect(AppDateUtils.completedCalendarYears(joining, asOf: asOf), 4);
      expect(AppDateUtils.hasMoreThanYearsOfService(joining, 5, asOf: asOf), false);
    });

    test('handles leap-day joining date accurately without fixed 365-day math', () {
      final joining = DateTime(2020, 2, 29);

      // Day before rollover anniversary in non-leap year 2025
      final feb28 = DateTime(2025, 2, 28);
      expect(AppDateUtils.completedCalendarYears(joining, asOf: feb28), 4);
      expect(AppDateUtils.hasMoreThanYearsOfService(joining, 5, asOf: feb28), false);

      // Exact rollover anniversary (2025-03-01) -> 5 completed years, not > 5 yet
      final mar01 = DateTime(2025, 3, 1);
      expect(AppDateUtils.completedCalendarYears(joining, asOf: mar01), 5);
      expect(AppDateUtils.hasMoreThanYearsOfService(joining, 5, asOf: mar01), false);

      // Day after anniversary (2025-03-02) -> strictly > 5 years
      final mar02 = DateTime(2025, 3, 2);
      expect(AppDateUtils.completedCalendarYears(joining, asOf: mar02), 5);
      expect(AppDateUtils.hasMoreThanYearsOfService(joining, 5, asOf: mar02), true);
    });

    test('formats compact and detailed ServiceDuration strings', () {
      const duration = ServiceDuration(years: 6, months: 2, days: 14);
      expect(duration.toCompactString(), '6 yrs 2 mos');
      expect(duration.toDetailedString(), '6 years, 2 months, 14 days');
      expect(duration.isMoreThanYears(5), true);

      const newJoiner = ServiceDuration(years: 0, months: 0, days: 1);
      expect(newJoiner.toCompactString(), '1 day');
      expect(newJoiner.toDetailedString(), '1 day');
    });

    test('formats and parses joining dates in Y.m.d format', () {
      final date = DateTime(2020, 5, 14);
      expect(AppDateUtils.formatDisplay(date), '2020.05.14');
      expect(AppDateUtils.formatForApi(date), '2020.05.14');
      expect(AppDateUtils.parseApiDate('2020.05.14'), date);
      expect(AppDateUtils.parseApiDate('2020-05-14'), date);
      expect(AppDateUtils.parseApiDate('2020.02.30'), isNull);
    });
  });
}
