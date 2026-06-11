/// Validation rules and regex patterns shared across the app.
class ValidationConstants {
  ValidationConstants._();

  // ── Phone ────────────────────────────────────────────────────────────────
  // Bangladesh mobile numbers: 01X-XXXXXXXX where X ∈ {3..9}
  static final RegExp phoneRegex = RegExp(r'^(\+88)?01[3-9]\d{8}$');

  // ── Email ────────────────────────────────────────────────────────────────
  static final RegExp emailRegex =
      RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

  // ── Password ─────────────────────────────────────────────────────────────
  static const int passwordMinLength = 8;
  static final RegExp uppercaseRegex = RegExp(r'[A-Z]');
  static final RegExp lowercaseRegex = RegExp(r'[a-z]');
  static final RegExp digitRegex = RegExp(r'[0-9]');

  // ── Child measurements (WHO child-growth reference ranges) ────────────────
  static const double weightMinKg = 1.0;
  static const double weightMaxKg = 50.0;

  static const double heightMinCm = 30.0;
  static const double heightMaxCm = 150.0;

  static const double muacMinCm = 5.0;
  static const double muacMaxCm = 30.0;

  static const int ageMinMonths = 0;
  static const int ageMaxMonths = 60;
}
