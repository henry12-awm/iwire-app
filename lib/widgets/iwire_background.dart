import 'dart:ui';
import 'package:flutter/material.dart';

class IWireBackground extends StatelessWidget {
  final Widget? child;

  const IWireBackground({
    super.key,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Deep Midnight Base Background
        Container(
          color: const Color(0xFF040714),
        ),

        // 2. Top-Right Atmospheric Glow (Figma: #7C70FF & #00FFFF / #182FB0 with Blur 200)
        Positioned(
          top: -size.height * 0.15,
          right: -size.width * 0.25,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 90, sigmaY: 90),
            child: Container(
              width: size.width * 1.1,
              height: size.height * 0.55,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(0.4, -0.4),
                  radius: 0.8,
                  colors: [
                    const Color(0xFF7C70FF).withValues(alpha: 0.38),
                    const Color(0xFF182FB0).withValues(alpha: 0.55),
                    const Color(0xFF00FFFF).withValues(alpha: 0.20),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.45, 0.75, 1.0],
                ),
              ),
            ),
          ),
        ),

        // 3. Mid-Left Soft Atmospheric Glow
        Positioned(
          top: size.height * 0.15,
          left: -size.width * 0.45,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 85, sigmaY: 85),
            child: Container(
              width: size.width * 0.95,
              height: size.height * 0.45,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.7,
                  colors: [
                    const Color(0xFF182FB0).withValues(alpha: 0.40),
                    const Color(0xFF7C70FF).withValues(alpha: 0.18),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
        ),

        // 4. Bottom Figma Shape (Figma: #182FB0, #00FFFF, #7C70FF with Layer blur 200)
        Positioned(
          bottom: -size.height * 0.18,
          left: -size.width * 0.35,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 95, sigmaY: 95),
            child: Transform.rotate(
              angle: -4.22 * (3.14159265359 / 180.0), // Exact -4.22° from Figma
              child: Container(
                width: size.width * 1.5,
                height: size.height * 0.55,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(180),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0x5500FFFF), // #00FFFF 0%
                      Color(0x99182FB0), // #182FB0 90.39%
                      Color(0x447C70FF), // #7C70FF
                    ],
                    stops: [0.0, 0.65, 1.0],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Child Content
        if (child != null) child!,
      ],
    );
  }
}
