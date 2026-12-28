import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';

/// 4-segment visual indicator of password strength.
class PasswordStrengthBar extends StatelessWidget {
  const PasswordStrengthBar({
    super.key,
    required this.password,
  });

  final String password;

  Color _colorForScore(int score) => switch (score) {
        1 => AppColors.error,
        2 => AppColors.warningFg,
        3 => AppColors.emerald,
        4 => AppColors.primary,
        _ => AppColors.borderLight,
      };

  @override
  Widget build(BuildContext context) {
    final score = Validators.passwordStrength(password);
    final activeColor = _colorForScore(score);
    final label = Validators.passwordStrengthLabel(score);

    return Column(
      children: [
        Row(
          children: List.generate(4, (index) {
            final isFilled = index < score;
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 6,
                margin: EdgeInsets.only(right: index == 3 ? 0 : 6),
                decoration: BoxDecoration(
                  color: isFilled ? activeColor : AppColors.borderLight,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Password strength',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: score == 0 ? AppColors.textSecondary : activeColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
