import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../services/attendance_service.dart';
import '../../services/campaign_service.dart';
import '../../services/volunteer_service.dart';

enum _AttendanceFilter { all, present, absent, unmarked }

/// Screen allowing coordinators to mark volunteer Present / Absent attendance per campaign.
class VolunteerAttendanceScreen extends StatefulWidget {
  const VolunteerAttendanceScreen({
    super.key,
    required this.attendanceService,
    required this.campaignService,
    required this.volunteerService,
  });

  final AttendanceService attendanceService;
  final CampaignService campaignService;
  final VolunteerService volunteerService;

  @override
  State<VolunteerAttendanceScreen> createState() =>
      _VolunteerAttendanceScreenState();
}

class _VolunteerAttendanceScreenState extends State<VolunteerAttendanceScreen> {
  String? _selectedCampaignId;
  _AttendanceFilter _filter = _AttendanceFilter.all;

  @override
  void initState() {
    super.initState();
    final campaigns = widget.campaignService.allCampaigns;
    if (campaigns.isNotEmpty) {
      _selectedCampaignId = campaigns.first.id;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.attendanceService,
        widget.campaignService,
        widget.volunteerService,
      ]),
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final secondary =
            isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
        final campaigns = widget.campaignService.allCampaigns;
        final volunteers = widget.volunteerService.allVolunteers;
        final campaignId = campaigns.any((c) => c.id == _selectedCampaignId)
            ? _selectedCampaignId!
            : (campaigns.isNotEmpty ? campaigns.first.id : '');

        final volIds = volunteers.map((v) => v.id).toList();
        final presentCount = widget.attendanceService.countByStatus(
          campaignId,
          volIds,
          AttendanceStatus.present,
        );
        final absentCount = widget.attendanceService.countByStatus(
          campaignId,
          volIds,
          AttendanceStatus.absent,
        );
        final unmarkedCount = widget.attendanceService.countByStatus(
          campaignId,
          volIds,
          AttendanceStatus.unmarked,
        );

        final visibleVolunteers = volunteers.where((vol) {
          final status = widget.attendanceService.statusFor(campaignId, vol.id);
          return switch (_filter) {
            _AttendanceFilter.all => true,
            _AttendanceFilter.present => status == AttendanceStatus.present,
            _AttendanceFilter.absent => status == AttendanceStatus.absent,
            _AttendanceFilter.unmarked => status == AttendanceStatus.unmarked,
          };
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Volunteer Attendance',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  'Mark present & absent status',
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
          ),
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                children: [
                  // Campaign selector & live KPI summary
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cleanup Campaign',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          if (campaigns.isNotEmpty)
                            DropdownButtonFormField<String>(
                              initialValue: campaignId,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                prefixIcon: Icon(
                                  Icons.eco_outlined,
                                  color: AppColors.emerald,
                                  size: 20,
                                ),
                              ),
                              items: campaigns
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c.id,
                                      child: Text(
                                        c.title,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _selectedCampaignId = value);
                                }
                              },
                            ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _StatusCounter(
                                  label: 'Present',
                                  value: '$presentCount',
                                  color: AppColors.primary,
                                  background: AppColors.mintTint,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _StatusCounter(
                                  label: 'Absent',
                                  value: '$absentCount',
                                  color: AppColors.error,
                                  background: const Color(0xFFFEE2E2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _StatusCounter(
                                  label: 'Unmarked',
                                  value: '$unmarkedCount',
                                  color: AppColors.textSecondary,
                                  background: isDark
                                      ? AppColors.darkSurface
                                      : AppColors.fieldFill,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    widget.attendanceService.markAll(
                                      campaignId: campaignId,
                                      volunteerIds: volIds,
                                      status: AttendanceStatus.present,
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.done_all_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('All Present'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    widget.attendanceService.markAll(
                                      campaignId: campaignId,
                                      volunteerIds: volIds,
                                      status: AttendanceStatus.unmarked,
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.restart_alt_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Reset'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Filter chips
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _FilterPill(
                          label: 'All (${volunteers.length})',
                          selected: _filter == _AttendanceFilter.all,
                          onTap: () =>
                              setState(() => _filter = _AttendanceFilter.all),
                        ),
                        const SizedBox(width: 8),
                        _FilterPill(
                          label: 'Present ($presentCount)',
                          selected: _filter == _AttendanceFilter.present,
                          onTap: () => setState(
                            () => _filter = _AttendanceFilter.present,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _FilterPill(
                          label: 'Absent ($absentCount)',
                          selected: _filter == _AttendanceFilter.absent,
                          onTap: () => setState(
                            () => _filter = _AttendanceFilter.absent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _FilterPill(
                          label: 'Unmarked ($unmarkedCount)',
                          selected: _filter == _AttendanceFilter.unmarked,
                          onTap: () => setState(
                            () => _filter = _AttendanceFilter.unmarked,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Volunteer attendance rows
                  if (visibleVolunteers.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No volunteers match this attendance filter.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: secondary),
                        ),
                      ),
                    )
                  else
                    ...visibleVolunteers.map((vol) {
                      final status = widget.attendanceService
                          .statusFor(campaignId, vol.id);
                      final isPresent = status == AttendanceStatus.present;
                      final isAbsent = status == AttendanceStatus.absent;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: isPresent
                                          ? AppColors.primary
                                          : (isAbsent
                                              ? AppColors.error
                                              : AppColors.mintTint),
                                      child: Text(
                                        vol.initials,
                                        style: TextStyle(
                                          color: (isPresent || isAbsent)
                                              ? AppColors.white
                                              : AppColors.primaryDark,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            vol.name,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          Text(
                                            '${vol.phoneNumber} · ${vol.email}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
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
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _StatusToggleButton(
                                        label: 'Present',
                                        icon: Icons.check_circle_outline_rounded,
                                        selected: isPresent,
                                        activeColor: AppColors.primary,
                                        activeBackground: AppColors.mintTint,
                                        onTap: () {
                                          widget.attendanceService.markStatus(
                                            campaignId: campaignId,
                                            volunteerId: vol.id,
                                            status: AttendanceStatus.present,
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _StatusToggleButton(
                                        label: 'Absent',
                                        icon: Icons.cancel_outlined,
                                        selected: isAbsent,
                                        activeColor: AppColors.error,
                                        activeBackground:
                                            const Color(0xFFFEE2E2),
                                        onTap: () {
                                          widget.attendanceService.markStatus(
                                            campaignId: campaignId,
                                            volunteerId: vol.id,
                                            status: AttendanceStatus.absent,
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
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

class _StatusCounter extends StatelessWidget {
  const _StatusCounter({
    required this.label,
    required this.value,
    required this.color,
    required this.background,
  });

  final String label;
  final String value;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusToggleButton extends StatelessWidget {
  const _StatusToggleButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.activeBackground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final Color activeBackground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: selected
          ? activeBackground
          : (isDark ? AppColors.darkSurface : AppColors.sageCanvas),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected
              ? activeColor
              : (isDark ? AppColors.darkBorder : AppColors.borderLight),
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? activeColor : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? activeColor
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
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
