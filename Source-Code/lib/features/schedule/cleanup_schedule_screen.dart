import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/cleanup_campaign.dart';
import '../../services/campaign_service.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../home/widgets/campaign_list_tile.dart';
import 'widgets/month_calendar_card.dart';

/// Schedule page displaying an interactive monthly calendar of upcoming cleanup campaigns.
class CleanupScheduleScreen extends StatefulWidget {
  const CleanupScheduleScreen({
    super.key,
    required this.campaignService,
    required this.onCreateCampaign,
    required this.onOpenDetails,
  });

  final CampaignService campaignService;
  final VoidCallback onCreateCampaign;
  final ValueChanged<CleanupCampaign> onOpenDetails;

  @override
  State<CleanupScheduleScreen> createState() => _CleanupScheduleScreenState();
}

class _CleanupScheduleScreenState extends State<CleanupScheduleScreen> {
  late DateTime _focusedMonth;
  DateTime? _selectedDate;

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
  void initState() {
    super.initState();
    final dated = widget.campaignService.allCampaigns
        .map((c) => c.scheduledDate)
        .whereType<DateTime>()
        .toList()
      ..sort();
    final initial = dated.isNotEmpty ? dated.first : DateTime.now();
    _focusedMonth = DateTime(initial.year, initial.month, 1);
  }

  DateTime _dayKey(DateTime date) => DateTime(date.year, date.month, date.day);

  void _shiftMonth(int delta) {
    setState(() {
      _focusedMonth =
          DateTime(_focusedMonth.year, _focusedMonth.month + delta, 1);
      _selectedDate = null;
    });
  }

  String _formatShort(DateTime date) =>
      '${_months[date.month - 1]} ${date.day}, ${date.year}';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.campaignService,
      builder: (context, _) {
        final service = widget.campaignService;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final secondary =
            isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

        final allCampaigns = service.allCampaigns;
        final eventCounts = <DateTime, int>{};
        for (final c in allCampaigns) {
          final d = c.scheduledDate;
          if (d == null) continue;
          final key = _dayKey(d);
          eventCounts[key] = (eventCounts[key] ?? 0) + 1;
        }

        final visible = allCampaigns.where((c) {
          final d = c.scheduledDate;
          if (d == null) return _selectedDate == null;
          if (_selectedDate != null) {
            return _dayKey(d) == _dayKey(_selectedDate!);
          }
          return d.year == _focusedMonth.year && d.month == _focusedMonth.month;
        }).toList()
          ..sort((a, b) {
            final da = a.scheduledDate;
            final db = b.scheduledDate;
            if (da == null && db == null) return 0;
            if (da == null) return 1;
            if (db == null) return -1;
            return da.compareTo(db);
          });

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cleanup Schedule',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  'Upcoming campaign calendar',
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
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                children: [
                  MonthCalendarCard(
                    focusedMonth: _focusedMonth,
                    selectedDate: _selectedDate,
                    eventCountsByDay: eventCounts,
                    onPreviousMonth: () => _shiftMonth(-1),
                    onNextMonth: () => _shiftMonth(1),
                    onSelectDate: (date) {
                      setState(() {
                        if (_selectedDate != null &&
                            _dayKey(_selectedDate!) == _dayKey(date)) {
                          _selectedDate = null;
                        } else {
                          _selectedDate = date;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _selectedDate != null
                              ? 'Drives on ${_formatShort(_selectedDate!)}'
                              : 'Upcoming Drives (${visible.length})',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      if (_selectedDate != null)
                        TextButton(
                          onPressed: () => setState(() => _selectedDate = null),
                          child: const Text(
                            'Show Month',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      else
                        Text(
                          'Tap a date to filter',
                          style: TextStyle(fontSize: 12, color: secondary),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (visible.isEmpty)
                    EmptyStateView(
                      icon: Icons.event_busy_outlined,
                      title: 'No drives on this date',
                      message:
                          'Pick a highlighted green date or schedule a new cleanup campaign.',
                      actionLabel: _selectedDate != null
                          ? 'Show Whole Month'
                          : 'Host Campaign',
                      onAction: _selectedDate != null
                          ? () => setState(() => _selectedDate = null)
                          : widget.onCreateCampaign,
                    )
                  else
                    ...visible.map(
                      (campaign) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: CampaignListTile(
                          campaign: campaign,
                          onTap: () => widget.onOpenDetails(campaign),
                          onToggleJoin: () => service.toggleJoin(campaign.id),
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
