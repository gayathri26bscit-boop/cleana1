import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../services/auth_service.dart';
import 'password_strength_bar.dart';

/// Registration form with username, email, password strength bar, and guidelines checkbox.
class SignUpForm extends StatefulWidget {
  const SignUpForm({
    super.key,
    required this.authService,
    required this.onSwitchToLogin,
  });

  final AuthService authService;
  final VoidCallback onSwitchToLogin;

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _acceptedTerms = false;
  bool _showTermsError = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    setState(() => _showTermsError = !_acceptedTerms);
    if (!formValid || !_acceptedTerms) return;

    setState(() => _isSubmitting = true);
    final result = await widget.authService.signUp(
      username: _usernameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!result.success && result.errorMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(result.errorMessage!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: Theme.of(context).brightness == Brightness.dark
          ? AppColors.darkTextPrimary
          : AppColors.primaryDark,
    );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Username', style: labelStyle),
          const SizedBox(height: 6),
          TextFormField(
            controller: _usernameController,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newUsername],
            validator: Validators.validateUsername,
            decoration: const InputDecoration(
              hintText: 'e.g., gayathri_green',
              prefixIcon: Icon(
                Icons.person_outline_rounded,
                color: AppColors.emerald,
                size: 20,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('Email address', style: labelStyle),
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
          Text('Password', style: labelStyle),
          const SizedBox(height: 6),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            validator: Validators.validatePassword,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Min. 6 characters',
              prefixIcon: const Icon(
                Icons.lock_outline_rounded,
                color: AppColors.emerald,
                size: 20,
              ),
              suffixIcon: TextButton(
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                child: Text(
                  _obscurePassword ? 'Show' : 'Hide',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          PasswordStrengthBar(password: _passwordController.text),
          const SizedBox(height: 10),
          InkWell(
            onTap: () {
              setState(() {
                _acceptedTerms = !_acceptedTerms;
                if (_acceptedTerms) _showTermsError = false;
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: _acceptedTerms,
                    activeColor: AppColors.primary,
                    onChanged: (value) {
                      setState(() {
                        _acceptedTerms = value ?? false;
                        if (_acceptedTerms) _showTermsError = false;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Text.rich(
                      TextSpan(
                        text: "I agree to Cleana's ",
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                        children: [
                          TextSpan(
                            text: 'Community Guidelines',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          TextSpan(text: ' & Terms.'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_showTermsError) ...[
            const SizedBox(height: 4),
            const Text(
              'Please agree to the Community Guidelines to continue.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
          ],
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _isSubmitting ? null : _submit,
            child: Text(_isSubmitting ? 'Creating...' : 'Create Account'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: widget.onSwitchToLogin,
            child: const Text('Log In to Existing Account'),
          ),
        ],
      ),
    );
  }
}
