import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/cleanup_campaign.dart';

/// Offline vector-style eco landscape banner tailored to each campaign category.
class CampaignBanner extends StatelessWidget {
  const CampaignBanner({
    super.key,
    required this.badgeLabel,
    required this.isBookmarked,
    required this.onBookmarkTap,
    this.category = CampaignCategory.park,
    this.isFeatured = true,
    this.height = 132,
  });

  final String badgeLabel;
  final bool isBookmarked;
  final VoidCallback onBookmarkTap;
  final CampaignCategory category;
  final bool isFeatured;
  final double height;

  LinearGradient _gradientForCategory(CampaignCategory cat) => switch (cat) {
        CampaignCategory.beach => const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D9488), Color(0xFF15803D), Color(0xFF14532D)],
          ),
        CampaignCategory.park => const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF22C55E), Color(0xFF15803D), Color(0xFF0F4D27)],
          ),
        CampaignCategory.river => const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0E7490), Color(0xFF0D9488), Color(0xFF166534)],
          ),
        CampaignCategory.street => const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF16A34A), Color(0xFF166534), Color(0xFF14532D)],
          ),
      };

  @override
  Widget build(BuildContext context) {
    final pillText = isFeatured ? 'Featured · $badgeLabel' : badgeLabel;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(gradient: _gradientForCategory(category)),
          ),
          CustomPaint(painter: _EcoScenePainter(category: category)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryDark.withValues(alpha: 0.14),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      pillText,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: AppColors.white.withValues(alpha: 0.94),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onBookmarkTap,
                    child: Padding(
                      padding: const EdgeInsets.all(7),
                      child: Icon(
                        isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_outline_rounded,
                        size: 18,
                        color: isBookmarked
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EcoScenePainter extends CustomPainter {
  const _EcoScenePainter({required this.category});

  final CampaignCategory category;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final sunPaint = Paint()..color = const Color(0xE6FEF9C3);
    canvas.drawCircle(Offset(w * 0.80, h * 0.28), 19, sunPaint);

    // Back terrain layer
    final backHill = Path()
      ..moveTo(0, h * 0.68)
      ..quadraticBezierTo(w * 0.24, h * 0.48, w * 0.48, h * 0.64)
      ..quadraticBezierTo(w * 0.75, h * 0.54, w, h * 0.66)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      backHill,
      Paint()..color = AppColors.emerald.withValues(alpha: 0.60),
    );

    switch (category) {
      case CampaignCategory.beach:
      case CampaignCategory.river:
        // Soft water waves
        final wave1 = Path()
          ..moveTo(0, h * 0.78)
          ..quadraticBezierTo(w * 0.25, h * 0.66, w * 0.50, h * 0.78)
          ..quadraticBezierTo(w * 0.75, h * 0.90, w, h * 0.76)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
        canvas.drawPath(
          wave1,
          Paint()..color = AppColors.mintSurface.withValues(alpha: 0.28),
        );
        final wave2 = Path()
          ..moveTo(0, h * 0.89)
          ..quadraticBezierTo(w * 0.32, h * 0.81, w * 0.66, h * 0.89)
          ..quadraticBezierTo(w * 0.86, h * 0.94, w, h * 0.87)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
        canvas.drawPath(
          wave2,
          Paint()..color = AppColors.white.withValues(alpha: 0.28),
        );
      case CampaignCategory.park:
        // Lush park canopies
        _drawTree(canvas, Offset(w * 0.16, h * 0.50), 18);
        _drawTree(canvas, Offset(w * 0.34, h * 0.56), 14);
        _drawTree(canvas, Offset(w * 0.88, h * 0.52), 16);
      case CampaignCategory.street:
        // Stylized avenue buildings + foreground trees
        final bldgPaint = Paint()
          ..color = AppColors.white.withValues(alpha: 0.18);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.10, h * 0.44, 34, h * 0.44),
            const Radius.circular(6),
          ),
          bldgPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.21, h * 0.34, 40, h * 0.54),
            const Radius.circular(6),
          ),
          bldgPaint,
        );
        _drawTree(canvas, Offset(w * 0.58, h * 0.58), 15);
        _drawTree(canvas, Offset(w * 0.86, h * 0.56), 13);
    }

    if (category == CampaignCategory.beach ||
        category == CampaignCategory.river) {
      _drawTree(canvas, Offset(w * 0.13, h * 0.52), 15);
      _drawTree(canvas, Offset(w * 0.89, h * 0.56), 12);
    }
  }

  void _drawTree(Canvas canvas, Offset crown, double radius) {
    final trunk = Paint()..color = AppColors.primaryDark;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(crown.dx, crown.dy + radius + 7),
          width: 5,
          height: radius * 1.4,
        ),
        const Radius.circular(3),
      ),
      trunk,
    );
    canvas.drawCircle(crown, radius, Paint()..color = AppColors.brightLeaf);
    canvas.drawCircle(
      Offset(crown.dx - radius * 0.55, crown.dy + radius * 0.35),
      radius * 0.62,
      Paint()..color = AppColors.softMint,
    );
  }

  @override
  bool shouldRepaint(covariant _EcoScenePainter oldDelegate) {
    return oldDelegate.category != category;
  }
}
