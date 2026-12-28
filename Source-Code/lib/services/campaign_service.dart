import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../models/cleanup_campaign.dart';
import '../models/cleanup_task.dart';
import 'storage_service.dart';

/// Manages community cleanup campaigns, tasks, filters, RSVPs, and dashboard KPIs.
class CampaignService extends ChangeNotifier {
  CampaignService(this._storage);

  final StorageService _storage;

  final List<CleanupCampaign> _campaigns = [];
  final List<CleanupTask> _tasks = [];
  CampaignCategory? _selectedCategory;
  String? _dashboardCampaignId;
  String _searchQuery = '';
  int _locationIndex = 0;

  List<CleanupCampaign> get allCampaigns => List.unmodifiable(_campaigns);
  List<CleanupTask> get allTasks => List.unmodifiable(_tasks);
  CampaignCategory? get selectedCategory => _selectedCategory;
  String? get dashboardCampaignId => _dashboardCampaignId;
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

  // Home summary metrics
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

  // Dashboard KPI metrics (scoped to selected campaign when set)
  List<CleanupCampaign> get dashboardCampaigns {
    final filterId = _dashboardCampaignId;
    if (filterId == null) return List.unmodifiable(_campaigns);
    return _campaigns.where((c) => c.id == filterId).toList();
  }

  List<CleanupTask> get dashboardTasks {
    final filterId = _dashboardCampaignId;
    if (filterId == null) return List.unmodifiable(_tasks);
    return _tasks.where((t) => t.campaignId == filterId).toList();
  }

  int get totalCampaignsCount => dashboardCampaigns.length;

  int get relatedVolunteersCount => dashboardCampaigns.fold<int>(
        0,
        (sum, campaign) => sum + campaign.joinedCount,
      );

  int get completedTasksCount =>
      dashboardTasks.where((t) => t.isCompleted).length;

  int get pendingTasksCount =>
      dashboardTasks.where((t) => !t.isCompleted).length;

  double get taskCompletionRate {
    final total = dashboardTasks.length;
    if (total == 0) return 0;
    return (completedTasksCount / total).clamp(0, 1);
  }

  String campaignTitleById(String campaignId) {
    for (final c in _campaigns) {
      if (c.id == campaignId) return c.title;
    }
    return 'General';
  }

  /// Loads persisted campaigns and tasks, seeding defaults on first run.
  Future<void> load() async {
    _loadCampaigns();
    _loadTasks();

    if (_campaigns.isEmpty) {
      _campaigns.addAll(_seedCampaigns());
      await _persistCampaigns();
    }
    if (_tasks.isEmpty) {
      _tasks.addAll(_seedTasks());
      await _persistTasks();
    }
    notifyListeners();
  }

  void _loadCampaigns() {
    final raw = _storage.getString(AppConstants.campaignsStorageKey);
    _campaigns.clear();
    if (raw == null || raw.isEmpty) return;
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

  void _loadTasks() {
    final raw = _storage.getString(AppConstants.tasksStorageKey);
    _tasks.clear();
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      for (final entry in decoded) {
        if (entry is Map<String, dynamic>) {
          _tasks.add(CleanupTask.fromJson(entry));
        }
      }
    } catch (_) {
      _tasks.clear();
    }
  }

  void setCategory(CampaignCategory? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setDashboardCampaign(String? campaignId) {
    if (_dashboardCampaignId == campaignId) return;
    _dashboardCampaignId = campaignId;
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
    await _persistCampaigns();
    notifyListeners();
  }

  Future<void> toggleBookmark(String campaignId) async {
    final index = _campaigns.indexWhere((c) => c.id == campaignId);
    if (index == -1) return;
    final current = _campaigns[index];
    _campaigns[index] = current.copyWith(isBookmarked: !current.isBookmarked);
    await _persistCampaigns();
    notifyListeners();
  }

  Future<CleanupCampaign> createCampaign({
    required String title,
    required CampaignCategory category,
    required String dateLabel,
    required int maxVolunteers,
    required String hostName,
    String? location,
    String description = '',
    DateTime? scheduledDate,
  }) async {
    final resolvedLocation = (location ?? '').trim();
    final created = CleanupCampaign(
      id: 'drive_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      category: category,
      dateLabel:
          dateLabel.trim().isEmpty ? 'Upcoming Weekend' : dateLabel.trim(),
      location: resolvedLocation.isEmpty ? activeLocation : resolvedLocation,
      hostName: hostName.trim().isEmpty ? 'You' : hostName.trim(),
      badgeLabel: 'New',
      joinedCount: 1,
      maxVolunteers: maxVolunteers.clamp(5, 500),
      description: description.trim(),
      scheduledDate: scheduledDate,
      isJoined: true,
    );

    _campaigns.insert(0, created);
    _selectedCategory = null;
    _searchQuery = '';
    await _persistCampaigns();
    notifyListeners();
    return created;
  }

  Future<void> toggleTaskCompleted(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;
    final current = _tasks[index];
    _tasks[index] = current.copyWith(isCompleted: !current.isCompleted);
    await _persistTasks();
    notifyListeners();
  }

  Future<CleanupTask> addTask({
    required String campaignId,
    required String title,
    required String assigneeName,
    required String dueLabel,
  }) async {
    final task = CleanupTask(
      id: 'task_${DateTime.now().microsecondsSinceEpoch}',
      campaignId: campaignId,
      title: title.trim(),
      assigneeName:
          assigneeName.trim().isEmpty ? 'Volunteer Team' : assigneeName.trim(),
      dueLabel: dueLabel.trim().isEmpty ? 'Upcoming' : dueLabel.trim(),
    );
    _tasks.insert(0, task);
    await _persistTasks();
    notifyListeners();
    return task;
  }

  Future<void> reassignTask({
    required String taskId,
    required String newAssigneeName,
  }) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;
    final current = _tasks[index];
    final trimmed = newAssigneeName.trim();
    if (trimmed.isEmpty) return;
    _tasks[index] = current.copyWith(assigneeName: trimmed);
    await _persistTasks();
    notifyListeners();
  }

  Future<void> _persistCampaigns() {
    final encoded = jsonEncode(_campaigns.map((c) => c.toJson()).toList());
    return _storage.setString(AppConstants.campaignsStorageKey, encoded);
  }

  Future<void> _persistTasks() {
    final encoded = jsonEncode(_tasks.map((t) => t.toJson()).toList());
    return _storage.setString(AppConstants.tasksStorageKey, encoded);
  }

  static List<CleanupCampaign> _seedCampaigns() => [
        CleanupCampaign(
          id: 'marina_sunrise',
          title: 'Marina Beach Sunrise Drive',
          category: CampaignCategory.beach,
          dateLabel: 'Sun, Jan 3 · 6:30 AM – 9:30 AM',
          location: 'Marina Beach, Zone 4 · 2.1 km',
          hostName: 'Coastal Green Squad',
          badgeLabel: 'Filling Fast',
          joinedCount: 42,
          maxVolunteers: 50,
          description:
              'Morning shoreline cleanup focused on removing single-use plastics and fishing debris. Gloves and bags provided.',
          scheduledDate: DateTime(2027, 1, 3),
          isFeatured: true,
          isBookmarked: true,
        ),
        CleanupCampaign(
          id: 'guindy_park',
          title: 'Guindy Park Plastic Sweep',
          category: CampaignCategory.park,
          dateLabel: 'Mon, Jan 4 · 7:00 AM',
          location: 'Guindy Park Gate 2 · 3.4 km',
          hostName: 'TreeLine Collective',
          badgeLabel: 'Open',
          joinedCount: 18,
          maxVolunteers: 30,
          description:
              'Clear plastic bottles and wrappers along shaded walking trails and picnic lawns. Bring a refillable water bottle.',
          scheduledDate: DateTime(2027, 1, 4),
        ),
        CleanupCampaign(
          id: 'adyar_riverbank',
          title: 'Adyar Riverbank Restore',
          category: CampaignCategory.river,
          dateLabel: 'Sun, Jan 10 · 6:45 AM',
          location: 'Adyar Eco Park · 1.2 km',
          hostName: 'RiverWatch Chennai',
          badgeLabel: 'Supplies Provided',
          joinedCount: 27,
          maxVolunteers: 40,
          description:
              'Restore the wetland edge by collecting floating debris and sorting recyclables with our river conservation crew.',
          scheduledDate: DateTime(2027, 1, 10),
          isJoined: true,
        ),
        CleanupCampaign(
          id: 'besant_street',
          title: 'Besant Nagar Street Greening',
          category: CampaignCategory.street,
          dateLabel: 'Mon, Jan 11 · 7:30 AM',
          location: '2nd Avenue · 2.8 km',
          hostName: 'CleanBlock Volunteers',
          badgeLabel: 'Family Friendly',
          joinedCount: 12,
          maxVolunteers: 25,
          description:
              'Sweep footpaths, clear litter around tree pits, and water newly planted saplings along 2nd Avenue.',
          scheduledDate: DateTime(2027, 1, 11),
        ),
      ];

  static List<CleanupTask> _seedTasks() => const [
        CleanupTask(
          id: 't_gloves',
          campaignId: 'marina_sunrise',
          title: 'Pack 50 pairs of reusable gloves & sacks',
          assigneeName: 'Ananya R.',
          dueLabel: 'Done · Dec 28',
          isCompleted: true,
        ),
        CleanupTask(
          id: 't_permits',
          campaignId: 'marina_sunrise',
          title: 'Confirm Zone 4 municipal permit',
          assigneeName: 'Karthik M.',
          dueLabel: 'Done · Dec 27',
          isCompleted: true,
        ),
        CleanupTask(
          id: 't_segregation',
          campaignId: 'marina_sunrise',
          title: 'Set up wet/dry waste sorting bins',
          assigneeName: 'Priya S.',
          dueLabel: 'Due Jan 2',
        ),
        CleanupTask(
          id: 't_water',
          campaignId: 'guindy_park',
          title: 'Arrange drinking water refill station',
          assigneeName: 'Rohan V.',
          dueLabel: 'Due Jan 3',
        ),
        CleanupTask(
          id: 't_briefing',
          campaignId: 'guindy_park',
          title: 'Share safety briefing PDF with squad',
          assigneeName: 'Divya K.',
          dueLabel: 'Done · Dec 28',
          isCompleted: true,
        ),
        CleanupTask(
          id: 't_pickup',
          campaignId: 'adyar_riverbank',
          title: 'Coordinate recycling van pickup slot',
          assigneeName: 'Suresh B.',
          dueLabel: 'Due Jan 9',
        ),
        CleanupTask(
          id: 't_signage',
          campaignId: 'adyar_riverbank',
          title: 'Print eco-park directional signage',
          assigneeName: 'Meena T.',
          dueLabel: 'Done · Dec 26',
          isCompleted: true,
        ),
        CleanupTask(
          id: 't_saplings',
          campaignId: 'besant_street',
          title: 'Pick up 25 native shade saplings',
          assigneeName: 'Arjun P.',
          dueLabel: 'Due Jan 10',
        ),
      ];
}
