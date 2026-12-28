import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/cleanup_task.dart';
import '../../services/campaign_service.dart';
import '../../services/volunteer_service.dart';
import '../../shared/widgets/cleana_logo.dart';

/// Administrator screen to assign and reassign cleanup activities to volunteers.
class TaskAssignmentScreen extends StatefulWidget {
  const TaskAssignmentScreen({
    super.key,
    required this.campaignService,
    required this.volunteerService,
    this.initialCampaignId,
    this.initialVolunteerName,
  });

  final CampaignService campaignService;
  final VolunteerService volunteerService;
  final String? initialCampaignId;
  final String? initialVolunteerName;

  @override
  State<TaskAssignmentScreen> createState() => _TaskAssignmentScreenState();
}

class _TaskAssignmentScreenState extends State<TaskAssignmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _dueController = TextEditingController(text: 'Due Tomorrow');

  String? _selectedCampaignId;
  String? _selectedVolunteerName;
  DateTime? _selectedDate;
  bool _submitting = false;

  static const _quickActivities = [
    'Waste Sorting',
    'Gloves & Bags Setup',
    'Water Refill Station',
    'Safety Briefing',
    'Recycling Pickup',
  ];

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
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
    final campaigns = widget.campaignService.allCampaigns;
    final volunteers = widget.volunteerService.allVolunteers;
    _selectedCampaignId = widget.initialCampaignId ??
        (campaigns.isNotEmpty ? campaigns.first.id : null);
    _selectedVolunteerName = widget.initialVolunteerName ??
        (volunteers.isNotEmpty ? volunteers.first.name : null);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dueController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final weekday = _weekdays[date.weekday - 1];
    final month = _months[date.month - 1];
    return 'Due $weekday, $month ${date.day}';
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = picked;
      _dueController.text = _formatDate(picked);
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final campaignId = _selectedCampaignId;
    final volunteerName = _selectedVolunteerName;
    if (campaignId == null || volunteerName == null) return;

    setState(() => _submitting = true);
    final created = await widget.campaignService.addTask(
      campaignId: campaignId,
      title: _titleController.text,
      assigneeName: volunteerName,
      dueLabel: _dueController.text,
    );

    if (!mounted) return;
    setState(() {
      _submitting = false;
      _titleController.clear();
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Assigned "${created.title}" to $volunteerName'),
        ),
      );
  }

  Future<void> _showReassignDialog(CleanupTask task) async {
    final volunteers = widget.volunteerService.allVolunteers;
    if (volunteers.isEmpty) return;

    final chosen = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text(
            'Reassign Task',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          children: volunteers.map((vol) {
            return SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(vol.name),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: AppColors.mintTint,
                    child: Text(
                      vol.initials,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      vol.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );

    if (chosen == null || !mounted) return;
    await widget.campaignService.reassignTask(
      taskId: task.id,
      newAssigneeName: chosen,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Reassigned "${task.title}" to $chosen')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.campaignService,
        widget.volunteerService,
      ]),
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final secondary =
            isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
        final labelStyle = TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.darkTextPrimary : AppColors.primaryDark,
        );

        final campaigns = widget.campaignService.allCampaigns;
        final volunteers = widget.volunteerService.allVolunteers;
        final tasks = widget.campaignService.allTasks;
        final pendingCount = tasks.where((t) => !t.isCompleted).length;
        final completedCount = tasks.length - pendingCount;

        final validCampaignId =
            campaigns.any((c) => c.id == _selectedCampaignId)
                ? _selectedCampaignId
                : (campaigns.isNotEmpty ? campaigns.first.id : null);
        final validVolunteerName =
            volunteers.any((v) => v.name == _selectedVolunteerName)
                ? _selectedVolunteerName
                : (volunteers.isNotEmpty ? volunteers.first.name : null);

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Task Assignment',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  'Assign cleanup activities to volunteers',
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
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                children: [
                  // Green admin header card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        CleanaLogo(
                          size: 44,
                          borderRadius: 12,
                          backgroundColor:
                              AppColors.white.withValues(alpha: 0.2),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Coordinator Console',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${volunteers.length} volunteers · $pendingCount pending · $completedCount completed',
                                style: const TextStyle(
                                  color: AppColors.mintTint,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Assignment Form Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Assign New Activity',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 14),
                            Text('Cleanup Activity', style: labelStyle),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _titleController,
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                if ((value?.trim() ?? '').length < 3) {
                                  return 'Enter an activity name (3+ characters).';
                                }
                                return null;
                              },
                              decoration: const InputDecoration(
                                hintText:
                                    'e.g., Set up waste segregation bins',
                                prefixIcon: Icon(
                                  Icons.assignment_outlined,
                                  color: AppColors.emerald,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: _quickActivities.map((activity) {
                                return ActionChip(
                                  label: Text(
                                    activity,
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
                                      _titleController.text = activity;
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            Text('Select Campaign', style: labelStyle),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: validCampaignId,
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
                                setState(() => _selectedCampaignId = value);
                              },
                            ),
                            const SizedBox(height: 14),
                            Text('Assign to Volunteer', style: labelStyle),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: validVolunteerName,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                prefixIcon: Icon(
                                  Icons.person_outline_rounded,
                                  color: AppColors.emerald,
                                  size: 20,
                                ),
                              ),
                              items: volunteers
                                  .map(
                                    (v) => DropdownMenuItem(
                                      value: v.name,
                                      child: Text(
                                        '${v.name} · ${v.phoneNumber}',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                setState(() => _selectedVolunteerName = value);
                              },
                            ),
                            const SizedBox(height: 14),
                            Text('Due Date', style: labelStyle),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _dueController,
                              readOnly: true,
                              onTap: _pickDueDate,
                              decoration: const InputDecoration(
                                hintText: 'Select due date',
                                prefixIcon: Icon(
                                  Icons.calendar_today_rounded,
                                  color: AppColors.emerald,
                                  size: 18,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            FilledButton.icon(
                              onPressed: (_submitting ||
                                      validCampaignId == null ||
                                      validVolunteerName == null)
                                  ? null
                                  : _submit,
                              icon: const Icon(Icons.add_task_rounded),
                              label: Text(
                                _submitting ? 'Assigning...' : 'Assign Task',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Current Assignments List
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Current Assignments (${tasks.length})',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'Tap to toggle status',
                        style: TextStyle(fontSize: 12, color: secondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...tasks.map((task) {
                    final done = task.isCompleted;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () =>
                              widget.campaignService.toggleTaskCompleted(task.id),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  done
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  color: done
                                      ? AppColors.tealAccent
                                      : AppColors.warningFg,
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        task.title,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          decoration: done
                                              ? TextDecoration.lineThrough
                                              : null,
                                          color: done
                                              ? secondary
                                              : (isDark
                                                  ? AppColors.darkTextPrimary
                                                  : AppColors.textPrimary),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${widget.campaignService.campaignTitleById(task.campaignId)} · ${task.dueLabel}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: secondary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.mintTint,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          task.assigneeName,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primaryDark,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Reassign volunteer',
                                  onPressed: () => _showReassignDialog(task),
                                  icon: const Icon(
                                    Icons.swap_horiz_rounded,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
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
