import 'package:material_ui/material_ui.dart';

/// Offline vector-style color-coded waste segregation bin illustration.
class WasteBinIllustration extends StatelessWidget {
  const WasteBinIllustration({
    super.key,
    required this.binColor,
    required this.emblemIcon,
    this.size = 76,
  });

  final Color binColor;
  final IconData emblemIcon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _BinPainter(color: binColor),
          ),
          Padding(
            padding: EdgeInsets.only(top: size * 0.14),
            child: Icon(
              emblemIcon,
              color: Colors.white,
              size: size * 0.30,
            ),
          ),
        ],
      ),
    );
  }
}

class _BinPainter extends CustomPainter {
  const _BinPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft ground shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.90),
        width: w * 0.58,
        height: h * 0.08,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.10),
    );

    // Subtle circular backdrop
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.50),
      w * 0.44,
      Paint()..color = color.withValues(alpha: 0.12),
    );

    // Bin body (trapezoid with rounded corners)
    final body = Path()
      ..moveTo(w * 0.24, h * 0.33)
      ..lineTo(w * 0.76, h * 0.33)
      ..lineTo(w * 0.70, h * 0.85)
      ..quadraticBezierTo(w * 0.69, h * 0.89, w * 0.64, h * 0.89)
      ..lineTo(w * 0.36, h * 0.89)
      ..quadraticBezierTo(w * 0.31, h * 0.89, w * 0.30, h * 0.85)
      ..close();
    canvas.drawPath(body, Paint()..color = color);

    // Subtle sheen highlight strip on left side
    final sheen = Path()
      ..moveTo(w * 0.29, h * 0.38)
      ..lineTo(w * 0.36, h * 0.38)
      ..lineTo(w * 0.39, h * 0.82)
      ..lineTo(w * 0.33, h * 0.82)
      ..close();
    canvas.drawPath(
      sheen,
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );

    // Lid handle
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.20),
          width: w * 0.20,
          height: h * 0.08,
        ),
        const Radius.circular(4),
      ),
      Paint()..color = color.withValues(alpha: 0.88),
    );

    // Lid bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.28),
          width: w * 0.62,
          height: h * 0.10,
        ),
        const Radius.circular(6),
      ),
      Paint()..color = color,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.33),
          width: w * 0.56,
          height: h * 0.03,
        ),
        const Radius.circular(2),
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );
  }

  @override
  bool shouldRepaint(covariant _BinPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
