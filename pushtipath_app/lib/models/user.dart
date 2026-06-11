class User {
  final String id;
  final String phoneNumber;
  final String? firstName;
  final String? lastName;
  final String? email;
  final UserRole role;
  final int? numberOfChildren;
  final String? district;
  final String? upazila;
  final String? village;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final String? areaId;
  final List<String>? assignedChildrenIds;
  final String? verificationStatus;

  User({
    required this.id,
    required this.phoneNumber,
    this.firstName,
    this.lastName,
    this.email,
    required this.role,
    this.numberOfChildren,
    this.district,
    this.upazila,
    this.village,
    required this.createdAt,
    this.lastLoginAt,
    this.areaId,
    this.assignedChildrenIds,
    this.verificationStatus,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      phoneNumber: json['phoneNumber'] as String,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      email: json['email'] as String?,
      role: UserRole.values.firstWhere(
        (e) => e.toString() == 'UserRole.${json['role']}',
        orElse: () => UserRole.guardian,
      ),
      numberOfChildren: json['numberOfChildren'] as int?,
      district: json['district'] as String?,
      upazila: json['upazila'] as String?,
      village: json['village'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.parse(json['lastLoginAt'] as String)
          : null,
      areaId: json['areaId'] as String?,
      assignedChildrenIds: (json['assignedChildrenIds'] as List<dynamic>?)?.cast<String>(),
      verificationStatus: json['verificationStatus'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phoneNumber': phoneNumber,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'role': role.toString().split('.').last,
      'numberOfChildren': numberOfChildren,
      'district': district,
      'upazila': upazila,
      'village': village,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'areaId': areaId,
      'assignedChildrenIds': assignedChildrenIds,
      'verificationStatus': verificationStatus,
    };
  }

  User copyWith({
    String? id,
    String? phoneNumber,
    String? firstName,
    String? lastName,
    String? email,
    UserRole? role,
    int? numberOfChildren,
    String? district,
    String? upazila,
    String? village,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    String? areaId,
    List<String>? assignedChildrenIds,
    String? verificationStatus,
  }) {
    return User(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      role: role ?? this.role,
      numberOfChildren: numberOfChildren ?? this.numberOfChildren,
      district: district ?? this.district,
      upazila: upazila ?? this.upazila,
      village: village ?? this.village,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      areaId: areaId ?? this.areaId,
      assignedChildrenIds: assignedChildrenIds ?? this.assignedChildrenIds,
      verificationStatus: verificationStatus ?? this.verificationStatus,
    );
  }

  String get fullName {
    if (firstName == null && lastName == null) return phoneNumber;
    return '${firstName ?? ''} ${lastName ?? ''}'.trim();
  }

  bool get isProfileComplete {
    if (firstName == null || firstName!.isEmpty) return false;

    return switch (role) {
      UserRole.guardian => numberOfChildren != null,
      UserRole.chw => verificationStatus != null && areaId != null,
      UserRole.volunteer => assignedChildrenIds != null && assignedChildrenIds!.isNotEmpty,
    };
  }
}

enum UserRole {
  guardian,
  chw,
  volunteer,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.guardian:
        return 'Guardian/Mother';
      case UserRole.chw:
        return 'Community Health Worker';
      case UserRole.volunteer:
        return 'Volunteer';
    }
  }
}
