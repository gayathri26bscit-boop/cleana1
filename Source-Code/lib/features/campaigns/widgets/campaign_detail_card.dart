import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/cleanup_campaign.dart';
import '../../../shared/widgets/campaign_banner.dart';

/// Rich cleanup campaign card showing banner artwork, description, metadata, and Participate button.
class CampaignDetailCard extends StatelessWidget {
  const CampaignDetailCard({
    super.key,
    required this.campaign,
    required this.onToggleParticipate,
    required this.onToggleBookmark,
    this.onTap,
  });

  final CleanupCampaign campaign;
  final VoidCallback onToggleParticipate;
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
        borderRadius: BorderRadius.circular(22),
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
              height: 126,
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
                  const SizedBox(height: 6),
                  Text(
                    campaign.description.isNotEmpty
                        ? campaign.description
                        : 'Join local volunteers to clean up ${campaign.location} and leave the space greener for everyone.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: secondaryText,
                    ),
                  ),
                  const SizedBox(height: 10),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '${campaign.joinedCount} / ${campaign.maxVolunteers} participating',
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
                        '${campaign.fillPercent}% full',
                        style: TextStyle(fontSize: 12, color: secondaryText),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: campaign.fillProgress,
                      minHeight: 7,
                      backgroundColor: isDark
                          ? AppColors.darkSurface
                          : AppColors.fieldFill,
                      valueColor: const AlwaysStoppedAnimation(
                        AppColors.emerald,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: campaign.isJoined
                        ? OutlinedButton.icon(
                            onPressed: onToggleParticipate,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.mintTint,
                              foregroundColor: AppColors.primaryDark,
                              side: const BorderSide(color: AppColors.softMint),
                            ),
                            icon: const Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                            ),
                            label: const Text('Participating'),
                          )
                        : FilledButton.icon(
                            onPressed: onToggleParticipate,
                            icon: const Icon(
                              Icons.volunteer_activism_outlined,
                              size: 18,
                            ),
                            label: const Text('Participate'),
                          ),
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
