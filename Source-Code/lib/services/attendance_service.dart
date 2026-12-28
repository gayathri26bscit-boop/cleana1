import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import 'storage_service.dart';

/// Attendance status recorded for a volunteer during a cleanup campaign.
enum AttendanceStatus {
  unmarked('Unmarked'),
  present('Present'),
  absent('Absent');

  const AttendanceStatus(this.label);

  final String label;

  static AttendanceStatus fromName(String? value) {
    for (final status in AttendanceStatus.values) {
      if (status.name == value || status.label == value) return status;
    }
    return AttendanceStatus.unmarked;
  }
}

/// Manages per-campaign volunteer attendance records (Present / Absent / Unmarked).
class AttendanceService extends ChangeNotifier {
  AttendanceService(this._storage);

  final StorageService _storage;

  // Map<campaignId, Map<volunteerId, AttendanceStatus>>
  final Map<String, Map<String, AttendanceStatus>> _records = {};

  AttendanceStatus statusFor(String campaignId, String volunteerId) {
    return _records[campaignId]?[volunteerId] ?? AttendanceStatus.unmarked;
  }

  int countByStatus(
    String campaignId,
    Iterable<String> volunteerIds,
    AttendanceStatus status,
  ) {
    var count = 0;
    for (final id in volunteerIds) {
      if (statusFor(campaignId, id) == status) count++;
    }
    return count;
  }

  Future<void> load() async {
    final raw = _storage.getString(AppConstants.attendanceStorageKey);
    _records.clear();
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        for (final campaignEntry in decoded.entries) {
          final inner = campaignEntry.value;
          if (inner is Map<String, dynamic>) {
            _records[campaignEntry.key] = {
              for (final volEntry in inner.entries)
                volEntry.key:
                    AttendanceStatus.fromName(volEntry.value as String?),
            };
          }
        }
      } catch (_) {
        _records.clear();
      }
    }

    if (_records.isEmpty) {
      _records['marina_sunrise'] = {
        'vol_ananya': AttendanceStatus.present,
        'vol_karthik': AttendanceStatus.present,
        'vol_priya': AttendanceStatus.absent,
      };
      await _persist();
    }
    notifyListeners();
  }

  Future<void> markStatus({
    required String campaignId,
    required String volunteerId,
    required AttendanceStatus status,
  }) async {
    final map = _records.putIfAbsent(campaignId, () => {});
    if (map[volunteerId] == status) return;
    map[volunteerId] = status;
    await _persist();
    notifyListeners();
  }

  Future<void> markAll({
    required String campaignId,
    required Iterable<String> volunteerIds,
    required AttendanceStatus status,
  }) async {
    final map = _records.putIfAbsent(campaignId, () => {});
    for (final id in volunteerIds) {
      map[id] = status;
    }
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() {
    final serialized = {
      for (final entry in _records.entries)
        entry.key: {
          for (final inner in entry.value.entries) inner.key: inner.value.name,
        },
    };
    return _storage.setString(
      AppConstants.attendanceStorageKey,
      jsonEncode(serialized),
    );
  }
}
