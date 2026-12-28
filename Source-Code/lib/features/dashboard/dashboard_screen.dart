import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../services/campaign_service.dart';
import '../../../shared/widgets/empty_state_view.dart';
import 'widgets/add_task_sheet.dart';
import 'widgets/dashboard_task_tile.dart';
import 'widgets/metric_stat_card.dart';
import 'widgets/task_progress_card.dart';
import 'widgets/volunteer_bar_chart_card.dart';

enum _TaskFilter { all, pending, completed }

/// Campaign operations dashboard displaying KPI totals, volunteer chart, and tasks.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.campaignService,
    this.onOpenVolunteers,
    this.onOpenTaskAssignment,
    this.onOpenWasteTracking,
    this.onOpenChecklist,
    this.onOpenAdminDashboard,
  });

  final CampaignService campaignService;
  final VoidCallback? onOpenVolunteers;
  final VoidCallback? onOpenTaskAssignment;
  final VoidCallback? onOpenWasteTracking;
  final VoidCallback? onOpenChecklist;
  final VoidCallback? onOpenAdminDashboard;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  _TaskFilter _taskFilter = _TaskFilter.all;

  void _openAddTaskSheet() {
    final service = widget.campaignService;
    AddTaskSheet.show(
      context,
      campaigns: service.allCampaigns,
      initialCampaignId: service.dashboardCampaignId,
      onCreate: ({
        required campaignId,
        required title,
        required assigneeName,
        required dueLabel,
      }) async {
        await service.addTask(
          campaignId: campaignId,
          title: title,
          assigneeName: assigneeName,
          dueLabel: dueLabel,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('Added task "$title"')));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.campaignService,
      builder: (context, _) {
        final service = widget.campaignService;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final scopedTasks = service.dashboardTasks;
        final visibleTasks = switch (_taskFilter) {
          _TaskFilter.all => scopedTasks,
          _TaskFilter.pending =>
            scopedTasks.where((t) => !t.isCompleted).toList(),
          _TaskFilter.completed =>
            scopedTasks.where((t) => t.isCompleted).toList(),
        };

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dashboard',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  'Campaigns, volunteers & task progress',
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
              if (widget.onOpenAdminDashboard != null)
                IconButton(
                  tooltip: 'Admin Dashboard',
                  onPressed: widget.onOpenAdminDashboard,
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                ),
              if (widget.onOpenChecklist != null)
                IconButton(
                  tooltip: 'Cleanup Checklist',
                  onPressed: widget.onOpenChecklist,
                  icon: const Icon(Icons.checklist_rounded),
                ),
              if (widget.onOpenWasteTracking != null)
                IconButton(
                  tooltip: 'Waste Tracking',
                  onPressed: widget.onOpenWasteTracking,
                  icon: const Icon(Icons.recycling_rounded),
                ),
              if (widget.onOpenVolunteers != null)
                IconButton(
                  tooltip: 'Volunteer Dashboard',
                  onPressed: widget.onOpenVolunteers,
                  icon: const Icon(Icons.groups_outlined),
                ),
              TextButton.icon(
                onPressed: widget.onOpenTaskAssignment ?? _openAddTaskSheet,
                icon: const Icon(Icons.add_task_rounded, size: 18),
                label: const Text(
                  'Assign',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                children: [
                  // Campaign scope filter strip
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _ScopeChip(
                          label: 'All Campaigns',
                          selected: service.dashboardCampaignId == null,
                          onTap: () => service.setDashboardCampaign(null),
                        ),
                        ...service.allCampaigns.map(
                          (campaign) => Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: _ScopeChip(
                              label: campaign.title,
                              selected:
                                  service.dashboardCampaignId == campaign.id,
                              onTap: () =>
                                  service.setDashboardCampaign(campaign.id),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // 2x2 KPI Summary Grid
                  Row(
                    children: [
                      Expanded(
                        child: MetricStatCard(
                          label: 'Total Campaigns',
                          value: '${service.totalCampaignsCount}',
                          caption: service.dashboardCampaignId == null
                              ? 'Active drives'
                              : 'Selected drive',
                          icon: Icons.eco_rounded,
                          accentColor: AppColors.primary,
                          iconBackground: AppColors.mintTint,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: MetricStatCard(
                          label: 'Related Volunteers',
                          value: '${service.relatedVolunteersCount}',
                          caption: 'Joined across scope',
                          icon: Icons.groups_rounded,
                          accentColor: AppColors.emerald,
                          iconBackground: AppColors.mintSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: MetricStatCard(
                          label: 'Completed Tasks',
                          value: '${service.completedTasksCount}',
                          caption: 'Finished & checked',
                          icon: Icons.check_circle_rounded,
                          accentColor: AppColors.tealAccent,
                          iconBackground: const Color(0xFFCCFBF1),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: MetricStatCard(
                          label: 'Pending Tasks',
                          value: '${service.pendingTasksCount}',
                          caption: 'Needs follow-up',
                          icon: Icons.pending_actions_rounded,
                          accentColor: AppColors.warningFg,
                          iconBackground: AppColors.warningBg,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Completion Ring Card
                  TaskProgressCard(
                    completedCount: service.completedTasksCount,
                    pendingCount: service.pendingTasksCount,
                    completionRate: service.taskCompletionRate,
                  ),
                  const SizedBox(height: 14),
                  // Volunteers Bar Chart
                  VolunteerBarChartCard(
                    campaigns: service.dashboardCampaigns,
                  ),
                  const SizedBox(height: 18),
                  // Task Checklist Header & Filter
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Text(
                        'Campaign Tasks',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      SegmentedButton<_TaskFilter>(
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
                            value: _TaskFilter.all,
                            label: Text('All'),
                          ),
                          ButtonSegment(
                            value: _TaskFilter.pending,
                            label: Text('Pending'),
                          ),
                          ButtonSegment(
                            value: _TaskFilter.completed,
                            label: Text('Done'),
                          ),
                        ],
                        selected: {_taskFilter},
                        onSelectionChanged: (selection) {
                          setState(() => _taskFilter = selection.first);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (visibleTasks.isEmpty)
                    EmptyStateView(
                      icon: Icons.task_alt_rounded,
                      title: 'No tasks in this view',
                      message:
                          'Add a new task or switch filters to see all campaign items.',
                      actionLabel: 'Add Task',
                      onAction: _openAddTaskSheet,
                    )
                  else
                    ...visibleTasks.map(
                      (task) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: DashboardTaskTile(
                          task: task,
                          campaignTitle:
                              service.campaignTitleById(task.campaignId),
                          onToggle: () => service.toggleTaskCompleted(task.id),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ScopeChip extends StatelessWidget {
  const _ScopeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: selected
          ? AppColors.primary
          : (isDark ? AppColors.darkCard : AppColors.white),
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? AppColors.primary
              : (isDark ? AppColors.darkBorder : AppColors.borderLight),
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected
                  ? AppColors.white
                  : (isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.primaryDark),
            ),
          ),
        ),
      ),
    );
  }
}
