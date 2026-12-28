import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/cleanup_campaign.dart';
import '../../services/campaign_service.dart';
import '../../services/waste_service.dart';

enum _ProgressFilter { all, onTrack, needsPush }

/// Tracks per-campaign completion percentages across volunteers, tasks, and waste collected.
class CampaignProgressScreen extends StatefulWidget {
  const CampaignProgressScreen({
    super.key,
    required this.campaignService,
    required this.wasteService,
    required this.onOpenDetails,
  });

  final CampaignService campaignService;
  final WasteService wasteService;
  final ValueChanged<CleanupCampaign> onOpenDetails;

  @override
  State<CampaignProgressScreen> createState() => _CampaignProgressScreenState();
}

class _CampaignProgressScreenState extends State<CampaignProgressScreen> {
  _ProgressFilter _filter = _ProgressFilter.all;

  ({
    CleanupCampaign campaign,
    double volunteerRatio,
    double taskRatio,
    int completedTasks,
    int totalTasks,
    double wasteRatio,
    double collectedKg,
    double targetKg,
    double overallRatio,
  }) _computeMetrics(CleanupCampaign campaign) {
    final volunteerRatio = campaign.fillProgress;

    final tasks = widget.campaignService.allTasks
        .where((t) => t.campaignId == campaign.id)
        .toList();
    final completedTasks = tasks.where((t) => t.isCompleted).length;
    final taskRatio =
        tasks.isEmpty ? 0.0 : (completedTasks / tasks.length).clamp(0.0, 1.0);

    final collectedKg = widget.wasteService.collectedForCampaign(campaign.id);
    final targetKg = widget.wasteService.targetForCampaign(campaign.id);
    final wasteRatio =
        targetKg <= 0 ? 0.0 : (collectedKg / targetKg).clamp(0.0, 1.0);

    final overallRatio = ((volunteerRatio + taskRatio + wasteRatio) / 3)
        .clamp(0.0, 1.0);

    return (
      campaign: campaign,
      volunteerRatio: volunteerRatio,
      taskRatio: taskRatio,
      completedTasks: completedTasks,
      totalTasks: tasks.length,
      wasteRatio: wasteRatio,
      collectedKg: collectedKg,
      targetKg: targetKg,
      overallRatio: overallRatio,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.campaignService,
        widget.wasteService,
      ]),
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final secondary =
            isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

        final allMetrics = widget.campaignService.allCampaigns
            .map(_computeMetrics)
            .toList()
          ..sort((a, b) => b.overallRatio.compareTo(a.overallRatio));

        final avgOverall = allMetrics.isEmpty
            ? 0.0
            : allMetrics.fold<double>(0, (sum, m) => sum + m.overallRatio) /
                allMetrics.length;
        final avgPct = (avgOverall * 100).round();
        final onTrackCount =
            allMetrics.where((m) => m.overallRatio >= 0.7).length;

        final visible = switch (_filter) {
          _ProgressFilter.all => allMetrics,
          _ProgressFilter.onTrack =>
            allMetrics.where((m) => m.overallRatio >= 0.7).toList(),
          _ProgressFilter.needsPush =>
            allMetrics.where((m) => m.overallRatio < 0.7).toList(),
        };

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Campaign Progress',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  'Completion bars & live percentages',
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
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                children: [
                  // Overall Progress Hero Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'Overall Progress',
                                style: TextStyle(
                                  color: AppColors.mintSurface,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '$onTrackCount of ${allMetrics.length} on track',
                              style: const TextStyle(
                                color: AppColors.mintTint,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '$avgPct%',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Average completion across volunteers, tasks & waste targets',
                          style: TextStyle(
                            color: AppColors.mintTint,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: avgOverall,
                            minHeight: 9,
                            backgroundColor:
                                AppColors.white.withValues(alpha: 0.2),
                            valueColor: const AlwaysStoppedAnimation(
                              AppColors.softMint,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Filter control
                  SegmentedButton<_ProgressFilter>(
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    segments: [
                      ButtonSegment(
                        value: _ProgressFilter.all,
                        label: Text('All (${allMetrics.length})'),
                      ),
                      ButtonSegment(
                        value: _ProgressFilter.onTrack,
                        label: Text('70%+ ($onTrackCount)'),
                      ),
                      ButtonSegment(
                        value: _ProgressFilter.needsPush,
                        label: Text(
                          'Under 70% (${allMetrics.length - onTrackCount})',
                        ),
                      ),
                    ],
                    selected: {_filter},
                    onSelectionChanged: (selection) {
                      setState(() => _filter = selection.first);
                    },
                  ),
                  const SizedBox(height: 14),
                  if (visible.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No campaigns in this progress tier right now.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: secondary),
                        ),
                      ),
                    )
                  else
                    ...visible.map((m) {
                      final campaign = m.campaign;
                      final overallPct = (m.overallRatio * 100).round();
                      final isOnTrack = m.overallRatio >= 0.7;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => widget.onOpenDetails(campaign),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              campaign.title,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${campaign.category.label} · ${campaign.location}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: secondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isOnTrack
                                              ? AppColors.mintTint
                                              : AppColors.warningBg,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          '$overallPct%',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w900,
                                            color: isOnTrack
                                                ? AppColors.primaryDark
                                                : AppColors.warningFg,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: m.overallRatio,
                                      minHeight: 9,
                                      backgroundColor: isDark
                                          ? AppColors.darkSurface
                                          : AppColors.fieldFill,
                                      valueColor: AlwaysStoppedAnimation(
                                        isOnTrack
                                            ? AppColors.primary
                                            : AppColors.warningFg,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  _SubProgressBar(
                                    label: 'Volunteers',
                                    detail:
                                        '${campaign.joinedCount}/${campaign.maxVolunteers}',
                                    ratio: m.volunteerRatio,
                                    color: AppColors.emerald,
                                  ),
                                  const SizedBox(height: 8),
                                  _SubProgressBar(
                                    label: 'Tasks',
                                    detail:
                                        '${m.completedTasks}/${m.totalTasks}',
                                    ratio: m.taskRatio,
                                    color: AppColors.tealAccent,
                                  ),
                                  const SizedBox(height: 8),
                                  _SubProgressBar(
                                    label: 'Waste Collected',
                                    detail:
                                        '${m.collectedKg.toStringAsFixed(0)}/${m.targetKg.toStringAsFixed(0)} kg',
                                    ratio: m.wasteRatio,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SubProgressBar extends StatelessWidget {
  const _SubProgressBar({
    required this.label,
    required this.detail,
    required this.ratio,
    required this.color,
  });

  final String label;
  final String detail;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pct = (ratio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
            ),
            Text(
              '$detail · $pct%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkTextPrimary : AppColors.primaryDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            backgroundColor:
                isDark ? AppColors.darkSurface : AppColors.fieldFill,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}
