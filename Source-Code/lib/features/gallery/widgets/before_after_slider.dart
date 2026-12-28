import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/cleanup_campaign.dart';

/// Interactive Before & After split comparison view with draggable divider.
class BeforeAfterSlider extends StatefulWidget {
  const BeforeAfterSlider({
    super.key,
    required this.category,
    this.height = 190,
  });

  final CampaignCategory category;
  final double height;

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _split = 0.5;

  void _updateSplit(double localX, double width) {
    if (width <= 0) return;
    setState(() {
      _split = (localX / width).clamp(0.08, 0.92);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final dividerX = width * _split;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: (details) {
              _updateSplit(details.localPosition.dx, width);
            },
            onTapDown: (details) {
              _updateSplit(details.localPosition.dx, width);
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Full AFTER (clean) scene underneath
                CustomPaint(
                  painter: _CleanupScenePainter(
                    category: widget.category,
                    isBefore: false,
                  ),
                ),
                // Clipped BEFORE (littered) scene on the left
                ClipRect(
                  clipper: _LeftSplitClipper(splitFraction: _split),
                  child: CustomPaint(
                    painter: _CleanupScenePainter(
                      category: widget.category,
                      isBefore: true,
                    ),
                  ),
                ),
                // BEFORE badge (top-left)
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xCC2D2A26),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'BEFORE',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ),
                // AFTER badge (top-right)
                Positioned(
                  right: 12,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'AFTER',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ),
                // Divider line
                Positioned(
                  left: dividerX - 1.5,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 3,
                    color: AppColors.white,
                  ),
                ),
                // Draggable handle pill
                Positioned(
                  left: dividerX - 18,
                  top: (widget.height / 2) - 18,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.compare_arrows_rounded,
                      color: AppColors.white,
                      size: 18,
                    ),
                  ),
                ),
                // Subtle drag hint (bottom center)
                Positioned(
                  bottom: 10,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.36),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Drag slider to compare',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LeftSplitClipper extends CustomClipper<Rect> {
  const _LeftSplitClipper({required this.splitFraction});

  final double splitFraction;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * splitFraction, size.height);
  }

  @override
  bool shouldReclip(covariant _LeftSplitClipper oldClipper) {
    return oldClipper.splitFraction != splitFraction;
  }
}

class _CleanupScenePainter extends CustomPainter {
  const _CleanupScenePainter({
    required this.category,
    required this.isBefore,
  });

  final CampaignCategory category;
  final bool isBefore;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Sky gradient
    final skyColors = isBefore
        ? const [Color(0xFF9CA3AF), Color(0xFFD6D3D1)]
        : switch (category) {
            CampaignCategory.beach => const [
                Color(0xFF38BDF8),
                Color(0xFFCCFBF1),
              ],
            CampaignCategory.river => const [
                Color(0xFF0EA5E9),
                Color(0xFFDCFCE7),
              ],
            _ => const [Color(0xFF86EFAC), Color(0xFFECFDF3)],
          };
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: skyColors,
        ).createShader(Offset.zero & size),
    );

    // Sun on AFTER scene only
    if (!isBefore) {
      canvas.drawCircle(
        Offset(w * 0.78, h * 0.25),
        20,
        Paint()..color = const Color(0xFFFEF08A),
      );
    }

    // Horizon / background layer
    final groundColor = isBefore
        ? const Color(0xFF78716C)
        : switch (category) {
            CampaignCategory.beach => const Color(0xFFFDE68A),
            CampaignCategory.river => const Color(0xFF0D9488),
            CampaignCategory.street => const Color(0xFF64748B),
            CampaignCategory.park => const Color(0xFF16A34A),
          };
    final horizonHill = Path()
      ..moveTo(0, h * 0.56)
      ..quadraticBezierTo(w * 0.30, h * 0.44, w * 0.62, h * 0.54)
      ..quadraticBezierTo(w * 0.85, h * 0.60, w, h * 0.50)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(horizonHill, Paint()..color = groundColor);

    // Foreground lush / dull layer
    final fgColor = isBefore
        ? const Color(0xFF57534E)
        : switch (category) {
            CampaignCategory.beach => const Color(0xFF0EA5E9),
            CampaignCategory.river => const Color(0xFF15803D),
            CampaignCategory.street => const Color(0xFF16A34A),
            CampaignCategory.park => const Color(0xFF15803D),
          };
    final fgPath = Path()
      ..moveTo(0, h * 0.74)
      ..quadraticBezierTo(w * 0.35, h * 0.66, w * 0.72, h * 0.74)
      ..quadraticBezierTo(w * 0.88, h * 0.78, w, h * 0.70)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(fgPath, Paint()..color = fgColor);

    // Trees
    final leafColor = isBefore ? const Color(0xFF8C7F70) : AppColors.brightLeaf;
    final treeHighlight =
        isBefore ? const Color(0xFFA8A29E) : AppColors.softMint;
    _drawTree(canvas, Offset(w * 0.16, h * 0.45), 18, leafColor, treeHighlight);
    _drawTree(canvas, Offset(w * 0.86, h * 0.47), 16, leafColor, treeHighlight);

    if (isBefore) {
      // Scattered litter objects for BEFORE state
      final litterPositions = [
        Offset(w * 0.10, h * 0.76),
        Offset(w * 0.22, h * 0.82),
        Offset(w * 0.34, h * 0.72),
        Offset(w * 0.44, h * 0.84),
        Offset(w * 0.56, h * 0.74),
        Offset(w * 0.66, h * 0.81),
        Offset(w * 0.78, h * 0.76),
        Offset(w * 0.88, h * 0.84),
        Offset(w * 0.28, h * 0.66),
        Offset(w * 0.60, h * 0.64),
      ];
      final colors = [
        const Color(0xFFF3F4F6),
        const Color(0xFFEF4444),
        const Color(0xFFFBBF24),
        const Color(0xFF60A5FA),
        const Color(0xFF1F2937),
      ];
      for (var i = 0; i < litterPositions.length; i++) {
        final pos = litterPositions[i];
        final paint = Paint()..color = colors[i % colors.length];
        if (i.isEven) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: pos, width: 14, height: 8),
              const Radius.circular(3),
            ),
            paint,
          );
        } else {
          canvas.drawCircle(pos, 5.5, paint);
        }
      }
    } else {
      // Sparkles & flowers for AFTER state
      final sparkles = [
        Offset(w * 0.58, h * 0.30),
        Offset(w * 0.68, h * 0.56),
        Offset(w * 0.80, h * 0.68),
        Offset(w * 0.42, h * 0.62),
      ];
      for (final s in sparkles) {
        _drawSparkle(canvas, s, 6);
      }
    }
  }

  void _drawTree(
    Canvas canvas,
    Offset crown,
    double radius,
    Color leafColor,
    Color highlight,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(crown.dx, crown.dy + radius + 8),
          width: 6,
          height: radius * 1.4,
        ),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF3F362C),
    );
    canvas.drawCircle(crown, radius, Paint()..color = leafColor);
    canvas.drawCircle(
      Offset(crown.dx - radius * 0.48, crown.dy + radius * 0.25),
      radius * 0.62,
      Paint()..color = highlight,
    );
  }

  void _drawSparkle(Canvas canvas, Offset center, double size) {
    final path = Path()
      ..moveTo(center.dx, center.dy - size)
      ..lineTo(center.dx + size * 0.28, center.dy - size * 0.28)
      ..lineTo(center.dx + size, center.dy)
      ..lineTo(center.dx + size * 0.28, center.dy + size * 0.28)
      ..lineTo(center.dx, center.dy + size)
      ..lineTo(center.dx - size * 0.28, center.dy + size * 0.28)
      ..lineTo(center.dx - size, center.dy)
      ..lineTo(center.dx - size * 0.28, center.dy - size * 0.28)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.white);
  }

  @override
  bool shouldRepaint(covariant _CleanupScenePainter oldDelegate) {
    return oldDelegate.category != category || oldDelegate.isBefore != isBefore;
  }
}
