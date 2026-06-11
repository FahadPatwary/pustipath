/// Abstraction over Firestore operations so that services can be tested
/// in a pure-Dart environment without the native `cloud_firestore` plugin.
///
/// The production implementation wraps `FirebaseFirestore`; test fakes
/// can return canned data or throw on demand.
library;

/// Result of a Firestore query — a list of document data maps.
class FirestoreQueryResult {
  final List<Map<String, dynamic>> docs;
  const FirestoreQueryResult(this.docs);
}

/// Abstract interface for the Firestore operations used by services.
abstract class FirestoreClient {
  /// Fetches documents from [collection] where [field] == [value].
  /// If [field] is null, fetches all documents in the collection.
  Future<FirestoreQueryResult> query(
    String collection, {
    String? field,
    dynamic value,
  });

  /// Returns a real-time stream of documents from [collection]
  /// where [field] == [value].
  Stream<List<Map<String, dynamic>>> watch(
    String collection, {
    String? field,
    dynamic value,
  });
}
