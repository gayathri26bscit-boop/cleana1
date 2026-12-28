import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/app_notification.dart';
import '../../models/cleanup_campaign.dart';
import '../../models/volunteer_profile.dart';
import '../../services/attendance_service.dart';
import '../../services/auth_service.dart';
import '../../services/campaign_service.dart';
import '../../services/complaint_service.dart';
import '../../services/feedback_service.dart';
import '../../services/notification_service.dart';
import '../../services/theme_service.dart';
import '../../services/volunteer_service.dart';
import '../../services/waste_service.dart';
import '../../shared/widgets/cleana_logo.dart';
import '../admin/admin_dashboard_screen.dart';
import '../announcements/community_announcements_screen.dart';
import '../campaigns/campaign_details_screen.dart';
import '../campaigns/campaign_list_screen.dart';
import '../campaigns/campaign_progress_screen.dart';
import '../campaigns/campaign_registration_screen.dart';
import '../campaigns/campaign_search_screen.dart';
import '../complaints/complaint_registration_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../feedback/volunteer_feedback_screen.dart';
import '../gallery/before_after_gallery_screen.dart';
import '../home/home_screen.dart';
import '../notifications/notifications_screen.dart';
import '../recycling/recycling_awareness_screen.dart';
import '../reports/campaign_report_screen.dart';
import '../schedule/cleanup_schedule_screen.dart';
import '../tasks/cleanup_checklist_screen.dart';
import '../tasks/task_assignment_screen.dart';
import '../volunteers/volunteer_attendance_screen.dart';
import '../volunteers/volunteer_dashboard_screen.dart';
import '../volunteers/volunteer_registration_screen.dart';
import '../waste/waste_tracking_screen.dart';

/// Root bottom-navigation shell shown after authentication.
class AppShell extends StatefulWidget {
  const AppShell({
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
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const int _tabHome = 0;
  static const int _tabCampaigns = 1;
  static const int _tabDashboard = 2;
  static const int _tabVolunteers = 3;
  static const int _tabNotifications = 4;
  static const int _tabReports = 5;
  static const int _tabProfile = 6;
  static const List<int> _mobileTabs = [
    _tabHome,
    _tabCampaigns,
    _tabDashboard,
    _tabVolunteers,
    _tabProfile,
  ];

  int _selectedIndex = _tabHome;

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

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
    await widget.notificationService.addAnnouncement(
      title: 'New Campaign: ${created.title}',
      message:
          'Scheduled for ${created.dateLabel} at ${created.location}. Tap to view details and participate!',
      type: NotificationType.announcement,
      campaignId: created.id,
    );
    if (!mounted) return;
    setState(() => _selectedIndex = 0);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Registered "${created.title}"')));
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
        SnackBar(content: Text('Welcome aboard, ${profile.name}!')),
      );
  }

  void _openGallery() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => const BeforeAfterGalleryScreen(),
      ),
    );
  }

  void _openCampaignReport() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CampaignReportScreen(
          campaignService: widget.campaignService,
          volunteerService: widget.volunteerService,
          complaintService: widget.complaintService,
          wasteService: widget.wasteService,
          feedbackService: widget.feedbackService,
        ),
      ),
    );
  }

  void _openAdminDashboard() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminDashboardScreen(
          campaignService: widget.campaignService,
          volunteerService: widget.volunteerService,
          complaintService: widget.complaintService,
          wasteService: widget.wasteService,
          feedbackService: widget.feedbackService,
          onCreateCampaign: _openRegistrationPage,
          onOpenCampaignDetails: _openCampaignDetails,
          onRegisterVolunteer: _openVolunteerRegistration,
          onOpenTaskAssignment: _openTaskAssignment,
          onOpenAttendance: _openAttendance,
          onOpenWasteTracking: _openWasteTracking,
          onOpenFeedback: _openFeedback,
          onOpenAnnouncements: _openAnnouncements,
          onOpenProgress: _openCampaignProgress,
          onOpenCampaignReport: _openCampaignReport,
        ),
      ),
    );
  }

  void _openRecyclingGuide() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => const RecyclingAwarenessScreen(),
      ),
    );
  }

  void _openWasteTracking() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => WasteTrackingScreen(
          wasteService: widget.wasteService,
          campaignService: widget.campaignService,
          onOpenGallery: _openGallery,
          onOpenRecyclingGuide: _openRecyclingGuide,
        ),
      ),
    );
  }

  void _openComplaintRegistration() {
    final reporter = widget.authService.currentUser?.displayName ?? 'Resident';
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ComplaintRegistrationScreen(
          complaintService: widget.complaintService,
          reporterName: reporter,
          onSubmitted: (report) {
            widget.notificationService.addAnnouncement(
              title: 'New Complaint: ${report.title}',
              message:
                  '${report.severity.label} severity ${report.category.label} reported at ${report.location}.',
              type: NotificationType.update,
            );
          },
        ),
      ),
    );
  }

  void _openAnnouncements() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CommunityAnnouncementsScreen(
          campaignService: widget.campaignService,
          notificationService: widget.notificationService,
          onOpenCampaign: _openCampaignDetails,
          onOpenSchedule: _openSchedule,
        ),
      ),
    );
  }

  void _openNotifications() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => NotificationsScreen(
          notificationService: widget.notificationService,
          onOpenAnnouncements: _openAnnouncements,
          onOpenCampaign: (campaignId) {
            for (final c in widget.campaignService.allCampaigns) {
              if (c.id == campaignId) {
                _openCampaignDetails(c);
                return;
              }
            }
          },
        ),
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

  void _openChecklist() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CleanupChecklistScreen(
          campaignService: widget.campaignService,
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

  void _openFeedback() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => VolunteerFeedbackScreen(
          feedbackService: widget.feedbackService,
          campaignService: widget.campaignService,
          initialVolunteerName: widget.authService.currentUser?.displayName ?? '',
        ),
      ),
    );
  }

  void _openAttendance() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => VolunteerAttendanceScreen(
          attendanceService: widget.attendanceService,
          campaignService: widget.campaignService,
          volunteerService: widget.volunteerService,
        ),
      ),
    );
  }

  void _openCampaignProgress() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CampaignProgressScreen(
          campaignService: widget.campaignService,
          wasteService: widget.wasteService,
          onOpenDetails: _openCampaignDetails,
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
    return ListenableBuilder(
      listenable: widget.notificationService,
      builder: (context, _) {
        final user = widget.authService.currentUser;
        final unreadCount = widget.notificationService.unreadCount;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final deviceSize = context.deviceSize;
        final isMobile = deviceSize == DeviceSize.mobile;
        final isDesktop = deviceSize == DeviceSize.desktop;

        final stack = IndexedStack(
          index: _selectedIndex,
          children: [
            HomeScreen(
              campaignService: widget.campaignService,
              user: user,
              onCreateCampaign: _openRegistrationPage,
              onRegisterVolunteer: _openVolunteerRegistration,
              onOpenDetails: _openCampaignDetails,
              onOpenSchedule: _openSchedule,
              onOpenNotifications: isMobile
                  ? _openNotifications
                  : () => _selectTab(_tabNotifications),
              onOpenReports: isMobile
                  ? _openCampaignReport
                  : () => _selectTab(_tabReports),
              onReportComplaint: _openComplaintRegistration,
              onOpenProfile: () => _selectTab(_tabProfile),
              unreadNotificationCount: unreadCount,
              onOpenTab: _selectTab,
            ),
            CampaignListScreen(
              campaignService: widget.campaignService,
              onCreateCampaign: _openRegistrationPage,
              onOpenDetails: _openCampaignDetails,
              onOpenSearch: _openCampaignSearch,
              onOpenProgress: _openCampaignProgress,
              onOpenNotifications: isMobile
                  ? _openNotifications
                  : () => _selectTab(_tabNotifications),
              onOpenReports: isMobile
                  ? _openCampaignReport
                  : () => _selectTab(_tabReports),
              unreadNotificationCount: unreadCount,
            ),
            DashboardScreen(
              campaignService: widget.campaignService,
              onOpenVolunteers: () => _selectTab(_tabVolunteers),
              onOpenTaskAssignment: _openTaskAssignment,
              onOpenWasteTracking: _openWasteTracking,
              onOpenChecklist: _openChecklist,
              onOpenAdminDashboard: _openAdminDashboard,
              onOpenNotifications: isMobile
                  ? _openNotifications
                  : () => _selectTab(_tabNotifications),
              onOpenReports: isMobile
                  ? _openCampaignReport
                  : () => _selectTab(_tabReports),
              unreadNotificationCount: unreadCount,
            ),
            VolunteerDashboardScreen(
              volunteerService: widget.volunteerService,
              campaignService: widget.campaignService,
              onOpenAttendance: _openAttendance,
              onOpenTaskAssignment: _openTaskAssignment,
              onOpenNotifications: isMobile
                  ? _openNotifications
                  : () => _selectTab(_tabNotifications),
              onOpenReports: isMobile
                  ? _openCampaignReport
                  : () => _selectTab(_tabReports),
              unreadNotificationCount: unreadCount,
            ),
            NotificationsScreen(
              notificationService: widget.notificationService,
              onOpenAnnouncements: _openAnnouncements,
              onOpenCampaign: (campaignId) {
                for (final c in widget.campaignService.allCampaigns) {
                  if (c.id == campaignId) {
                    _openCampaignDetails(c);
                    return;
                  }
                }
              },
            ),
            CampaignReportScreen(
              campaignService: widget.campaignService,
              volunteerService: widget.volunteerService,
              complaintService: widget.complaintService,
              wasteService: widget.wasteService,
              feedbackService: widget.feedbackService,
            ),
            _ProfileTab(
              authService: widget.authService,
              campaignService: widget.campaignService,
              volunteerService: widget.volunteerService,
              notificationService: widget.notificationService,
              complaintService: widget.complaintService,
              wasteService: widget.wasteService,
              themeService: widget.themeService,
              onRegisterVolunteer: _openVolunteerRegistration,
              onOpenVolunteerDashboard: () => _selectTab(_tabVolunteers),
              onOpenTaskAssignment: _openTaskAssignment,
              onOpenSchedule: _openSchedule,
              onOpenSearch: _openCampaignSearch,
              onOpenNotifications: isMobile
                  ? _openNotifications
                  : () => _selectTab(_tabNotifications),
              onOpenComplaints: _openComplaintRegistration,
              onOpenWasteTracking: _openWasteTracking,
              onOpenGallery: _openGallery,
              onOpenAttendance: _openAttendance,
              onOpenChecklist: _openChecklist,
              onOpenFeedback: _openFeedback,
              onOpenAnnouncements: _openAnnouncements,
              onOpenProgress: _openCampaignProgress,
              onOpenRecyclingGuide: _openRecyclingGuide,
              onOpenAdminDashboard: _openAdminDashboard,
              onOpenCampaignReport: isMobile
                  ? _openCampaignReport
                  : () => _selectTab(_tabReports),
            ),
          ],
        );

        if (isMobile) {
          final rawMobileIndex = _mobileTabs.indexOf(_selectedIndex);
          final mobileSelectedIndex = rawMobileIndex == -1 ? 0 : rawMobileIndex;
          return Scaffold(
            body: stack,
            floatingActionButton: FloatingActionButton(
              tooltip: 'Host cleanup drive',
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              onPressed: _openRegistrationPage,
              child: const Icon(Icons.add_rounded),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: mobileSelectedIndex,
              onDestinationSelected: (index) =>
                  _selectTab(_mobileTabs[index]),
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
                  icon: Icon(Icons.groups_outlined),
                  selectedIcon: Icon(Icons.groups_rounded),
                  label: 'Volunteers',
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

        // Tablet (compact NavigationRail) & Laptop/Desktop (extended NavigationRail)
        return Scaffold(
          body: Row(
            children: [
              SafeArea(
                right: false,
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.white,
                    border: Border(
                      right: BorderSide(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.borderLight,
                      ),
                    ),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: NavigationRail(
                              backgroundColor: Colors.transparent,
                              extended: isDesktop,
                              minExtendedWidth: 232,
                              selectedIndex: _selectedIndex,
                              labelType: isDesktop
                                  ? NavigationRailLabelType.none
                                  : NavigationRailLabelType.all,
                              onDestinationSelected: _selectTab,
                              leading: SizedBox(
                                width: isDesktop ? 232 : 84,
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    isDesktop ? 16 : 0,
                                    12,
                                    isDesktop ? 16 : 0,
                                    10,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: isDesktop
                                        ? CrossAxisAlignment.stretch
                                        : CrossAxisAlignment.center,
                                    children: [
                                      if (isDesktop)
                                        const Row(
                                          children: [
                                            CleanaLogo(
                                              size: 38,
                                              borderRadius: 12,
                                              backgroundColor:
                                                  AppColors.mintTint,
                                              iconColor: AppColors.primary,
                                            ),
                                            SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    AppConstants.appName,
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      height: 1.0,
                                                    ),
                                                  ),
                                                  SizedBox(height: 2),
                                                  Text(
                                                    'Community Cleanup',
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        )
                                      else
                                        const CleanaLogo(
                                          size: 36,
                                          borderRadius: 11,
                                          backgroundColor: AppColors.mintTint,
                                          iconColor: AppColors.primary,
                                        ),
                                      const SizedBox(height: 10),
                                      if (isDesktop)
                                        FilledButton.icon(
                                          onPressed: _openRegistrationPage,
                                          icon: const Icon(
                                            Icons.add_rounded,
                                            size: 18,
                                          ),
                                          label: const Text('Host Drive'),
                                        )
                                      else
                                        FloatingActionButton.small(
                                          tooltip: 'Host cleanup drive',
                                          elevation: 0,
                                          backgroundColor: AppColors.primary,
                                          foregroundColor: AppColors.white,
                                          onPressed: _openRegistrationPage,
                                          child: const Icon(Icons.add_rounded),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              trailing: Expanded(
                                child: SizedBox(
                                  width: isDesktop ? 232 : 84,
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        isDesktop ? 16 : 0,
                                        8,
                                        isDesktop ? 16 : 0,
                                        12,
                                      ),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(14),
                                        onTap: () => _selectTab(_tabProfile),
                                        child: isDesktop
                                            ? Container(
                                                padding:
                                                    const EdgeInsets.all(10),
                                                decoration: BoxDecoration(
                                                  color: isDark
                                                      ? AppColors.darkCard
                                                      : AppColors.mintSurface,
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                  border: Border.all(
                                                    color: isDark
                                                        ? AppColors.darkBorder
                                                        : AppColors.softMint,
                                                  ),
                                                ),
                                                child: Row(
                                                  children: [
                                                    CircleAvatar(
                                                      radius: 17,
                                                      backgroundColor:
                                                          AppColors.primary,
                                                      child: Text(
                                                        user?.initials ?? 'CL',
                                                        style: const TextStyle(
                                                          color:
                                                              AppColors.white,
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            user?.displayName ??
                                                                'Volunteer',
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                            ),
                                                          ),
                                                          Text(
                                                            user?.email ?? '',
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 11,
                                                              color: AppColors
                                                                  .textSecondary,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              )
                                            : CircleAvatar(
                                                radius: 17,
                                                backgroundColor:
                                                    AppColors.primary,
                                                child: Text(
                                                  user?.initials ?? 'CL',
                                                  style: const TextStyle(
                                                    color: AppColors.white,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              destinations: [
                                const NavigationRailDestination(
                                  icon: Icon(Icons.home_outlined),
                                  selectedIcon: Icon(Icons.home_rounded),
                                  label: Text('Home'),
                                ),
                                const NavigationRailDestination(
                                  icon: Icon(Icons.campaign_outlined),
                                  selectedIcon: Icon(Icons.campaign_rounded),
                                  label: Text('Campaigns'),
                                ),
                                const NavigationRailDestination(
                                  icon: Icon(Icons.dashboard_outlined),
                                  selectedIcon: Icon(Icons.dashboard_rounded),
                                  label: Text('Dashboard'),
                                ),
                                const NavigationRailDestination(
                                  icon: Icon(Icons.groups_outlined),
                                  selectedIcon: Icon(Icons.groups_rounded),
                                  label: Text('Volunteers'),
                                ),
                                NavigationRailDestination(
                                  icon: _RailNotifIcon(
                                    icon: Icons.notifications_none_rounded,
                                    unreadCount: unreadCount,
                                  ),
                                  selectedIcon: _RailNotifIcon(
                                    icon: Icons.notifications_rounded,
                                    unreadCount: unreadCount,
                                  ),
                                  label: const Text('Notifications'),
                                ),
                                const NavigationRailDestination(
                                  icon: Icon(Icons.summarize_outlined),
                                  selectedIcon: Icon(Icons.summarize_rounded),
                                  label: Text('Reports'),
                                ),
                                const NavigationRailDestination(
                                  icon: Icon(Icons.person_outline_rounded),
                                  selectedIcon: Icon(Icons.person_rounded),
                                  label: Text('Profile'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Expanded(child: stack),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({
    required this.authService,
    required this.campaignService,
    required this.volunteerService,
    required this.notificationService,
    required this.themeService,
    required this.onRegisterVolunteer,
    required this.onOpenVolunteerDashboard,
    required this.onOpenTaskAssignment,
    required this.onOpenSchedule,
    required this.onOpenSearch,
    required this.onOpenNotifications,
    required this.complaintService,
    required this.onOpenComplaints,
    required this.wasteService,
    required this.onOpenWasteTracking,
    required this.onOpenGallery,
    required this.onOpenAttendance,
    required this.onOpenChecklist,
    required this.onOpenFeedback,
    required this.onOpenAnnouncements,
    required this.onOpenProgress,
    required this.onOpenRecyclingGuide,
    required this.onOpenAdminDashboard,
    required this.onOpenCampaignReport,
  });

  final AuthService authService;
  final CampaignService campaignService;
  final VolunteerService volunteerService;
  final NotificationService notificationService;
  final ComplaintService complaintService;
  final WasteService wasteService;
  final ThemeService themeService;
  final VoidCallback onRegisterVolunteer;
  final VoidCallback onOpenVolunteerDashboard;
  final VoidCallback onOpenTaskAssignment;
  final VoidCallback onOpenSchedule;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenComplaints;
  final VoidCallback onOpenWasteTracking;
  final VoidCallback onOpenGallery;
  final VoidCallback onOpenAttendance;
  final VoidCallback onOpenChecklist;
  final VoidCallback onOpenFeedback;
  final VoidCallback onOpenAnnouncements;
  final VoidCallback onOpenProgress;
  final VoidCallback onOpenRecyclingGuide;
  final VoidCallback onOpenAdminDashboard;
  final VoidCallback onOpenCampaignReport;

  @override
  Widget build(BuildContext context) {
    final user = authService.currentUser;
    return ListenableBuilder(
      listenable: volunteerService,
      builder: (context, _) {
        final registered = volunteerService.allVolunteers;
        final shortcutCards = <Widget>[
          _ProfileLinkCard(
            icon: Icons.summarize_outlined,
            title: 'Campaign Report',
            subtitle: 'Completed activities, volunteers & complaints',
            onTap: onOpenCampaignReport,
            boldTitle: true,
          ),
          _ProfileLinkCard(
            icon: Icons.admin_panel_settings_rounded,
            title: 'Admin Dashboard',
            subtitle: 'Manage campaigns, volunteers, complaints & reports',
            onTap: onOpenAdminDashboard,
            iconBackground: AppColors.primary,
            iconColor: AppColors.white,
            boldTitle: true,
          ),
          _ProfileLinkCard(
            icon: Icons.menu_book_rounded,
            title: 'Recycling Awareness',
            subtitle: 'Waste segregation bins & sorting tips',
            onTap: onOpenRecyclingGuide,
          ),
          _ProfileLinkCard(
            icon: Icons.trending_up_rounded,
            title: 'Campaign Progress',
            subtitle: 'Progress bars & completion percentages',
            onTap: onOpenProgress,
          ),
          _ProfileLinkCard(
            icon: Icons.campaign_outlined,
            title: 'Community Announcements',
            subtitle: 'Upcoming events & important info',
            onTap: onOpenAnnouncements,
          ),
          _ProfileLinkCard(
            icon: Icons.rate_review_outlined,
            title: 'Campaign Feedback',
            subtitle: 'Rate drives & share your experience',
            onTap: onOpenFeedback,
          ),
          _ProfileLinkCard(
            icon: Icons.checklist_rounded,
            title: 'Cleanup Checklist',
            subtitle: 'Completed & pending activity tracker',
            onTap: onOpenChecklist,
          ),
          _ProfileLinkCard(
            icon: Icons.volunteer_activism_outlined,
            title: 'Volunteer Registration',
            subtitle: registered.isEmpty
                ? 'Register with name, email, phone & address'
                : '${registered.length} volunteer profile(s) registered',
            onTap: onRegisterVolunteer,
          ),
          _ProfileLinkCard(
            icon: Icons.groups_rounded,
            title: 'Volunteer Dashboard',
            subtitle: 'View contacts & assigned tasks (${registered.length})',
            onTap: onOpenVolunteerDashboard,
          ),
          _ProfileLinkCard(
            icon: Icons.assignment_ind_outlined,
            title: 'Task Assignment',
            subtitle: 'Assign & reassign cleanup tasks to volunteers',
            onTap: onOpenTaskAssignment,
          ),
          _ProfileLinkCard(
            icon: Icons.calendar_month_outlined,
            title: 'Cleanup Schedule',
            subtitle: 'Calendar of upcoming campaign dates',
            onTap: onOpenSchedule,
          ),
          _ProfileLinkCard(
            icon: Icons.search_rounded,
            title: 'Search Campaigns',
            subtitle: 'Find drives by name, date & location',
            onTap: onOpenSearch,
          ),
          _ProfileLinkCard(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            subtitle: notificationService.unreadCount == 0
                ? 'All caught up on announcements'
                : '${notificationService.unreadCount} unread announcement(s)',
            onTap: onOpenNotifications,
          ),
          _ProfileLinkCard(
            icon: Icons.report_problem_outlined,
            title: 'Report Unclean Place',
            subtitle:
                '${complaintService.openReportsCount} open complaint(s) awaiting cleanup',
            onTap: onOpenComplaints,
            iconBackground: AppColors.warningBg,
            iconColor: AppColors.warningFg,
          ),
          _ProfileLinkCard(
            icon: Icons.recycling_rounded,
            title: 'Waste Tracking',
            subtitle:
                '${wasteService.totalCollectedKg.toStringAsFixed(0)} kg collected across campaigns',
            onTap: onOpenWasteTracking,
          ),
          _ProfileLinkCard(
            icon: Icons.compare_rounded,
            title: 'Before & After Gallery',
            subtitle: 'View completed cleanup transformations',
            onTap: onOpenGallery,
          ),
          _ProfileLinkCard(
            icon: Icons.fact_check_outlined,
            title: 'Volunteer Attendance',
            subtitle: 'Mark present & absent status per drive',
            onTap: onOpenAttendance,
          ),
        ];

        return Scaffold(
          appBar: AppBar(title: const Text('Profile')),
          body: ResponsiveContainer(
            child: ListView(
              padding: EdgeInsets.all(context.responsivePadding),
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
                ResponsiveGrid(
                  columns: context.gridColumns(
                    mobile: 1,
                    tablet: 2,
                    desktop: 3,
                  ),
                  spacing: 12,
                  runSpacing: 12,
                  children: shortcutCards,
                ),
                const SizedBox(height: 12),
                Card(
                  child: SwitchListTile(
                    title: const Text('Dark Mode'),
                    subtitle: const Text(
                      'Toggle between light green & dark theme',
                    ),
                    value: themeService.isDarkMode,
                    activeThumbColor: AppColors.primary,
                    onChanged: (_) => themeService.toggleLightDark(),
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: context.isMobile
                      ? Alignment.center
                      : Alignment.centerRight,
                  child: SizedBox(
                    width: context.isMobile ? double.infinity : 200,
                    child: OutlinedButton.icon(
                      onPressed: authService.signOut,
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Log Out'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileLinkCard extends StatelessWidget {
  const _ProfileLinkCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconBackground = AppColors.mintTint,
    this.iconColor = AppColors.primary,
    this.boldTitle = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color iconBackground;
  final Color iconColor;
  final bool boldTitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: boldTitle ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}

class _RailNotifIcon extends StatelessWidget {
  const _RailNotifIcon({
    required this.icon,
    required this.unreadCount,
  });

  final IconData icon;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        if (unreadCount > 0)
          Positioned(
            right: -6,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.emerald,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                unreadCount > 99 ? '99+' : '$unreadCount',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
