enum ReminderType { feeding, vaccination, checkup, medication }

class UserReminder {
  final String id;
  final String userId;
  final String? childId;
  final ReminderType reminderType;
  final String scheduledTime; // "HH:mm"
  final List<int> scheduledDays; // 0=Sun … 6=Sat
  final bool isActive;
  final DateTime? lastTriggeredAt;

  const UserReminder({
    required this.id,
    required this.userId,
    this.childId,
    required this.reminderType,
    required this.scheduledTime,
    required this.scheduledDays,
    this.isActive = true,
    this.lastTriggeredAt,
  });

  factory UserReminder.fromJson(Map<String, dynamic> json) => UserReminder(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        childId: json['child_id'] as String?,
        reminderType: _parseType(json['reminder_type']),
        scheduledTime: json['scheduled_time'] as String,
        scheduledDays:
            (json['scheduled_days'] as List<dynamic>?)?.cast<int>() ?? [],
        isActive: json['is_active'] as bool? ?? true,
        lastTriggeredAt: json['last_triggered_at'] != null
            ? DateTime.parse(json['last_triggered_at'] as String)
            : null,
      );

  static ReminderType _parseType(dynamic v) => switch (v as String?) {
        'vaccination' => ReminderType.vaccination,
        'checkup' => ReminderType.checkup,
        'medication' => ReminderType.medication,
        _ => ReminderType.feeding,
      };
}
