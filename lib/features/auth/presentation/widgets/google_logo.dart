import 'package:flutter/material.dart';

/// Vector-drawn Google "G" logo using [CustomPaint] (zero network assets).
class GoogleLogo extends StatelessWidget {
  /// Creates a [GoogleLogo] with the given square [size].
  const GoogleLogo({super.key, this.size = 20});

  /// Width and height of the logo.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Google logo',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _GoogleLogoPainter()),
      ),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);
    final radius = w * 0.42;
    final strokeWidth = w * 0.18;

    Paint arcPaint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromCircle(center: center, radius: radius);

    // Blue right-bottom arc + horizontal bar
    canvas.drawArc(rect, -0.35, 1.35, false, arcPaint(const Color(0xFF4285F4)));
    // Green bottom-left arc
    canvas.drawArc(rect, 1.0, 1.25, false, arcPaint(const Color(0xFF34A853)));
    // Yellow left arc
    canvas.drawArc(rect, 2.25, 1.0, false, arcPaint(const Color(0xFFFBBC05)));
    // Red top arc
    canvas.drawArc(rect, 3.25, 1.9, false, arcPaint(const Color(0xFFEA4335)));

    // Horizontal blue bar of the 'G'
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(w * 0.5, h * 0.42, w * 0.42, strokeWidth * 0.9),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
