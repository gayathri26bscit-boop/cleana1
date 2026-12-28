/// Immutable model representing an actionable cleanup campaign task.
class CleanupTask {
  const CleanupTask({
    required this.id,
    required this.campaignId,
    required this.title,
    required this.assigneeName,
    required this.dueLabel,
    this.isCompleted = false,
  });

  final String id;
  final String campaignId;
  final String title;
  final String assigneeName;
  final String dueLabel;
  final bool isCompleted;

  CleanupTask copyWith({
    String? id,
    String? campaignId,
    String? title,
    String? assigneeName,
    String? dueLabel,
    bool? isCompleted,
  }) {
    return CleanupTask(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      title: title ?? this.title,
      assigneeName: assigneeName ?? this.assigneeName,
      dueLabel: dueLabel ?? this.dueLabel,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'campaignId': campaignId,
        'title': title,
        'assigneeName': assigneeName,
        'dueLabel': dueLabel,
        'isCompleted': isCompleted,
      };

  factory CleanupTask.fromJson(Map<String, dynamic> json) {
    return CleanupTask(
      id: json['id'] as String? ?? '',
      campaignId: json['campaignId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      assigneeName: json['assigneeName'] as String? ?? 'Volunteer Team',
      dueLabel: json['dueLabel'] as String? ?? 'Today',
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}
