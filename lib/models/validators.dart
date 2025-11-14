class Validators {
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Employee name is required';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters long';
    }
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
      return 'Name can only contain letters and spaces';
    }
    return null;
  }

  static String? validateDate(DateTime? date) {
    if (date == null) {
      return 'Start date is required';
    }
    if (date.isBefore(DateTime.now())) {
      return 'Start date cannot be in the past';
    }
    return null;
  }

  static String? validateVisaType(String? value, bool isInternational) {
    if (isInternational && (value == null || value.isEmpty)) {
      return 'Visa type is required for international assignments';
    }
    return null;
  }
}