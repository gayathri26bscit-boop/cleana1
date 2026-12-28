import 'package:cleana/models/complaint_report.dart';
import 'package:cleana/services/complaint_service.dart';
import 'package:cleana/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ComplaintService', () {
    test('seeds reports, submits new complaint, updates status & persists',
        () async {
      final storage = InMemoryStorageService();
      final service = ComplaintService(storage);
      await service.load();

      final initialCount = service.allReports.length;
      expect(initialCount, greaterThan(0));

      final created = await service.submitReport(
        title: 'Broken bin near beach entrance',
        location: 'Marina Beach South Gate',
        category: ComplaintCategory.overflowingBin,
        severity: ComplaintSeverity.high,
        description: 'Garbage spilling onto the sand near the main gate.',
        reporterName: 'Gayathri',
        hasPhotoEvidence: true,
      );
      expect(service.allReports.length, initialCount + 1);
      expect(created.status, ComplaintStatus.submitted);
      expect(created.hasPhotoEvidence, isTrue);

      final openBefore = service.openReportsCount;
      await service.updateStatus(created.id, ComplaintStatus.resolved);
      expect(service.openReportsCount, openBefore - 1);

      final reloaded = ComplaintService(storage);
      await reloaded.load();
      expect(reloaded.allReports.first.status, ComplaintStatus.resolved);
    });
  });
}
