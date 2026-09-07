import 'package:flutter/material.dart';

class IWireLogo extends StatelessWidget {
  final double width;
  final double height;
  final double? size;
  final Color circleColor;
  final Color waveColor;

  const IWireLogo({
    super.key,
    this.width = 138,
    this.height = 94,
    this.size,
    this.circleColor = const Color(0xFF00A3FF), // Vibrant electric cyan from screenshot
    this.waveColor = const Color(0xFF040814),
  });

  @override
  Widget build(BuildContext context) {
    final effectiveWidth = size != null ? size! * 1.45 : width;
    final effectiveHeight = size != null ? size! : height;

    return SizedBox(
      width: effectiveWidth,
      height: effectiveHeight,
      child: CustomPaint(
        size: Size(effectiveWidth, effectiveHeight),
        painter: _IWireLogoPainter(
          circleColor: circleColor,
          waveColor: waveColor,
        ),
      ),
    );
  }
}

class _IWireLogoPainter extends CustomPainter {
  final Color circleColor;
  final Color waveColor;

  _IWireLogoPainter({
    required this.circleColor,
    required this.waveColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Rect ovalRect = Rect.fromLTWH(0, 0, w, h);

    // 1. Draw Vibrant Electric Cyan Oval
    final Paint ovalPaint = Paint()
      ..color = circleColor
      ..isAntiAlias = true
      ..style = PaintingStyle.fill;

    canvas.drawOval(ovalRect, ovalPaint);

    // Clip to oval so waveform edges smoothly terminate inside the perimeter
    canvas.save();
    final Path clipPath = Path()..addOval(ovalRect);
    canvas.clipPath(clipPath);

    // 2. Draw the Black Waveform / Pulse
    final Paint wavePaint = Paint()
      ..color = waveColor
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.082
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Path wavePath = Path();

    // Exact waveform geometry matching the reference screenshot
    final points = [
      Offset(w * -0.05, h * 0.48), // Left entrance
      Offset(w * 0.04, h * 0.48),
      Offset(w * 0.16, h * 0.32),  // Peak 1
      Offset(w * 0.28, h * 0.82),  // Valley 1
      Offset(w * 0.39, h * 0.20),  // Peak 2
      Offset(w * 0.50, h * 0.88),  // Valley 2 (Deep center)
      Offset(w * 0.60, h * 0.14),  // Peak 3 (Highest crest)
      Offset(w * 0.71, h * 0.84),  // Valley 3
      Offset(w * 0.82, h * 0.28),  // Peak 4
      Offset(w * 0.93, h * 0.68),  // Valley 4
      Offset(w * 1.05, h * 0.48),  // Right exit
    ];

    wavePath.moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      wavePath.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(wavePath, wavePaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _IWireLogoPainter oldDelegate) {
    return oldDelegate.circleColor != circleColor ||
        oldDelegate.waveColor != waveColor;
  }
}
