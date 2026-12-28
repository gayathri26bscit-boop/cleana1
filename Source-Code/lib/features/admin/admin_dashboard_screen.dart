import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/cleanup_campaign.dart';
import '../../models/complaint_report.dart';
import '../../services/campaign_service.dart';
import '../../services/complaint_service.dart';
import '../../services/feedback_service.dart';
import '../../services/volunteer_service.dart';
import '../../services/waste_service.dart';
import '../dashboard/widgets/metric_stat_card.dart';

enum _AdminTab { campaigns, volunteers, complaints, reports }

/// Unified administrator control center to manage campaigns, volunteers, complaints, and reports.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({
    super.key,
    required this.campaignService,
    required this.volunteerService,
    required this.complaintService,
    required this.wasteService,
    required this.feedbackService,
    required this.onCreateCampaign,
    required this.onOpenCampaignDetails,
    required this.onRegisterVolunteer,
    required this.onOpenTaskAssignment,
    required this.onOpenAttendance,
    required this.onOpenWasteTracking,
    required this.onOpenFeedback,
    required this.onOpenAnnouncements,
    required this.onOpenProgress,
    this.onOpenCampaignReport,
  });

  final CampaignService campaignService;
  final VolunteerService volunteerService;
  final ComplaintService complaintService;
  final WasteService wasteService;
  final FeedbackService feedbackService;
  final VoidCallback onCreateCampaign;
  final ValueChanged<CleanupCampaign> onOpenCampaignDetails;
  final VoidCallback onRegisterVolunteer;
  final VoidCallback onOpenTaskAssignment;
  final VoidCallback onOpenAttendance;
  final VoidCallback onOpenWasteTracking;
  final VoidCallback onOpenFeedback;
  final VoidCallback onOpenAnnouncements;
  final VoidCallback onOpenProgress;
  final VoidCallback? onOpenCampaignReport;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  _AdminTab _tab = _AdminTab.campaigns;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.campaignService,
        widget.volunteerService,
        widget.complaintService,
        widget.wasteService,
        widget.feedbackService,
      ]),
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final secondary =
            isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

        final campaigns = widget.campaignService.allCampaigns;
        final volunteers = widget.volunteerService.allVolunteers;
        final complaints = widget.complaintService.allReports;
        final openComplaints = widget.complaintService.openReportsCount;
        final totalReports = widget.wasteService.allEntries.length +
            widget.feedbackService.allFeedback.length;

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Admin Dashboard',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  'Campaigns, volunteers, complaints & reports',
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
          ),
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                children: [
                  // Emerald Hero Banner
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.admin_panel_settings_rounded,
                              color: AppColors.softMint,
                              size: 20,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Administrator Control Center',
                              style: TextStyle(
                                color: AppColors.mintSurface,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Community Operations Overview',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$openComplaints open complaint(s) · ${widget.campaignService.pendingTasksCount} pending task(s)',
                          style: const TextStyle(
                            color: AppColors.mintTint,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _HeroActionButton(
                              icon: Icons.add_rounded,
                              label: 'New Drive',
                              onTap: widget.onCreateCampaign,
                            ),
                            _HeroActionButton(
                              icon: Icons.person_add_alt_1_rounded,
                              label: 'Add Volunteer',
                              onTap: widget.onRegisterVolunteer,
                            ),
                            _HeroActionButton(
                              icon: Icons.add_task_rounded,
                              label: 'Assign Task',
                              onTap: widget.onOpenTaskAssignment,
                            ),
                            _HeroActionButton(
                              icon: Icons.campaign_rounded,
                              label: 'Announce',
                              onTap: widget.onOpenAnnouncements,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // 2x2 Management KPI Grid
                  Row(
                    children: [
                      Expanded(
                        child: MetricStatCard(
                          label: 'Campaigns',
                          value: '${campaigns.length}',
                          caption: 'Active cleanup drives',
                          icon: Icons.eco_rounded,
                          accentColor: AppColors.primary,
                          iconBackground: AppColors.mintTint,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: MetricStatCard(
                          label: 'Volunteers',
                          value: '${volunteers.length}',
                          caption: 'Registered members',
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
                          label: 'Complaints',
                          value: '$openComplaints',
                          caption: '${complaints.length} total filed',
                          icon: Icons.report_problem_outlined,
                          accentColor: AppColors.warningFg,
                          iconBackground: AppColors.warningBg,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: MetricStatCard(
                          label: 'Reports',
                          value: '$totalReports',
                          caption: 'Waste logs & reviews',
                          icon: Icons.assessment_outlined,
                          accentColor: AppColors.tealAccent,
                          iconBackground: const Color(0xFFCCFBF1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Section switcher
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SegmentedButton<_AdminTab>(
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
                          value: _AdminTab.campaigns,
                          label: Text('Campaigns'),
                        ),
                        ButtonSegment(
                          value: _AdminTab.volunteers,
                          label: Text('Volunteers'),
                        ),
                        ButtonSegment(
                          value: _AdminTab.complaints,
                          label: Text('Complaints'),
                        ),
                        ButtonSegment(
                          value: _AdminTab.reports,
                          label: Text('Reports'),
                        ),
                      ],
                      selected: {_tab},
                      onSelectionChanged: (selection) {
                        setState(() => _tab = selection.first);
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Dynamic management panel
                  switch (_tab) {
                    _AdminTab.campaigns => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Manage Campaigns (${campaigns.length})',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              TextButton(
                                onPressed: widget.onOpenProgress,
                                child: const Text(
                                  'View Progress',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ...campaigns.map(
                            (c) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                child: ListTile(
                                  onTap: () => widget.onOpenCampaignDetails(c),
                                  leading: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppColors.mintTint,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.eco_rounded,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  title: Text(
                                    c.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${c.dateLabel} · ${c.joinedCount}/${c.maxVolunteers} joined',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: secondary,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    _AdminTab.volunteers => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Manage Volunteers (${volunteers.length})',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              TextButton(
                                onPressed: widget.onOpenAttendance,
                                child: const Text(
                                  'Attendance',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ...volunteers.map(
                            (v) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: AppColors.primary,
                                    child: Text(
                                      v.initials,
                                      style: const TextStyle(
                                        color: AppColors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    v.name,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${v.phoneNumber} · ${v.email}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: secondary,
                                    ),
                                  ),
                                  trailing: IconButton(
                                    tooltip: 'Assign task',
                                    onPressed: widget.onOpenTaskAssignment,
                                    icon: const Icon(
                                      Icons.add_task_rounded,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    _AdminTab.complaints => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Manage Complaints (${complaints.length})',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 10),
                          ...complaints.map((report) {
                            final nextStatus = switch (report.status) {
                              ComplaintStatus.submitted =>
                                ComplaintStatus.inReview,
                              ComplaintStatus.inReview =>
                                ComplaintStatus.resolved,
                              ComplaintStatus.resolved =>
                                ComplaintStatus.submitted,
                            };
                            final actionText = switch (report.status) {
                              ComplaintStatus.submitted => 'Review',
                              ComplaintStatus.inReview => 'Resolve',
                              ComplaintStatus.resolved => 'Reopen',
                            };
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              report.title,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: report.status ==
                                                      ComplaintStatus.resolved
                                                  ? AppColors.mintTint
                                                  : AppColors.warningBg,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              report.status.label,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: report.status ==
                                                        ComplaintStatus.resolved
                                                    ? AppColors.primaryDark
                                                    : AppColors.warningFg,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${report.location} · ${report.severity.label} severity',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: secondary,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          onPressed: () {
                                            widget.complaintService
                                                .updateStatus(
                                              report.id,
                                              nextStatus,
                                            );
                                          },
                                          child: Text(
                                            actionText,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    _AdminTab.reports => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Operational Reports',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 10),
                          if (widget.onOpenCampaignReport != null) ...[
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
                                    Icons.summarize_outlined,
                                    color: AppColors.white,
                                  ),
                                ),
                                title: const Text(
                                  'Full Campaign Report',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                                subtitle: const Text(
                                  'Activities, volunteers, complaints & logs',
                                  style: TextStyle(fontSize: 12),
                                ),
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
                                onTap: widget.onOpenCampaignReport,
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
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
                                'Waste Collection Report',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              subtitle: Text(
                                '${widget.wasteService.totalCollectedKg.toStringAsFixed(0)} kg logged across ${widget.wasteService.allEntries.length} entries',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing:
                                  const Icon(Icons.chevron_right_rounded),
                              onTap: widget.onOpenWasteTracking,
                            ),
                          ),
                          const SizedBox(height: 10),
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
                                'Campaign Progress Report',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              subtitle: Text(
                                '${(widget.campaignService.taskCompletionRate * 100).round()}% of tasks completed',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing:
                                  const Icon(Icons.chevron_right_rounded),
                              onTap: widget.onOpenProgress,
                            ),
                          ),
                          const SizedBox(height: 10),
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
                                  Icons.star_rounded,
                                  color: AppColors.warningFg,
                                ),
                              ),
                              title: const Text(
                                'Volunteer Feedback Report',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              subtitle: Text(
                                '${widget.feedbackService.averageRating.toStringAsFixed(1)} / 5.0 avg from ${widget.feedbackService.allFeedback.length} review(s)',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing:
                                  const Icon(Icons.chevron_right_rounded),
                              onTap: widget.onOpenFeedback,
                            ),
                          ),
                        ],
                      ),
                  },
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HeroActionButton extends StatelessWidget {
  const _HeroActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: AppColors.primaryDark),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
