import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../models/cleanup_campaign.dart';
import '../../../services/campaign_service.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/notification_bell_button.dart';
import 'widgets/campaign_detail_card.dart';

/// Browseable list page of cleanup campaigns with images, descriptions, and participate buttons.
class CampaignListScreen extends StatefulWidget {
  const CampaignListScreen({
    super.key,
    required this.campaignService,
    required this.onCreateCampaign,
    required this.onOpenDetails,
    this.onOpenSearch,
    this.onOpenProgress,
    this.onOpenNotifications,
    this.onOpenReports,
    this.unreadNotificationCount = 0,
  });

  final CampaignService campaignService;
  final VoidCallback onCreateCampaign;
  final ValueChanged<CleanupCampaign> onOpenDetails;
  final VoidCallback? onOpenSearch;
  final VoidCallback? onOpenProgress;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenReports;
  final int unreadNotificationCount;

  @override
  State<CampaignListScreen> createState() => _CampaignListScreenState();
}

class _CampaignListScreenState extends State<CampaignListScreen> {
  final _searchController = TextEditingController();
  CampaignCategory? _selectedCategory;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CleanupCampaign> _filter(List<CleanupCampaign> items) {
    final normalized = _query.trim().toLowerCase();
    return items.where((c) {
      final matchesCategory =
          _selectedCategory == null || c.category == _selectedCategory;
      final matchesQuery = normalized.isEmpty ||
          c.title.toLowerCase().contains(normalized) ||
          c.description.toLowerCase().contains(normalized) ||
          c.location.toLowerCase().contains(normalized);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.campaignService,
      builder: (context, _) {
        final service = widget.campaignService;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final filtered = _filter(service.allCampaigns);

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Cleanup Campaigns',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  '${filtered.length} drive${filtered.length == 1 ? '' : 's'} open near you',
                  style: const TextStyle(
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
              if (widget.onOpenProgress != null)
                IconButton(
                  tooltip: 'Campaign Progress',
                  onPressed: widget.onOpenProgress,
                  icon: const Icon(Icons.trending_up_rounded),
                ),
              if (widget.onOpenSearch != null)
                IconButton(
                  tooltip: 'Search Campaigns',
                  onPressed: widget.onOpenSearch,
                  icon: const Icon(Icons.search_rounded),
                ),
              if (widget.onOpenReports != null)
                IconButton(
                  tooltip: 'Campaign Report',
                  onPressed: widget.onOpenReports,
                  icon: const Icon(Icons.summarize_outlined),
                ),
              if (widget.onOpenNotifications != null)
                NotificationBellButton(
                  unreadCount: widget.unreadNotificationCount,
                  onPressed: widget.onOpenNotifications!,
                ),
              TextButton.icon(
                onPressed: widget.onCreateCampaign,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'Host',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: ResponsiveContainer(
            child: Column(
              children: [
                // Search & category filter bar
                Container(
                  padding: EdgeInsets.fromLTRB(
                    context.responsivePadding,
                    12,
                    context.responsivePadding,
                    12,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.white,
                    border: Border(
                      bottom: BorderSide(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.borderLight,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
                        decoration: InputDecoration(
                          hintText: 'Search campaigns by name or location...',
                          prefixIcon:
                              const Icon(Icons.search_rounded, size: 20),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                  icon:
                                      const Icon(Icons.close_rounded, size: 18),
                                ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _FilterPill(
                              label: 'All',
                              selected: _selectedCategory == null,
                              onTap: () =>
                                  setState(() => _selectedCategory = null),
                            ),
                            ...CampaignCategory.values.map(
                              (category) => Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: _FilterPill(
                                  label: category.label,
                                  selected: _selectedCategory == category,
                                  onTap: () => setState(
                                    () => _selectedCategory = category,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Campaign card list / responsive multi-column grid
                Expanded(
                  child: filtered.isEmpty
                      ? ListView(
                          padding: EdgeInsets.all(context.responsivePadding),
                          children: [
                            EmptyStateView(
                              icon: Icons.eco_outlined,
                              title: 'No campaigns found',
                              message:
                                  'Try clearing filters or start a new cleanup drive.',
                              actionLabel: 'Clear Filters',
                              onAction: () {
                                _searchController.clear();
                                setState(() {
                                  _query = '';
                                  _selectedCategory = null;
                                });
                              },
                            ),
                          ],
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final cols = constraints.maxWidth >= 900
                                ? 3
                                : constraints.maxWidth >= 560
                                    ? 2
                                    : 1;
                            final pad = context.responsivePadding;
                            final cards = filtered
                                .map(
                                  (item) => CampaignDetailCard(
                                    campaign: item,
                                    onTap: () => widget.onOpenDetails(item),
                                    onToggleParticipate: () async {
                                      await service.toggleJoin(item.id);
                                      if (!mounted) return;
                                      final joined = service.allCampaigns
                                          .firstWhere((c) => c.id == item.id)
                                          .isJoined;
                                      _showSnack(
                                        joined
                                            ? 'You are now participating in "${item.title}"'
                                            : 'Removed participation from "${item.title}"',
                                      );
                                    },
                                    onToggleBookmark: () async {
                                      await service.toggleBookmark(item.id);
                                      if (!mounted) return;
                                      final saved = service.allCampaigns
                                          .firstWhere((c) => c.id == item.id)
                                          .isBookmarked;
                                      _showSnack(
                                        saved
                                            ? 'Saved to bookmarks'
                                            : 'Removed from bookmarks',
                                      );
                                    },
                                  ),
                                )
                                .toList();

                            return ListView(
                              padding: EdgeInsets.fromLTRB(pad, 16, pad, 96),
                              children: [
                                ResponsiveGrid(
                                  columns: cols,
                                  spacing: 14,
                                  runSpacing: 14,
                                  children: cards,
                                ),
                              ],
                            );
                          },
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

class _FilterPill extends StatelessWidget {
  const _FilterPill({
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
