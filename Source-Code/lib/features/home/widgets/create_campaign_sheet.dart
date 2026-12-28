import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/cleanup_campaign.dart';

/// Modal bottom sheet allowing volunteers to publish a new cleanup campaign.
class CreateCampaignSheet extends StatefulWidget {
  const CreateCampaignSheet({
    super.key,
    required this.onCreate,
  });

  final Future<void> Function({
    required String title,
    required CampaignCategory category,
    required String dateLabel,
    required int maxVolunteers,
  }) onCreate;

  static Future<void> show(
    BuildContext context, {
    required Future<void> Function({
      required String title,
      required CampaignCategory category,
      required String dateLabel,
      required int maxVolunteers,
    }) onCreate,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateCampaignSheet(onCreate: onCreate),
    );
  }

  @override
  State<CreateCampaignSheet> createState() => _CreateCampaignSheetState();
}

class _CreateCampaignSheetState extends State<CreateCampaignSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _dateController =
      TextEditingController(text: 'Sun, Jan 18 · 7:00 AM');
  final _goalController = TextEditingController(text: '30');

  CampaignCategory _selectedCategory = CampaignCategory.park;
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);

    final parsedGoal = int.tryParse(_goalController.text.trim()) ?? 30;
    await widget.onCreate(
      title: _titleController.text,
      category: _selectedCategory,
      dateLabel: _dateController.text,
      maxVolunteers: parsedGoal,
    );

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Start a Cleanup Drive',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if ((value?.trim() ?? '').length < 3) {
                    return 'Enter a campaign title (3+ characters).';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Campaign title',
                  hintText: "e.g., Elliot's Beach Plastic Drive",
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<CampaignCategory>(
                      initialValue: _selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: CampaignCategory.values
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedCategory = value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _goalController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Volunteer goal',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dateController,
                decoration: const InputDecoration(
                  labelText: 'Date & time',
                  hintText: 'Sun, Jan 18 · 7:00 AM',
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: Text(
                  _submitting ? 'Publishing...' : 'Publish to Home Feed',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
