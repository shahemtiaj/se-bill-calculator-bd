import 'package:flutter/material.dart';

/// The SE Bill Calculator BD brand mark.
/// Renders the custom Electricity + Calculation geometric icon seamlessly.
class AppLogo extends StatelessWidget {
  final double size;
  final bool showBackground;
  final double borderRadius;

  const AppLogo({
    super.key,
    this.size = 48.0,
    this.showBackground = true,
    this.borderRadius = 14.0,
  });

  @override
  Widget build(BuildContext context) {
    final logoWidget = CustomPaint(
      size: Size(size, size),
      painter: _AppLogoPainter(showBackground: showBackground),
    );

    if (!showBackground) {
      return logoWidget;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1D4ED8),
            Color(0xFF2563EB),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: 0.25),
            blurRadius: size * 0.15,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size, size),
          painter: const _AppLogoPainter(showBackground: false),
        ),
      ),
    );
  }
}

class _AppLogoPainter extends CustomPainter {
  final bool showBackground;

  const _AppLogoPainter({this.showBackground = false});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 108.0;

    if (showBackground) {
      final bgPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);
    }

    // 1. Top Screen Visor in Electric Cyan
    final screenRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(29.0 * s, 24.0 * s, 50.0 * s, 15.0 * s),
      Radius.circular(6.0 * s),
    );
    final screenPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0284C7), Color(0xFF38BDF8)],
      ).createShader(screenRect.outerRect);
    canvas.drawRRect(screenRect, screenPaint);

    // Screen readout line
    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.4 * s
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(36.0 * s, 31.5 * s),
      Offset(52.0 * s, 31.5 * s),
      linePaint,
    );

    // Screen status dot
    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(69.0 * s, 31.5 * s), 1.6 * s, dotPaint);

    // 2. Keypad Matrix (4 Pure White Pads)
    final keyPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final keyRadius = Radius.circular(4.5 * s);

    final keys = [
      Rect.fromLTWH(29.0 * s, 47.0 * s, 14.0 * s, 14.0 * s),
      Rect.fromLTWH(65.0 * s, 47.0 * s, 14.0 * s, 14.0 * s),
      Rect.fromLTWH(29.0 * s, 67.0 * s, 14.0 * s, 14.0 * s),
      Rect.fromLTWH(65.0 * s, 67.0 * s, 14.0 * s, 14.0 * s),
    ];

    for (final k in keys) {
      canvas.drawRRect(RRect.fromRectAndRadius(k, keyRadius), keyPaint);
    }

    // 3. Dynamic Center Electric Lightning Bolt
    final boltPath = Path()
      ..moveTo(58.5 * s, 39.0 * s)
      ..lineTo(45.5 * s, 59.0 * s)
      ..lineTo(56.0 * s, 59.0 * s)
      ..lineTo(49.5 * s, 81.0 * s)
      ..lineTo(63.5 * s, 56.0 * s)
      ..lineTo(53.5 * s, 56.0 * s)
      ..close();

    // Outer cyan energy stroke
    final glowPaint = Paint()
      ..color = const Color(0xFF0EA5E9)
      ..strokeWidth = 4.0 * s
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(boltPath, glowPaint);

    // Solid white bolt core
    final boltCorePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawPath(boltPath, boltCorePaint);
  }

  @override
  bool shouldRepaint(covariant _AppLogoPainter oldDelegate) =>
      oldDelegate.showBackground != showBackground;
}
