import 'package:cleana/models/waste_entry.dart';
import 'package:cleana/services/storage_service.dart';
import 'package:cleana/services/waste_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WasteService', () {
    test('seeds waste entries, aggregates totals, logs new waste & persists',
        () async {
      final storage = InMemoryStorageService();
      final service = WasteService(storage);
      await service.load();

      expect(service.allEntries, isNotEmpty);
      final initialTotal = service.totalCollectedKg;
      expect(initialTotal, greaterThan(0));

      final beforeMarina = service.collectedForCampaign('marina_sunrise');
      await service.logWaste(
        campaignId: 'marina_sunrise',
        type: WasteType.plastic,
        weightKg: 30,
        notes: 'Extra beach collection bags.',
      );

      expect(service.totalCollectedKg, initialTotal + 30);
      expect(
        service.collectedForCampaign('marina_sunrise'),
        beforeMarina + 30,
      );

      final reloaded = WasteService(storage);
      await reloaded.load();
      expect(reloaded.totalCollectedKg, initialTotal + 30);
      expect(reloaded.totalsByType[WasteType.plastic], greaterThan(0));
    });
  });
}
