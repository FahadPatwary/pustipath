enum NotificationType { reminder, alert, achievement, info, emergency }

class NotificationModel {
  final String id;
  final String userId;
  final NotificationType type;
  final String? titleBn;
  final String? titleEn;
  final String? bodyBn;
  final String? bodyEn;
  final Map<String, dynamic>? actionPayload;
  final bool isRead;
  final bool isDelivered;
  final DateTime? deliveredAt;
  final DateTime? readAt;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    this.titleBn,
    this.titleEn,
    this.bodyBn,
    this.bodyEn,
    this.actionPayload,
    this.isRead = false,
    this.isDelivered = false,
    this.deliveredAt,
    this.readAt,
    required this.createdAt,
  });

  String title(String locale) =>
      (locale == 'bn' ? titleBn : titleEn) ?? titleEn ?? titleBn ?? '';

  String body(String locale) =>
      (locale == 'bn' ? bodyBn : bodyEn) ?? bodyEn ?? bodyBn ?? '';

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        type: _parseType(json['type']),
        titleBn: json['title_bn'] as String?,
        titleEn: json['title_en'] as String?,
        bodyBn: json['body_bn'] as String?,
        bodyEn: json['body_en'] as String?,
        actionPayload: json['action_payload'] as Map<String, dynamic>?,
        isRead: json['is_read'] as bool? ?? false,
        isDelivered: json['is_delivered'] as bool? ?? false,
        deliveredAt: json['delivered_at'] != null
            ? DateTime.parse(json['delivered_at'] as String)
            : null,
        readAt: json['read_at'] != null
            ? DateTime.parse(json['read_at'] as String)
            : null,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  static NotificationType _parseType(dynamic v) => switch (v as String?) {
        'alert' => NotificationType.alert,
        'achievement' => NotificationType.achievement,
        'info' => NotificationType.info,
        'emergency' => NotificationType.emergency,
        _ => NotificationType.reminder,
      };
}
