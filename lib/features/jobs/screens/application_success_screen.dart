import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/widgets/app_page_route.dart';
import '../../application_status/screens/tracking_timeline_screen.dart';
import '../../main_layout.dart';
import '../widgets/apply_job/apply_job_colors.dart';

class ApplicationSuccessScreen extends StatefulWidget {
  final String jobTitle;
  final int? lamaranId;

  const ApplicationSuccessScreen({
    super.key,
    required this.jobTitle,
    this.lamaranId,
  });

  @override
  State<ApplicationSuccessScreen> createState() =>
      _ApplicationSuccessScreenState();
}

class _ApplicationSuccessScreenState extends State<ApplicationSuccessScreen>
    with TickerProviderStateMixin {
  late final AnimationController _flightController;
  late final AnimationController _hoverController;
  late final AnimationController _pulseController;
  late final ConfettiController _confettiController;

  late final Animation<double> _flightAnim;
  late final Animation<double> _contentAnim;

  @override
  void initState() {
    super.initState();
    _flightController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _flightAnim = CurvedAnimation(
      parent: _flightController,
      curve: const Interval(0.0, 0.78, curve: Curves.easeOutCubic),
    );
    _contentAnim = CurvedAnimation(
      parent: _flightController,
      curve: const Interval(0.35, 1.0, curve: Curves.easeOutCubic),
    );

    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );

    _flightController.forward().then((_) {
      if (mounted) {
        _hoverController.repeat(reverse: true);
        _confettiController.play();
      }
    });
  }

  @override
  void dispose() {
    _flightController.dispose();
    _hoverController.dispose();
    _pulseController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _goToBeranda() {
    Navigator.of(context).pushAndRemoveUntil(
      appPageRoute(const MainLayout(initialIndex: 0)),
      (route) => false,
    );
  }

  void _goToApplicationStatus() {
    final navigator = Navigator.of(context);
    navigator.pushAndRemoveUntil(
      appPageRoute(const MainLayout(initialIndex: 2)),
      (route) => false,
    );
    final id = widget.lamaranId;
    if (id != null) {
      navigator.push(
        appPageRoute(TrackingTimelineScreen(lamaranId: id)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _goToBeranda();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFBF7F0),
        body: Stack(
          children: [
            SafeArea(
              child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
            child: Column(
              children: [
                const Spacer(),

                // ── Animasi Pesawat Kertas ala Telegram Terbang ──
                _TelegramPlaneStage(
                  flightAnim: _flightAnim,
                  hoverAnim: _hoverController,
                  pulseAnim: _pulseController,
                ),
                const SizedBox(height: 22),

                // ── Informasi Lamaran Terkirim ──
                AnimatedBuilder(
                  animation: _contentAnim,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _contentAnim.value,
                      child: Transform.translate(
                        offset: Offset(0, 18 * (1 - _contentAnim.value)),
                        child: child,
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF3),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFF86EFAC)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: 14,
                              color: Color(0xFF16A34A),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'LAMARAN BERHASIL DIKIRIM',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: Color(0xFF166534),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Lamaran Terkirim!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          color: applyBrown,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B5344),
                            height: 1.55,
                          ),
                          children: [
                            const TextSpan(
                              text: 'Lamaran Anda untuk posisi ',
                            ),
                            TextSpan(
                              text: widget.jobTitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMain,
                              ),
                            ),
                            const TextSpan(
                              text:
                                  ' telah berhasil dikirim. Tim rekrutmen akan segera meninjau profil dan berkas Anda.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Kartu Ringkasan Informasi Lamaran
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.cardOutline.withValues(alpha: 0.7),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.textMain.withValues(alpha: 0.05),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF6EDE2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.timeline_rounded,
                                color: AppColors.brownDark,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Status Awal: Diproses',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textMain,
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'Anda dapat memantau tahapan seleksi dan jadwal wawancara melalui halaman Status Lamaran.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF7A6151),
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // ── Dua Tombol Navigasi: Lihat Status Lamaran & Kembali ──
                AnimatedBuilder(
                  animation: _contentAnim,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _contentAnim.value,
                      child: child,
                    );
                  },
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF8A6546),
                                Color(0xFF66462F),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF66462F)
                                    .withValues(alpha: 0.28),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: ElevatedButton.icon(
                            onPressed: _goToApplicationStatus,
                            icon: const Icon(
                              Icons.assignment_turned_in_rounded,
                              size: 19,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Lihat Status Lamaran',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: _goToBeranda,
                          icon: const Icon(
                            Icons.home_rounded,
                            size: 19,
                            color: AppColors.brownDark,
                          ),
                          label: const Text(
                            'Kembali',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppColors.brownDark,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: const BorderSide(
                              color: AppColors.cardOutline,
                              width: 1.4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 24,
              gravity: 0.25,
              colors: const [
                Color(0xFFC49A6C),
                Color(0xFFF6DFC2),
                Color(0xFF7B5E43),
                Color(0xFFFFFFFF),
              ],
            ),
          ),
          ],
        ),
      ),
    );
  }
}

class _TelegramPlaneStage extends StatelessWidget {
  final Animation<double> flightAnim;
  final Animation<double> hoverAnim;
  final Animation<double> pulseAnim;

  const _TelegramPlaneStage({
    required this.flightAnim,
    required this.hoverAnim,
    required this.pulseAnim,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 165,
      child: AnimatedBuilder(
        animation: Listenable.merge([flightAnim, hoverAnim, pulseAnim]),
        builder: (context, _) {
          final double t = flightAnim.value;
          final double pulse = pulseAnim.value;
          final double hoverDy =
              t >= 0.99 ? math.sin(hoverAnim.value * math.pi) * -6.0 : 0.0;

          // Kurva Bézier kuadratik: pesawat meluncur dari kiri-bawah ke tengah atas
          const Offset p0 = Offset(-74, 52);
          const Offset p1 = Offset(-18, -36);
          const Offset p2 = Offset(4, -4);

          final double oneMinusT = 1 - t;
          final double planeX = (oneMinusT * oneMinusT * p0.dx) +
              (2 * oneMinusT * t * p1.dx) +
              (t * t * p2.dx);
          final double planeY = (oneMinusT * oneMinusT * p0.dy) +
              (2 * oneMinusT * t * p1.dy) +
              (t * t * p2.dy) +
              hoverDy;

          // Sudut pesawat sedikit menanjak saat terbang lalu stabil mengarah ke kanan atas
          final double tiltAngle = -0.32 + ((1 - t) * 0.22);
          final double planeScale = 0.55 + (0.45 * t);

          return Stack(
            alignment: Alignment.center,
            children: [
              // Pulse ring halus di belakang medali
              Transform.scale(
                scale: 0.95 + (pulse * 0.28),
                child: Opacity(
                  opacity: ((1 - pulse) * 0.28).clamp(0.0, 1.0),
                  child: Container(
                    width: 126,
                    height: 126,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: applyGold,
                        width: 2.5,
                      ),
                    ),
                  ),
                ),
              ),

              // Lingkaran utama bertema espresso-latte
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF7B5E43),
                      Color(0xFF4A3428),
                    ],
                  ),
                  border: Border.all(
                    color: const Color(0xFFE7D0B3),
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4A3428).withValues(alpha: 0.24),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
              ),

              // Jejak garis putus-putus terbang pesawat
              CustomPaint(
                size: const Size(220, 165),
                painter: _FlightTrailPainter(
                  progress: t,
                  p0: p0,
                  p1: p1,
                  p2: p2,
                ),
              ),

              // Sparkle kecil di sekitar lingkaran
              if (t > 0.65)
                ..._buildSparkles(((t - 0.65) / 0.35).clamp(0.0, 1.0), pulse),

              // Pesawat kertas ala Telegram
              Transform.translate(
                offset: Offset(planeX, planeY),
                child: Transform.rotate(
                  angle: tiltAngle,
                  child: Transform.scale(
                    scale: planeScale,
                    child: const SizedBox(
                      width: 62,
                      height: 62,
                      child: CustomPaint(
                        painter: _TelegramPaperPlanePainter(),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildSparkles(double appear, double pulse) {
    final double twinkle = 0.75 + 0.25 * math.sin(pulse * 2 * math.pi);
    return [
      Positioned(
        top: 16,
        right: 36,
        child: Opacity(
          opacity: (appear * twinkle).clamp(0.0, 1.0),
          child: const Icon(
            Icons.auto_awesome_rounded,
            size: 18,
            color: Color(0xFFC49A6C),
          ),
        ),
      ),
      Positioned(
        bottom: 24,
        left: 34,
        child: Opacity(
          opacity: (appear * (1.2 - twinkle)).clamp(0.0, 1.0),
          child: const Icon(
            Icons.auto_awesome_rounded,
            size: 14,
            color: Color(0xFF16A34A),
          ),
        ),
      ),
    ];
  }
}

class _FlightTrailPainter extends CustomPainter {
  final double progress;
  final Offset p0;
  final Offset p1;
  final Offset p2;

  const _FlightTrailPainter({
    required this.progress,
    required this.p0,
    required this.p1,
    required this.p2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.05) return;
    final center = Offset(size.width / 2, size.height / 2);

    final Paint dashPaint = Paint()
      ..color = const Color(0xFFC49A6C).withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    const int segments = 18;
    for (int i = 0; i < segments; i += 2) {
      final double tStart = i / segments;
      final double tEnd = ((i + 1) / segments).clamp(0.0, 1.0);
      if (tStart > progress) break;
      final double clampedEnd = math.min(tEnd, progress);
      if (clampedEnd <= tStart) break;

      final Offset a = center + _quadBezier(p0, p1, p2, tStart);
      final Offset b = center + _quadBezier(p0, p1, p2, clampedEnd);
      canvas.drawLine(a, b, dashPaint);
    }
  }

  Offset _quadBezier(Offset a, Offset b, Offset c, double t) {
    final double omt = 1 - t;
    return Offset(
      (omt * omt * a.dx) + (2 * omt * t * b.dx) + (t * t * c.dx),
      (omt * omt * a.dy) + (2 * omt * t * b.dy) + (t * t * c.dy),
    );
  }

  @override
  bool shouldRepaint(_FlightTrailPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// CustomPainter ikon pesawat kertas dua-nada seperti Telegram.
class _TelegramPaperPlanePainter extends CustomPainter {
  const _TelegramPaperPlanePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Offset nose = Offset(w * 0.94, h * 0.16);
    final Offset topTail = Offset(w * 0.06, h * 0.48);
    final Offset centerFoldTop = Offset(w * 0.42, h * 0.60);
    final Offset centerFoldBottom = Offset(w * 0.47, h * 0.84);
    final Offset bottomWingTip = Offset(w * 0.72, h * 0.78);

    // Bayangan lembut di bawah pesawat
    final Path shadowPath = Path()
      ..moveTo(topTail.dx, topTail.dy + 4)
      ..lineTo(nose.dx, nose.dy + 4)
      ..lineTo(bottomWingTip.dx, bottomWingTip.dy + 4)
      ..close();
    canvas.drawPath(
      shadowPath,
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );

    // Sayap kiri atas (terang)
    final Path upperWing = Path()
      ..moveTo(topTail.dx, topTail.dy)
      ..lineTo(nose.dx, nose.dy)
      ..lineTo(centerFoldTop.dx, centerFoldTop.dy)
      ..close();
    canvas.drawPath(upperWing, Paint()..color = Colors.white);

    // Lipatan dalam (bayangan hangat)
    final Path innerFold = Path()
      ..moveTo(centerFoldTop.dx, centerFoldTop.dy)
      ..lineTo(nose.dx, nose.dy)
      ..lineTo(centerFoldBottom.dx, centerFoldBottom.dy)
      ..close();
    canvas.drawPath(innerFold, Paint()..color = const Color(0xFFE5CEB2));

    // Sayap kanan bawah (krem)
    final Path lowerWing = Path()
      ..moveTo(centerFoldTop.dx, centerFoldTop.dy)
      ..lineTo(nose.dx, nose.dy)
      ..lineTo(bottomWingTip.dx, bottomWingTip.dy)
      ..lineTo(centerFoldBottom.dx, centerFoldBottom.dy)
      ..close();
    canvas.drawPath(lowerWing, Paint()..color = const Color(0xFFF9EFE2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
