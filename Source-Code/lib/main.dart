import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/attendance_service.dart';
import 'services/auth_service.dart';
import 'services/campaign_service.dart';
import 'services/complaint_service.dart';
import 'services/feedback_service.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'services/theme_service.dart';
import 'services/volunteer_service.dart';
import 'services/waste_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await SharedPreferencesStorageService.init();
  final authService = AuthService(storage);
  final campaignService = CampaignService(storage);
  final volunteerService = VolunteerService(storage);
  final attendanceService = AttendanceService(storage);
  final notificationService = NotificationService(storage);
  final complaintService = ComplaintService(storage);
  final wasteService = WasteService(storage);
  final feedbackService = FeedbackService(storage);
  final themeService = ThemeService(storage);

  await Future.wait([
    authService.load(),
    campaignService.load(),
    volunteerService.load(),
    attendanceService.load(),
    notificationService.load(),
    complaintService.load(),
    wasteService.load(),
    feedbackService.load(),
    themeService.load(),
  ]);

  runApp(
    CleanaApp(
      authService: authService,
      campaignService: campaignService,
      volunteerService: volunteerService,
      attendanceService: attendanceService,
      notificationService: notificationService,
      complaintService: complaintService,
      wasteService: wasteService,
      feedbackService: feedbackService,
      themeService: themeService,
    ),
  );
}
