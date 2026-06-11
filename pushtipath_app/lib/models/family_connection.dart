enum FamilyRelationship { husband, parent, sibling, inLaw, other }

class FamilyConnection {
  final String id;
  final String motherId;
  final String familyMemberId;
  final FamilyRelationship relationship;
  final bool isPrimaryCaregiver;
  final bool canViewData;
  final bool canReceiveNotifications;
  final DateTime connectedAt;

  const FamilyConnection({
    required this.id,
    required this.motherId,
    required this.familyMemberId,
    required this.relationship,
    this.isPrimaryCaregiver = false,
    this.canViewData = true,
    this.canReceiveNotifications = true,
    required this.connectedAt,
  });

  factory FamilyConnection.fromJson(Map<String, dynamic> json) =>
      FamilyConnection(
        id: json['id'] as String,
        motherId: json['mother_id'] as String,
        familyMemberId: json['family_member_id'] as String,
        relationship: _parseRelationship(json['relationship']),
        isPrimaryCaregiver: json['is_primary_caregiver'] as bool? ?? false,
        canViewData: json['can_view_data'] as bool? ?? true,
        canReceiveNotifications:
            json['can_receive_notifications'] as bool? ?? true,
        connectedAt: DateTime.parse(json['connected_at'] as String),
      );

  static FamilyRelationship _parseRelationship(dynamic v) =>
      switch (v as String?) {
        'husband' => FamilyRelationship.husband,
        'parent' => FamilyRelationship.parent,
        'sibling' => FamilyRelationship.sibling,
        'in_law' => FamilyRelationship.inLaw,
        _ => FamilyRelationship.other,
      };
}
