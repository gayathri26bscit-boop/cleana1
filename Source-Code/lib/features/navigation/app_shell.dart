import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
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

  void _openVolunteerDashboard() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => VolunteerDashboardScreen(
          volunteerService: widget.volunteerService,
          campaignService: widget.campaignService,
          onOpenAttendance: _openAttendance,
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
                onOpenNotifications: _openNotifications,
                onReportComplaint: _openComplaintRegistration,
                unreadNotificationCount: unreadCount,
                onOpenTab: (index) => setState(() => _selectedIndex = index),
              ),
              CampaignListScreen(
                campaignService: widget.campaignService,
                onCreateCampaign: _openRegistrationPage,
                onOpenDetails: _openCampaignDetails,
                onOpenSearch: _openCampaignSearch,
                onOpenProgress: _openCampaignProgress,
              ),
              DashboardScreen(
                campaignService: widget.campaignService,
                onOpenVolunteers: _openVolunteerDashboard,
                onOpenTaskAssignment: _openTaskAssignment,
                onOpenWasteTracking: _openWasteTracking,
                onOpenChecklist: _openChecklist,
                onOpenAdminDashboard: _openAdminDashboard,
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
                onOpenVolunteerDashboard: _openVolunteerDashboard,
                onOpenTaskAssignment: _openTaskAssignment,
                onOpenSchedule: _openSchedule,
                onOpenSearch: _openCampaignSearch,
                onOpenNotifications: _openNotifications,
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
                onOpenCampaignReport: _openCampaignReport,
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
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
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
                      Icons.summarize_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'Campaign Report',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text(
                    'Completed activities, volunteers & complaints',
                    style: TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenCampaignReport,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: AppColors.white,
                    ),
                  ),
                  title: const Text(
                    'Admin Dashboard',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text(
                    'Manage campaigns, volunteers, complaints & reports',
                    style: TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenAdminDashboard,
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
                      Icons.menu_book_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'Recycling Awareness',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Waste segregation bins & sorting tips',
                    style: TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenRecyclingGuide,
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
                      Icons.trending_up_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'Campaign Progress',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Progress bars & completion percentages',
                    style: TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenProgress,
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
                      Icons.campaign_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'Community Announcements',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Upcoming events & important info',
                    style: TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenAnnouncements,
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
                      Icons.rate_review_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'Campaign Feedback',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Rate drives & share your experience',
                    style: TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenFeedback,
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
                      Icons.checklist_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'Cleanup Checklist',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Completed & pending activity tracker',
                    style: TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenChecklist,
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
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.mintTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'Notifications',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    notificationService.unreadCount == 0
                        ? 'All caught up on announcements'
                        : '${notificationService.unreadCount} unread announcement(s)',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenNotifications,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.warningBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.report_problem_outlined,
                      color: AppColors.warningFg,
                    ),
                  ),
                  title: const Text(
                    'Report Unclean Place',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${complaintService.openReportsCount} open complaint(s) awaiting cleanup',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenComplaints,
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
                      Icons.recycling_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'Waste Tracking',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${wasteService.totalCollectedKg.toStringAsFixed(0)} kg collected across campaigns',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenWasteTracking,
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
                      Icons.compare_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'Before & After Gallery',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'View completed cleanup transformations',
                    style: TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenGallery,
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
                      Icons.fact_check_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'Volunteer Attendance',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Mark present & absent status per drive',
                    style: TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenAttendance,
                ),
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
