enum HelpRequestType { medicalEmergency, foodSupport, counseling, generalHelp }

enum UrgencyLevel { low, medium, high, emergency }

enum HelpRequestStatus { pending, assigned, inProgress, resolved, cancelled }

class HelpRequest {
  final String id;
  final String userId;
  final HelpRequestType requestType;
  final UrgencyLevel urgencyLevel;
  final double? locationLat;
  final double? locationLng;
  final int? locationAccuracyMeters;
  final String? description;
  final List<String> photoUrls;
  final HelpRequestStatus status;
  final String? assignedTo;
  final DateTime? resolvedAt;
  final String? resolutionNotes;
  final DateTime createdAt;

  const HelpRequest({
    required this.id,
    required this.userId,
    required this.requestType,
    required this.urgencyLevel,
    this.locationLat,
    this.locationLng,
    this.locationAccuracyMeters,
    this.description,
    this.photoUrls = const [],
    this.status = HelpRequestStatus.pending,
    this.assignedTo,
    this.resolvedAt,
    this.resolutionNotes,
    required this.createdAt,
  });

  factory HelpRequest.fromJson(Map<String, dynamic> json) => HelpRequest(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        requestType: _parseType(json['request_type']),
        urgencyLevel: _parseUrgency(json['urgency_level']),
        locationLat: (json['location_lat'] as num?)?.toDouble(),
        locationLng: (json['location_lng'] as num?)?.toDouble(),
        locationAccuracyMeters: json['location_accuracy_meters'] as int?,
        description: json['description'] as String?,
        photoUrls:
            (json['photo_urls'] as List<dynamic>?)?.cast<String>() ?? [],
        status: _parseStatus(json['status']),
        assignedTo: json['assigned_to'] as String?,
        resolvedAt: json['resolved_at'] != null
            ? DateTime.parse(json['resolved_at'] as String)
            : null,
        resolutionNotes: json['resolution_notes'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  static HelpRequestType _parseType(dynamic v) => switch (v as String?) {
        'food_support' => HelpRequestType.foodSupport,
        'counseling' => HelpRequestType.counseling,
        'general_help' => HelpRequestType.generalHelp,
        _ => HelpRequestType.medicalEmergency,
      };

  static UrgencyLevel _parseUrgency(dynamic v) => switch (v as String?) {
        'low' => UrgencyLevel.low,
        'medium' => UrgencyLevel.medium,
        'high' => UrgencyLevel.high,
        _ => UrgencyLevel.emergency,
      };

  static HelpRequestStatus _parseStatus(dynamic v) => switch (v as String?) {
        'assigned' => HelpRequestStatus.assigned,
        'in_progress' => HelpRequestStatus.inProgress,
        'resolved' => HelpRequestStatus.resolved,
        'cancelled' => HelpRequestStatus.cancelled,
        _ => HelpRequestStatus.pending,
      };

  Map<String, dynamic> toInsertJson() => {
        'user_id': userId,
        'request_type': requestType.name,
        'urgency_level': urgencyLevel.name,
        'location_lat': locationLat,
        'location_lng': locationLng,
        'location_accuracy_meters': locationAccuracyMeters,
        'description': description,
        'status': 'pending',
      }..removeWhere((_, v) => v == null);
}
