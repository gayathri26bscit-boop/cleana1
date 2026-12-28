/// Cleanup location category used for filtering and icon styling.
enum CampaignCategory {
  beach('Beach'),
  park('Park'),
  street('Street'),
  river('River');

  const CampaignCategory(this.label);

  final String label;

  static CampaignCategory fromName(String? value) {
    for (final category in CampaignCategory.values) {
      if (category.name == value || category.label == value) {
        return category;
      }
    }
    return CampaignCategory.park;
  }
}

/// Immutable model representing a community cleanup campaign.
class CleanupCampaign {
  const CleanupCampaign({
    required this.id,
    required this.title,
    required this.category,
    required this.dateLabel,
    required this.location,
    required this.hostName,
    required this.badgeLabel,
    required this.joinedCount,
    required this.maxVolunteers,
    this.description = '',
    this.scheduledDate,
    this.isFeatured = false,
    this.isJoined = false,
    this.isBookmarked = false,
  });

  final String id;
  final String title;
  final CampaignCategory category;
  final String dateLabel;
  final String location;
  final String hostName;
  final String badgeLabel;
  final int joinedCount;
  final int maxVolunteers;
  final String description;
  final DateTime? scheduledDate;
  final bool isFeatured;
  final bool isJoined;
  final bool isBookmarked;

  double get fillProgress {
    if (maxVolunteers <= 0) return 0;
    return (joinedCount / maxVolunteers).clamp(0, 1);
  }

  int get fillPercent => (fillProgress * 100).round();

  CleanupCampaign copyWith({
    String? id,
    String? title,
    CampaignCategory? category,
    String? dateLabel,
    String? location,
    String? hostName,
    String? badgeLabel,
    int? joinedCount,
    int? maxVolunteers,
    String? description,
    DateTime? scheduledDate,
    bool? isFeatured,
    bool? isJoined,
    bool? isBookmarked,
  }) {
    return CleanupCampaign(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      dateLabel: dateLabel ?? this.dateLabel,
      location: location ?? this.location,
      hostName: hostName ?? this.hostName,
      badgeLabel: badgeLabel ?? this.badgeLabel,
      joinedCount: joinedCount ?? this.joinedCount,
      maxVolunteers: maxVolunteers ?? this.maxVolunteers,
      description: description ?? this.description,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      isFeatured: isFeatured ?? this.isFeatured,
      isJoined: isJoined ?? this.isJoined,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category.name,
        'dateLabel': dateLabel,
        'location': location,
        'hostName': hostName,
        'badgeLabel': badgeLabel,
        'joinedCount': joinedCount,
        'maxVolunteers': maxVolunteers,
        'description': description,
        'scheduledDate': scheduledDate?.toIso8601String(),
        'isFeatured': isFeatured,
        'isJoined': isJoined,
        'isBookmarked': isBookmarked,
      };

  factory CleanupCampaign.fromJson(Map<String, dynamic> json) {
    return CleanupCampaign(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: CampaignCategory.fromName(json['category'] as String?),
      dateLabel: json['dateLabel'] as String? ?? '',
      location: json['location'] as String? ?? '',
      hostName: json['hostName'] as String? ?? 'Community',
      badgeLabel: json['badgeLabel'] as String? ?? 'Open',
      joinedCount: json['joinedCount'] as int? ?? 0,
      maxVolunteers: json['maxVolunteers'] as int? ?? 25,
      description: json['description'] as String? ?? '',
      scheduledDate: json['scheduledDate'] is String
          ? DateTime.tryParse(json['scheduledDate'] as String)
          : null,
      isFeatured: json['isFeatured'] as bool? ?? false,
      isJoined: json['isJoined'] as bool? ?? false,
      isBookmarked: json['isBookmarked'] as bool? ?? false,
    );
  }
}
