/// Reusable form field validators for Zylu EMS.
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$",
  );

  static final RegExp _phoneAllowedRegex = RegExp(r'^[+\d\s().-]+$');
  static final RegExp _digitsOnlyRegex = RegExp(r'\D');

  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? name(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Employee name is required.';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    if (trimmed.length > 100) {
      return 'Name cannot exceed 100 characters.';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email address is required.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? phone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Phone number is required.';
    }
    if (!_phoneAllowedRegex.hasMatch(trimmed)) {
      return 'Phone number contains invalid characters.';
    }
    final digits = trimmed.replaceAll(_digitsOnlyRegex, '');
    if (digits.length < 7 || digits.length > 15) {
      return 'Enter a valid phone number (7–15 digits).';
    }
    return null;
  }

  static String? address(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Address is required.';
    }
    if (trimmed.length < 5) {
      return 'Enter a complete address.';
    }
    return null;
  }

  static String? designation(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Designation is required.';
    }
    if (trimmed.length < 2) {
      return 'Designation must be at least 2 characters.';
    }
    return null;
  }

  static String? joiningDate(DateTime? date, {DateTime? now}) {
    if (date == null) {
      return 'Joining date is required.';
    }
    final today = now ?? DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final selectedDate = DateTime(date.year, date.month, date.day);

    if (selectedDate.isAfter(todayDate)) {
      return 'Joining date cannot be in the future.';
    }
    if (selectedDate.year < 1950) {
      return 'Please select a valid joining date.';
    }
    return null;
  }
}
