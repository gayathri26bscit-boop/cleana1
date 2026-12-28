import 'package:cleana/models/volunteer_profile.dart';
import 'package:cleana/services/storage_service.dart';
import 'package:cleana/services/volunteer_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('VolunteerService', () {
    test('registers volunteer, rejects duplicates, and persists profile',
        () async {
      final storage = InMemoryStorageService();
      final service = VolunteerService(storage);
      await service.load();

      final initialCount = service.totalRegistered;
      expect(initialCount, greaterThan(0));

      final result = await service.register(
        name: 'Gayathri Raman',
        email: 'gayathri@example.com',
        phoneNumber: '+91 98765 43210',
        address: '12 Adyar Main Road, Chennai 600020',
        preferredCampaignId: 'marina_sunrise',
      );
      expect(result.success, isTrue);
      expect(service.totalRegistered, initialCount + 1);
      expect(result.profile?.initials, 'GR');

      final duplicate = await service.register(
        name: 'Another Name',
        email: 'GAYATHRI@example.com',
        phoneNumber: '9876543210',
        address: '14 Besant Nagar, Chennai 600090',
      );
      expect(duplicate.success, isFalse);

      // Reload from shared storage to verify persistence.
      final reloaded = VolunteerService(storage);
      await reloaded.load();
      expect(reloaded.totalRegistered, initialCount + 1);
      final roundTrip =
          VolunteerProfile.fromJson(reloaded.allVolunteers.first.toJson());
      expect(roundTrip.phoneNumber, '+91 98765 43210');
      expect(roundTrip.address, contains('Adyar'));
    });
  });
}
