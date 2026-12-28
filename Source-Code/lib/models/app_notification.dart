/// Category of community notification displayed in Cleana.
enum NotificationType {
  announcement('Announcement'),
  update('Update'),
  reminder('Reminder');

  const NotificationType(this.label);

  final String label;

  static NotificationType fromName(String? value) {
    for (final type in NotificationType.values) {
      if (type.name == value || type.label == value) {
        return type;
      }
    }
    return NotificationType.update;
  }
}

/// Immutable notification model for campaign announcements and updates.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timeLabel,
    this.campaignId,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final String timeLabel;
  final String? campaignId;
  final bool isRead;

  AppNotification copyWith({
    String? id,
    String? title,
    String? message,
    NotificationType? type,
    String? timeLabel,
    String? campaignId,
    bool? isRead,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      timeLabel: timeLabel ?? this.timeLabel,
      campaignId: campaignId ?? this.campaignId,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'type': type.name,
        'timeLabel': timeLabel,
        'campaignId': campaignId,
        'isRead': isRead,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      type: NotificationType.fromName(json['type'] as String?),
      timeLabel: json['timeLabel'] as String? ?? 'Just now',
      campaignId: json['campaignId'] as String?,
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}
