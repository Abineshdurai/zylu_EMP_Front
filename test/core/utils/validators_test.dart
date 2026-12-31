import 'package:flutter_test/flutter_test.dart';
import 'package:zylu_ems/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('name validation', () {
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('A'), isNotNull);
      expect(Validators.name('Priya Nair'), isNull);
    });

    test('email validation', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('invalid-email'), isNotNull);
      expect(Validators.email('user@zylu.io'), isNull);
    });

    test('phone validation', () {
      expect(Validators.phone(''), isNotNull);
      expect(Validators.phone('123'), isNotNull);
      expect(Validators.phone('abc-def-ghij'), isNotNull);
      expect(Validators.phone('+91 98765 43210'), isNull);
    });

    test('address validation', () {
      expect(Validators.address(''), isNotNull);
      expect(Validators.address('abc'), isNotNull);
      expect(Validators.address('Indiranagar, Bengaluru'), isNull);
    });

    test('joiningDate validation', () {
      final now = DateTime(2026, 12, 30);
      expect(Validators.joiningDate(null, now: now), isNotNull);
      expect(Validators.joiningDate(DateTime(2027, 1, 1), now: now), isNotNull);
      expect(Validators.joiningDate(DateTime(1940, 1, 1), now: now), isNotNull);
      expect(Validators.joiningDate(DateTime(2020, 5, 10), now: now), isNull);
    });
  });
}
