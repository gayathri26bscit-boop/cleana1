import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/cleanup_campaign.dart';

/// Compact campaign row card used in the Upcoming Near You feed.
class CampaignListTile extends StatelessWidget {
  const CampaignListTile({
    super.key,
    required this.campaign,
    required this.onToggleJoin,
    this.onTap,
  });

  final CleanupCampaign campaign;
  final VoidCallback onToggleJoin;
  final VoidCallback? onTap;

  IconData _iconForCategory(CampaignCategory category) => switch (category) {
    CampaignCategory.beach => Icons.waves_rounded,
    CampaignCategory.park => Icons.park_rounded,
    CampaignCategory.river => Icons.water_rounded,
    CampaignCategory.street => Icons.location_city_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.mintTint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _iconForCategory(campaign.category),
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      campaign.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      campaign.dateLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: secondary),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${campaign.joinedCount}/${campaign.maxVolunteers} joined · ${campaign.category.label}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              campaign.isJoined
                  ? OutlinedButton(
                      onPressed: onToggleJoin,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(74, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        backgroundColor: AppColors.mintTint,
                        foregroundColor: AppColors.primaryDark,
                        side: const BorderSide(color: AppColors.softMint),
                      ),
                      child: const Text('Joined ✓'),
                    )
                  : FilledButton(
                      onPressed: onToggleJoin,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(68, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      child: const Text('Join'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
