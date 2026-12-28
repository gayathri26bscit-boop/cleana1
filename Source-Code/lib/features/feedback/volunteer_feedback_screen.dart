import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/campaign_feedback.dart';
import '../../services/campaign_service.dart';
import '../../services/feedback_service.dart';

/// Feedback form screen where volunteers rate and share their cleanup campaign experience.
class VolunteerFeedbackScreen extends StatefulWidget {
  const VolunteerFeedbackScreen({
    super.key,
    required this.feedbackService,
    required this.campaignService,
    this.initialVolunteerName = '',
  });

  final FeedbackService feedbackService;
  final CampaignService campaignService;
  final String initialVolunteerName;

  @override
  State<VolunteerFeedbackScreen> createState() =>
      _VolunteerFeedbackScreenState();
}

class _VolunteerFeedbackScreenState extends State<VolunteerFeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final _commentController = TextEditingController();

  static const _highlightOptions = [
    'Well Organized',
    'Great Team',
    'Supplies Ready',
    'Clear Instructions',
    'Clean Impact',
  ];

  String? _selectedCampaignId;
  int _rating = 5;
  final Set<String> _selectedHighlights = {'Well Organized'};
  bool _wouldRecommend = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialVolunteerName);
    final campaigns = widget.campaignService.allCampaigns;
    if (campaigns.isNotEmpty) {
      _selectedCampaignId = campaigns.first.id;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  String _ratingLabel(int rating) => switch (rating) {
        1 => 'Poor',
        2 => 'Fair',
        3 => 'Good',
        4 => 'Very Good',
        _ => 'Excellent',
      };

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final campaignId = _selectedCampaignId;
    if (campaignId == null) return;

    setState(() => _submitting = true);
    await widget.feedbackService.submitFeedback(
      campaignId: campaignId,
      volunteerName: _nameController.text,
      rating: _rating,
      highlights: _selectedHighlights.toList(),
      comment: _commentController.text,
      wouldRecommend: _wouldRecommend,
    );

    if (!mounted) return;
    _commentController.clear();
    setState(() {
      _submitting = false;
      _rating = 5;
      _selectedHighlights
        ..clear()
        ..add('Well Organized');
      _wouldRecommend = true;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Thank you for sharing your campaign feedback!'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.feedbackService,
        widget.campaignService,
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
        final entries = widget.feedbackService.allFeedback;
        final avgRating = widget.feedbackService.averageRating;
        final validCampaignId =
            campaigns.any((c) => c.id == _selectedCampaignId)
                ? _selectedCampaignId
                : (campaigns.isNotEmpty ? campaigns.first.id : null);

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Campaign Feedback',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  'Share your volunteer experience',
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
                  // Green average rating banner
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFFDE047),
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${avgRating.toStringAsFixed(1)} / 5.0 Average Rating',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Based on ${entries.length} volunteer review${entries.length == 1 ? '' : 's'}',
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
                  // Feedback form card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('Select Campaign', style: labelStyle),
                            const SizedBox(height: 6),
                            if (campaigns.isNotEmpty)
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
                            Text('Your Name', style: labelStyle),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                if ((value?.trim() ?? '').length < 2) {
                                  return 'Please enter your name.';
                                }
                                return null;
                              },
                              decoration: const InputDecoration(
                                hintText: 'e.g., Gayathri Raman',
                                prefixIcon: Icon(
                                  Icons.person_outline_rounded,
                                  color: AppColors.emerald,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Overall Rating', style: labelStyle),
                                Text(
                                  _ratingLabel(_rating),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(5, (index) {
                                final starValue = index + 1;
                                final selected = starValue <= _rating;
                                return IconButton(
                                  tooltip: '$starValue stars',
                                  onPressed: () =>
                                      setState(() => _rating = starValue),
                                  icon: Icon(
                                    selected
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    size: 34,
                                    color: selected
                                        ? const Color(0xFFF59E0B)
                                        : AppColors.textMuted,
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 10),
                            Text('What went well?', style: labelStyle),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _highlightOptions.map((option) {
                                final selected =
                                    _selectedHighlights.contains(option);
                                return FilterChip(
                                  label: Text(option),
                                  selected: selected,
                                  selectedColor: AppColors.mintTint,
                                  checkmarkColor: AppColors.primaryDark,
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? AppColors.primaryDark
                                        : (isDark
                                            ? AppColors.darkTextSecondary
                                            : AppColors.textSecondary),
                                  ),
                                  onSelected: (value) {
                                    setState(() {
                                      if (value) {
                                        _selectedHighlights.add(option);
                                      } else {
                                        _selectedHighlights.remove(option);
                                      }
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            Text('Experience Comments', style: labelStyle),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _commentController,
                              maxLines: 4,
                              maxLength: 350,
                              validator: (value) {
                                if ((value?.trim() ?? '').length < 10) {
                                  return 'Share a brief comment (10+ characters).';
                                }
                                return null;
                              },
                              decoration: const InputDecoration(
                                hintText:
                                    'Tell us about the cleanup, teamwork, supplies, or ideas to improve future drives.',
                                alignLabelWithHint: true,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Material(
                              color: isDark
                                  ? AppColors.darkSurface
                                  : AppColors.sageCanvas,
                              clipBehavior: Clip.antiAlias,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: isDark
                                      ? AppColors.darkBorder
                                      : AppColors.borderLight,
                                ),
                              ),
                              child: SwitchListTile(
                                title: const Text(
                                  'Recommend to others?',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: const Text(
                                  'Would you invite friends to join next time?',
                                  style: TextStyle(fontSize: 12),
                                ),
                                value: _wouldRecommend,
                                activeThumbColor: AppColors.primary,
                                onChanged: (value) {
                                  setState(() => _wouldRecommend = value);
                                },
                              ),
                            ),
                            const SizedBox(height: 18),
                            FilledButton.icon(
                              onPressed: _submitting ? null : _submit,
                              icon: const Icon(Icons.rate_review_outlined),
                              label: Text(
                                _submitting
                                    ? 'Submitting...'
                                    : 'Submit Feedback',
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
                  // Recent volunteer feedback
                  Text(
                    'Recent Feedback (${entries.length})',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  ...entries.map(
                    (fb) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _FeedbackCard(
                        feedback: fb,
                        campaignTitle: widget.campaignService
                            .campaignTitleById(fb.campaignId),
                        secondaryColor: secondary,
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

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({
    required this.feedback,
    required this.campaignTitle,
    required this.secondaryColor,
  });

  final CampaignFeedback feedback;
  final String campaignTitle;
  final Color secondaryColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    feedback.volunteerName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Row(
                  children: List.generate(5, (i) {
                    return Icon(
                      i < feedback.rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 16,
                      color: i < feedback.rating
                          ? const Color(0xFFF59E0B)
                          : AppColors.textMuted,
                    );
                  }),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              campaignTitle,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              feedback.comment,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: secondaryColor,
              ),
            ),
            if (feedback.highlights.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: feedback.highlights
                    .map(
                      (tag) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.mintTint,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
