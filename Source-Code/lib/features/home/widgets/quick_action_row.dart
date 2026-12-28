import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// Four-column row of quick actions on the Cleana homepage.
class QuickActionRow extends StatelessWidget {
  const QuickActionRow({
    super.key,
    required this.onHost,
    required this.onJoin,
    required this.onReport,
    required this.onSquads,
  });

  final VoidCallback onHost;
  final VoidCallback onJoin;
  final VoidCallback onReport;
  final VoidCallback onSquads;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionTile(
            label: 'Host',
            icon: Icons.add_rounded,
            background: AppColors.mintTint,
            foreground: AppColors.primary,
            onTap: onHost,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickActionTile(
            label: 'Join',
            icon: Icons.groups_rounded,
            background: AppColors.mintTint,
            foreground: AppColors.primary,
            onTap: onJoin,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickActionTile(
            label: 'Report',
            icon: Icons.photo_camera_outlined,
            background: AppColors.warningBg,
            foreground: AppColors.warningFg,
            onTap: onReport,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickActionTile(
            label: 'Squads',
            icon: Icons.emoji_events_outlined,
            background: AppColors.mintTint,
            foreground: AppColors.primary,
            onTap: onSquads,
          ),
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: foreground, size: 20),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
