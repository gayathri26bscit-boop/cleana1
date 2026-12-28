import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../models/cleanup_campaign.dart';
import '../../../models/user_account.dart';
import '../../../services/campaign_service.dart';
import '../../../shared/widgets/cleana_logo.dart';
import '../../../shared/widgets/empty_state_view.dart';
import 'widgets/campaign_list_tile.dart';
import 'widgets/featured_campaign_card.dart';
import 'widgets/impact_hero_card.dart';
import 'widgets/quick_action_row.dart';

/// Main Cleana community cleanup dashboard screen.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.campaignService,
    required this.user,
    required this.onCreateCampaign,
    required this.onRegisterVolunteer,
    required this.onOpenDetails,
    required this.onOpenTab,
    this.onOpenSchedule,
    this.onOpenNotifications,
    this.onReportComplaint,
    this.unreadNotificationCount = 0,
  });

  final CampaignService campaignService;
  final UserAccount? user;
  final VoidCallback onCreateCampaign;
  final VoidCallback onRegisterVolunteer;
  final ValueChanged<CleanupCampaign> onOpenDetails;
  final ValueChanged<int> onOpenTab;
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onReportComplaint;
  final int unreadNotificationCount;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final _upcomingKey = GlobalKey();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _scrollToUpcoming() {
    final ctx = _upcomingKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.campaignService,
      builder: (context, _) {
        final service = widget.campaignService;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final featured = service.featuredCampaign;
        final upcoming = service.upcomingCampaigns;
        final displayName = widget.user?.displayName ?? 'Volunteer';

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                color: isDark ? AppColors.darkBorder : AppColors.borderLight,
              ),
            ),
            title: Row(
              children: [
                const CleanaLogo(
                  size: 34,
                  borderRadius: 10,
                  backgroundColor: AppColors.mintTint,
                  iconColor: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.appName,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.primaryDark,
                          height: 1.05,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          service.cycleLocation();
                          _showSnack(
                            'Showing drives near ${service.activeLocation}',
                          );
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 13,
                              color: AppColors.emerald,
                            ),
                            const SizedBox(width: 2),
                            Flexible(
                              child: Text(
                                service.activeLocation,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              if (widget.onOpenSchedule != null)
                IconButton(
                  tooltip: 'Cleanup Schedule',
                  onPressed: widget.onOpenSchedule,
                  icon: const Icon(Icons.calendar_month_outlined),
                ),
              IconButton(
                tooltip: 'Notifications',
                onPressed: widget.onOpenNotifications ??
                    () => _showSnack(
                          'Reminder: Marina Beach Drive starts Sun 6:30 AM',
                        ),
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.notifications_none_rounded),
                    if (widget.unreadNotificationCount > 0)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.emerald,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${widget.unreadNotificationCount}',
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 14, left: 2),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => widget.onOpenTab(3),
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      widget.user?.initials ?? 'CL',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: ResponsiveContainer(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                // Rounded white greeting & search header
                Container(
                  padding: EdgeInsets.fromLTRB(
                    context.responsivePadding,
                    14,
                    context.responsivePadding,
                    18,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.white,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryDark
                            .withValues(alpha: isDark ? 0.2 : 0.06),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_greeting()}, $displayName',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ready to make your neighborhood cleaner today?',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: service.setSearchQuery,
                              decoration: InputDecoration(
                                hintText: 'Search drives, parks, beaches...',
                                prefixIcon: const Icon(
                                  Icons.search_rounded,
                                  size: 20,
                                ),
                                suffixIcon: _searchController.text.isEmpty
                                    ? null
                                    : IconButton(
                                        onPressed: () {
                                          _searchController.clear();
                                          service.setSearchQuery('');
                                        },
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 48,
                            width: 48,
                            child: IconButton.filled(
                              tooltip: 'Host new drive',
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: widget.onCreateCampaign,
                              icon: const Icon(Icons.tune_rounded),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    context.responsivePadding,
                    16,
                    context.responsivePadding,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (context.isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: ImpactHeroCard(
                                totalVolunteers: service.totalVolunteers,
                                monthlyProgress: service.monthlyGoalProgress,
                                onStartCampaign: widget.onCreateCampaign,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 5,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  QuickActionRow(
                                    onHost: widget.onCreateCampaign,
                                    onJoin: _scrollToUpcoming,
                                    onReport: widget.onReportComplaint ??
                                        () => _showSnack(
                                              'Spot Reporting will open in the Report flow.',
                                            ),
                                    onSquads: widget.onRegisterVolunteer,
                                  ),
                                  const SizedBox(height: 14),
                                  _EcoStreakCard(isDark: isDark),
                                ],
                              ),
                            ),
                          ],
                        )
                      else ...[
                        ImpactHeroCard(
                          totalVolunteers: service.totalVolunteers,
                          monthlyProgress: service.monthlyGoalProgress,
                          onStartCampaign: widget.onCreateCampaign,
                        ),
                        const SizedBox(height: 14),
                        QuickActionRow(
                          onHost: widget.onCreateCampaign,
                          onJoin: _scrollToUpcoming,
                          onReport: widget.onReportComplaint ??
                              () => _showSnack(
                                    'Spot Reporting will open in the Report flow.',
                                  ),
                          onSquads: widget.onRegisterVolunteer,
                        ),
                      ],
                      const SizedBox(height: 14),
                      // Category Filter Chips
                      SizedBox(
                        height: 38,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _CategoryChip(
                              label: 'All',
                              selected: service.selectedCategory == null,
                              onTap: () => service.setCategory(null),
                            ),
                            ...CampaignCategory.values.map(
                              (category) => Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: _CategoryChip(
                                  label: category.label,
                                  selected:
                                      service.selectedCategory == category,
                                  onTap: () => service.setCategory(category),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (featured != null) ...[
                        FeaturedCampaignCard(
                          campaign: featured,
                          onTap: () => widget.onOpenDetails(featured),
                          onToggleJoin: () async {
                            await service.toggleJoin(featured.id);
                            if (!context.mounted) return;
                            final joined = service.allCampaigns
                                .firstWhere((c) => c.id == featured.id)
                                .isJoined;
                            _showSnack(
                              joined
                                  ? 'Joined "${featured.title}"'
                                  : 'Left "${featured.title}"',
                            );
                          },
                          onToggleBookmark: () async {
                            await service.toggleBookmark(featured.id);
                            if (!context.mounted) return;
                            final saved = service.allCampaigns
                                .firstWhere((c) => c.id == featured.id)
                                .isBookmarked;
                            _showSnack(
                              saved
                                  ? 'Saved to bookmarks'
                                  : 'Removed from bookmarks',
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (!context.isDesktop) ...[
                        _EcoStreakCard(isDark: isDark),
                        const SizedBox(height: 18),
                      ] else
                        const SizedBox(height: 6),
                      // Upcoming Near You
                      Row(
                        key: _upcomingKey,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Upcoming Near You',
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          TextButton(
                            onPressed: () => widget.onOpenTab(1),
                            child: const Text(
                              'See all',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (featured == null)
                        EmptyStateView(
                          icon: Icons.search_off_rounded,
                          title: 'No matching campaigns',
                          message:
                              'Try another filter or start your own cleanup drive.',
                          actionLabel: 'Clear Filters',
                          onAction: () {
                            _searchController.clear();
                            service
                              ..setCategory(null)
                              ..setSearchQuery('');
                          },
                        )
                      else if (upcoming.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(14),
                            child: Text(
                              'Showing the featured match for this filter.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        )
                      else
                        ResponsiveGrid(
                          columns: context.gridColumns(
                            mobile: 1,
                            tablet: 2,
                            desktop: 2,
                          ),
                          spacing: 12,
                          runSpacing: 10,
                          children: upcoming
                              .map(
                                (campaign) => CampaignListTile(
                                  campaign: campaign,
                                  onTap: () => widget.onOpenDetails(campaign),
                                  onToggleJoin: () async {
                                    await service.toggleJoin(campaign.id);
                                    if (!context.mounted) return;
                                    final joined = service.allCampaigns
                                        .firstWhere((c) => c.id == campaign.id)
                                        .isJoined;
                                    _showSnack(
                                      joined
                                          ? 'Joined "${campaign.title}"'
                                          : 'Left "${campaign.title}"',
                                    );
                                  },
                                ),
                              )
                              .toList(),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EcoStreakCard extends StatelessWidget {
  const _EcoStreakCard({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF163223) : AppColors.mintSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.softMint,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.emerald,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.star_rounded,
              color: AppColors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '3-Cleanup Streak · +120 Eco Points',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.primaryDark,
                  ),
                ),
                Text(
                  'Badge unlocked: Green Guardian',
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
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.white,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Lv. 4',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
