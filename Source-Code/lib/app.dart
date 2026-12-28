import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_screen.dart';
import 'features/navigation/app_shell.dart';
import 'services/auth_service.dart';
import 'services/campaign_service.dart';
import 'services/theme_service.dart';

/// Root widget for Cleana wiring theme mode and auth-gated navigation.
class CleanaApp extends StatelessWidget {
  const CleanaApp({
    super.key,
    required this.authService,
    required this.campaignService,
    required this.themeService,
  });

  final AuthService authService;
  final CampaignService campaignService;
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
                  themeService: themeService,
                )
              : AuthScreen(authService: authService),
        );
      },
    );
  }
}
