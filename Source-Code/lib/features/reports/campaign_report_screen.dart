import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/complaint_report.dart';
import '../../services/campaign_service.dart';
import '../../services/complaint_service.dart';
import '../../services/feedback_service.dart';
import '../../services/volunteer_service.dart';
import '../../services/waste_service.dart';

/// Comprehensive campaign report page summarizing completed activities, volunteers, complaints, and logs.
class CampaignReportScreen extends StatefulWidget {
  const CampaignReportScreen({
    super.key,
    required this.campaignService,
    required this.volunteerService,
    required this.complaintService,
    required this.wasteService,
    required this.feedbackService,
  });

  final CampaignService campaignService;
  final VolunteerService volunteerService;
  final ComplaintService complaintService;
  final WasteService wasteService;
  final FeedbackService feedbackService;

  @override
  State<CampaignReportScreen> createState() => _CampaignReportScreenState();
}

class _CampaignReportScreenState extends State<CampaignReportScreen> {
  String? _selectedCampaignId;

  Future<void> _copyReportSummary() async {
    final campaignName = _selectedCampaignId == null
        ? 'All Campaigns'
        : widget.campaignService.campaignTitleById(_selectedCampaignId!);
    final completedTasks = _scopedTasks().where((t) => t.isCompleted).length;
    final totalTasks = _scopedTasks().length;
    final volunteers = _scopedVolunteers().length;
    final complaints = widget.complaintService.allReports.length;
    final wasteKg = _scopedWasteKg().toStringAsFixed(0);
    final avgRating = widget.feedbackService.averageRating.toStringAsFixed(1);

    final summary = '''
Cleana Campaign Report — $campaignName
Completed Activities: $completedTasks / $totalTasks
Volunteers: $volunteers
Complaints Filed: $complaints (${widget.complaintService.openReportsCount} open)
Waste Collected: $wasteKg kg
Average Volunteer Rating: $avgRating / 5.0
''';
    await Clipboard.setData(ClipboardData(text: summary.trim()));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Report summary copied to clipboard.')),
      );
  }

  List<dynamic> _scopedTasks() {
    final all = widget.campaignService.allTasks;
    if (_selectedCampaignId == null) return all;
    return all.where((t) => t.campaignId == _selectedCampaignId).toList();
  }

  List<dynamic> _scopedVolunteers() {
    final all = widget.volunteerService.allVolunteers;
    if (_selectedCampaignId == null) return all;
    return all
        .where((v) => v.preferredCampaignId == _selectedCampaignId)
        .toList();
  }

  double _scopedWasteKg() {
    if (_selectedCampaignId == null) {
      return widget.wasteService.totalCollectedKg;
    }
    return widget.wasteService.collectedForCampaign(_selectedCampaignId!);
  }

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
        final tasks = _selectedCampaignId == null
            ? widget.campaignService.allTasks
            : widget.campaignService.allTasks
                .where((t) => t.campaignId == _selectedCampaignId)
                .toList();
        final completedActivities =
            tasks.where((t) => t.isCompleted).toList();

        final volunteers = _selectedCampaignId == null
            ? widget.volunteerService.allVolunteers
            : widget.volunteerService.allVolunteers
                .where((v) => v.preferredCampaignId == _selectedCampaignId)
                .toList();

        final complaints = widget.complaintService.allReports;
        final resolvedComplaints = complaints
            .where((c) => c.status == ComplaintStatus.resolved)
            .length;
        final openComplaints = complaints.length - resolvedComplaints;

        final wasteEntries = _selectedCampaignId == null
            ? widget.wasteService.allEntries
            : widget.wasteService.allEntries
                .where((e) => e.campaignId == _selectedCampaignId)
                .toList();
        final wasteKg = _scopedWasteKg();

        final feedback = _selectedCampaignId == null
            ? widget.feedbackService.allFeedback
            : widget.feedbackService.allFeedback
                .where((f) => f.campaignId == _selectedCampaignId)
                .toList();
        final avgRating = feedback.isEmpty
            ? 0.0
            : feedback.fold<int>(0, (sum, f) => sum + f.rating) /
                feedback.length;

        final scopeTitle = _selectedCampaignId == null
            ? 'All Cleanup Campaigns'
            : widget.campaignService.campaignTitleById(_selectedCampaignId!);

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Campaign Report',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  'Activities, volunteers, complaints & reports',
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
              TextButton.icon(
                onPressed: _copyReportSummary,
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text(
                  'Export',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: ResponsiveContainer(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                context.responsivePadding,
                16,
                context.responsivePadding,
                36,
              ),
              children: [
                // Campaign scope filter strip
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _ScopeChip(
                        label: 'All Campaigns',
                        selected: _selectedCampaignId == null,
                        onTap: () =>
                            setState(() => _selectedCampaignId = null),
                      ),
                      ...campaigns.map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: _ScopeChip(
                            label: c.title,
                            selected: _selectedCampaignId == c.id,
                            onTap: () =>
                                setState(() => _selectedCampaignId = c.id),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Executive Summary Banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: AppColors.heroGradient,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'EXECUTIVE SUMMARY',
                        style: TextStyle(
                          color: AppColors.softMint,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        scopeTitle,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ResponsiveGrid(
                        columns: context.gridColumns(
                          mobile: 2,
                          tablet: 4,
                          desktop: 4,
                        ),
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _SummaryPill(
                            value: '${completedActivities.length}',
                            label: 'Done Tasks',
                          ),
                          _SummaryPill(
                            value: '${volunteers.length}',
                            label: 'Volunteers',
                          ),
                          _SummaryPill(
                            value: '${complaints.length}',
                            label: 'Complaints',
                          ),
                          _SummaryPill(
                            value: '${wasteKg.toStringAsFixed(0)}kg',
                            label: 'Waste',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ResponsiveGrid(
                  columns: context.gridColumns(
                    mobile: 1,
                    tablet: 2,
                    desktop: 2,
                  ),
                  spacing: 16,
                  runSpacing: 18,
                  children: [
                    // Section 1: Completed Activities
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SectionHeading(
                          icon: Icons.task_alt_rounded,
                          title: 'Completed Activities',
                          badge:
                              '${completedActivities.length} / ${tasks.length}',
                        ),
                        const SizedBox(height: 8),
                        if (completedActivities.isEmpty)
                          const Card(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                'No completed activities for this scope yet.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          )
                        else
                          ...completedActivities.map(
                            (task) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Card(
                                child: ListTile(
                                  leading: const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.tealAccent,
                                  ),
                                  title: Text(
                                    task.title,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${task.assigneeName} · ${widget.campaignService.campaignTitleById(task.campaignId)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: secondary,
                                    ),
                                  ),
                                  trailing: Text(
                                    task.dueLabel,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    // Section 2: Volunteers
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SectionHeading(
                          icon: Icons.groups_rounded,
                          title: 'Volunteers',
                          badge: '${volunteers.length} listed',
                        ),
                        const SizedBox(height: 8),
                        if (volunteers.isEmpty)
                          const Card(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                'No volunteers linked to this campaign yet.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          )
                        else
                          ...volunteers.map(
                            (vol) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: AppColors.mintTint,
                                    child: Text(
                                      vol.initials,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    vol.name,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${vol.phoneNumber} · ${vol.email}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: secondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    // Section 3: Complaints
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SectionHeading(
                          icon: Icons.report_problem_outlined,
                          title: 'Complaints',
                          badge:
                              '$openComplaints open · $resolvedComplaints resolved',
                        ),
                        const SizedBox(height: 8),
                        ...complaints.map(
                          (report) {
                            final resolved =
                                report.status == ComplaintStatus.resolved;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Card(
                                child: ListTile(
                                  leading: Icon(
                                    resolved
                                        ? Icons.verified_outlined
                                        : Icons.warning_amber_rounded,
                                    color: resolved
                                        ? AppColors.tealAccent
                                        : AppColors.warningFg,
                                  ),
                                  title: Text(
                                    report.title,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${report.location} · ${report.severity.label} severity',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: secondary,
                                    ),
                                  ),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: resolved
                                          ? AppColors.mintTint
                                          : AppColors.warningBg,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      report.status.label,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: resolved
                                            ? AppColors.primaryDark
                                            : AppColors.warningFg,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    // Section 4: Waste & Feedback Reports
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SectionHeading(
                          icon: Icons.assessment_outlined,
                          title: 'Waste & Feedback Reports',
                          badge:
                              '${wasteEntries.length} logs · ${feedback.length} reviews',
                        ),
                        const SizedBox(height: 8),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        '${wasteKg.toStringAsFixed(0)} kg',
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      Text(
                                        'Waste Logged',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: secondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 40,
                                  color: isDark
                                      ? AppColors.darkBorder
                                      : AppColors.borderLight,
                                ),
                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        feedback.isEmpty
                                            ? '—'
                                            : '${avgRating.toStringAsFixed(1)} / 5',
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.emerald,
                                        ),
                                      ),
                                      Text(
                                        'Avg Rating',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: secondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (feedback.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          ...feedback.take(2).map(
                                (fb) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Card(
                                    child: ListTile(
                                      leading: const Icon(
                                        Icons.star_rounded,
                                        color: Color(0xFFF59E0B),
                                      ),
                                      title: Text(
                                        '${fb.volunteerName} · ${fb.rating}/5',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      subtitle: Text(
                                        fb.comment,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: secondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                        ],
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.icon,
    required this.title,
    required this.badge,
  });

  final IconData icon;
  final String title;
  final String badge;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: AppColors.primary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.mintTint,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            badge,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.mintTint,
              fontSize: 11,
            ),
          ),
        ],
      ),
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
