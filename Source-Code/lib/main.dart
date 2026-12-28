import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/auth_service.dart';
import 'services/campaign_service.dart';
import 'services/complaint_service.dart';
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
  final notificationService = NotificationService(storage);
  final complaintService = ComplaintService(storage);
  final wasteService = WasteService(storage);
  final themeService = ThemeService(storage);

  await Future.wait([
    authService.load(),
    campaignService.load(),
    volunteerService.load(),
    notificationService.load(),
    complaintService.load(),
    wasteService.load(),
    themeService.load(),
  ]);

  runApp(
    CleanaApp(
      authService: authService,
      campaignService: campaignService,
      volunteerService: volunteerService,
      notificationService: notificationService,
      complaintService: complaintService,
      wasteService: wasteService,
      themeService: themeService,
    ),
  );
}
