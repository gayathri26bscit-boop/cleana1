import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/cleanup_campaign.dart';
import '../../services/campaign_service.dart';
import '../../shared/widgets/cleana_logo.dart';

/// Full-page registration screen for creating a new community cleanup campaign.
class CampaignRegistrationScreen extends StatefulWidget {
  const CampaignRegistrationScreen({
    super.key,
    required this.campaignService,
    required this.hostName,
  });

  final CampaignService campaignService;
  final String hostName;

  @override
  State<CampaignRegistrationScreen> createState() =>
      _CampaignRegistrationScreenState();
}

class _CampaignRegistrationScreenState
    extends State<CampaignRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _locationController = TextEditingController();
  final _goalController = TextEditingController(text: '30');
  final _descriptionController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  CampaignCategory _selectedCategory = CampaignCategory.park;
  bool _submitting = false;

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
    _locationController.text = widget.campaignService.activeLocation;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _locationController.dispose();
    _goalController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final weekday = _weekdays[date.weekday - 1];
    final month = _months[date.month - 1];
    return '$weekday, $month ${date.day}, ${date.year}';
  }

  Future<void> _pickDate() async {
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
      _dateController.text = _formatDate(picked);
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 7, minute: 0),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedTime = picked;
      _timeController.text = picked.format(context);
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);

    final parsedGoal = int.tryParse(_goalController.text.trim()) ?? 30;
    final created = await widget.campaignService.createCampaign(
      title: _nameController.text,
      category: _selectedCategory,
      dateLabel: '${_dateController.text.trim()} · ${_timeController.text.trim()}',
      location: _locationController.text,
      maxVolunteers: parsedGoal,
      description: _descriptionController.text,
      scheduledDate: _selectedDate,
      hostName: widget.hostName,
    );

    if (!mounted) return;
    Navigator.of(context).pop(created);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: isDark ? AppColors.darkTextPrimary : AppColors.primaryDark,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Register Campaign',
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
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                // Green summary banner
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
                        backgroundColor: AppColors.white.withValues(alpha: 0.2),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Launch a Cleanup Drive',
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Fill in the details below so local volunteers can join.',
                              style: TextStyle(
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
                // Main white form card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Campaign Name', style: labelStyle),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if ((value?.trim() ?? '').length < 3) {
                              return 'Enter a campaign name (3+ characters).';
                            }
                            return null;
                          },
                          decoration: const InputDecoration(
                            hintText: "e.g., Elliot's Beach Plastic Drive",
                            prefixIcon: Icon(
                              Icons.campaign_outlined,
                              color: AppColors.emerald,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text('Category', style: labelStyle),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: CampaignCategory.values.map((category) {
                            final selected = category == _selectedCategory;
                            return ChoiceChip(
                              label: Text(category.label),
                              selected: selected,
                              selectedColor: AppColors.primary,
                              backgroundColor: isDark
                                  ? AppColors.darkSurface
                                  : AppColors.fieldFill,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? AppColors.white
                                    : (isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.primaryDark),
                              ),
                              side: BorderSide(
                                color: selected
                                    ? AppColors.primary
                                    : (isDark
                                        ? AppColors.darkBorder
                                        : AppColors.borderLight),
                              ),
                              showCheckmark: false,
                              onSelected: (_) {
                                setState(() => _selectedCategory = category);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Date', style: labelStyle),
                                  const SizedBox(height: 6),
                                  TextFormField(
                                    controller: _dateController,
                                    readOnly: true,
                                    onTap: _pickDate,
                                    validator: (value) {
                                      if ((value?.trim() ?? '').isEmpty) {
                                        return 'Pick a date.';
                                      }
                                      return null;
                                    },
                                    decoration: const InputDecoration(
                                      hintText: 'Select date',
                                      prefixIcon: Icon(
                                        Icons.calendar_today_rounded,
                                        color: AppColors.emerald,
                                        size: 18,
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
                                  Text('Time', style: labelStyle),
                                  const SizedBox(height: 6),
                                  TextFormField(
                                    controller: _timeController,
                                    readOnly: true,
                                    onTap: _pickTime,
                                    validator: (value) {
                                      if ((value?.trim() ?? '').isEmpty) {
                                        return 'Pick a time.';
                                      }
                                      return null;
                                    },
                                    decoration: const InputDecoration(
                                      hintText: 'Select time',
                                      prefixIcon: Icon(
                                        Icons.schedule_rounded,
                                        color: AppColors.emerald,
                                        size: 19,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text('Location', style: labelStyle),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _locationController,
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if ((value?.trim() ?? '').length < 3) {
                              return 'Enter the cleanup location.';
                            }
                            return null;
                          },
                          decoration: const InputDecoration(
                            hintText: 'e.g., Marina Beach, Gate 4',
                            prefixIcon: Icon(
                              Icons.location_on_outlined,
                              color: AppColors.emerald,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: AppConstants.locations.map((loc) {
                            return ActionChip(
                              label: Text(
                                loc,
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
                                setState(() => _locationController.text = loc);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        Text('Volunteer Goal', style: labelStyle),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _goalController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            final parsed = int.tryParse(value?.trim() ?? '');
                            if (parsed == null || parsed < 5 || parsed > 500) {
                              return 'Enter a goal between 5 and 500 volunteers.';
                            }
                            return null;
                          },
                          decoration: const InputDecoration(
                            hintText: '30',
                            prefixIcon: Icon(
                              Icons.groups_outlined,
                              color: AppColors.emerald,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text('Description', style: labelStyle),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 4,
                          maxLength: 300,
                          textInputAction: TextInputAction.done,
                          validator: (value) {
                            if ((value?.trim() ?? '').length < 10) {
                              return 'Add a short description (10+ characters).';
                            }
                            return null;
                          },
                          decoration: const InputDecoration(
                            hintText:
                                'Describe the cleanup goal, meeting point, and whether gloves or bags will be provided.',
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _submitting ? null : _submit,
                          icon: const Icon(Icons.check_circle_outline_rounded),
                          label: Text(
                            _submitting
                                ? 'Registering...'
                                : 'Register Campaign',
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: _submitting
                              ? null
                              : () => Navigator.of(context).pop(),
                          child: const Text('Cancel'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
