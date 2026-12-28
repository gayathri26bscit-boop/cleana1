import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../models/campaign_feedback.dart';
import 'storage_service.dart';

/// Manages persisted volunteer experience feedback and average campaign ratings.
class FeedbackService extends ChangeNotifier {
  FeedbackService(this._storage);

  final StorageService _storage;
  final List<CampaignFeedback> _entries = [];

  List<CampaignFeedback> get allFeedback => List.unmodifiable(_entries);

  double get averageRating {
    if (_entries.isEmpty) return 0;
    final total = _entries.fold<int>(0, (sum, entry) => sum + entry.rating);
    return total / _entries.length;
  }

  Future<void> load() async {
    final raw = _storage.getString(AppConstants.feedbackStorageKey);
    _entries.clear();
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        for (final entry in decoded) {
          if (entry is Map<String, dynamic>) {
            _entries.add(CampaignFeedback.fromJson(entry));
          }
        }
      } catch (_) {
        _entries.clear();
      }
    }

    if (_entries.isEmpty) {
      _entries.addAll(_seedFeedback());
      await _persist();
    }
    notifyListeners();
  }

  Future<CampaignFeedback> submitFeedback({
    required String campaignId,
    required String volunteerName,
    required int rating,
    required List<String> highlights,
    required String comment,
    required bool wouldRecommend,
  }) async {
    final entry = CampaignFeedback(
      id: 'fb_${DateTime.now().microsecondsSinceEpoch}',
      campaignId: campaignId,
      volunteerName:
          volunteerName.trim().isEmpty ? 'Volunteer' : volunteerName.trim(),
      rating: rating.clamp(1, 5),
      highlights: List.unmodifiable(highlights),
      comment: comment.trim(),
      wouldRecommend: wouldRecommend,
      submittedAt: DateTime.now(),
    );

    _entries.insert(0, entry);
    await _persist();
    notifyListeners();
    return entry;
  }

  Future<void> _persist() {
    final encoded = jsonEncode(_entries.map((e) => e.toJson()).toList());
    return _storage.setString(AppConstants.feedbackStorageKey, encoded);
  }

  static List<CampaignFeedback> _seedFeedback() => [
        CampaignFeedback(
          id: 'fb_marina',
          campaignId: 'marina_sunrise',
          volunteerName: 'Ananya Raman',
          rating: 5,
          highlights: const ['Well Organized', 'Great Team', 'Supplies Ready'],
          comment:
              'Gloves and sorting bags were ready at sunrise. The zone leads kept everyone energized and safe!',
          wouldRecommend: true,
          submittedAt: DateTime(2026, 12, 21),
        ),
        CampaignFeedback(
          id: 'fb_guindy',
          campaignId: 'guindy_park',
          volunteerName: 'Rohan Verma',
          rating: 4,
          highlights: const ['Clean Impact', 'Clear Instructions'],
          comment:
              'Very rewarding morning sweep along the walking trails. Would love extra drinking water stations next time.',
          wouldRecommend: true,
          submittedAt: DateTime(2026, 12, 15),
        ),
      ];
}
