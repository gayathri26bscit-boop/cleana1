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

    test('creates a new campaign with custom location and description',
        () async {
      final created = await service.createCampaign(
        title: 'Kotturpuram Tree Drive',
        category: CampaignCategory.park,
        dateLabel: 'Sun, Jan 25, 2027 · 7:00 AM',
        location: 'Kotturpuram Eco Park Gate 1',
        description: 'Community tree planting and litter sweep along the park.',
        scheduledDate: DateTime(2027, 1, 25),
        maxVolunteers: 20,
        hostName: 'Gayathri',
      );
      expect(service.allCampaigns.first.id, created.id);
      expect(created.location, 'Kotturpuram Eco Park Gate 1');
      expect(created.description, contains('tree planting'));
      expect(created.scheduledDate, DateTime(2027, 1, 25));
      expect(created.isJoined, isTrue);

      final roundTrip = CleanupCampaign.fromJson(created.toJson());
      expect(roundTrip.description, created.description);
      expect(roundTrip.scheduledDate, DateTime(2027, 1, 25));
    });

    test('computes dashboard KPIs, scopes by campaign, and toggles tasks',
        () async {
      expect(service.totalCampaignsCount, 4);
      expect(service.relatedVolunteersCount, 99);
      expect(service.completedTasksCount, 4);
      expect(service.pendingTasksCount, 4);

      final pendingTask =
          service.allTasks.firstWhere((task) => !task.isCompleted);
      await service.toggleTaskCompleted(pendingTask.id);
      expect(service.completedTasksCount, 5);
      expect(service.pendingTasksCount, 3);

      service.setDashboardCampaign('marina_sunrise');
      expect(service.totalCampaignsCount, 1);
      expect(service.relatedVolunteersCount, 42);

      final added = await service.addTask(
        campaignId: 'marina_sunrise',
        title: 'Bring extra gloves',
        assigneeName: 'Team A',
        dueLabel: 'Due Jan 2',
      );
      expect(service.dashboardTasks.any((t) => t.id == added.id), isTrue);
      expect(service.pendingTasksCount, greaterThan(0));

      await service.reassignTask(
        taskId: added.id,
        newAssigneeName: 'Priya Subramanian',
      );
      final reassigned =
          service.allTasks.firstWhere((task) => task.id == added.id);
      expect(reassigned.assigneeName, 'Priya Subramanian');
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
