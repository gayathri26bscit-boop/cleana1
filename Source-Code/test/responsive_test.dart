import 'package:cleana/app.dart';
import 'package:cleana/core/utils/responsive.dart';
import 'package:cleana/services/attendance_service.dart';
import 'package:cleana/services/auth_service.dart';
import 'package:cleana/services/campaign_service.dart';
import 'package:cleana/services/complaint_service.dart';
import 'package:cleana/services/feedback_service.dart';
import 'package:cleana/services/notification_service.dart';
import 'package:cleana/services/storage_service.dart';
import 'package:cleana/services/theme_service.dart';
import 'package:cleana/services/volunteer_service.dart';
import 'package:cleana/services/waste_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<CleanaApp> _buildApp({bool preSignIn = true}) async {
  final storage = InMemoryStorageService();
  final auth = AuthService(storage);
  final campaigns = CampaignService(storage);
  final volunteers = VolunteerService(storage);
  final attendance = AttendanceService(storage);
  final notifications = NotificationService(storage);
  final complaints = ComplaintService(storage);
  final waste = WasteService(storage);
  final feedback = FeedbackService(storage);
  final theme = ThemeService(storage);
  await Future.wait([
    auth.load(),
    campaigns.load(),
    volunteers.load(),
    attendance.load(),
    notifications.load(),
    complaints.load(),
    waste.load(),
    feedback.load(),
    theme.load(),
  ]);
  if (preSignIn) {
    await auth.signUp(
      username: 'gayathri_green',
      email: 'gayathri@example.com',
      password: 'Password1!',
    );
  }
  return CleanaApp(
    authService: auth,
    campaignService: campaigns,
    volunteerService: volunteers,
    attendanceService: attendance,
    notificationService: notifications,
    complaintService: complaints,
    wasteService: waste,
    feedbackService: feedback,
    themeService: theme,
  );
}

void main() {
  test('ResponsiveBreakpoints classifies smartphone, tablet, and laptop', () {
    expect(ResponsiveBreakpoints.fromWidth(390), DeviceSize.mobile);
    expect(ResponsiveBreakpoints.fromWidth(599), DeviceSize.mobile);
    expect(ResponsiveBreakpoints.fromWidth(600), DeviceSize.tablet);
    expect(ResponsiveBreakpoints.fromWidth(1023), DeviceSize.tablet);
    expect(ResponsiveBreakpoints.fromWidth(1024), DeviceSize.desktop);
    expect(ResponsiveBreakpoints.fromWidth(1440), DeviceSize.desktop);
  });

  testWidgets('Smartphone viewport (390x844) uses bottom NavigationBar',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(await _buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Host Drive'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tablet viewport (768x1024) uses compact NavigationRail',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(await _buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isFalse);
    expect(tester.takeException(), isNull);

    // Verify all primary tabs render cleanly without overflow
    for (final tab in ['Campaigns', 'Dashboard', 'Profile']) {
      await tester.tap(find.text(tab).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Laptop viewport (1440x900) uses extended sidebar NavigationRail',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(await _buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isTrue);
    expect(find.text('Host Drive'), findsOneWidget);
    expect(tester.takeException(), isNull);

    for (final tab in ['Campaigns', 'Dashboard', 'Profile']) {
      await tester.tap(find.text(tab).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Auth screen switches to split-screen hero on tablet & laptop',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(await _buildApp(preSignIn: false));
    await tester.pumpAndSettle();

    expect(
      find.text('Welcome back to a greener neighborhood.'),
      findsOneWidget,
    );
    expect(
      find.text('Volunteer rosters & live attendance'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Laptop sidebar connects Home, Campaigns, Dashboard, Volunteers, Notifications, Reports, Profile and Log Out',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(await _buildApp());
    await tester.pumpAndSettle();

    for (final label in [
      'Home',
      'Campaigns',
      'Dashboard',
      'Volunteers',
      'Notifications',
      'Reports',
      'Profile',
    ]) {
      expect(find.text(label), findsWidgets);
    }

    await tester.tap(find.text('Volunteers').first);
    await tester.pumpAndSettle();
    expect(find.text('Volunteer Dashboard'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Notifications').first);
    await tester.pumpAndSettle();
    expect(find.text('Mark all read'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Reports').first);
    await tester.pumpAndSettle();
    expect(find.text('EXECUTIVE SUMMARY'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Profile').first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Log Out'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();

    expect(
      find.text('Welcome back to a greener neighborhood.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
