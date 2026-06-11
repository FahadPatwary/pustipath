/// Utility for parsing and serializing dates without a direct dependency on
/// `cloud_firestore`.  Handles Firestore `Timestamp`, `DateTime`, epoch-millis
/// (`int`), and ISO-8601 strings transparently via duck-typing.
///
/// **Design rationale** – Models must remain testable in a pure-Dart
/// environment where the native Firebase SDK cannot be loaded.  By keeping
/// the `Timestamp` type out of the import graph we can run unit / property
/// tests with `dart test` or `flutter test` without plugin registration.
///
/// The service layer (future wave) will decide whether to store dates as
/// Firestore `Timestamp` fields or epoch-millis numbers.  These helpers
/// guarantee that models can round-trip either representation.

library;

/// Parses a [value] that may be a Firestore `Timestamp`, a [DateTime], an
/// epoch-millis [int], or an ISO-8601 [String] into a [DateTime].
///
/// Falls back to [DateTime.now()] when [value] is `null` or unrecognised.
/// The result is always truncated to **millisecond** precision so that
/// round-trip tests comparing `DateTime` values are deterministic regardless
/// of whether the source carried microsecond precision.
DateTime parseDate(dynamic value) {
  if (value == null) return DateTime.now();

  if (value is DateTime) {
    return _truncateToMillis(value);
  }

  if (value is int) {
    return DateTime.fromMillisecondsSinceEpoch(value);
  }

  if (value is double) {
    // JSON numbers may arrive as double.
    return DateTime.fromMillisecondsSinceEpoch(value.toInt());
  }

  if (value is String) {
    return _truncateToMillis(DateTime.parse(value));
  }

  // Duck-type Firestore Timestamp: it exposes a `toDate()` method that
  // returns a `DateTime`.  We avoid importing the package so that pure-Dart
  // test runners are not forced to resolve native Firebase plugins.
  try {
    // ignore: avoid_dynamic_calls
    final dynamic ts = value;
    final dynamic date = ts.toDate();
    if (date is DateTime) return _truncateToMillis(date);
  } catch (_) {
    // Not a Timestamp-like object – fall through.
  }

  return DateTime.now();
}

/// Serialises a [DateTime] into a value that can be stored in Firestore.
///
/// Returns epoch-milliseconds (`int`) which Firestore stores as a `number`
/// field.  The service layer can wrap this in `Timestamp.fromDate()` if a
/// native Timestamp field is preferred.
int serializeDate(DateTime date) => date.millisecondsSinceEpoch;

/// Truncates a [DateTime] to millisecond precision by re-creating it from
/// its [millisecondsSinceEpoch] value.  This eliminates microsecond jitter
/// that would otherwise break equality assertions in round-trip tests.
DateTime _truncateToMillis(DateTime dt) =>
    DateTime.fromMillisecondsSinceEpoch(dt.millisecondsSinceEpoch);
