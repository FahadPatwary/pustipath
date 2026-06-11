// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_client.dart';

/// Production implementation of [FirestoreClient] wrapping [FirebaseFirestore].
///
/// This is the only file in the feature that imports `cloud_firestore`
/// directly. All services depend on the abstract [FirestoreClient] interface.
class FirestoreClientImpl implements FirestoreClient {
  final FirebaseFirestore _firestore;

  FirestoreClientImpl(this._firestore);

  @override
  Future<FirestoreQueryResult> query(
    String collection, {
    String? field,
    dynamic value,
  }) async {
    Query<Map<String, dynamic>> ref = _firestore.collection(collection);

    if (field != null && value != null) {
      ref = ref.where(field, isEqualTo: value);
    }

    final snapshot = await ref.get();
    final docs = snapshot.docs.map((doc) => doc.data()).toList();
    return FirestoreQueryResult(docs);
  }

  @override
  Stream<List<Map<String, dynamic>>> watch(
    String collection, {
    String? field,
    dynamic value,
  }) {
    Query<Map<String, dynamic>> ref = _firestore.collection(collection);

    if (field != null && value != null) {
      ref = ref.where(field, isEqualTo: value);
    }

    return ref.snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => doc.data()).toList(),
        );
  }
}
