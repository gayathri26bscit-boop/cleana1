import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/complaint_report.dart';
import '../../services/complaint_service.dart';
import '../../shared/widgets/cleana_logo.dart';

/// Screen where community members can report unclean public places and track recent reports.
class ComplaintRegistrationScreen extends StatefulWidget {
  const ComplaintRegistrationScreen({
    super.key,
    required this.complaintService,
    required this.reporterName,
    this.onSubmitted,
  });

  final ComplaintService complaintService;
  final String reporterName;
  final ValueChanged<ComplaintReport>? onSubmitted;

  @override
  State<ComplaintRegistrationScreen> createState() =>
      _ComplaintRegistrationScreenState();
}

class _ComplaintRegistrationScreenState
    extends State<ComplaintRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();

  ComplaintCategory _category = ComplaintCategory.overflowingBin;
  ComplaintSeverity _severity = ComplaintSeverity.medium;
  bool _hasPhotoEvidence = false;
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);

    final created = await widget.complaintService.submitReport(
      title: _titleController.text,
      location: _locationController.text,
      category: _category,
      severity: _severity,
      description: _descriptionController.text,
      reporterName: widget.reporterName,
      hasPhotoEvidence: _hasPhotoEvidence,
    );

    if (!mounted) return;
    _titleController.clear();
    _locationController.clear();
    _descriptionController.clear();
    setState(() {
      _submitting = false;
      _hasPhotoEvidence = false;
      _severity = ComplaintSeverity.medium;
    });

    widget.onSubmitted?.call(created);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Complaint submitted: "${created.title}"'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.complaintService,
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final secondary =
            isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
        final labelStyle = TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.darkTextPrimary : AppColors.primaryDark,
        );
        final reports = widget.complaintService.allReports;

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Report Unclean Place',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  'Submit a community cleanliness complaint',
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
                  // Green header banner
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
                                'Keep Public Spaces Clean',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${widget.complaintService.openReportsCount} open report(s) awaiting cleanup attention.',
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
                  // Form card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('Issue Title', style: labelStyle),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _titleController,
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                if ((value?.trim() ?? '').length < 3) {
                                  return 'Enter a short title (3+ characters).';
                                }
                                return null;
                              },
                              decoration: const InputDecoration(
                                hintText:
                                    'e.g., Overflowing bin near park gate',
                                prefixIcon: Icon(
                                  Icons.report_problem_outlined,
                                  color: AppColors.emerald,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text('Issue Category', style: labelStyle),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: ComplaintCategory.values.map((cat) {
                                final selected = cat == _category;
                                return ChoiceChip(
                                  label: Text(cat.label),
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
                                    setState(() => _category = cat);
                                  },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            Text('Location', style: labelStyle),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _locationController,
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                if ((value?.trim() ?? '').length < 3) {
                                  return 'Enter the unclean location.';
                                }
                                return null;
                              },
                              decoration: const InputDecoration(
                                hintText: 'Street, landmark, or zone',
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
                                    setState(
                                      () => _locationController.text = loc,
                                    );
                                  },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            Text('Severity Level', style: labelStyle),
                            const SizedBox(height: 8),
                            SegmentedButton<ComplaintSeverity>(
                              showSelectedIcon: false,
                              segments: ComplaintSeverity.values
                                  .map(
                                    (s) => ButtonSegment(
                                      value: s,
                                      label: Text(s.label),
                                    ),
                                  )
                                  .toList(),
                              selected: {_severity},
                              onSelectionChanged: (selection) {
                                setState(() => _severity = selection.first);
                              },
                            ),
                            const SizedBox(height: 14),
                            Text('Description', style: labelStyle),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _descriptionController,
                              maxLines: 4,
                              maxLength: 350,
                              validator: (value) {
                                if ((value?.trim() ?? '').length < 10) {
                                  return 'Describe the issue (10+ characters).';
                                }
                                return null;
                              },
                              decoration: const InputDecoration(
                                hintText:
                                    'Describe what needs cleaning, how long it has been there, and any safety concerns.',
                                alignLabelWithHint: true,
                              ),
                            ),
                            const SizedBox(height: 6),
                            // Photo attachment toggle card (offline-safe stub)
                            Material(
                              color: isDark
                                  ? AppColors.darkSurface
                                  : AppColors.sageCanvas,
                              clipBehavior: Clip.antiAlias,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: _hasPhotoEvidence
                                      ? AppColors.emerald
                                      : (isDark
                                          ? AppColors.darkBorder
                                          : AppColors.borderLight),
                                ),
                              ),
                              child: SwitchListTile(
                                secondary: Icon(
                                  Icons.photo_camera_outlined,
                                  color: _hasPhotoEvidence
                                      ? AppColors.primary
                                      : secondary,
                                ),
                                title: const Text(
                                  'Attach Photo Evidence',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  _hasPhotoEvidence
                                      ? 'Photo marker attached to report'
                                      : 'Flag that you can share a site photo',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                value: _hasPhotoEvidence,
                                activeThumbColor: AppColors.primary,
                                onChanged: (value) {
                                  setState(() => _hasPhotoEvidence = value);
                                },
                              ),
                            ),
                            const SizedBox(height: 18),
                            FilledButton.icon(
                              onPressed: _submitting ? null : _submit,
                              icon: const Icon(Icons.send_rounded, size: 18),
                              label: Text(
                                _submitting
                                    ? 'Submitting...'
                                    : 'Submit Complaint',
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
                  ),
                  const SizedBox(height: 20),
                  // Recent community complaints list
                  Text(
                    'Recent Reports (${reports.length})',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  ...reports.map(
                    (report) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ReportCard(
                        report: report,
                        onToggleResolved: () {
                          final nextStatus =
                              report.status == ComplaintStatus.resolved
                                  ? ComplaintStatus.submitted
                                  : ComplaintStatus.resolved;
                          widget.complaintService
                              .updateStatus(report.id, nextStatus);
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

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.report,
    required this.onToggleResolved,
  });

  final ComplaintReport report;
  final VoidCallback onToggleResolved;

  (Color fg, Color bg) _statusColors(ComplaintStatus status) => switch (status) {
        ComplaintStatus.submitted => (
            AppColors.warningFg,
            AppColors.warningBg,
          ),
        ComplaintStatus.inReview => (
            AppColors.primary,
            AppColors.mintTint,
          ),
        ComplaintStatus.resolved => (
            AppColors.tealAccent,
            const Color(0xFFCCFBF1),
          ),
      };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final (fg, bg) = _statusColors(report.status);
    final isResolved = report.status == ComplaintStatus.resolved;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    report.status.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${report.severity.label} · ${report.category.label}',
                  style: TextStyle(fontSize: 12, color: secondary),
                ),
                const Spacer(),
                if (report.hasPhotoEvidence)
                  const Icon(
                    Icons.photo_outlined,
                    size: 16,
                    color: AppColors.emerald,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              report.title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 3),
            Text(
              report.location,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              report.description,
              style: TextStyle(fontSize: 12, height: 1.4, color: secondary),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Reported by ${report.reporterName}',
                  style: TextStyle(fontSize: 12, color: secondary),
                ),
                TextButton(
                  onPressed: onToggleResolved,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    isResolved ? 'Reopen' : 'Mark Resolved',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
