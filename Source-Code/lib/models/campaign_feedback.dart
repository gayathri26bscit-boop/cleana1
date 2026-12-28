/// Immutable volunteer feedback entry for a cleanup campaign experience.
class CampaignFeedback {
  const CampaignFeedback({
    required this.id,
    required this.campaignId,
    required this.volunteerName,
    required this.rating,
    required this.comment,
    required this.submittedAt,
    this.highlights = const [],
    this.wouldRecommend = true,
  });

  final String id;
  final String campaignId;
  final String volunteerName;
  final int rating;
  final List<String> highlights;
  final String comment;
  final bool wouldRecommend;
  final DateTime submittedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'campaignId': campaignId,
        'volunteerName': volunteerName,
        'rating': rating,
        'highlights': highlights,
        'comment': comment,
        'wouldRecommend': wouldRecommend,
        'submittedAt': submittedAt.toIso8601String(),
      };

  factory CampaignFeedback.fromJson(Map<String, dynamic> json) {
    final rawHighlights = json['highlights'];
    final parsedHighlights = rawHighlights is List
        ? rawHighlights.whereType<String>().toList()
        : const <String>[];
    return CampaignFeedback(
      id: json['id'] as String? ?? '',
      campaignId: json['campaignId'] as String? ?? '',
      volunteerName: json['volunteerName'] as String? ?? 'Volunteer',
      rating: (json['rating'] as int? ?? 5).clamp(1, 5),
      highlights: parsedHighlights,
      comment: json['comment'] as String? ?? '',
      wouldRecommend: json['wouldRecommend'] as bool? ?? true,
      submittedAt: DateTime.tryParse(json['submittedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
