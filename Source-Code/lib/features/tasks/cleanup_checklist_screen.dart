import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../services/campaign_service.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../dashboard/widgets/add_task_sheet.dart';

enum _ChecklistFilter { all, completed, pending }

/// Interactive checklist screen for cleanup activities with completed and pending indicators.
class CleanupChecklistScreen extends StatefulWidget {
  const CleanupChecklistScreen({
    super.key,
    required this.campaignService,
  });

  final CampaignService campaignService;

  @override
  State<CleanupChecklistScreen> createState() => _CleanupChecklistScreenState();
}

class _CleanupChecklistScreenState extends State<CleanupChecklistScreen> {
  String? _selectedCampaignId;
  _ChecklistFilter _statusFilter = _ChecklistFilter.all;

  void _openAddActivity() {
    final service = widget.campaignService;
    AddTaskSheet.show(
      context,
      campaigns: service.allCampaigns,
      initialCampaignId: _selectedCampaignId,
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
          ..showSnackBar(
            SnackBar(content: Text('Added checklist activity "$title"')),
          );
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
        final secondary =
            isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

        final scopedTasks = _selectedCampaignId == null
            ? service.allTasks
            : service.allTasks
                .where((t) => t.campaignId == _selectedCampaignId)
                .toList();

        final completedCount = scopedTasks.where((t) => t.isCompleted).length;
        final pendingCount = scopedTasks.length - completedCount;
        final progress = scopedTasks.isEmpty
            ? 0.0
            : (completedCount / scopedTasks.length).clamp(0.0, 1.0);
        final pct = (progress * 100).round();

        final visibleTasks = switch (_statusFilter) {
          _ChecklistFilter.all => scopedTasks,
          _ChecklistFilter.completed =>
            scopedTasks.where((t) => t.isCompleted).toList(),
          _ChecklistFilter.pending =>
            scopedTasks.where((t) => !t.isCompleted).toList(),
        };

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cleanup Checklist',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  'Track completed & pending activities',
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
                onPressed: _openAddActivity,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'Add',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                children: [
                  // Progress & status indicator summary card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Checklist Progress',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.mintTint,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '$pct% Done',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              backgroundColor: isDark
                                  ? AppColors.darkSurface
                                  : AppColors.fieldFill,
                              valueColor: const AlwaysStoppedAnimation(
                                AppColors.emerald,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _IndicatorPill(
                                  icon: Icons.check_circle_rounded,
                                  label: 'Completed',
                                  count: completedCount,
                                  color: AppColors.tealAccent,
                                  background: const Color(0xFFCCFBF1),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _IndicatorPill(
                                  icon: Icons.pending_actions_rounded,
                                  label: 'Pending',
                                  count: pendingCount,
                                  color: AppColors.warningFg,
                                  background: AppColors.warningBg,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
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
                        ...service.allCampaigns.map(
                          (campaign) => Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: _ScopeChip(
                              label: campaign.title,
                              selected: _selectedCampaignId == campaign.id,
                              onTap: () => setState(
                                () => _selectedCampaignId = campaign.id,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Status segmented filter
                  SegmentedButton<_ChecklistFilter>(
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
                        value: _ChecklistFilter.all,
                        label: Text('All (${scopedTasks.length})'),
                      ),
                      ButtonSegment(
                        value: _ChecklistFilter.completed,
                        label: Text('Completed ($completedCount)'),
                      ),
                      ButtonSegment(
                        value: _ChecklistFilter.pending,
                        label: Text('Pending ($pendingCount)'),
                      ),
                    ],
                    selected: {_statusFilter},
                    onSelectionChanged: (selection) {
                      setState(() => _statusFilter = selection.first);
                    },
                  ),
                  const SizedBox(height: 14),
                  // Checklist activity items
                  if (visibleTasks.isEmpty)
                    EmptyStateView(
                      icon: Icons.checklist_rounded,
                      title: 'No activities here',
                      message:
                          'Try switching status filters or add a new cleanup activity.',
                      actionLabel: 'Add Activity',
                      onAction: _openAddActivity,
                    )
                  else
                    ...visibleTasks.map((task) {
                      final done = task.isCompleted;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          color: done
                              ? (isDark
                                  ? const Color(0xFF13261C)
                                  : AppColors.mintSurface)
                              : (isDark ? AppColors.darkCard : AppColors.white),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(
                              color: done
                                  ? AppColors.softMint
                                  : (isDark
                                      ? AppColors.darkBorder
                                      : AppColors.borderLight),
                            ),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => service.toggleTaskCompleted(task.id),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 1),
                                    child: Icon(
                                      done
                                          ? Icons.check_box_rounded
                                          : Icons.check_box_outline_blank_rounded,
                                      size: 24,
                                      color: done
                                          ? AppColors.primary
                                          : AppColors.warningFg,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          task.title,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            decoration: done
                                                ? TextDecoration.lineThrough
                                                : null,
                                            color: done
                                                ? secondary
                                                : (isDark
                                                    ? AppColors.darkTextPrimary
                                                    : AppColors.textPrimary),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${service.campaignTitleById(task.campaignId)} · ${task.assigneeName} · ${task.dueLabel}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: secondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: done
                                          ? const Color(0xFFCCFBF1)
                                          : AppColors.warningBg,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      done ? 'Completed' : 'Pending',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: done
                                            ? AppColors.tealAccent
                                            : AppColors.warningFg,
                                      ),
                                    ),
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

class _IndicatorPill extends StatelessWidget {
  const _IndicatorPill({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String label;
  final int count;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '$label: $count',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: color,
              ),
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
