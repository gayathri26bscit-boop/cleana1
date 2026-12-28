import 'package:cleana/services/feedback_service.dart';
import 'package:cleana/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FeedbackService', () {
    test('seeds feedback, submits new review, calculates avg & persists',
        () async {
      final storage = InMemoryStorageService();
      final service = FeedbackService(storage);
      await service.load();

      final initialCount = service.allFeedback.length;
      expect(initialCount, greaterThan(0));
      expect(service.averageRating, greaterThan(0));

      final created = await service.submitFeedback(
        campaignId: 'adyar_riverbank',
        volunteerName: 'Gayathri Raman',
        rating: 5,
        highlights: const ['Great Team', 'Clean Impact'],
        comment: 'Really enjoyed working with the riverbank squad today!',
        wouldRecommend: true,
      );

      expect(service.allFeedback.length, initialCount + 1);
      expect(created.rating, 5);
      expect(service.allFeedback.first.volunteerName, 'Gayathri Raman');

      final reloaded = FeedbackService(storage);
      await reloaded.load();
      expect(reloaded.allFeedback.length, initialCount + 1);
      expect(reloaded.allFeedback.first.highlights, contains('Great Team'));
    });
  });
}
