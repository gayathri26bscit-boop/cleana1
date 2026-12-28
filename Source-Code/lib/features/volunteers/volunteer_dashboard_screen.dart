import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/cleanup_task.dart';
import '../../models/volunteer_profile.dart';
import '../../services/campaign_service.dart';
import '../../services/volunteer_service.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/notification_bell_button.dart';
import '../dashboard/widgets/add_task_sheet.dart';
import 'volunteer_registration_screen.dart';
import 'widgets/volunteer_card.dart';

enum _VolunteerFilter { all, hasPending, allDone }

/// Volunteer management dashboard showing names, contact details, and assigned tasks.
class VolunteerDashboardScreen extends StatefulWidget {
  const VolunteerDashboardScreen({
    super.key,
    required this.volunteerService,
    required this.campaignService,
    this.onOpenAttendance,
    this.onOpenTaskAssignment,
    this.onOpenNotifications,
    this.onOpenReports,
    this.unreadNotificationCount = 0,
  });

  final VolunteerService volunteerService;
  final CampaignService campaignService;
  final VoidCallback? onOpenAttendance;
  final VoidCallback? onOpenTaskAssignment;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenReports;
  final int unreadNotificationCount;

  @override
  State<VolunteerDashboardScreen> createState() =>
      _VolunteerDashboardScreenState();
}

class _VolunteerDashboardScreenState extends State<VolunteerDashboardScreen> {
  final _searchController = TextEditingController();
  _VolunteerFilter _filter = _VolunteerFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CleanupTask> _tasksForVolunteer(
    VolunteerProfile volunteer,
    List<CleanupTask> allTasks,
  ) {
    final volName = volunteer.name.trim().toLowerCase();
    final volFirst = volName.split(' ').first;
    return allTasks.where((task) {
      final assignee = task.assigneeName.trim().toLowerCase();
      if (assignee.isEmpty) return false;
      if (assignee == volName) return true;
      return assignee.split(' ').first == volFirst;
    }).toList();
  }

  Future<void> _openRegistration() async {
    final profile = await Navigator.of(context).push<VolunteerProfile>(
      MaterialPageRoute(
        builder: (_) => VolunteerRegistrationScreen(
          volunteerService: widget.volunteerService,
          campaigns: widget.campaignService.allCampaigns,
        ),
      ),
    );
    if (profile == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Added volunteer "${profile.name}"')),
      );
  }

  void _openAssignTaskSheet(VolunteerProfile volunteer) {
    AddTaskSheet.show(
      context,
      campaigns: widget.campaignService.allCampaigns,
      initialCampaignId: volunteer.preferredCampaignId,
      initialAssignee: volunteer.name,
      onCreate: ({
        required campaignId,
        required title,
        required assigneeName,
        required dueLabel,
      }) async {
        await widget.campaignService.addTask(
          campaignId: campaignId,
          title: title,
          assigneeName: assigneeName,
          dueLabel: dueLabel,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Assigned "$title" to ${volunteer.name}')),
          );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.volunteerService,
        widget.campaignService,
      ]),
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final allVolunteers = widget.volunteerService.allVolunteers;
        final allTasks = widget.campaignService.allTasks;

        final entries = allVolunteers.map((v) {
          return (volunteer: v, tasks: _tasksForVolunteer(v, allTasks));
        }).toList();

        final totalAssigned = entries.fold<int>(
          0,
          (sum, e) => sum + e.tasks.length,
        );
        final totalCompleted = entries.fold<int>(
          0,
          (sum, e) => sum + e.tasks.where((t) => t.isCompleted).length,
        );

        final normalizedQuery = _query.trim().toLowerCase();
        final filtered = entries.where((entry) {
          final v = entry.volunteer;
          final tasks = entry.tasks;
          final hasPending = tasks.any((t) => !t.isCompleted);

          final matchesFilter = switch (_filter) {
            _VolunteerFilter.all => true,
            _VolunteerFilter.hasPending => hasPending,
            _VolunteerFilter.allDone => !hasPending,
          };

          final matchesQuery = normalizedQuery.isEmpty ||
              v.name.toLowerCase().contains(normalizedQuery) ||
              v.email.toLowerCase().contains(normalizedQuery) ||
              v.phoneNumber.toLowerCase().contains(normalizedQuery) ||
              v.address.toLowerCase().contains(normalizedQuery) ||
              tasks.any(
                (t) => t.title.toLowerCase().contains(normalizedQuery),
              );

          return matchesFilter && matchesQuery;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Volunteer Dashboard',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  'Contacts & assigned cleanup tasks',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                color: isDark ? AppColors.darkBorder : AppColors.borderLight,
              ),
            ),
            actions: [
              if (widget.onOpenAttendance != null)
                IconButton(
                  tooltip: 'Volunteer Attendance',
                  onPressed: widget.onOpenAttendance,
                  icon: const Icon(Icons.fact_check_outlined),
                ),
              if (widget.onOpenTaskAssignment != null)
                IconButton(
                  tooltip: 'Task Assignment',
                  onPressed: widget.onOpenTaskAssignment,
                  icon: const Icon(Icons.assignment_ind_outlined),
                ),
              if (widget.onOpenReports != null)
                IconButton(
                  tooltip: 'Campaign Report',
                  onPressed: widget.onOpenReports,
                  icon: const Icon(Icons.summarize_outlined),
                ),
              if (widget.onOpenNotifications != null)
                NotificationBellButton(
                  unreadCount: widget.unreadNotificationCount,
                  onPressed: widget.onOpenNotifications!,
                ),
              TextButton.icon(
                onPressed: _openRegistration,
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: const Text(
                  'Add',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: ResponsiveContainer(
            child: Column(
              children: [
                // Header summary + search + filter
                Container(
                  padding: EdgeInsets.fromLTRB(
                    context.responsivePadding,
                    12,
                    context.responsivePadding,
                    12,
                  ),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.white,
                      border: Border(
                        bottom: BorderSide(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.borderLight,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _MiniSummaryTile(
                                value: '${allVolunteers.length}',
                                label: 'Volunteers',
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MiniSummaryTile(
                                value: '$totalAssigned',
                                label: 'Assigned',
                                color: AppColors.warningFg,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MiniSummaryTile(
                                value: '$totalCompleted',
                                label: 'Completed',
                                color: AppColors.tealAccent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _searchController,
                          onChanged: (value) => setState(() => _query = value),
                          decoration: InputDecoration(
                            hintText: 'Search name, email, phone, or task...',
                            prefixIcon:
                                const Icon(Icons.search_rounded, size: 20),
                            suffixIcon: _query.isEmpty
                                ? null
                                : IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _query = '');
                                    },
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<_VolunteerFilter>(
                            showSelectedIcon: false,
                            style: SegmentedButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              textStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            segments: const [
                              ButtonSegment(
                                value: _VolunteerFilter.all,
                                label: Text('All'),
                              ),
                              ButtonSegment(
                                value: _VolunteerFilter.hasPending,
                                label: Text('Pending'),
                              ),
                              ButtonSegment(
                                value: _VolunteerFilter.allDone,
                                label: Text('All Done'),
                              ),
                            ],
                            selected: {_filter},
                            onSelectionChanged: (selection) {
                              setState(() => _filter = selection.first);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              EmptyStateView(
                                icon: Icons.groups_outlined,
                                title: 'No matching volunteers',
                                message:
                                    'Try clearing your search or register a new volunteer.',
                                actionLabel: 'Clear Filters',
                                onAction: () {
                                  _searchController.clear();
                                  setState(() {
                                    _query = '';
                                    _filter = _VolunteerFilter.all;
                                  });
                                },
                              ),
                            ],
                          )
                        : ListView(
                            padding: EdgeInsets.fromLTRB(
                              context.responsivePadding,
                              14,
                              context.responsivePadding,
                              96,
                            ),
                            children: [
                              ResponsiveGrid(
                                columns: context.gridColumns(
                                  mobile: 1,
                                  tablet: 1,
                                  desktop: 2,
                                ),
                                spacing: 14,
                                runSpacing: 12,
                                children: filtered.map((entry) {
                                  final preferredId =
                                      entry.volunteer.preferredCampaignId;
                                  return VolunteerCard(
                                    volunteer: entry.volunteer,
                                    assignedTasks: entry.tasks,
                                    campaignTitleResolver: widget
                                        .campaignService.campaignTitleById,
                                    preferredCampaignTitle: preferredId == null
                                        ? null
                                        : widget.campaignService
                                            .campaignTitleById(preferredId),
                                    onToggleTask: widget
                                        .campaignService.toggleTaskCompleted,
                                    onAssignTask: () =>
                                        _openAssignTaskSheet(entry.volunteer),
                                  );
                                }).toList(),
                              ),
                            ],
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

class _MiniSummaryTile extends StatelessWidget {
  const _MiniSummaryTile({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.sageCanvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.borderLight,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
