import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pushtipath_app/core/firebase/doc_utils.dart';
import 'package:pushtipath_app/core/firebase/firestore.dart';
import 'package:pushtipath_app/models/helper_location.dart';

class LocationService extends ChangeNotifier {
  Position? _currentPosition;
  List<HelperLocation> _nearbyHelpers = [];
  List<AreaCoverage> _areaCoverages = [];
  bool _isLoading = false;
  String? _error;

  static const double _defaultLatitude = 23.8103;
  static const double _defaultLongitude = 90.3563;
  static const double _searchRadiusKm = 5.0;

  Position? get currentPosition => _currentPosition;
  List<HelperLocation> get nearbyHelpers => List.unmodifiable(_nearbyHelpers);
  List<AreaCoverage> get areaCoverages => List.unmodifiable(_areaCoverages);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> requestLocationPermission() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        final result = await Geolocator.requestPermission();
        return result == LocationPermission.whileInUse ||
            result == LocationPermission.always;
      }
      return permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (e) {
      debugPrint('Location permission error: $e');
      return false;
    }
  }

  Future<void> getCurrentLocation() async {
    try {
      _isLoading = true;
      notifyListeners();

      final hasPermission = await requestLocationPermission();
      if (!hasPermission) {
        _error = 'অবস্থান অনুমতি দেওয়া হয়নি';
        _currentPosition = Position(
          latitude: _defaultLatitude,
          longitude: _defaultLongitude,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        );
        notifyListeners();
        return;
      }

      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        timeLimit: const Duration(seconds: 10),
      ).catchError((_) async {
        return await Geolocator.getLastKnownPosition() ??
            Position(
              latitude: _defaultLatitude,
              longitude: _defaultLongitude,
              timestamp: DateTime.now(),
              accuracy: 0,
              altitude: 0,
              heading: 0,
              speed: 0,
              speedAccuracy: 0,
              altitudeAccuracy: 0,
              headingAccuracy: 0,
            );
      });

      _error = null;
      notifyListeners();
      await fetchNearbyHelpers();
    } catch (e) {
      _error = 'অবস্থান খুঁজতে ব্যর্থ: $e';
      debugPrint(_error);
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchNearbyHelpers() async {
    if (_currentPosition == null) return;

    try {
      final snap = await db
          .collection('helper_locations')
          .where('is_online', isEqualTo: true)
          .get();

      final helpers = snap.docs.map((doc) {
        final data = docToJson(doc);
        return HelperLocation.fromJson(data);
      }).toList();

      final withDistance = helpers
          .map((h) {
            final distance = _calculateDistance(
              _currentPosition!.latitude,
              _currentPosition!.longitude,
              h.latitude,
              h.longitude,
            );
            return (helper: h, distance: distance);
          })
          .where((item) => item.distance <= _searchRadiusKm)
          .toList();

      withDistance.sort((a, b) => a.distance.compareTo(b.distance));
      _nearbyHelpers = withDistance.map((item) => item.helper).toList();

      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'সাহায্যকারী খুঁজতে ব্যর্থ: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  Stream<List<HelperLocation>> streamNearbyHelpers() {
    if (_currentPosition == null) {
      return Stream.value([]);
    }

    return db
        .collection('helper_locations')
        .where('is_online', isEqualTo: true)
        .snapshots()
        .map((snap) {
      final helpers = snap.docs
          .map((doc) => HelperLocation.fromJson(docToJson(doc)))
          .toList();

      final withDistance = helpers
          .map((h) {
            final distance = _calculateDistance(
              _currentPosition!.latitude,
              _currentPosition!.longitude,
              h.latitude,
              h.longitude,
            );
            return (helper: h, distance: distance);
          })
          .where((item) => item.distance <= _searchRadiusKm)
          .toList();

      withDistance.sort((a, b) => a.distance.compareTo(b.distance));
      return withDistance.map((item) => item.helper).toList();
    });
  }

  Future<void> fetchAreaCoverages() async {
    try {
      _isLoading = true;
      notifyListeners();

      final areasSnap = await db.collection('areas').get();
      final areas = areasSnap.docs;

      List<AreaCoverage> coverages = [];

      for (final areaDoc in areas) {
        final areaData = docToJson(areaDoc);
        final areaId = areaDoc.id;

        final childrenSnap = await db
            .collection('children')
            .where('area_id', isEqualTo: areaId)
            .get();

        int totalChildren = childrenSnap.docs.length;
        int malnourished = 0;

        for (final childDoc in childrenSnap.docs) {
          final metricsSnap =
              await childDoc.reference.collection('metrics').limit(1).get();
          if (metricsSnap.docs.isNotEmpty) {
            final metric = metricsSnap.docs.first.data();
            if (metric['nutrition_status'] == 'malnourished') {
              malnourished++;
            }
          }
        }

        final helpersSnap = await db
            .collection('helper_locations')
            .where('area_name', isEqualTo: areaData['name'])
            .where('is_online', isEqualTo: true)
            .get();

        final helpers = helpersSnap.docs
            .map((doc) => HelperLocation.fromJson(docToJson(doc)))
            .toList();

        final riskPercentage = totalChildren > 0
            ? (malnourished / totalChildren * 100)
            : 0.0;

        coverages.add(AreaCoverage(
          id: areaId,
          name: areaData['name'] as String? ?? 'অজানা',
          latitude: (areaData['latitude'] as num?)?.toDouble() ?? 0.0,
          longitude: (areaData['longitude'] as num?)?.toDouble() ?? 0.0,
          totalChildren: totalChildren,
          malnourishedCount: malnourished,
          riskPercentage: riskPercentage,
          activeHelpers: helpers,
          lastUpdated: DateTime.now(),
        ));
      }

      _areaCoverages = coverages
        ..sort((a, b) => b.riskPercentage.compareTo(a.riskPercentage));

      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'এলাকা তথ্য খুঁজতে ব্যর্থ: $e';
      debugPrint(_error);
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<List<AreaCoverage>> streamAreaCoverages() {
    return db.collection('areas').snapshots().asyncMap((areasSnap) async {
      List<AreaCoverage> coverages = [];

      for (final areaDoc in areasSnap.docs) {
        final areaData = docToJson(areaDoc);
        final areaId = areaDoc.id;

        final childrenSnap = await db
            .collection('children')
            .where('area_id', isEqualTo: areaId)
            .get();

        int totalChildren = childrenSnap.docs.length;
        int malnourished = 0;

        for (final childDoc in childrenSnap.docs) {
          final metricsSnap =
              await childDoc.reference.collection('metrics').limit(1).get();
          if (metricsSnap.docs.isNotEmpty) {
            final metric = metricsSnap.docs.first.data();
            if (metric['nutrition_status'] == 'malnourished') {
              malnourished++;
            }
          }
        }

        final helpersSnap = await db
            .collection('helper_locations')
            .where('area_name', isEqualTo: areaData['name'])
            .where('is_online', isEqualTo: true)
            .get();

        final helpers = helpersSnap.docs
            .map((doc) => HelperLocation.fromJson(docToJson(doc)))
            .toList();

        final riskPercentage = totalChildren > 0
            ? (malnourished / totalChildren * 100)
            : 0.0;

        coverages.add(AreaCoverage(
          id: areaId,
          name: areaData['name'] as String? ?? 'অজানা',
          latitude: (areaData['latitude'] as num?)?.toDouble() ?? 0.0,
          longitude: (areaData['longitude'] as num?)?.toDouble() ?? 0.0,
          totalChildren: totalChildren,
          malnourishedCount: malnourished,
          riskPercentage: riskPercentage,
          activeHelpers: helpers,
          lastUpdated: DateTime.now(),
        ));
      }

      return coverages
        ..sort((a, b) => b.riskPercentage.compareTo(a.riskPercentage));
    });
  }

  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const p = 0.017453292519943295;
    final a = 0.5 -
        math.cos((lat2 - lat1) * p) / 2 +
        math.cos(lat1 * p) *
            math.cos(lat2 * p) *
            (1 - math.cos((lon2 - lon1) * p)) /
            2;
    return 12742 * math.asin(math.sqrt(a));
  }

  Future<void> updateMyLocation({
    required String userId,
    required String name,
    required HelperRole role,
    double? lat,
    double? lng,
    String? areaName,
    int? childrenServed,
  }) async {
    try {
      final position = lat != null && lng != null
          ? Position(
              latitude: lat,
              longitude: lng,
              timestamp: DateTime.now(),
              accuracy: 0,
              altitude: 0,
              heading: 0,
              speed: 0,
              speedAccuracy: 0,
              altitudeAccuracy: 0,
              headingAccuracy: 0,
            )
          : (await Geolocator.getCurrentPosition().then(
              (p) => p,
              onError: (_) async {
                return await Geolocator.getLastKnownPosition() ??
                    Position(
                      latitude: _defaultLatitude,
                      longitude: _defaultLongitude,
                      timestamp: DateTime.now(),
                      accuracy: 0,
                      altitude: 0,
                      heading: 0,
                      speed: 0,
                      speedAccuracy: 0,
                      altitudeAccuracy: 0,
                      headingAccuracy: 0,
                    );
              },
            ));

      if (position == null) return;

      await db.collection('helper_locations').doc(userId).set({
        'user_id': userId,
        'name': name,
        'role': role.name,
        'location': {
          'latitude': position.latitude,
          'longitude': position.longitude,
        },
        'last_updated': FieldValue.serverTimestamp(),
        'is_online': true,
        'area_name': areaName,
        'children_served': childrenServed,
      }, SetOptions(merge: true));

      await fetchNearbyHelpers();
      await fetchAreaCoverages();
    } catch (e) {
      _error = 'অবস্থান আপডেট ব্যর্থ: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  Future<void> goOffline(String userId) async {
    try {
      await db.collection('helper_locations').doc(userId).update({
        'is_online': false,
      });
      await fetchNearbyHelpers();
    } catch (e) {
      debugPrint('goOffline error: $e');
    }
  }
}
