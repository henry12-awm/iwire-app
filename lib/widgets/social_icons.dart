import 'package:flutter/material.dart';

class GoogleLogo extends StatelessWidget {
  final double size;

  const GoogleLogo({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _GoogleLogoPainter(),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final center = Offset(w / 2, h / 2);
    final radius = w / 2;
    final strokeWidth = w * 0.22;

    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // 1. Blue arc (Right top / right edge)
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.45, 0.95, false, paint);

    // 2. Green arc (Bottom)
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.50, 1.35, false, paint);

    // 3. Yellow arc (Bottom-left to mid-left)
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 1.85, 1.30, false, paint);

    // 4. Red arc (Top-left to top)
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, 3.15, 1.45, false, paint);

    // 5. Blue Horizontal Crossbar
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;

    final barRect = Rect.fromLTRB(
      w * 0.45,
      h * 0.5 - strokeWidth / 2,
      w * 0.98,
      h * 0.5 + strokeWidth / 2,
    );
    canvas.drawRect(barRect, barPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class FacebookLogo extends StatelessWidget {
  final double size;
  final Color color;

  const FacebookLogo({
    super.key,
    this.size = 20,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _FacebookLogoPainter(color: color),
    );
  }
}

class _FacebookLogoPainter extends CustomPainter {
  final Color color;

  _FacebookLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final Path path = Path();
    // Pure vector crisp Facebook 'f' matching standard official geometry
    path.moveTo(w * 0.72, h * 0.35);
    path.lineTo(w * 0.55, h * 0.35);
    path.lineTo(w * 0.55, h * 0.22);
    path.cubicTo(w * 0.55, h * 0.14, w * 0.60, h * 0.10, w * 0.70, h * 0.10);
    path.lineTo(w * 0.85, h * 0.10);
    path.lineTo(w * 0.85, 0);
    path.lineTo(w * 0.65, 0);
    path.cubicTo(w * 0.45, 0, w * 0.35, h * 0.12, w * 0.35, h * 0.28);
    path.lineTo(w * 0.35, h * 0.35);
    path.lineTo(w * 0.18, h * 0.35);
    path.lineTo(w * 0.18, h * 0.54);
    path.lineTo(w * 0.35, h * 0.54);
    path.lineTo(w * 0.35, h * 1.0);
    path.lineTo(w * 0.55, h * 1.0);
    path.lineTo(w * 0.55, h * 0.54);
    path.lineTo(w * 0.72, h * 0.54);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FacebookLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
