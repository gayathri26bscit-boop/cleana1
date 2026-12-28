import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../models/cleanup_campaign.dart';
import 'storage_service.dart';

/// Manages community cleanup campaigns, filters, RSVP toggles, and impact metrics.
class CampaignService extends ChangeNotifier {
  CampaignService(this._storage);

  final StorageService _storage;

  final List<CleanupCampaign> _campaigns = [];
  CampaignCategory? _selectedCategory;
  String _searchQuery = '';
  int _locationIndex = 0;

  List<CleanupCampaign> get allCampaigns => List.unmodifiable(_campaigns);
  CampaignCategory? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  String get activeLocation => AppConstants.locations[_locationIndex];

  List<CleanupCampaign> get filteredCampaigns {
    final query = _searchQuery.trim().toLowerCase();
    return _campaigns.where((c) {
      final matchesCategory =
          _selectedCategory == null || c.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          c.title.toLowerCase().contains(query) ||
          c.location.toLowerCase().contains(query) ||
          c.category.label.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  CleanupCampaign? get featuredCampaign {
    final list = filteredCampaigns;
    if (list.isEmpty) return null;
    for (final c in list) {
      if (c.isFeatured) return c;
    }
    return list.first;
  }

  List<CleanupCampaign> get upcomingCampaigns {
    final featured = featuredCampaign;
    return filteredCampaigns.where((c) => c.id != featured?.id).toList();
  }

  int get totalVolunteers {
    final joinedByUser = _campaigns.where((c) => c.isJoined).length;
    return AppConstants.baseVolunteersCount + (joinedByUser - 1);
  }

  int get joinedCampaignsCount => _campaigns.where((c) => c.isJoined).length;

  int get bookmarkedCampaignsCount =>
      _campaigns.where((c) => c.isBookmarked).length;

  double get monthlyGoalProgress =>
      (AppConstants.baseWasteClearedKg / AppConstants.monthlyWasteGoalKg)
          .clamp(0, 1);

  /// Loads persisted campaigns, or seeds default community drives on first run.
  Future<void> load() async {
    final raw = _storage.getString(AppConstants.campaignsStorageKey);
    _campaigns.clear();
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        for (final entry in decoded) {
          if (entry is Map<String, dynamic>) {
            _campaigns.add(CleanupCampaign.fromJson(entry));
          }
        }
      } catch (_) {
        _campaigns.clear();
      }
    }

    if (_campaigns.isEmpty) {
      _campaigns.addAll(_seedCampaigns());
      await _persist();
    }
    notifyListeners();
  }

  void setCategory(CampaignCategory? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void cycleLocation() {
    _locationIndex = (_locationIndex + 1) % AppConstants.locations.length;
    notifyListeners();
  }

  Future<void> toggleJoin(String campaignId) async {
    final index = _campaigns.indexWhere((c) => c.id == campaignId);
    if (index == -1) return;
    final current = _campaigns[index];
    final nextJoined = !current.isJoined;
    final nextCount = nextJoined
        ? current.joinedCount + 1
        : (current.joinedCount - 1).clamp(0, current.maxVolunteers);

    _campaigns[index] = current.copyWith(
      isJoined: nextJoined,
      joinedCount: nextCount,
    );
    await _persist();
    notifyListeners();
  }

  Future<void> toggleBookmark(String campaignId) async {
    final index = _campaigns.indexWhere((c) => c.id == campaignId);
    if (index == -1) return;
    final current = _campaigns[index];
    _campaigns[index] = current.copyWith(isBookmarked: !current.isBookmarked);
    await _persist();
    notifyListeners();
  }

  Future<CleanupCampaign> createCampaign({
    required String title,
    required CampaignCategory category,
    required String dateLabel,
    required int maxVolunteers,
    required String hostName,
  }) async {
    final created = CleanupCampaign(
      id: 'drive_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      category: category,
      dateLabel: dateLabel.trim().isEmpty ? 'Upcoming Weekend' : dateLabel.trim(),
      location: activeLocation,
      hostName: hostName.trim().isEmpty ? 'You' : hostName.trim(),
      badgeLabel: 'New',
      joinedCount: 1,
      maxVolunteers: maxVolunteers.clamp(5, 500),
      isJoined: true,
    );

    _campaigns.insert(0, created);
    _selectedCategory = null;
    _searchQuery = '';
    await _persist();
    notifyListeners();
    return created;
  }

  Future<void> _persist() {
    final encoded = jsonEncode(_campaigns.map((c) => c.toJson()).toList());
    return _storage.setString(AppConstants.campaignsStorageKey, encoded);
  }

  static List<CleanupCampaign> _seedCampaigns() => const [
        CleanupCampaign(
          id: 'marina_sunrise',
          title: 'Marina Beach Sunrise Drive',
          category: CampaignCategory.beach,
          dateLabel: 'Sat, Jan 3 · 6:30 AM – 9:30 AM',
          location: 'Marina Beach, Zone 4 · 2.1 km',
          hostName: 'Coastal Green Squad',
          badgeLabel: 'Filling Fast',
          joinedCount: 42,
          maxVolunteers: 50,
          isFeatured: true,
          isBookmarked: true,
        ),
        CleanupCampaign(
          id: 'guindy_park',
          title: 'Guindy Park Plastic Sweep',
          category: CampaignCategory.park,
          dateLabel: 'Sun, Jan 4 · 7:00 AM',
          location: 'Guindy Park Gate 2 · 3.4 km',
          hostName: 'TreeLine Collective',
          badgeLabel: 'Open',
          joinedCount: 18,
          maxVolunteers: 30,
        ),
        CleanupCampaign(
          id: 'adyar_riverbank',
          title: 'Adyar Riverbank Restore',
          category: CampaignCategory.river,
          dateLabel: 'Sat, Jan 10 · 6:45 AM',
          location: 'Adyar Eco Park · 1.2 km',
          hostName: 'RiverWatch Chennai',
          badgeLabel: 'Supplies Provided',
          joinedCount: 27,
          maxVolunteers: 40,
          isJoined: true,
        ),
        CleanupCampaign(
          id: 'besant_street',
          title: 'Besant Nagar Street Greening',
          category: CampaignCategory.street,
          dateLabel: 'Sun, Jan 11 · 7:30 AM',
          location: '2nd Avenue · 2.8 km',
          hostName: 'CleanBlock Volunteers',
          badgeLabel: 'Family Friendly',
          joinedCount: 12,
          maxVolunteers: 25,
        ),
      ];
}
