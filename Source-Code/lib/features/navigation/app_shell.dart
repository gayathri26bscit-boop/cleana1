import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/campaign_service.dart';
import '../../services/theme_service.dart';
import '../home/home_screen.dart';
import '../home/widgets/campaign_list_tile.dart';
import '../home/widgets/create_campaign_sheet.dart';

/// Root bottom-navigation shell shown after authentication.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.authService,
    required this.campaignService,
    required this.themeService,
  });

  final AuthService authService;
  final CampaignService campaignService;
  final ThemeService themeService;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _openCreateSheet() {
    CreateCampaignSheet.show(
      context,
      onCreate: ({
        required title,
        required category,
        required dateLabel,
        required maxVolunteers,
      }) async {
        final created = await widget.campaignService.createCampaign(
          title: title,
          category: category,
          dateLabel: dateLabel,
          maxVolunteers: maxVolunteers,
          hostName: widget.authService.currentUser?.displayName ?? 'You',
        );
        if (!mounted) return;
        setState(() => _selectedIndex = 0);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Published "${created.title}"')),
          );
      },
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
            onCreateCampaign: _openCreateSheet,
            onOpenTab: (index) => setState(() => _selectedIndex = index),
          ),
          _ExploreTab(campaignService: widget.campaignService),
          _ImpactTab(campaignService: widget.campaignService),
          _ProfileTab(
            authService: widget.authService,
            campaignService: widget.campaignService,
            themeService: widget.themeService,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Host cleanup drive',
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        onPressed: _openCreateSheet,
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
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Impact',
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

class _ExploreTab extends StatelessWidget {
  const _ExploreTab({required this.campaignService});

  final CampaignService campaignService;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: campaignService,
      builder: (context, _) {
        final campaigns = campaignService.allCampaigns;
        return Scaffold(
          appBar: AppBar(title: const Text('Explore Campaigns')),
          body: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            itemCount: campaigns.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = campaigns[index];
              return CampaignListTile(
                campaign: item,
                onToggleJoin: () => campaignService.toggleJoin(item.id),
              );
            },
          ),
        );
      },
    );
  }
}

class _ImpactTab extends StatelessWidget {
  const _ImpactTab({required this.campaignService});

  final CampaignService campaignService;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: campaignService,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Community Impact')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Participation',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _ImpactMetric(
                              value: '${campaignService.joinedCampaignsCount}',
                              label: 'Drives Joined',
                            ),
                          ),
                          Expanded(
                            child: _ImpactMetric(
                              value:
                                  '${campaignService.bookmarkedCampaignsCount}',
                              label: 'Saved',
                            ),
                          ),
                          Expanded(
                            child: _ImpactMetric(
                              value: '${campaignService.totalVolunteers}',
                              label: 'Volunteers',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ImpactMetric extends StatelessWidget {
  const _ImpactMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({
    required this.authService,
    required this.campaignService,
    required this.themeService,
  });

  final AuthService authService;
  final CampaignService campaignService;
  final ThemeService themeService;

  @override
  Widget build(BuildContext context) {
    final user = authService.currentUser;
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
  }
}
