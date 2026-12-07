import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen>
    with TickerProviderStateMixin {
  late final AnimationController _waveController;
  late final AnimationController _entranceController;
  final Set<String> _viewedSteps = <String>{};

  static const List<_TutorialStep> _steps = <_TutorialStep>[
    _TutorialStep(
      id: '1.',
      numberLabel: '01',
      title: 'Cari Lowongan Pekerjaan',
      subtitle: 'Temukan posisi, lokasi, dan kategori kedai impianmu.',
      brewLabel: 'Cari Lowongan',
      description:
          'Gunakan fitur pencarian di halaman utama untuk menemukan pekerjaan berdasarkan posisi, lokasi, atau kategori yang Anda inginkan.',
      proTip:
          'Gunakan kata kunci spesifik seperti "Barista", "Cashier", atau nama kota agar hasil lebih akurat.',
      icon: Icons.search_rounded,
      fillLevel: 0.25,
      liquidColor: Color(0xFFD6A87C),
      foamColor: Color(0xFFEDD5BC),
    ),
    _TutorialStep(
      id: '2.',
      numberLabel: '02',
      title: 'Lamar Lowongan Tersebut',
      subtitle: 'Baca detail kualifikasi lalu ketuk Lamar Sekarang.',
      brewLabel: 'Lamar Lowongan',
      description:
          'Klik pada kartu lowongan yang menarik minat Anda, lalu tekan tombol Lamar Sekarang untuk memulai proses pendaftaran.',
      proTip:
          'Pastikan jam kerja dan lokasi outlet sesuai dengan ketersediaan waktu Anda sebelum mendaftar.',
      icon: Icons.work_outline_rounded,
      fillLevel: 0.30,
      liquidColor: Color(0xFFC49264),
      foamColor: Color(0xFFE5C4A1),
    ),
    _TutorialStep(
      id: '3.',
      numberLabel: '03',
      title: 'Upload Dokumen Lamaran',
      subtitle: 'Siapkan CV dan portofolio rapi dalam format PDF.',
      brewLabel: 'Upload Dokumen',
      description:
          'Pastikan CV, portofolio, dan dokumen pendukung lainnya dalam format PDF sudah siap untuk diunggah ke sistem.',
      proTip:
          'Beri nama file yang profesional seperti "CV_NamaLengkap.pdf" dengan ukuran file yang ringan.',
      icon: Icons.cloud_upload_outlined,
      fillLevel: 0.34,
      liquidColor: Color(0xFFB37E52),
      foamColor: Color(0xFFDAB490),
    ),
    _TutorialStep(
      id: '4.',
      numberLabel: '04',
      title: 'Jawab Pertanyaan Perusahaan',
      subtitle: 'Ceritakan pengalaman dan motivasimu secara jujur.',
      brewLabel: 'Jawab Pertanyaan',
      description:
          'Beberapa perusahaan memerlukan jawaban singkat terkait pengalaman Anda. Jawablah dengan jujur dan profesional.',
      proTip:
          'Ceritakan keahlian nyata seperti hospitality, kerja tim, atau penguasaan alat seduh secara ringkas.',
      icon: Icons.chat_bubble_outline_rounded,
      fillLevel: 0.38,
      liquidColor: Color(0xFF9E6B44),
      foamColor: Color(0xFFCEA27E),
    ),
    _TutorialStep(
      id: '5.',
      numberLabel: '05',
      title: 'Periksa dan Perbarui Profil',
      subtitle: 'Pastikan data diri dan kontak aktif selalu mutakhir.',
      brewLabel: 'Perbarui Profil',
      description:
          'Selalu perbarui data diri, pengalaman kerja, dan kontak Anda di menu Profil agar perusahaan mudah menghubungi Anda.',
      proTip:
          'Gunakan nomor WhatsApp aktif dan foto profil yang rapi agar HRD mudah mengenali kandidat.',
      icon: Icons.person_outline_rounded,
      fillLevel: 0.42,
      liquidColor: Color(0xFF835737),
      foamColor: Color(0xFFBC8E6B),
    ),
    _TutorialStep(
      id: '6.',
      numberLabel: '06',
      title: 'Review Data dan Kirim Lamaran',
      subtitle: 'Cek kembali semua isian sebelum menyajikan lamaranmu.',
      brewLabel: 'Review dan Kirim',
      description:
          'Cek kembali semua data yang sudah diisi. Jika sudah sesuai, klik Kirim Lamaran dan tunggu notifikasi selanjutnya.',
      proTip:
          'Setelah terkirim, pantau perkembangan lamaran Anda secara berkala di menu Status Lamaran.',
      icon: Icons.check_circle_outline_rounded,
      fillLevel: 0.47,
      liquidColor: Color(0xFF69432C),
      foamColor: Color(0xFFA77A59),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _waveController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  void _openStepDetail(int index) {
    final step = _steps[index];
    setState(() {
      _viewedSteps.add(step.id);
    });

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return _TutorialDetailDialog(
          steps: _steps,
          initialIndex: index,
          waveAnimation: _waveController,
          onStepChanged: (newIndex) {
            if (!mounted) return;
            setState(() {
              _viewedSteps.add(_steps[newIndex].id);
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double brewProgress = _viewedSteps.length / _steps.length;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Stack(
        children: [
          // Latar belakang hangat bertema kopi dengan jejak cincin cangkir halus
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFCF9F4),
                    Color(0xFFF6EFE5),
                    Color(0xFFEFE4D5),
                  ],
                ),
              ),
              child: CustomPaint(
                painter: _CoffeeBackdropPainter(),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(context),
                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    itemCount: _steps.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: _BrewHeroCard(
                            waveAnimation: _waveController,
                            viewedCount: _viewedSteps.length,
                            totalCount: _steps.length,
                            progress: brewProgress,
                          ),
                        );
                      }

                      final int stepIndex = index - 1;
                      final _TutorialStep step = _steps[stepIndex];
                      final bool isViewed = _viewedSteps.contains(step.id);

                      final double start = (stepIndex * 0.08).clamp(0.0, 0.5);
                      final double end = (start + 0.45).clamp(0.0, 1.0);
                      final Animation<double> itemAnim = CurvedAnimation(
                        parent: _entranceController,
                        curve: Interval(start, end, curve: Curves.easeOutCubic),
                      );

                      return AnimatedBuilder(
                        animation: itemAnim,
                        builder: (context, child) {
                          return Opacity(
                            opacity: itemAnim.value,
                            child: Transform.translate(
                              offset: Offset(0, 18 * (1 - itemAnim.value)),
                              child: child,
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _LiquidTutorialCard(
                            step: step,
                            stepIndex: stepIndex,
                            isViewed: isViewed,
                            waveAnimation: _waveController,
                            onTap: () => _openStepDetail(stepIndex),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          color: AppColors.brownLight,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 10,
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.textMain,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const Text(
              'Tutorial',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textMain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TutorialStep {
  final String id;
  final String numberLabel;
  final String title;
  final String subtitle;
  final String brewLabel;
  final String description;
  final String proTip;
  final IconData icon;
  final double fillLevel;
  final Color liquidColor;
  final Color foamColor;

  const _TutorialStep({
    required this.id,
    required this.numberLabel,
    required this.title,
    required this.subtitle,
    required this.brewLabel,
    required this.description,
    required this.proTip,
    required this.icon,
    required this.fillLevel,
    required this.liquidColor,
    required this.foamColor,
  });
}

class _BrewHeroCard extends StatelessWidget {
  final Animation<double> waveAnimation;
  final int viewedCount;
  final int totalCount;
  final double progress;

  const _BrewHeroCard({
    required this.waveAnimation,
    required this.viewedCount,
    required this.totalCount,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final String statusText = viewedCount == 0
        ? 'Ketuk kartu di bawah untuk mulai menyeduh langkah'
        : viewedCount == totalCount
            ? 'Racikan selesai! Kamu siap melamar pekerjaan'
            : '$viewedCount dari $totalCount langkah sudah dipelajari';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A3428).withValues(alpha: 0.16),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Base rich espresso gradient
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF3E271E),
                      Color(0xFF5A3B2C),
                      Color(0xFF7B543D),
                    ],
                  ),
                ),
              ),
            ),
            // Animated coffee crema liquid wave at the bottom of hero banner
            Positioned.fill(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: waveAnimation,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _CoffeeLiquidPainter(
                        wavePhase: waveAnimation.value * 2 * math.pi,
                        fillFraction: 0.28 + (progress * 0.14),
                        primaryColor:
                            const Color(0xFFC49A6C).withValues(alpha: 0.26),
                        secondaryColor:
                            const Color(0xFFE7C7A2).withValues(alpha: 0.18),
                        crestHighlightColor:
                            const Color(0xFFFBE8D3).withValues(alpha: 0.35),
                        waveAmplitude: 5.5,
                        phaseOffset: 0.4,
                        bubbleColor:
                            const Color(0xFFFFF4E6).withValues(alpha: 0.28),
                      ),
                    );
                  },
                ),
              ),
            ),
            // Subtle decorative icon watermark
            Positioned(
              right: -12,
              top: -12,
              child: Icon(
                Icons.coffee_maker_rounded,
                size: 112,
                color: const Color(0xFFFBEAD6).withValues(alpha: 0.08),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.coffee_rounded,
                              color: Color(0xFFF6DFC2),
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '$viewedCount/$totalCount',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFF6DFC2),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '6 Langkah Melamar di Cofe Job',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: const Color(0xFFF6E7D7).withValues(alpha: 0.88),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Brew progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      width: double.infinity,
                      height: 7,
                      color: Colors.white.withValues(alpha: 0.18),
                      alignment: Alignment.centerLeft,
                      child: AnimatedFractionallySizedBox(
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeOutCubic,
                        widthFactor: progress.clamp(0.06, 1.0),
                        heightFactor: 1.0,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFFE5BE90),
                                Color(0xFFF8DFBE),
                              ],
                            ),
                          ),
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
    );
  }
}

class _LiquidTutorialCard extends StatefulWidget {
  final _TutorialStep step;
  final int stepIndex;
  final bool isViewed;
  final Animation<double> waveAnimation;
  final VoidCallback onTap;

  const _LiquidTutorialCard({
    required this.step,
    required this.stepIndex,
    required this.isViewed,
    required this.waveAnimation,
    required this.onTap,
  });

  @override
  State<_LiquidTutorialCard> createState() => _LiquidTutorialCardState();
}

class _LiquidTutorialCardState extends State<_LiquidTutorialCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final step = widget.step;
    final double targetFill =
        widget.isViewed ? (step.fillLevel + 0.14).clamp(0.0, 0.72) : step.fillLevel;

    return AnimatedScale(
      scale: _isPressed ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: step.liquidColor.withValues(
                alpha: widget.isViewed ? 0.22 : 0.13,
              ),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Material(
            color: const Color(0xFFFFFCF7),
            child: InkWell(
              onTap: widget.onTap,
              onHighlightChanged: (highlighted) {
                setState(() => _isPressed = highlighted);
              },
              splashColor: step.liquidColor.withValues(alpha: 0.14),
              highlightColor: step.foamColor.withValues(alpha: 0.12),
              child: Stack(
                children: [
                  // Efek cairan kopi bergelombang di dalam card container
                  Positioned.fill(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: targetFill),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutCubic,
                      builder: (context, animatedFill, _) {
                        return RepaintBoundary(
                          child: AnimatedBuilder(
                            animation: widget.waveAnimation,
                            builder: (context, _) {
                              return CustomPaint(
                                painter: _CoffeeLiquidPainter(
                                  wavePhase:
                                      widget.waveAnimation.value * 2 * math.pi,
                                  fillFraction: animatedFill,
                                  primaryColor: step.liquidColor.withValues(
                                    alpha: widget.isViewed ? 0.24 : 0.17,
                                  ),
                                  secondaryColor: step.foamColor.withValues(
                                    alpha: widget.isViewed ? 0.34 : 0.25,
                                  ),
                                  crestHighlightColor:
                                      Colors.white.withValues(alpha: 0.65),
                                  waveAmplitude: 5.0,
                                  phaseOffset: widget.stepIndex * 1.15,
                                  bubbleColor:
                                      step.liquidColor.withValues(alpha: 0.24),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  // Border halus di atas efek cairan
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: widget.isViewed
                                ? step.liquidColor.withValues(alpha: 0.55)
                                : AppColors.cardOutline.withValues(alpha: 0.72),
                            width: widget.isViewed ? 1.4 : 1.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Konten Card Tutorial
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 15, 14, 15),
                    child: Row(
                      children: [
                        _MiniCoffeeCupBadge(
                          stepNumber: step.numberLabel,
                          icon: step.icon,
                          fillRatio: (widget.stepIndex + 1) / 6,
                          liquidColor: step.liquidColor,
                          isViewed: widget.isViewed,
                          waveAnimation: widget.waveAnimation,
                          phaseOffset: widget.stepIndex * 0.9,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: step.liquidColor
                                          .withValues(alpha: 0.13),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'LANGKAH ${step.numberLabel} • ${step.brewLabel.toUpperCase()}',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.5,
                                        color: Color.lerp(
                                          step.liquidColor,
                                          AppColors.textMain,
                                          0.55,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (widget.isViewed) ...[
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.verified_rounded,
                                      size: 15,
                                      color: Color.lerp(
                                        step.liquidColor,
                                        const Color(0xFF4A7C3A),
                                        0.55,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                step.title,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textMain,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                step.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.2,
                                  color: Color(0xFF725A4B),
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: step.liquidColor.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            color: Color.lerp(
                              step.liquidColor,
                              AppColors.textMain,
                              0.5,
                            ),
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Badge cangkir/gelas mini dengan cairan kopi bergelombang sesuai progres langkah.
class _MiniCoffeeCupBadge extends StatelessWidget {
  final String stepNumber;
  final IconData icon;
  final double fillRatio;
  final Color liquidColor;
  final bool isViewed;
  final Animation<double> waveAnimation;
  final double phaseOffset;

  const _MiniCoffeeCupBadge({
    required this.stepNumber,
    required this.icon,
    required this.fillRatio,
    required this.liquidColor,
    required this.isViewed,
    required this.waveAnimation,
    required this.phaseOffset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 54,
      decoration: BoxDecoration(
        color: const Color(0xFFF9F2E8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: liquidColor.withValues(alpha: 0.45),
          width: 1.3,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.5),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: waveAnimation,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _CoffeeLiquidPainter(
                        wavePhase: waveAnimation.value * 2 * math.pi,
                        fillFraction: 0.24 + (fillRatio * 0.48),
                        primaryColor: liquidColor.withValues(alpha: 0.82),
                        secondaryColor: liquidColor.withValues(alpha: 0.40),
                        crestHighlightColor:
                            Colors.white.withValues(alpha: 0.55),
                        waveAmplitude: 2.6,
                        phaseOffset: phaseOffset,
                        bubbleColor: Colors.white.withValues(alpha: 0.28),
                      ),
                    );
                  },
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.88),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textMain.withValues(alpha: 0.08),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    icon,
                    size: 16,
                    color: AppColors.textMain,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  stepNumber,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: fillRatio > 0.55 ? Colors.white : AppColors.textMain,
                    shadows: fillRatio > 0.55
                        ? [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.28),
                              blurRadius: 3,
                            ),
                          ]
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TutorialDetailDialog extends StatefulWidget {
  final List<_TutorialStep> steps;
  final int initialIndex;
  final Animation<double> waveAnimation;
  final ValueChanged<int> onStepChanged;

  const _TutorialDetailDialog({
    required this.steps,
    required this.initialIndex,
    required this.waveAnimation,
    required this.onStepChanged,
  });

  @override
  State<_TutorialDetailDialog> createState() => _TutorialDetailDialogState();
}

class _TutorialDetailDialogState extends State<_TutorialDetailDialog> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _goToStep(int index) {
    setState(() {
      _currentIndex = index;
    });
    widget.onStepChanged(index);
  }

  @override
  Widget build(BuildContext context) {
    final _TutorialStep step = widget.steps[_currentIndex];
    final bool hasPrev = _currentIndex > 0;
    final bool hasNext = _currentIndex < widget.steps.length - 1;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Container(
          color: const Color(0xFFFFFCF7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header espresso dengan efek ombak crema di bagian bawah header
              SizedBox(
                height: 126,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF3E271E),
                              Color.lerp(
                                const Color(0xFF5A3B2C),
                                step.liquidColor,
                                0.35,
                              )!,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: AnimatedBuilder(
                          animation: widget.waveAnimation,
                          builder: (context, _) {
                            return CustomPaint(
                              painter: _CoffeeLiquidPainter(
                                wavePhase:
                                    widget.waveAnimation.value * 2 * math.pi,
                                fillFraction: 0.22,
                                primaryColor: const Color(0xFFFFFCF7),
                                secondaryColor:
                                    step.foamColor.withValues(alpha: 0.45),
                                crestHighlightColor:
                                    step.foamColor.withValues(alpha: 0.8),
                                waveAmplitude: 5.0,
                                phaseOffset: _currentIndex * 0.8,
                                bubbleColor: Colors.transparent,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 16, 22),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.28),
                              ),
                            ),
                            child: Icon(
                              step.icon,
                              color: const Color(0xFFFBEAD6),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'LANGKAH ${step.numberLabel} • ${step.brewLabel.toUpperCase()}',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    color: Color(0xFFE7C7A2),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  step.title,
                                  style: const TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    height: 1.25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Color(0xFFF6DFC2),
                              size: 20,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF4F3B2F),
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F0E5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.cardOutline.withValues(alpha: 0.8),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 1),
                            child: Icon(
                              Icons.coffee_rounded,
                              size: 18,
                              color: AppColors.brownDark,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Tips',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textMain,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  step.proTip,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF6E5749),
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        if (hasPrev) ...[
                          OutlinedButton(
                            onPressed: () => _goToStep(_currentIndex - 1),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.brownDark,
                              side: BorderSide(
                                color: AppColors.brownLight
                                    .withValues(alpha: 0.8),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Sebelumnya'),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: FilledButton(
                            onPressed: hasNext
                                ? () => _goToStep(_currentIndex + 1)
                                : () => Navigator.pop(context),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.brownDark,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              hasNext ? 'Langkah Berikutnya' : 'Mengerti',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// CustomPainter gelombang cairan kopi berlapis dengan crema & micro-bubbles.
class _CoffeeLiquidPainter extends CustomPainter {
  final double wavePhase;
  final double fillFraction;
  final Color primaryColor;
  final Color secondaryColor;
  final Color crestHighlightColor;
  final double waveAmplitude;
  final double phaseOffset;
  final Color bubbleColor;

  const _CoffeeLiquidPainter({
    required this.wavePhase,
    required this.fillFraction,
    required this.primaryColor,
    required this.secondaryColor,
    required this.crestHighlightColor,
    required this.waveAmplitude,
    required this.phaseOffset,
    required this.bubbleColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final double baseLineY = size.height * (1.0 - fillFraction.clamp(0.0, 1.0));

    // Gelombang belakang (foam / crema lebih tinggi sedikit)
    final Path backWave = _buildWavePath(
      size: size,
      baseY: baseLineY - waveAmplitude * 0.65,
      amplitude: waveAmplitude * 0.85,
      frequency: 1.5,
      phase: -wavePhase + phaseOffset + 1.4,
    );
    canvas.drawPath(
      backWave,
      Paint()
        ..color = secondaryColor
        ..style = PaintingStyle.fill,
    );

    // Gelombang depan (cairan kopi utama)
    final Path frontWave = _buildWavePath(
      size: size,
      baseY: baseLineY,
      amplitude: waveAmplitude,
      frequency: 1.8,
      phase: wavePhase + phaseOffset,
    );
    canvas.drawPath(
      frontWave,
      Paint()
        ..color = primaryColor
        ..style = PaintingStyle.fill,
    );

    // Garis kilau crema di puncak gelombang depan
    final Path crestPath = Path();
    const int segments = 36;
    for (int i = 0; i <= segments; i++) {
      final double t = i / segments;
      final double x = t * size.width;
      final double y = baseLineY +
          math.sin((t * 1.8 * 2 * math.pi) + wavePhase + phaseOffset) *
              waveAmplitude;
      if (i == 0) {
        crestPath.moveTo(x, y);
      } else {
        crestPath.lineTo(x, y);
      }
    }
    canvas.drawPath(
      crestPath,
      Paint()
        ..color = crestHighlightColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );

    // Gelembung micro-crema halus di dalam cairan
    if (bubbleColor.a > 0) {
      final Paint bubblePaint = Paint()
        ..color = bubbleColor
        ..style = PaintingStyle.fill;

      const List<double> xFactors = <double>[0.18, 0.44, 0.72, 0.87];
      const List<double> radii = <double>[2.2, 3.0, 2.0, 2.6];

      for (int i = 0; i < xFactors.length; i++) {
        final double drift = math.sin(wavePhase + phaseOffset + i * 1.7);
        final double bx = (size.width * xFactors[i]) + drift * 4.0;
        final double by =
            baseLineY + 10.0 + ((i % 2) * 7.0) + math.cos(wavePhase + i) * 2.5;
        if (by < size.height - 4) {
          canvas.drawCircle(Offset(bx, by), radii[i], bubblePaint);
        }
      }
    }
  }

  Path _buildWavePath({
    required Size size,
    required double baseY,
    required double amplitude,
    required double frequency,
    required double phase,
  }) {
    final Path path = Path()..moveTo(0, size.height);
    const int steps = 40;
    for (int i = 0; i <= steps; i++) {
      final double t = i / steps;
      final double x = t * size.width;
      final double y =
          baseY + math.sin((t * frequency * 2 * math.pi) + phase) * amplitude;
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldRepaint(_CoffeeLiquidPainter oldDelegate) {
    return oldDelegate.wavePhase != wavePhase ||
        oldDelegate.fillFraction != fillFraction ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor;
  }
}

/// Dekorasi latar belakang lembut menyerupai jejak cincin cangkir kopi.
class _CoffeeBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint ringPaint = Paint()
      ..color = const Color(0xFFC49A6C).withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final Paint innerRingPaint = Paint()
      ..color = const Color(0xFFC49A6C).withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0;

    final Offset topRightCenter = Offset(size.width * 0.92, size.height * 0.14);
    canvas.drawCircle(topRightCenter, 72, ringPaint);
    canvas.drawCircle(topRightCenter, 66, innerRingPaint);

    final Offset bottomLeftCenter = Offset(size.width * 0.06, size.height * 0.84);
    canvas.drawCircle(bottomLeftCenter, 92, ringPaint);
    canvas.drawCircle(bottomLeftCenter, 84, innerRingPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
