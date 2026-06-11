import 'package:cloud_firestore/cloud_firestore.dart';

/// Converts a Firestore document into a plain JSON-style map that legacy
/// `fromJson` factories (which expect ISO-8601 date strings, as Supabase
/// returned) can consume:
///  - injects the document `id`
///  - converts any [Timestamp] values to ISO-8601 strings (deeply)
Map<String, dynamic> docToJson(DocumentSnapshot<Map<String, dynamic>> doc) {
  final data = doc.data() ?? <String, dynamic>{};
  return {..._normalize(data), 'id': doc.id};
}

/// Normalizes an already-fetched map (e.g. `doc.data()`).
Map<String, dynamic> mapToJson(Map<String, dynamic> data, String id) {
  return {..._normalize(data), 'id': id};
}

Map<String, dynamic> _normalize(Map<String, dynamic> input) {
  return input.map((key, value) => MapEntry(key, _convert(value)));
}

dynamic _convert(dynamic value) {
  if (value is Timestamp) return value.toDate().toIso8601String();
  if (value is Map<String, dynamic>) return _normalize(value);
  if (value is List) return value.map(_convert).toList();
  return value;
}
