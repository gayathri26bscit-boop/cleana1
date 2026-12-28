import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../models/waste_entry.dart';
import 'storage_service.dart';

/// Tracks collected waste quantities by type and per-campaign progress.
class WasteService extends ChangeNotifier {
  WasteService(this._storage);

  final StorageService _storage;
  final List<WasteEntry> _entries = [];

  List<WasteEntry> get allEntries => List.unmodifiable(_entries);

  double get totalCollectedKg =>
      _entries.fold<double>(0, (sum, entry) => sum + entry.weightKg);

  double get monthlyGoalProgress =>
      (totalCollectedKg / AppConstants.monthlyWasteGoalKg).clamp(0, 1);

  double get averagePerEntryKg =>
      _entries.isEmpty ? 0 : totalCollectedKg / _entries.length;

  Map<WasteType, double> get totalsByType {
    final map = <WasteType, double>{
      for (final type in WasteType.values) type: 0,
    };
    for (final entry in _entries) {
      map[entry.type] = (map[entry.type] ?? 0) + entry.weightKg;
    }
    return map;
  }

  double collectedForCampaign(String campaignId) {
    return _entries
        .where((e) => e.campaignId == campaignId)
        .fold<double>(0, (sum, e) => sum + e.weightKg);
  }

  /// Target kg for a campaign based on a clean default allocation.
  double targetForCampaign(String campaignId) => switch (campaignId) {
        'marina_sunrise' => 500,
        'guindy_park' => 350,
        'adyar_riverbank' => 400,
        'besant_street' => 250,
        _ => 200,
      };

  Future<void> load() async {
    final raw = _storage.getString(AppConstants.wasteLogsStorageKey);
    _entries.clear();
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        for (final entry in decoded) {
          if (entry is Map<String, dynamic>) {
            _entries.add(WasteEntry.fromJson(entry));
          }
        }
      } catch (_) {
        _entries.clear();
      }
    }

    if (_entries.isEmpty) {
      _entries.addAll(_seedEntries());
      await _persist();
    }
    notifyListeners();
  }

  Future<WasteEntry> logWaste({
    required String campaignId,
    required WasteType type,
    required double weightKg,
    String notes = '',
  }) async {
    final entry = WasteEntry(
      id: 'wst_${DateTime.now().microsecondsSinceEpoch}',
      campaignId: campaignId,
      type: type,
      weightKg: weightKg.clamp(0.5, 5000),
      recordedAt: DateTime.now(),
      notes: notes.trim(),
    );
    _entries.insert(0, entry);
    await _persist();
    notifyListeners();
    return entry;
  }

  Future<void> _persist() {
    final encoded = jsonEncode(_entries.map((e) => e.toJson()).toList());
    return _storage.setString(AppConstants.wasteLogsStorageKey, encoded);
  }

  static List<WasteEntry> _seedEntries() => [
        WasteEntry(
          id: 'w_marina_plastic',
          campaignId: 'marina_sunrise',
          type: WasteType.plastic,
          weightKg: 265,
          recordedAt: DateTime(2026, 12, 27),
          notes: 'Single-use bottles and discarded fishing nets.',
        ),
        WasteEntry(
          id: 'w_marina_mixed',
          campaignId: 'marina_sunrise',
          type: WasteType.mixed,
          weightKg: 155,
          recordedAt: DateTime(2026, 12, 26),
          notes: 'Shoreline debris bagged at Zone 4.',
        ),
        WasteEntry(
          id: 'w_guindy_plastic',
          campaignId: 'guindy_park',
          type: WasteType.plastic,
          weightKg: 190,
          recordedAt: DateTime(2026, 12, 25),
          notes: 'Trail-side wrappers and beverage containers.',
        ),
        WasteEntry(
          id: 'w_guindy_organic',
          campaignId: 'guindy_park',
          type: WasteType.organic,
          weightKg: 110,
          recordedAt: DateTime(2026, 12, 24),
          notes: 'Compostable leaf and garden trimmings.',
        ),
        WasteEntry(
          id: 'w_adyar_paper',
          campaignId: 'adyar_riverbank',
          type: WasteType.paper,
          weightKg: 175,
          recordedAt: DateTime(2026, 12, 23),
          notes: 'Cardboard and packaging diverted to recycling.',
        ),
        WasteEntry(
          id: 'w_adyar_metal',
          campaignId: 'adyar_riverbank',
          type: WasteType.metal,
          weightKg: 145,
          recordedAt: DateTime(2026, 12, 22),
          notes: 'Aluminum cans and scrap metal pieces.',
        ),
        WasteEntry(
          id: 'w_besant_organic',
          campaignId: 'besant_street',
          type: WasteType.organic,
          weightKg: 180,
          recordedAt: DateTime(2026, 12, 21),
          notes: 'Cleared tree-pit waste along 2nd Avenue.',
        ),
      ];
}
