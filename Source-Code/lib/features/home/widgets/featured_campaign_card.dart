import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/cleanup_campaign.dart';
import '../../../shared/widgets/campaign_banner.dart';

/// Highlighted campaign card with landscape artwork, progress bar, and Join CTA.
class FeaturedCampaignCard extends StatelessWidget {
  const FeaturedCampaignCard({
    super.key,
    required this.campaign,
    required this.onToggleJoin,
    required this.onToggleBookmark,
    this.onTap,
  });

  final CleanupCampaign campaign;
  final VoidCallback onToggleJoin;
  final VoidCallback onToggleBookmark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.borderLight,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CampaignBanner(
              badgeLabel: campaign.badgeLabel,
              category: campaign.category,
              isFeatured: campaign.isFeatured,
              isBookmarked: campaign.isBookmarked,
              onBookmarkTap: onToggleBookmark,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.mintTint,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            campaign.category.label,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'by ${campaign.hostName}',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: secondaryText),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    campaign.title,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (campaign.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      campaign.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: secondaryText,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        size: 14,
                        color: AppColors.emerald,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          campaign.dateLabel,
                          style: TextStyle(fontSize: 12, color: secondaryText),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: AppColors.emerald,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          campaign.location,
                          style: TextStyle(fontSize: 12, color: secondaryText),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    '${campaign.joinedCount} / ${campaign.maxVolunteers} joined',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.primaryDark,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${campaign.fillPercent}%',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: secondaryText,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: campaign.fillProgress,
                                minHeight: 6,
                                backgroundColor: isDark
                                    ? AppColors.darkSurface
                                    : AppColors.fieldFill,
                                valueColor: const AlwaysStoppedAnimation(
                                  AppColors.emerald,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      campaign.isJoined
                          ? OutlinedButton(
                              onPressed: onToggleJoin,
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(104, 42),
                                backgroundColor: AppColors.mintTint,
                                foregroundColor: AppColors.primaryDark,
                                side: const BorderSide(
                                  color: AppColors.softMint,
                                ),
                              ),
                              child: const Text('Joined ✓'),
                            )
                          : FilledButton(
                              onPressed: onToggleJoin,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(104, 42),
                              ),
                              child: const Text('Join Drive'),
                            ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
