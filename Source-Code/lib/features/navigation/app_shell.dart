import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/cleanup_campaign.dart';
import '../../models/volunteer_profile.dart';
import '../../services/auth_service.dart';
import '../../services/campaign_service.dart';
import '../../services/theme_service.dart';
import '../../services/volunteer_service.dart';
import '../campaigns/campaign_details_screen.dart';
import '../campaigns/campaign_list_screen.dart';
import '../campaigns/campaign_registration_screen.dart';
import '../campaigns/campaign_search_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../home/home_screen.dart';
import '../schedule/cleanup_schedule_screen.dart';
import '../tasks/task_assignment_screen.dart';
import '../volunteers/volunteer_dashboard_screen.dart';
import '../volunteers/volunteer_registration_screen.dart';

/// Root bottom-navigation shell shown after authentication.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.authService,
    required this.campaignService,
    required this.volunteerService,
    required this.themeService,
  });

  final AuthService authService;
  final CampaignService campaignService;
  final VolunteerService volunteerService;
  final ThemeService themeService;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  Future<void> _openRegistrationPage() async {
    final created = await Navigator.of(context).push<CleanupCampaign>(
      MaterialPageRoute(
        builder: (_) => CampaignRegistrationScreen(
          campaignService: widget.campaignService,
          hostName: widget.authService.currentUser?.displayName ?? 'You',
        ),
      ),
    );
    if (created == null || !mounted) return;
    setState(() => _selectedIndex = 0);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Registered "${created.title}"')),
      );
  }

  Future<void> _openVolunteerRegistration() async {
    final user = widget.authService.currentUser;
    final profile = await Navigator.of(context).push<VolunteerProfile>(
      MaterialPageRoute(
        builder: (_) => VolunteerRegistrationScreen(
          volunteerService: widget.volunteerService,
          campaigns: widget.campaignService.allCampaigns,
          initialName: user?.displayName ?? '',
          initialEmail: user?.email ?? '',
        ),
      ),
    );
    if (profile == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Welcome aboard, ${profile.name}!'),
        ),
      );
  }

  void _openCampaignSearch() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CampaignSearchScreen(
          campaignService: widget.campaignService,
          onOpenDetails: _openCampaignDetails,
        ),
      ),
    );
  }

  void _openSchedule() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CleanupScheduleScreen(
          campaignService: widget.campaignService,
          onCreateCampaign: _openRegistrationPage,
          onOpenDetails: _openCampaignDetails,
        ),
      ),
    );
  }

  void _openTaskAssignment() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => TaskAssignmentScreen(
          campaignService: widget.campaignService,
          volunteerService: widget.volunteerService,
        ),
      ),
    );
  }

  void _openVolunteerDashboard() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => VolunteerDashboardScreen(
          volunteerService: widget.volunteerService,
          campaignService: widget.campaignService,
        ),
      ),
    );
  }

  void _openCampaignDetails(CleanupCampaign campaign) {
    final user = widget.authService.currentUser;
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CampaignDetailsScreen(
          campaignId: campaign.id,
          campaignService: widget.campaignService,
          volunteerService: widget.volunteerService,
          initialVolunteerName: user?.displayName ?? '',
          initialVolunteerEmail: user?.email ?? '',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.authService.currentUser;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomeScreen(
            campaignService: widget.campaignService,
            user: user,
            onCreateCampaign: _openRegistrationPage,
            onRegisterVolunteer: _openVolunteerRegistration,
            onOpenDetails: _openCampaignDetails,
            onOpenSchedule: _openSchedule,
            onOpenTab: (index) => setState(() => _selectedIndex = index),
          ),
          CampaignListScreen(
            campaignService: widget.campaignService,
            onCreateCampaign: _openRegistrationPage,
            onOpenDetails: _openCampaignDetails,
            onOpenSearch: _openCampaignSearch,
          ),
          DashboardScreen(
            campaignService: widget.campaignService,
            onOpenVolunteers: _openVolunteerDashboard,
            onOpenTaskAssignment: _openTaskAssignment,
          ),
          _ProfileTab(
            authService: widget.authService,
            campaignService: widget.campaignService,
            volunteerService: widget.volunteerService,
            themeService: widget.themeService,
            onRegisterVolunteer: _openVolunteerRegistration,
            onOpenVolunteerDashboard: _openVolunteerDashboard,
            onOpenTaskAssignment: _openTaskAssignment,
            onOpenSchedule: _openSchedule,
            onOpenSearch: _openCampaignSearch,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Host cleanup drive',
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        onPressed: _openRegistrationPage,
        child: const Icon(Icons.add_rounded),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign_rounded),
            label: 'Campaigns',
          ),
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({
    required this.authService,
    required this.campaignService,
    required this.volunteerService,
    required this.themeService,
    required this.onRegisterVolunteer,
    required this.onOpenVolunteerDashboard,
    required this.onOpenTaskAssignment,
    required this.onOpenSchedule,
    required this.onOpenSearch,
  });

  final AuthService authService;
  final CampaignService campaignService;
  final VolunteerService volunteerService;
  final ThemeService themeService;
  final VoidCallback onRegisterVolunteer;
  final VoidCallback onOpenVolunteerDashboard;
  final VoidCallback onOpenTaskAssignment;
  final VoidCallback onOpenSchedule;
  final VoidCallback onOpenSearch;

  @override
  Widget build(BuildContext context) {
    final user = authService.currentUser;
    return ListenableBuilder(
      listenable: volunteerService,
      builder: (context, _) {
        final registered = volunteerService.allVolunteers;
        return Scaffold(
          appBar: AppBar(title: const Text('Profile')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          user?.initials ?? 'CL',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.displayName ?? 'Volunteer',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user?.email ?? '',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.mintTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.volunteer_activism_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'Volunteer Registration',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    registered.isEmpty
                        ? 'Register with name, email, phone & address'
                        : '${registered.length} volunteer profile(s) registered',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onRegisterVolunteer,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.mintTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.groups_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'Volunteer Dashboard',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    'View contacts & assigned tasks (${registered.length})',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenVolunteerDashboard,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.mintTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.assignment_ind_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'Task Assignment',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Assign & reassign cleanup tasks to volunteers',
                    style: TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenTaskAssignment,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.mintTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.calendar_month_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'Cleanup Schedule',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Calendar of upcoming campaign dates',
                    style: TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenSchedule,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.mintTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.search_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'Search Campaigns',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Find drives by name, date & location',
                    style: TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenSearch,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Toggle between light green & dark theme'),
                  value: themeService.isDarkMode,
                  activeThumbColor: AppColors.primary,
                  onChanged: (_) => themeService.toggleLightDark(),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: authService.signOut,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Log Out'),
              ),
            ],
          ),
        );
      },
    );
  }
}
