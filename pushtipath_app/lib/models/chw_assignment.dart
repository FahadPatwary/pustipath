class ChwAssignment {
  final String id;
  final String motherId;
  final String chwId;
  final DateTime assignmentDate;
  final bool isActive;
  final int meetingFrequencyDays;
  final DateTime? lastContactDate;
  final DateTime? nextFollowupDate;
  final String? notes;
  final DateTime createdAt;

  const ChwAssignment({
    required this.id,
    required this.motherId,
    required this.chwId,
    required this.assignmentDate,
    this.isActive = true,
    this.meetingFrequencyDays = 30,
    this.lastContactDate,
    this.nextFollowupDate,
    this.notes,
    required this.createdAt,
  });

  factory ChwAssignment.fromJson(Map<String, dynamic> json) => ChwAssignment(
        id: json['id'] as String,
        motherId: json['mother_id'] as String,
        chwId: json['chw_id'] as String,
        assignmentDate: DateTime.parse(json['assignment_date'] as String),
        isActive: json['is_active'] as bool? ?? true,
        meetingFrequencyDays: json['meeting_frequency_days'] as int? ?? 30,
        lastContactDate: json['last_contact_date'] != null
            ? DateTime.parse(json['last_contact_date'] as String)
            : null,
        nextFollowupDate: json['next_followup_date'] != null
            ? DateTime.parse(json['next_followup_date'] as String)
            : null,
        notes: json['notes'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
