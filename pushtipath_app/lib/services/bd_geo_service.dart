import 'dart:convert';
import 'package:http/http.dart' as http;

class Division {
  final String name;
  final String bnName;
  const Division({required this.name, required this.bnName});
}

class District {
  final String name;
  final String bnName;
  final List<String> upazilas;
  const District({required this.name, required this.bnName, required this.upazilas});
}

class BdGeoService {
  BdGeoService._();

  static const _base = 'https://bdapis.com/api/v1.2';

  static Future<List<Division>> fetchDivisions() async {
    try {
      final res = await http
          .get(Uri.parse('$_base/divisions'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return [];
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final data = body['data'];
      if (data is! List) return [];
      return data
          .whereType<Map<String, dynamic>>()
          .map((e) => Division(
                name: e['division'] as String? ?? '',
                bnName: e['divisionbn'] as String? ?? '',
              ))
          .where((d) => d.name.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  // Returns districts for a division, each carrying its upazila list.
  static Future<List<District>> fetchDistricts(String divisionName) async {
    try {
      final encoded = Uri.encodeComponent(divisionName);
      final res = await http
          .get(Uri.parse('$_base/division/$encoded'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return [];
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final data = body['data'];
      if (data is! List) return [];
      return data
          .whereType<Map<String, dynamic>>()
          .map((e) {
            final rawUpa = e['upazilla'] ?? e['upazillas'];
            final upazilas = (rawUpa is List)
                ? rawUpa.whereType<String>().toList()
                : <String>[];
            return District(
              name: e['district'] as String? ?? '',
              bnName: e['districtbn'] as String? ?? '',
              upazilas: upazilas,
            );
          })
          .where((d) => d.name.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }
}
