import 'package:cloud_firestore/cloud_firestore.dart';

enum HelperRole { chw, volunteer, coordinator }

extension HelperRoleExt on HelperRole {
  String label() => switch (this) {
    HelperRole.chw => 'কমিউনিটি স্বাস্থ্যকর্মী',
    HelperRole.volunteer => 'স্বেচ্ছাসেবী',
    HelperRole.coordinator => 'সমন্বয়কারী',
  };

  String emoji() => switch (this) {
    HelperRole.chw => '👩‍⚕️',
    HelperRole.volunteer => '🤝',
    HelperRole.coordinator => '📋',
  };
}

class HelperLocation {
  final String id;
  final String userId;
  final String name;
  final String? phone;
  final HelperRole role;
  final double latitude;
  final double longitude;
  final DateTime lastUpdated;
  final bool isOnline;
  final String? areaName;
  final int? childrenServed;
  final String? profileImageUrl;

  const HelperLocation({
    required this.id,
    required this.userId,
    required this.name,
    required this.role,
    required this.latitude,
    required this.longitude,
    required this.lastUpdated,
    this.isOnline = true,
    this.phone,
    this.areaName,
    this.childrenServed,
    this.profileImageUrl,
  });

  factory HelperLocation.fromJson(Map<String, dynamic> json) {
    final locData = json['location'] as Map<String, dynamic>? ?? {};
    return HelperLocation(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      name: json['name'] as String? ?? 'অজানা',
      phone: json['phone'] as String?,
      role: _parseRole(json['role'] as String? ?? 'chw'),
      latitude: (locData['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (locData['longitude'] as num?)?.toDouble() ?? 0.0,
      lastUpdated: json['last_updated'] is Timestamp
          ? (json['last_updated'] as Timestamp).toDate()
          : DateTime.tryParse(json['last_updated'] as String? ?? '') ?? DateTime.now(),
      isOnline: json['is_online'] as bool? ?? false,
      areaName: json['area_name'] as String?,
      childrenServed: json['children_served'] as int?,
      profileImageUrl: json['profile_image_url'] as String?,
    );
  }

  static HelperRole _parseRole(String role) => switch (role.toLowerCase()) {
    'volunteer' => HelperRole.volunteer,
    'coordinator' => HelperRole.coordinator,
    _ => HelperRole.chw,
  };

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'name': name,
    'phone': phone,
    'role': role.name,
    'location': {
      'latitude': latitude,
      'longitude': longitude,
    },
    'last_updated': lastUpdated,
    'is_online': isOnline,
    'area_name': areaName,
    'children_served': childrenServed,
    'profile_image_url': profileImageUrl,
  };
}

class AreaCoverage {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final int totalChildren;
  final int malnourishedCount;
  final double riskPercentage;
  final List<HelperLocation> activeHelpers;
  final DateTime lastUpdated;

  const AreaCoverage({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.totalChildren,
    required this.malnourishedCount,
    required this.riskPercentage,
    required this.activeHelpers,
    required this.lastUpdated,
  });

  String get riskLevel {
    if (riskPercentage > 25) return 'উচ্চ';
    if (riskPercentage > 10) return 'মধ্যম';
    return 'কম';
  }

  factory AreaCoverage.fromJson(Map<String, dynamic> json) {
    final helpers = (json['active_helpers'] as List?)
        ?.map((h) => HelperLocation.fromJson(h as Map<String, dynamic>))
        .toList() ?? [];

    return AreaCoverage(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'অজানা এলাকা',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      totalChildren: json['total_children'] as int? ?? 0,
      malnourishedCount: json['malnourished_count'] as int? ?? 0,
      riskPercentage: ((json['malnourished_count'] as num? ?? 0) /
              (json['total_children'] as num? ?? 1) *
              100)
          .toDouble(),
      activeHelpers: helpers,
      lastUpdated: json['last_updated'] is Timestamp
          ? (json['last_updated'] as Timestamp).toDate()
          : DateTime.tryParse(json['last_updated'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
