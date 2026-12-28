import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/cleanup_campaign.dart';
import '../../models/volunteer_profile.dart';
import '../../services/campaign_service.dart';
import '../../services/volunteer_service.dart';
import '../../shared/widgets/campaign_banner.dart';
import '../volunteers/volunteer_registration_screen.dart';

/// Full campaign details view showing event information, date, location, and volunteer details.
class CampaignDetailsScreen extends StatelessWidget {
  const CampaignDetailsScreen({
    super.key,
    required this.campaignId,
    required this.campaignService,
    required this.volunteerService,
    this.initialVolunteerName = '',
    this.initialVolunteerEmail = '',
  });

  final String campaignId;
  final CampaignService campaignService;
  final VolunteerService volunteerService;
  final String initialVolunteerName;
  final String initialVolunteerEmail;

  CleanupCampaign? _findCampaign() {
    for (final c in campaignService.allCampaigns) {
      if (c.id == campaignId) return c;
    }
    return null;
  }

  Future<void> _openVolunteerForm(
    BuildContext context,
    CleanupCampaign campaign,
  ) async {
    final profile = await Navigator.of(context).push<VolunteerProfile>(
      MaterialPageRoute(
        builder: (_) => VolunteerRegistrationScreen(
          volunteerService: volunteerService,
          campaigns: campaignService.allCampaigns,
          initialName: initialVolunteerName,
          initialEmail: initialVolunteerEmail,
        ),
      ),
    );
    if (profile == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Registered ${profile.name} as a volunteer!'),
        ),
      );
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([campaignService, volunteerService]),
      builder: (context, _) {
        final campaign = _findCampaign();
        if (campaign == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Campaign Details')),
            body: const Center(
              child: Text('This campaign is no longer available.'),
            ),
          );
        }

        final isDark = Theme.of(context).brightness == Brightness.dark;
        final secondary =
            isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
        final spotsLeft =
            (campaign.maxVolunteers - campaign.joinedCount).clamp(0, 999);
        final linkedVolunteers = volunteerService.allVolunteers
            .where((v) => v.preferredCampaignId == campaign.id)
            .toList();
        final campaignTasks = campaignService.allTasks
            .where((t) => t.campaignId == campaign.id)
            .toList();
        final completedTasks =
            campaignTasks.where((t) => t.isCompleted).length;
        final pendingTasks = campaignTasks.length - completedTasks;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Campaign Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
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
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.only(bottom: 108),
                children: [
                  // Hero banner image with category scene & bookmark toggle
                  CampaignBanner(
                    badgeLabel: campaign.badgeLabel,
                    category: campaign.category,
                    isFeatured: campaign.isFeatured,
                    isBookmarked: campaign.isBookmarked,
                    height: 196,
                    onBookmarkTap: () async {
                      await campaignService.toggleBookmark(campaign.id);
                      if (!context.mounted) return;
                      final updated = _findCampaign();
                      _showSnack(
                        context,
                        (updated?.isBookmarked ?? false)
                            ? 'Saved to bookmarks'
                            : 'Removed from bookmarks',
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Event Information Card
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.mintTint,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        campaign.category.label,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      'Hosted by ${campaign.hostName}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: secondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  campaign.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Event Information',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  campaign.description.isNotEmpty
                                      ? campaign.description
                                      : 'Join local volunteers to clean up ${campaign.location}. Bring comfortable footwear and a reusable water bottle.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.5,
                                    color: secondary,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _QuickFactPill(
                                        label: 'Status',
                                        value: campaign.badgeLabel,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _QuickFactPill(
                                        label: 'Open Spots',
                                        value: '$spotsLeft left',
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _QuickFactPill(
                                        label: 'Tasks',
                                        value:
                                            '$completedTasks/${campaignTasks.length} done',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Date & Location Card
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Date & Location',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 14),
                                _DetailInfoRow(
                                  icon: Icons.calendar_today_rounded,
                                  label: 'Date & Time',
                                  value: campaign.dateLabel,
                                ),
                                const SizedBox(height: 12),
                                _DetailInfoRow(
                                  icon: Icons.location_on_outlined,
                                  label: 'Location',
                                  value: campaign.location,
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.darkSurface
                                        : AppColors.mintSurface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isDark
                                          ? AppColors.darkBorder
                                          : AppColors.borderLight,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.pin_drop_outlined,
                                        size: 18,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Meet 10 minutes early at the main entrance check-in desk.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: secondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Volunteer Details Card
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Volunteer Details',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                              fontWeight: FontWeight.w800),
                                    ),
                                    Text(
                                      '${campaign.joinedCount} / ${campaign.maxVolunteers}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: campaign.fillProgress,
                                    minHeight: 8,
                                    backgroundColor: isDark
                                        ? AppColors.darkSurface
                                        : AppColors.fieldFill,
                                    valueColor: const AlwaysStoppedAnimation(
                                      AppColors.emerald,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${campaign.fillPercent}% filled · $pendingTasks pending task(s) assigned',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: secondary,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _VolunteerRow(
                                  initials: _initialsFor(campaign.hostName),
                                  name: campaign.hostName,
                                  subtitle: 'Campaign Lead & Organizer',
                                  badge: 'Host',
                                ),
                                ...linkedVolunteers.map(
                                  (vol) => Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: _VolunteerRow(
                                      initials: vol.initials,
                                      name: vol.name,
                                      subtitle:
                                          '${vol.phoneNumber} · ${vol.email}',
                                      badge: 'Registered',
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      _openVolunteerForm(context, campaign),
                                  icon: const Icon(
                                    Icons.volunteer_activism_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Register as Volunteer'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.white,
              border: Border(
                top: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.borderLight,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${campaign.joinedCount}/${campaign.maxVolunteers} joined',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        spotsLeft == 0 ? 'Campaign full' : '$spotsLeft spots left',
                        style: TextStyle(fontSize: 12, color: secondary),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: campaign.isJoined
                        ? OutlinedButton.icon(
                            onPressed: () async {
                              await campaignService.toggleJoin(campaign.id);
                              if (!context.mounted) return;
                              _showSnack(
                                context,
                                'Removed participation from "${campaign.title}"',
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.mintTint,
                              foregroundColor: AppColors.primaryDark,
                              side: const BorderSide(color: AppColors.softMint),
                            ),
                            icon: const Icon(Icons.check_circle_rounded,
                                size: 18),
                            label: const Text('Participating'),
                          )
                        : FilledButton.icon(
                            onPressed: () async {
                              await campaignService.toggleJoin(campaign.id);
                              if (!context.mounted) return;
                              _showSnack(
                                context,
                                'You are now participating in "${campaign.title}"',
                              );
                            },
                            icon: const Icon(Icons.volunteer_activism_outlined,
                                size: 18),
                            label: const Text('Participate'),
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

  static String _initialsFor(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'CL';
    if (parts.length == 1) {
      final word = parts.first;
      return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}

class _QuickFactPill extends StatelessWidget {
  const _QuickFactPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.sageCanvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.borderLight,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkTextPrimary : AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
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

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.mintTint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primary, size: 19),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VolunteerRow extends StatelessWidget {
  const _VolunteerRow({
    required this.initials,
    required this.name,
    required this.subtitle,
    required this.badge,
  });

  final String initials;
  final String name;
  final String subtitle;
  final String badge;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        CircleAvatar(
          radius: 19,
          backgroundColor: AppColors.mintTint,
          child: Text(
            initials,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.mintSurface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Text(
            badge,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
