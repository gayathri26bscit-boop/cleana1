import 'package:cleana/models/cleanup_campaign.dart';
import 'package:cleana/services/auth_service.dart';
import 'package:cleana/services/campaign_service.dart';
import 'package:cleana/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CampaignService', () {
    late InMemoryStorageService storage;
    late CampaignService service;

    setUp(() async {
      storage = InMemoryStorageService();
      service = CampaignService(storage);
      await service.load();
    });

    test('seeds initial campaigns on first launch', () {
      expect(service.allCampaigns, isNotEmpty);
      expect(service.featuredCampaign, isNotNull);
    });

    test('filters campaigns by category and search query', () {
      service.setCategory(CampaignCategory.beach);
      expect(
        service.filteredCampaigns
            .every((c) => c.category == CampaignCategory.beach),
        isTrue,
      );

      service.setCategory(null);
      service.setSearchQuery('Guindy');
      expect(service.filteredCampaigns.length, 1);
      expect(service.filteredCampaigns.first.title, contains('Guindy'));
    });

    test('toggles join count and bookmark state', () async {
      final target = service.allCampaigns.first;
      final originalCount = target.joinedCount;

      await service.toggleJoin(target.id);
      final updated = service.allCampaigns.firstWhere((c) => c.id == target.id);
      expect(updated.isJoined, isTrue);
      expect(updated.joinedCount, originalCount + 1);

      final originalSaved = updated.isBookmarked;
      await service.toggleBookmark(target.id);
      final bookmarked =
          service.allCampaigns.firstWhere((c) => c.id == target.id);
      expect(bookmarked.isBookmarked, !originalSaved);
    });

    test('creates a new campaign at the top of the feed', () async {
      final created = await service.createCampaign(
        title: 'Kotturpuram Tree Drive',
        category: CampaignCategory.park,
        dateLabel: 'Sun, Jan 25 · 7:00 AM',
        maxVolunteers: 20,
        hostName: 'Gayathri',
      );
      expect(service.allCampaigns.first.id, created.id);
      expect(created.isJoined, isTrue);
    });
  });

  group('AuthService', () {
    test('supports sign up, duplicate rejection, sign out, and sign in',
        () async {
      final auth = AuthService(InMemoryStorageService());
      await auth.load();
      expect(auth.isAuthenticated, isFalse);

      final signUpOk = await auth.signUp(
        username: 'gayathri_green',
        email: 'gayathri@example.com',
        password: 'Password1!',
      );
      expect(signUpOk.success, isTrue);
      expect(auth.isAuthenticated, isTrue);
      expect(auth.currentUser?.initials, 'GG');

      final duplicate = await auth.signUp(
        username: 'other_user',
        email: 'gayathri@example.com',
        password: 'Password1!',
      );
      expect(duplicate.success, isFalse);

      await auth.signOut();
      expect(auth.isAuthenticated, isFalse);

      final badLogin = await auth.signIn(
        email: 'gayathri@example.com',
        password: 'wrongPassword',
      );
      expect(badLogin.success, isFalse);

      final goodLogin = await auth.signIn(
        email: 'gayathri@example.com',
        password: 'Password1!',
      );
      expect(goodLogin.success, isTrue);
      expect(auth.currentUser?.username, 'gayathri_green');
    });
  });
}
