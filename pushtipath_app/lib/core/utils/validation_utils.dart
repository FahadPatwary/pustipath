import 'package:pushtipath_app/core/constants/validation_constants.dart';

/// Utility class for input validation across the application.
///
/// All validators return null for valid inputs and error message strings for
/// invalid inputs, following Flutter's TextFormField validator pattern.
class ValidationUtils {
  ValidationUtils._();

  /// Validates a phone number for Bangladesh format.
  ///
  /// Accepts formats:
  /// - 01XXXXXXXXX (11 digits starting with 01)
  /// - +8801XXXXXXXXX (with country code)
  ///
  /// Valid prefixes: 013, 014, 015, 016, 017, 018, 019
  ///
  /// Returns null if valid, error message if invalid.
  static String? validatePhone(String? phone) {
    if (phone == null || phone.isEmpty) {
      return 'ফোন নম্বর প্রয়োজন';
    }

    final cleanPhone = phone.trim();

    if (!ValidationConstants.phoneRegex.hasMatch(cleanPhone)) {
      return 'ফোন নম্বর সঠিক নয়। ০১ দিয়ে শুরু হওয়া ১১ সংখ্যার নম্বর দিন।';
    }

    return null;
  }

  /// Validates an email address format.
  ///
  /// Uses standard email regex pattern to validate format.
  ///
  /// Returns null if valid, error message if invalid.
  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'ইমেইল প্রয়োজন';
    }

    final cleanEmail = email.trim();

    if (cleanEmail.contains('..') ||
        cleanEmail.startsWith('.') ||
        cleanEmail.contains('@.') ||
        cleanEmail.contains('.@')) {
      return 'ইমেইল সঠিক নয়। সঠিক ফরম্যাট: example@domain.com';
    }

    if (!ValidationConstants.emailRegex.hasMatch(cleanEmail)) {
      return 'ইমেইল সঠিক নয়। সঠিক ফরম্যাট: example@domain.com';
    }

    return null;
  }

  /// Validates password strength.
  ///
  /// Requirements:
  /// - Minimum 8 characters
  /// - At least one uppercase letter (A-Z)
  /// - At least one lowercase letter (a-z)
  /// - At least one number (0-9)
  ///
  /// Returns null if valid, error message if invalid.
  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'পাসওয়ার্ড প্রয়োজন';
    }

    if (password.length < ValidationConstants.passwordMinLength) {
      return 'পাসওয়ার্ড কমপক্ষে ৮ অক্ষরের হতে হবে';
    }

    if (!ValidationConstants.uppercaseRegex.hasMatch(password)) {
      return 'পাসওয়ার্ডে কমপক্ষে একটি বড় হাতের অক্ষর থাকতে হবে';
    }

    if (!ValidationConstants.lowercaseRegex.hasMatch(password)) {
      return 'পাসওয়ার্ডে কমপক্ষে একটি ছোট হাতের অক্ষর থাকতে হবে';
    }

    if (!ValidationConstants.digitRegex.hasMatch(password)) {
      return 'পাসওয়ার্ডে কমপক্ষে একটি সংখ্যা থাকতে হবে';
    }

    return null;
  }

  /// Validates that a required field is not empty.
  ///
  /// [value] The value to validate
  /// [fieldName] The name of the field for the error message
  ///
  /// Returns null if valid, error message if invalid.
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName প্রয়োজন';
    }
    return null;
  }

  /// Validates weight in kilograms.
  ///
  /// [value] The weight value to validate
  /// [minKg] Minimum weight in kg (default: 1)
  /// [maxKg] Maximum weight in kg (default: 50)
  ///
  /// Returns null if valid, error message if invalid.
  static String? validateWeight(String? value, {
    double minKg = ValidationConstants.weightMinKg,
    double maxKg = ValidationConstants.weightMaxKg,
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'ওজন প্রয়োজন';
    }

    final weight = double.tryParse(value.trim());
    if (weight == null) {
      return 'সঠিক ওজন দিন';
    }

    if (weight <= 0) {
      return 'ওজন ০ এর বেশি হতে হবে';
    }

    if (weight < minKg || weight > maxKg) {
      return 'ওজন $minKg-$maxKg কেজির মধ্যে হতে হবে';
    }

    return null;
  }

  /// Validates height in centimeters.
  ///
  /// [value] The height value to validate
  /// [minCm] Minimum height in cm (default: 30)
  /// [maxCm] Maximum height in cm (default: 150)
  /// [required] Whether the field is required (default: false)
  ///
  /// Returns null if valid, error message if invalid.
  static String? validateHeight(String? value, {
    double minCm = ValidationConstants.heightMinCm,
    double maxCm = ValidationConstants.heightMaxCm,
    bool required = false,
  }) {
    if (value == null || value.trim().isEmpty) {
      if (required) {
        return 'উচ্চতা প্রয়োজন';
      }
      return null; // Optional field
    }

    final height = double.tryParse(value.trim());
    if (height == null) {
      return 'সঠিক উচ্চতা দিন';
    }

    if (height <= 0) {
      return 'উচ্চতা ০ এর বেশি হতে হবে';
    }

    if (height < minCm || height > maxCm) {
      return 'উচ্চতা $minCm-$maxCm সেমির মধ্যে হতে হবে';
    }

    return null;
  }
}
