import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_screen.dart';
import 'features/navigation/app_shell.dart';
import 'services/attendance_service.dart';
import 'services/auth_service.dart';
import 'services/campaign_service.dart';
import 'services/complaint_service.dart';
import 'services/feedback_service.dart';
import 'services/notification_service.dart';
import 'services/theme_service.dart';
import 'services/volunteer_service.dart';
import 'services/waste_service.dart';

/// Root widget for Cleana wiring theme mode and auth-gated navigation.
class CleanaApp extends StatelessWidget {
  const CleanaApp({
    super.key,
    required this.authService,
    required this.campaignService,
    required this.volunteerService,
    required this.attendanceService,
    required this.notificationService,
    required this.complaintService,
    required this.wasteService,
    required this.feedbackService,
    required this.themeService,
  });

  final AuthService authService;
  final CampaignService campaignService;
  final VolunteerService volunteerService;
  final AttendanceService attendanceService;
  final NotificationService notificationService;
  final ComplaintService complaintService;
  final WasteService wasteService;
  final FeedbackService feedbackService;
  final ThemeService themeService;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([authService, themeService]),
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeService.themeMode,
          home: authService.isAuthenticated
              ? AppShell(
                  authService: authService,
                  campaignService: campaignService,
                  volunteerService: volunteerService,
                  attendanceService: attendanceService,
                  notificationService: notificationService,
                  complaintService: complaintService,
                  wasteService: wasteService,
                  feedbackService: feedbackService,
                  themeService: themeService,
                )
              : AuthScreen(authService: authService),
        );
      },
    );
  }
}
