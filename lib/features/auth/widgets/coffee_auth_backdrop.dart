import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Latar belakang bertema cairan kopi bergelombang untuk halaman autentikasi.
class CoffeeAuthBackdrop extends StatefulWidget {
  const CoffeeAuthBackdrop({super.key});

  @override
  State<CoffeeAuthBackdrop> createState() => _CoffeeAuthBackdropState();
}

class _CoffeeAuthBackdropState extends State<CoffeeAuthBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFCF8F2),
                Color(0xFFF6EFE4),
                Color(0xFFEDE0CE),
              ],
            ),
          ),
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _waveController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _CoffeeLiquidBackdropPainter(
                    phase: _waveController.value * 2 * math.pi,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _CoffeeLiquidBackdropPainter extends CustomPainter {
  final double phase;

  const _CoffeeLiquidBackdropPainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    // ── 1. Aliran cairan kopi lembut di bagian atas (crema & latte swirl) ──
    final Path topBackPour = _buildTopWavePath(
      size: size,
      baseY: size.height * 0.145,
      amplitude: 14,
      frequency: 1.1,
      phase: phase * 0.8 + 1.1,
      tiltDelta: -size.height * 0.045,
    );
    canvas.drawPath(
      topBackPour,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFD6AE82).withValues(alpha: 0.22),
            const Color(0xFFC49A6C).withValues(alpha: 0.10),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.24)),
    );

    final Path topFrontPour = _buildTopWavePath(
      size: size,
      baseY: size.height * 0.105,
      amplitude: 11,
      frequency: 1.35,
      phase: -phase + 0.3,
      tiltDelta: size.height * 0.035,
    );
    canvas.drawPath(
      topFrontPour,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            const Color(0xFF8C6242).withValues(alpha: 0.16),
            const Color(0xFFC49A6C).withValues(alpha: 0.11),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.20)),
    );

    // ── 2. Gelombang cairan kopi di bagian bawah ──
    final Path bottomBackWave = _buildBottomWavePath(
      size: size,
      baseY: size.height * 0.835,
      amplitude: 13,
      frequency: 1.25,
      phase: -phase + 1.8,
      tiltDelta: -18,
    );
    canvas.drawPath(
      bottomBackWave,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFD8B287).withValues(alpha: 0.26),
            const Color(0xFFC49A6C).withValues(alpha: 0.16),
          ],
        ).createShader(
          Rect.fromLTWH(0, size.height * 0.78, size.width, size.height * 0.22),
        ),
    );

    final Path bottomFrontWave = _buildBottomWavePath(
      size: size,
      baseY: size.height * 0.875,
      amplitude: 11,
      frequency: 1.55,
      phase: phase + 0.4,
      tiltDelta: 14,
    );
    canvas.drawPath(
      bottomFrontWave,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF9C6D47).withValues(alpha: 0.20),
            const Color(0xFF6E4B32).withValues(alpha: 0.26),
          ],
        ).createShader(
          Rect.fromLTWH(0, size.height * 0.82, size.width, size.height * 0.18),
        ),
    );

    // Garis kilau crema pada puncak gelombang depan bawah
    final Path crestLine = Path();
    const int segments = 48;
    for (int i = 0; i <= segments; i++) {
      final double t = i / segments;
      final double x = t * size.width;
      final double tilt = (t - 0.5) * 14;
      final double y = size.height * 0.875 +
          tilt +
          math.sin((t * 1.55 * 2 * math.pi) + phase + 0.4) * 11;
      if (i == 0) {
        crestLine.moveTo(x, y);
      } else {
        crestLine.lineTo(x, y);
      }
    }
    canvas.drawPath(
      crestLine,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );

    // ── 3. Tetesan / gelembung crema kopi halus ──
    final Paint dropletPaint = Paint()
      ..color = const Color(0xFF9C6D47).withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;

    const List<Offset> dropletAnchors = <Offset>[
      Offset(0.14, 0.84),
      Offset(0.32, 0.91),
      Offset(0.76, 0.86),
      Offset(0.88, 0.92),
      Offset(0.82, 0.16),
      Offset(0.22, 0.14),
    ];
    const List<double> dropletRadii = <double>[4.2, 3.0, 4.8, 3.4, 3.8, 2.8];

    for (int i = 0; i < dropletAnchors.length; i++) {
      final Offset anchor = dropletAnchors[i];
      final double dx = math.sin(phase + i * 1.3) * 4.5;
      final double dy = math.cos(phase + i * 1.1) * 3.5;
      canvas.drawCircle(
        Offset(size.width * anchor.dx + dx, size.height * anchor.dy + dy),
        dropletRadii[i],
        dropletPaint,
      );
    }
  }

  Path _buildTopWavePath({
    required Size size,
    required double baseY,
    required double amplitude,
    required double frequency,
    required double phase,
    required double tiltDelta,
  }) {
    final Path path = Path()..moveTo(0, 0);
    const int steps = 48;
    for (int i = 0; i <= steps; i++) {
      final double t = i / steps;
      final double x = t * size.width;
      final double tilt = (t - 0.5) * tiltDelta;
      final double y =
          baseY + tilt + math.sin((t * frequency * 2 * math.pi) + phase) * amplitude;
      if (i == 0) {
        path.lineTo(0, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  Path _buildBottomWavePath({
    required Size size,
    required double baseY,
    required double amplitude,
    required double frequency,
    required double phase,
    required double tiltDelta,
  }) {
    final Path path = Path()..moveTo(0, size.height);
    const int steps = 48;
    for (int i = 0; i <= steps; i++) {
      final double t = i / steps;
      final double x = t * size.width;
      final double tilt = (t - 0.5) * tiltDelta;
      final double y =
          baseY + tilt + math.sin((t * frequency * 2 * math.pi) + phase) * amplitude;
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldRepaint(_CoffeeLiquidBackdropPainter oldDelegate) {
    return oldDelegate.phase != phase;
  }
}
