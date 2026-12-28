import 'package:cleana/services/attendance_service.dart';
import 'package:cleana/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AttendanceService', () {
    test('seeds attendance, toggles Present/Absent, marks all & persists',
        () async {
      final storage = InMemoryStorageService();
      final service = AttendanceService(storage);
      await service.load();

      const ids = ['vol_ananya', 'vol_karthik', 'vol_priya'];
      expect(
        service.countByStatus('marina_sunrise', ids, AttendanceStatus.present),
        2,
      );
      expect(
        service.countByStatus('marina_sunrise', ids, AttendanceStatus.absent),
        1,
      );

      await service.markStatus(
        campaignId: 'marina_sunrise',
        volunteerId: 'vol_priya',
        status: AttendanceStatus.present,
      );
      expect(
        service.countByStatus('marina_sunrise', ids, AttendanceStatus.present),
        3,
      );

      await service.markAll(
        campaignId: 'guindy_park',
        volunteerIds: ids,
        status: AttendanceStatus.absent,
      );
      expect(
        service.countByStatus('guindy_park', ids, AttendanceStatus.absent),
        3,
      );

      final reloaded = AttendanceService(storage);
      await reloaded.load();
      expect(
        reloaded.statusFor('marina_sunrise', 'vol_priya'),
        AttendanceStatus.present,
      );
      expect(
        reloaded.statusFor('guindy_park', 'vol_ananya'),
        AttendanceStatus.absent,
      );
    });
  });
}
