import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../models/complaint_report.dart';
import 'storage_service.dart';

/// Manages persisted complaints reporting unclean public places.
class ComplaintService extends ChangeNotifier {
  ComplaintService(this._storage);

  final StorageService _storage;
  final List<ComplaintReport> _reports = [];

  List<ComplaintReport> get allReports => List.unmodifiable(_reports);

  int get openReportsCount =>
      _reports.where((r) => r.status != ComplaintStatus.resolved).length;

  Future<void> load() async {
    final raw = _storage.getString(AppConstants.complaintsStorageKey);
    _reports.clear();
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        for (final entry in decoded) {
          if (entry is Map<String, dynamic>) {
            _reports.add(ComplaintReport.fromJson(entry));
          }
        }
      } catch (_) {
        _reports.clear();
      }
    }

    if (_reports.isEmpty) {
      _reports.addAll(_seedReports());
      await _persist();
    }
    notifyListeners();
  }

  Future<ComplaintReport> submitReport({
    required String title,
    required String location,
    required ComplaintCategory category,
    required ComplaintSeverity severity,
    required String description,
    required String reporterName,
    bool hasPhotoEvidence = false,
  }) async {
    final report = ComplaintReport(
      id: 'cmp_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      location: location.trim(),
      category: category,
      severity: severity,
      description: description.trim(),
      reporterName:
          reporterName.trim().isEmpty ? 'Resident' : reporterName.trim(),
      createdAt: DateTime.now(),
      hasPhotoEvidence: hasPhotoEvidence,
    );

    _reports.insert(0, report);
    await _persist();
    notifyListeners();
    return report;
  }

  Future<void> updateStatus(String id, ComplaintStatus status) async {
    final index = _reports.indexWhere((r) => r.id == id);
    if (index == -1 || _reports[index].status == status) return;
    _reports[index] = _reports[index].copyWith(status: status);
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() {
    final encoded = jsonEncode(_reports.map((r) => r.toJson()).toList());
    return _storage.setString(AppConstants.complaintsStorageKey, encoded);
  }

  static List<ComplaintReport> _seedReports() => [
        ComplaintReport(
          id: 'cmp_bus_stop',
          title: 'Overflowing bin near Adyar bus stand',
          location: 'Adyar Signal, LB Road',
          category: ComplaintCategory.overflowingBin,
          severity: ComplaintSeverity.high,
          description:
              'Public garbage bin has been overflowing onto the footpath since yesterday morning.',
          reporterName: 'Ananya Raman',
          status: ComplaintStatus.inReview,
          createdAt: DateTime(2026, 12, 27),
          hasPhotoEvidence: true,
        ),
        ComplaintReport(
          id: 'cmp_corner_dump',
          title: 'Uncollected garden & plastic waste',
          location: 'Besant Nagar 4th Main Rd',
          category: ComplaintCategory.plasticLitter,
          severity: ComplaintSeverity.medium,
          description:
              'Mixed plastic bags piled beside the park boundary wall blocking the walkway.',
          reporterName: 'Karthik Menon',
          status: ComplaintStatus.submitted,
          createdAt: DateTime(2026, 12, 28),
        ),
      ];
}
