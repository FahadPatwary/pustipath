/// Exception thrown when data validation fails
class ValidationException implements Exception {
  final String message;
  final String? field;

  const ValidationException(this.message, {this.field});

  @override
  String toString() {
    if (field != null) {
      return 'ValidationException: $field - $message';
    }
    return 'ValidationException: $message';
  }
}
