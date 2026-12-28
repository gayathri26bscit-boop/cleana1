import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/cleanup_campaign.dart';

/// Modal bottom sheet to add a new task linked to a cleanup campaign.
class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({
    super.key,
    required this.campaigns,
    required this.initialCampaignId,
    this.initialAssignee = '',
    required this.onCreate,
  });

  final List<CleanupCampaign> campaigns;
  final String? initialCampaignId;
  final String initialAssignee;
  final Future<void> Function({
    required String campaignId,
    required String title,
    required String assigneeName,
    required String dueLabel,
  }) onCreate;

  static Future<void> show(
    BuildContext context, {
    required List<CleanupCampaign> campaigns,
    required String? initialCampaignId,
    String initialAssignee = '',
    required Future<void> Function({
      required String campaignId,
      required String title,
      required String assigneeName,
      required String dueLabel,
    }) onCreate,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTaskSheet(
        campaigns: campaigns,
        initialCampaignId: initialCampaignId,
        initialAssignee: initialAssignee,
        onCreate: onCreate,
      ),
    );
  }

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _assigneeController = TextEditingController();
  final _dueController = TextEditingController(text: 'Due Next Week');

  late String _selectedCampaignId;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _assigneeController.text = widget.initialAssignee;
    _selectedCampaignId = widget.initialCampaignId ??
        (widget.campaigns.isNotEmpty ? widget.campaigns.first.id : '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _assigneeController.dispose();
    _dueController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);

    await widget.onCreate(
      campaignId: _selectedCampaignId,
      title: _titleController.text,
      assigneeName: _assigneeController.text,
      dueLabel: _dueController.text,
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
                    'Add Campaign Task',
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
                    return 'Enter a task name (3+ characters).';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Task title',
                  hintText: 'e.g., Bring extra recycling sacks',
                ),
              ),
              const SizedBox(height: 12),
              if (widget.campaigns.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: _selectedCampaignId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Campaign'),
                  items: widget.campaigns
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
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _assigneeController,
                      decoration: const InputDecoration(
                        labelText: 'Assignee',
                        hintText: 'Volunteer Team',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _dueController,
                      decoration: const InputDecoration(
                        labelText: 'Due date',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: Text(_submitting ? 'Adding...' : 'Add Task'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
