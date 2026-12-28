import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Offline vector-style eco landscape banner for featured cleanup cards.
class CampaignBanner extends StatelessWidget {
  const CampaignBanner({
    super.key,
    required this.badgeLabel,
    required this.isBookmarked,
    required this.onBookmarkTap,
    this.height = 132,
  });

  final String badgeLabel;
  final bool isBookmarked;
  final VoidCallback onBookmarkTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(gradient: AppColors.bannerGradient),
          ),
          const CustomPaint(painter: _EcoHillsPainter()),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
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
                    'Featured · $badgeLabel',
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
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

class _EcoHillsPainter extends CustomPainter {
  const _EcoHillsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final sunPaint = Paint()..color = const Color(0xE6FEF9C3);
    canvas.drawCircle(Offset(w * 0.82, h * 0.28), 20, sunPaint);

    final backHill = Path()
      ..moveTo(0, h * 0.68)
      ..quadraticBezierTo(w * 0.22, h * 0.48, w * 0.45, h * 0.64)
      ..quadraticBezierTo(w * 0.72, h * 0.56, w, h * 0.66)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      backHill,
      Paint()..color = AppColors.emerald.withValues(alpha: 0.62),
    );

    final midHill = Path()
      ..moveTo(0, h * 0.80)
      ..quadraticBezierTo(w * 0.30, h * 0.64, w * 0.60, h * 0.78)
      ..quadraticBezierTo(w * 0.82, h * 0.72, w, h * 0.78)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      midHill,
      Paint()..color = AppColors.mintSurface.withValues(alpha: 0.22),
    );

    final frontWave = Path()
      ..moveTo(0, h * 0.90)
      ..quadraticBezierTo(w * 0.35, h * 0.82, w * 0.70, h * 0.90)
      ..quadraticBezierTo(w * 0.88, h * 0.92, w, h * 0.88)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      frontWave,
      Paint()..color = AppColors.white.withValues(alpha: 0.26),
    );

    // Stylized trees
    _drawTree(canvas, Offset(w * 0.14, h * 0.52), 16);
    _drawTree(canvas, Offset(w * 0.88, h * 0.56), 13);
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
