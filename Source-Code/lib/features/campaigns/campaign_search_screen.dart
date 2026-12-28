import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/cleanup_campaign.dart';
import '../../services/campaign_service.dart';
import '../../shared/widgets/empty_state_view.dart';
import 'widgets/campaign_detail_card.dart';

/// Dedicated multi-criteria search page to find cleanup campaigns by name, date, and location.
class CampaignSearchScreen extends StatefulWidget {
  const CampaignSearchScreen({
    super.key,
    required this.campaignService,
    required this.onOpenDetails,
  });

  final CampaignService campaignService;
  final ValueChanged<CleanupCampaign> onOpenDetails;

  @override
  State<CampaignSearchScreen> createState() => _CampaignSearchScreenState();
}

class _CampaignSearchScreenState extends State<CampaignSearchScreen> {
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _dateController = TextEditingController();

  DateTime? _selectedDate;
  CampaignCategory? _selectedCategory;

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _nameController.text.trim().isNotEmpty ||
      _locationController.text.trim().isNotEmpty ||
      _selectedDate != null ||
      _selectedCategory != null;

  String _formatDate(DateTime date) =>
      '${_months[date.month - 1]} ${date.day}, ${date.year}';

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(2027, 1, 3),
      firstDate: DateTime(now.year, 1, 1),
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = picked;
      _dateController.text = _formatDate(picked);
    });
  }

  void _resetFilters() {
    _nameController.clear();
    _locationController.clear();
    _dateController.clear();
    setState(() {
      _selectedDate = null;
      _selectedCategory = null;
    });
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<CleanupCampaign> _filterCampaigns(List<CleanupCampaign> items) {
    final nameQuery = _nameController.text.trim().toLowerCase();
    final locationQuery = _locationController.text.trim().toLowerCase();

    return items.where((campaign) {
      final matchesName = nameQuery.isEmpty ||
          campaign.title.toLowerCase().contains(nameQuery) ||
          campaign.description.toLowerCase().contains(nameQuery);

      final matchesLocation = locationQuery.isEmpty ||
          campaign.location.toLowerCase().contains(locationQuery);

      final matchesDate = _selectedDate == null ||
          (campaign.scheduledDate != null &&
              _sameDay(campaign.scheduledDate!, _selectedDate!)) ||
          campaign.dateLabel
              .toLowerCase()
              .contains('${_months[_selectedDate!.month - 1].toLowerCase()} ${_selectedDate!.day}');

      final matchesCategory = _selectedCategory == null ||
          campaign.category == _selectedCategory;

      return matchesName && matchesLocation && matchesDate && matchesCategory;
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
        final secondary =
            isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
        final labelStyle = TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.darkTextPrimary : AppColors.primaryDark,
        );

        final results = _filterCampaigns(service.allCampaigns);

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Search Campaigns',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  'Find by name, date & location',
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
              if (_hasActiveFilters)
                TextButton(
                  onPressed: _resetFilters,
                  child: const Text(
                    'Reset',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                children: [
                  // Filter Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Campaign Name', style: labelStyle),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _nameController,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: 'Search by campaign title...',
                              prefixIcon:
                                  const Icon(Icons.search_rounded, size: 20),
                              suffixIcon: _nameController.text.isEmpty
                                  ? null
                                  : IconButton(
                                      onPressed: () {
                                        _nameController.clear();
                                        setState(() {});
                                      },
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Date', style: labelStyle),
                                    const SizedBox(height: 6),
                                    TextField(
                                      controller: _dateController,
                                      readOnly: true,
                                      onTap: _pickDate,
                                      decoration: InputDecoration(
                                        hintText: 'Any date',
                                        prefixIcon: const Icon(
                                          Icons.calendar_today_rounded,
                                          size: 18,
                                          color: AppColors.emerald,
                                        ),
                                        suffixIcon: _selectedDate == null
                                            ? null
                                            : IconButton(
                                                onPressed: () {
                                                  _dateController.clear();
                                                  setState(
                                                    () => _selectedDate = null,
                                                  );
                                                },
                                                icon: const Icon(
                                                  Icons.close_rounded,
                                                  size: 18,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Location', style: labelStyle),
                                    const SizedBox(height: 6),
                                    TextField(
                                      controller: _locationController,
                                      onChanged: (_) => setState(() {}),
                                      decoration: InputDecoration(
                                        hintText: 'Any area',
                                        prefixIcon: const Icon(
                                          Icons.location_on_outlined,
                                          size: 19,
                                          color: AppColors.emerald,
                                        ),
                                        suffixIcon:
                                            _locationController.text.isEmpty
                                                ? null
                                                : IconButton(
                                                    onPressed: () {
                                                      _locationController
                                                          .clear();
                                                      setState(() {});
                                                    },
                                                    icon: const Icon(
                                                      Icons.close_rounded,
                                                      size: 18,
                                                    ),
                                                  ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: AppConstants.locations.map((loc) {
                              final shortLabel = loc.split(',').first;
                              return ActionChip(
                                label: Text(
                                  shortLabel,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                backgroundColor: isDark
                                    ? AppColors.darkSurface
                                    : AppColors.mintSurface,
                                side: BorderSide(
                                  color: isDark
                                      ? AppColors.darkBorder
                                      : AppColors.borderLight,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _locationController.text = shortLabel;
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 12),
                          Text('Category', style: labelStyle),
                          const SizedBox(height: 6),
                          SizedBox(
                            height: 34,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                _CatChip(
                                  label: 'All',
                                  selected: _selectedCategory == null,
                                  onTap: () =>
                                      setState(() => _selectedCategory = null),
                                ),
                                ...CampaignCategory.values.map(
                                  (cat) => Padding(
                                    padding: const EdgeInsets.only(left: 8),
                                    child: _CatChip(
                                      label: cat.label,
                                      selected: _selectedCategory == cat,
                                      onTap: () => setState(
                                        () => _selectedCategory = cat,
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
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${results.length} campaign${results.length == 1 ? '' : 's'} found',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      if (_hasActiveFilters)
                        Text(
                          'Filtered results',
                          style: TextStyle(fontSize: 12, color: secondary),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (results.isEmpty)
                    EmptyStateView(
                      icon: Icons.search_off_rounded,
                      title: 'No matching campaigns',
                      message:
                          'Try widening your name, date, or location filters.',
                      actionLabel: 'Reset Filters',
                      onAction: _resetFilters,
                    )
                  else
                    ...results.map(
                      (campaign) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: CampaignDetailCard(
                          campaign: campaign,
                          onTap: () => widget.onOpenDetails(campaign),
                          onToggleParticipate: () async {
                            await service.toggleJoin(campaign.id);
                            if (!mounted) return;
                            final joined = service.allCampaigns
                                .firstWhere((c) => c.id == campaign.id)
                                .isJoined;
                            _showSnack(
                              joined
                                  ? 'You are now participating in "${campaign.title}"'
                                  : 'Removed participation from "${campaign.title}"',
                            );
                          },
                          onToggleBookmark: () async {
                            await service.toggleBookmark(campaign.id);
                            if (!mounted) return;
                            final saved = service.allCampaigns
                                .firstWhere((c) => c.id == campaign.id)
                                .isBookmarked;
                            _showSnack(
                              saved
                                  ? 'Saved to bookmarks'
                                  : 'Removed from bookmarks',
                            );
                          },
                        ),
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
}

class _CatChip extends StatelessWidget {
  const _CatChip({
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
          : (isDark ? AppColors.darkSurface : AppColors.fieldFill),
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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
