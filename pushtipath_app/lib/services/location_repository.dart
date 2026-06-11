import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// A single administrative location (division/district/upazila/union).
class LocationItem {
  final String id;
  final String name; // canonical English name — used as the matching key
  final String bnName; // Bengali label for display
  final String parentId;

  const LocationItem({
    required this.id,
    required this.name,
    required this.bnName,
    required this.parentId,
  });
}

/// Loads Bangladesh administrative geography from the bundled JSON
/// (`assets/locations/*.json`) — the same dataset the web admin uses — and
/// exposes cascading lookups: Division → District → Upazila → Union.
///
/// The JSON is a phpMyAdmin export: a top-level array whose third element is
/// `{ "type": "table", "data": [ ...records... ] }`.
class LocationRepository {
  LocationRepository._();
  static final LocationRepository instance = LocationRepository._();

  List<LocationItem> _divisions = [];
  List<LocationItem> _districts = [];
  List<LocationItem> _upazilas = [];
  List<LocationItem> _unions = [];
  bool _loaded = false;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _divisions = await _load('assets/locations/divisions.json', parentKey: null);
    _districts =
        await _load('assets/locations/districts.json', parentKey: 'division_id');
    _upazilas =
        await _load('assets/locations/upazilas.json', parentKey: 'district_id');
    // Note: unions use the misspelled key 'upazilla_id' in the source data.
    _unions =
        await _load('assets/locations/unions.json', parentKey: 'upazilla_id');
    _loaded = true;
  }

  Future<List<LocationItem>> _load(String path, {required String? parentKey}) async {
    final raw = await rootBundle.loadString(path);
    final decoded = jsonDecode(raw) as List<dynamic>;
    final table = decoded.firstWhere(
      (e) => e is Map && e['type'] == 'table',
      orElse: () => null,
    );
    final data = (table is Map ? table['data'] : null) as List<dynamic>? ?? [];
    return data.map((r) {
      final m = Map<String, dynamic>.from(r as Map);
      return LocationItem(
        id: m['id'].toString(),
        name: (m['name'] ?? '').toString(),
        bnName: (m['bn_name'] ?? '').toString(),
        parentId: parentKey == null ? '' : (m[parentKey] ?? '').toString(),
      );
    }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  List<LocationItem> get divisions => List.unmodifiable(_divisions);

  List<LocationItem> districtsOf(String divisionId) =>
      _districts.where((d) => d.parentId == divisionId).toList();

  List<LocationItem> upazilasOf(String districtId) =>
      _upazilas.where((u) => u.parentId == districtId).toList();

  List<LocationItem> unionsOf(String upazilaId) =>
      _unions.where((u) => u.parentId == upazilaId).toList();
}
