import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/cleanup_task.dart';
import '../../../models/volunteer_profile.dart';

/// Card displaying a volunteer's name, contact details, assigned tasks, and quick actions.
class VolunteerCard extends StatelessWidget {
  const VolunteerCard({
    super.key,
    required this.volunteer,
    required this.assignedTasks,
    required this.campaignTitleResolver,
    required this.preferredCampaignTitle,
    required this.onToggleTask,
    required this.onAssignTask,
  });

  final VolunteerProfile volunteer;
  final List<CleanupTask> assignedTasks;
  final String Function(String campaignId) campaignTitleResolver;
  final String? preferredCampaignTitle;
  final ValueChanged<String> onToggleTask;
  final VoidCallback onAssignTask;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final completedCount = assignedTasks.where((t) => t.isCompleted).length;
    final pendingCount = assignedTasks.length - completedCount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Volunteer header row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    volunteer.initials,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        volunteer.name,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      if (preferredCampaignTitle != null) ...[
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.mintTint,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            preferredCampaignTitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: pendingCount > 0
                        ? AppColors.warningBg
                        : AppColors.mintSurface,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    pendingCount > 0
                        ? '$pendingCount pending'
                        : 'All done',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: pendingCount > 0
                          ? AppColors.warningFg
                          : AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Contact details strip
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.sageCanvas,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.borderLight,
                ),
              ),
              child: Column(
                children: [
                  _ContactRow(
                    icon: Icons.email_outlined,
                    text: volunteer.email,
                  ),
                  const SizedBox(height: 6),
                  _ContactRow(
                    icon: Icons.phone_outlined,
                    text: volunteer.phoneNumber,
                  ),
                  const SizedBox(height: 6),
                  _ContactRow(
                    icon: Icons.location_on_outlined,
                    text: volunteer.address,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Assigned tasks section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Assigned Tasks (${assignedTasks.length})',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.primaryDark,
                  ),
                ),
                TextButton.icon(
                  onPressed: onAssignTask,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.add_task_rounded, size: 16),
                  label: const Text(
                    'Assign',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (assignedTasks.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'No tasks assigned yet. Tap Assign to add one.',
                  style: TextStyle(fontSize: 12, color: secondary),
                ),
              )
            else
              ...assignedTasks.map(
                (task) => InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onToggleTask(task.id),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          task.isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 19,
                          color: task.isCompleted
                              ? AppColors.tealAccent
                              : AppColors.warningFg,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: task.isCompleted
                                      ? secondary
                                      : (isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.textPrimary),
                                ),
                              ),
                              Text(
                                '${campaignTitleResolver(task.campaignId)} · ${task.dueLabel}',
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
              ),
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: AppColors.emerald),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color:
                  isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
