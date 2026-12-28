import 'package:cleana/app.dart';
import 'package:cleana/features/dashboard/dashboard_screen.dart';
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

Future<
    ({
      AuthService auth,
      CampaignService campaigns,
      VolunteerService volunteers,
      AttendanceService attendance,
      NotificationService notifications,
      ComplaintService complaints,
      WasteService waste,
      FeedbackService feedback,
      ThemeService theme,
    })> _buildServices({bool preSignIn = false}) async {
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
  return (
    auth: auth,
    campaigns: campaigns,
    volunteers: volunteers,
    attendance: attendance,
    notifications: notifications,
    complaints: complaints,
    waste: waste,
    feedback: feedback,
    theme: theme,
  );
}

void main() {
  testWidgets('Auth screen toggles between Log In and Sign Up forms',
      (WidgetTester tester) async {
    final s = await _buildServices();
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );

    expect(find.textContaining('Welcome back'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Log In'), findsOneWidget);

    await tester.tap(find.text('Sign Up').first);
    await tester.pumpAndSettle();

    expect(find.text('Create your account to lead cleanups.'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
  });

  testWidgets('Home screen renders impact hero and campaigns when signed in',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Community Impact'), findsOneWidget);
    expect(find.text('1,420 kg'), findsOneWidget);
    expect(find.text('Marina Beach Sunrise Drive'), findsOneWidget);
    expect(find.text('Join Drive'), findsOneWidget);
  });

  testWidgets('Dashboard tab displays all 4 KPI cards and toggles tasks',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Total Campaigns'), findsOneWidget);
    expect(find.text('Related Volunteers'), findsOneWidget);
    expect(find.text('Completed Tasks'), findsOneWidget);
    expect(find.text('Pending Tasks'), findsOneWidget);
    expect(find.text('Task Completion'), findsOneWidget);
    expect(find.text('99'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Volunteers by Campaign'),
      200,
      scrollable: find.descendant(
        of: find.byType(DashboardScreen),
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(find.text('Volunteers by Campaign'), findsOneWidget);
  });

  testWidgets('FAB opens campaign registration page with all required fields',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Register Campaign'), findsWidgets);
    expect(find.text('Campaign Name'), findsOneWidget);
    expect(find.text('Date'), findsOneWidget);
    expect(find.text('Time'), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);
  });

  testWidgets('Volunteer registration page displays name, email, phone & address',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    final squadsBtn = find.text('Squads');
    await tester.ensureVisible(squadsBtn);
    await tester.pumpAndSettle();
    await tester.tap(squadsBtn);
    await tester.pumpAndSettle();

    expect(find.text('Join as a Volunteer'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Address'), findsOneWidget);
  });

  testWidgets(
      'Campaigns tab lists banner images, descriptions & participate toggle',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Campaigns'));
    await tester.pumpAndSettle();

    expect(find.text('Cleanup Campaigns'), findsOneWidget);
    expect(find.textContaining('Morning shoreline cleanup'), findsWidgets);
    expect(find.text('Participate'), findsWidgets);

    final firstParticipate = find.text('Participate').first;
    await tester.ensureVisible(firstParticipate);
    await tester.pumpAndSettle();
    await tester.tap(firstParticipate);
    await tester.pumpAndSettle();

    expect(find.text('43 / 50 participating'), findsOneWidget);
  });

  testWidgets('Tapping a campaign card opens campaign details page',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Campaigns'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Marina Beach Sunrise Drive').first);
    await tester.pumpAndSettle();

    expect(find.text('Campaign Details'), findsOneWidget);
    expect(find.text('Event Information'), findsOneWidget);
    expect(find.text('Date & Location'), findsOneWidget);
    expect(find.text('Volunteer Details'), findsOneWidget);
    expect(find.text('Coastal Green Squad'), findsWidgets);
  });

  testWidgets(
      'Volunteer dashboard shows names, contact details & assigned tasks',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Volunteer Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Volunteer Dashboard'), findsOneWidget);
    expect(find.text('Ananya Raman'), findsOneWidget);
    expect(find.text('ananya.r@cleana.org'), findsOneWidget);
    expect(find.text('+91 98401 11223'), findsOneWidget);
    expect(find.textContaining('Pack 50 pairs'), findsOneWidget);
  });

  testWidgets('Task assignment page lets admins assign cleanup activities',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assign'));
    await tester.pumpAndSettle();

    expect(find.text('Coordinator Console'), findsOneWidget);
    expect(find.text('Assign New Activity'), findsOneWidget);
    expect(find.text('Select Campaign'), findsOneWidget);
    expect(find.text('Assign to Volunteer'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).first,
      'Bring extra compost bags',
    );
    final assignBtn = find.widgetWithText(FilledButton, 'Assign Task');
    await tester.ensureVisible(assignBtn);
    await tester.pumpAndSettle();
    await tester.tap(assignBtn);
    await tester.pumpAndSettle();

    expect(s.campaigns.allTasks.first.title, 'Bring extra compost bags');
  });

  testWidgets('Cleanup schedule calendar displays and filters upcoming dates',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Cleanup Schedule'));
    await tester.pumpAndSettle();

    expect(find.text('January 2027'), findsOneWidget);
    expect(find.text('Cleanup drive scheduled'), findsOneWidget);

    await tester.tap(find.text('3').first);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Marina Beach Sunrise Drive'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Drives on Jan 3, 2027'), findsOneWidget);
    expect(find.text('Marina Beach Sunrise Drive'), findsOneWidget);
  });

  testWidgets('Search page filters campaigns by name, date, and location',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Campaigns'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Search Campaigns'));
    await tester.pumpAndSettle();

    expect(find.text('Campaign Name'), findsOneWidget);
    expect(find.text('Date'), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);
    expect(find.text('4 campaigns found'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField).first,
      'Guindy',
    );
    await tester.pumpAndSettle();

    expect(find.text('1 campaign found'), findsOneWidget);
    expect(find.text('Guindy Park Plastic Sweep'), findsOneWidget);
  });

  testWidgets('Notifications UI displays announcements and marks all read',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Notifications').first);
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsWidgets);
    expect(
      find.text('New Campaign: Marina Beach Sunrise Drive'),
      findsOneWidget,
    );
    expect(find.text('Mark all read'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(find.text('All caught up'), findsOneWidget);
    expect(s.notifications.unreadCount, 0);
  });

  testWidgets('Complaint registration page lets residents report unclean spots',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    final reportBtn = find.text('Report');
    await tester.ensureVisible(reportBtn);
    await tester.pumpAndSettle();
    await tester.tap(reportBtn);
    await tester.pumpAndSettle();

    expect(find.text('Report Unclean Place'), findsOneWidget);
    expect(find.text('Issue Title'), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);
    expect(find.text('Severity Level'), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);
  });

  testWidgets('Waste tracking dashboard displays totals and campaign progress',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Waste Tracking'));
    await tester.pumpAndSettle();

    expect(find.text('Waste Tracking'), findsOneWidget);
    expect(find.text('Total Collected Waste'), findsOneWidget);
    expect(find.text('Waste Breakdown by Type'), findsOneWidget);
    expect(find.text('1220 kg'), findsOneWidget);
  });

  testWidgets('Before & after gallery displays comparison cards and labels',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Waste Tracking'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Before & After Gallery'));
    await tester.pumpAndSettle();

    expect(find.text('Before & After Gallery'), findsOneWidget);
    expect(find.text('BEFORE'), findsWidgets);
    expect(find.text('AFTER'), findsWidgets);
    expect(find.text('Marina Beach South Stretch'), findsOneWidget);
    expect(find.text('4 Completed Drives'), findsOneWidget);
  });

  testWidgets('Volunteer attendance page tracks Present and Absent status',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Volunteer Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Volunteer Attendance'));
    await tester.pumpAndSettle();

    expect(find.text('Volunteer Attendance'), findsOneWidget);
    expect(find.text('Present'), findsWidgets);
    expect(find.text('Absent'), findsWidgets);
    expect(find.text('All Present'), findsOneWidget);
  });

  testWidgets('Cleanup checklist shows completed and pending task indicators',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cleanup Checklist'));
    await tester.pumpAndSettle();

    expect(find.text('Cleanup Checklist'), findsOneWidget);
    expect(find.text('Checklist Progress'), findsOneWidget);
    expect(find.text('Completed: 4'), findsOneWidget);
    expect(find.text('Pending: 4'), findsOneWidget);
    expect(find.text('50% Done'), findsOneWidget);
  });

  testWidgets('Feedback form displays rating stars, highlights & submits',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -260));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Campaign Feedback'));
    await tester.pumpAndSettle();

    expect(find.text('Select Campaign'), findsOneWidget);
    expect(find.text('Overall Rating'), findsOneWidget);
    expect(find.text('What went well?'), findsOneWidget);
    expect(find.text('Experience Comments'), findsOneWidget);
    expect(find.text('4.5 / 5.0 Average Rating'), findsOneWidget);
  });

  testWidgets(
      'Community announcements page displays upcoming events and info',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Community Announcements'));
    await tester.pumpAndSettle();

    expect(find.text('Pinned Notice'), findsOneWidget);
    expect(find.text('Weekend Cleanup Advisory'), findsOneWidget);
    expect(find.text('Upcoming Events'), findsOneWidget);
  });

  testWidgets('Campaign progress page displays bars and completion percentages',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Campaigns'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Campaign Progress'));
    await tester.pumpAndSettle();

    expect(find.text('Overall Progress'), findsOneWidget);
    expect(find.text('Volunteers'), findsWidgets);
    expect(find.text('Tasks'), findsWidgets);
    expect(find.text('Waste Collected'), findsWidgets);
    expect(find.textContaining('%'), findsWidgets);
  });

  testWidgets('Recycling awareness page displays segregation bins & guide',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Waste Tracking'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Recycling Guide'));
    await tester.pumpAndSettle();

    expect(find.text('Recycling Awareness'), findsOneWidget);
    expect(find.text('Sort Right for a Cleaner City'), findsOneWidget);
    expect(find.text('Waste Segregation Bins'), findsOneWidget);
    expect(find.text('Wet / Organic Waste'), findsOneWidget);
  });

  testWidgets(
      'Admin dashboard manages campaigns, volunteers, complaints & reports',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Admin Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Administrator Control Center'), findsOneWidget);
    expect(find.text('Campaigns'), findsWidgets);
    expect(find.text('Volunteers'), findsWidgets);
    expect(find.text('Complaints'), findsWidgets);
    expect(find.text('Reports'), findsWidgets);

    final reportsTab = find.text('Reports').last;
    await tester.scrollUntilVisible(
      reportsTab,
      200,
      scrollable: find.descendant(
        of: find.byType(ListView).last,
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.ensureVisible(reportsTab);
    await tester.pumpAndSettle();
    await tester.tap(reportsTab);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Operational Reports'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Operational Reports'), findsOneWidget);
  });

  testWidgets(
      'Campaign report page displays activities, volunteers, complaints & logs',
      (WidgetTester tester) async {
    final s = await _buildServices(preSignIn: true);
    await tester.pumpWidget(
      CleanaApp(
        authService: s.auth,
        campaignService: s.campaigns,
        volunteerService: s.volunteers,
        attendanceService: s.attendance,
        notificationService: s.notifications,
        complaintService: s.complaints,
        wasteService: s.waste,
        feedbackService: s.feedback,
        themeService: s.theme,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Campaign Report'));
    await tester.pumpAndSettle();

    expect(find.text('EXECUTIVE SUMMARY'), findsOneWidget);
    expect(find.text('Completed Activities'), findsOneWidget);
    expect(find.text('All Cleanup Campaigns'), findsOneWidget);
  });
}
