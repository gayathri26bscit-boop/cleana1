import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../models/cleanup_campaign.dart';
import '../../models/volunteer_profile.dart';
import '../../services/volunteer_service.dart';
import '../../shared/widgets/cleana_logo.dart';

/// Green-and-white volunteer registration form collecting name, email, phone, and address.
class VolunteerRegistrationScreen extends StatefulWidget {
  const VolunteerRegistrationScreen({
    super.key,
    required this.volunteerService,
    required this.campaigns,
    this.initialName = '',
    this.initialEmail = '',
  });

  final VolunteerService volunteerService;
  final List<CleanupCampaign> campaigns;
  final String initialName;
  final String initialEmail;

  @override
  State<VolunteerRegistrationScreen> createState() =>
      _VolunteerRegistrationScreenState();
}

class _VolunteerRegistrationScreenState
    extends State<VolunteerRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  String? _selectedCampaignId;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);

    final result = await widget.volunteerService.register(
      name: _nameController.text,
      email: _emailController.text,
      phoneNumber: _phoneController.text,
      address: _addressController.text,
      preferredCampaignId: _selectedCampaignId,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (!result.success) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(result.errorMessage ?? 'Registration failed.'),
          ),
        );
      return;
    }

    Navigator.of(context).pop<VolunteerProfile>(result.profile);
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
          'Volunteer Registration',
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
                // Green welcome header card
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
                              'Join as a Volunteer',
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Share your contact details to join local cleanup squads.',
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
                // Registration form card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Full Name', style: labelStyle),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.name],
                          validator: Validators.validateFullName,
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
                        Text('Email Address', style: labelStyle),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          validator: Validators.validateEmail,
                          decoration: const InputDecoration(
                            hintText: 'you@example.com',
                            prefixIcon: Icon(
                              Icons.email_outlined,
                              color: AppColors.emerald,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text('Phone Number', style: labelStyle),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.telephoneNumber],
                          validator: Validators.validatePhoneNumber,
                          decoration: const InputDecoration(
                            hintText: '+91 98765 43210',
                            prefixIcon: Icon(
                              Icons.phone_outlined,
                              color: AppColors.emerald,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text('Address', style: labelStyle),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _addressController,
                          maxLines: 3,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.fullStreetAddress],
                          validator: Validators.validateAddress,
                          decoration: const InputDecoration(
                            hintText:
                                'Street, area, city, and postal code',
                            alignLabelWithHint: true,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(bottom: 36),
                              child: Icon(
                                Icons.home_outlined,
                                color: AppColors.emerald,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        if (widget.campaigns.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Text(
                            'Preferred Campaign (Optional)',
                            style: labelStyle,
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String?>(
                            initialValue: _selectedCampaignId,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(
                                Icons.eco_outlined,
                                color: AppColors.emerald,
                                size: 20,
                              ),
                            ),
                            items: [
                              const DropdownMenuItem<String?>(
                                value: null,
                                child: Text('Any Upcoming Drive'),
                              ),
                              ...widget.campaigns.map(
                                (c) => DropdownMenuItem<String?>(
                                  value: c.id,
                                  child: Text(
                                    c.title,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() => _selectedCampaignId = value);
                            },
                          ),
                        ],
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: _submitting ? null : _submit,
                          icon: const Icon(Icons.volunteer_activism_outlined),
                          label: Text(
                            _submitting
                                ? 'Registering...'
                                : 'Register as Volunteer',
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
