import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/services/notification_navigation_service.dart';
import '../auth/screens/login_screen.dart';
import '../main_layout.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.isLoggedIn,
    this.navigatorKey,
    this.name = 'Cafe Job',
    this.nextPage,
  });

  final bool isLoggedIn;
  final GlobalKey<NavigatorState>? navigatorKey;
  final String name;
  final Widget? nextPage;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const List<String> _layers = [
    'ring',
    'cup',
    'wave',
    'steam1',
    'steam2',
    'steam3',
  ];
  static const String _logo = 'assets/logo_cofe_job.png';
  static const Color _background = Color(0xFFFBF7F2);
  static const Color _ink = Color(0xFF5A3A2E);

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  );
  late final AnimationController _steam = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _play();
  }

  Future<void> _play() async {
    await Future.wait([
      precacheImage(const AssetImage(_logo), context),
      for (final layer in _layers)
        precacheImage(AssetImage('assets/logo/$layer.png'), context),
    ]);
    if (!mounted) return;

    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion) {
      _intro.value = 1;
    } else {
      _steam.repeat();
      await _intro.forward().orCancel.catchError((_) {});
    }
    if (!mounted) return;

    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    final Widget destination =
        widget.nextPage ??
        (widget.isLoggedIn ? const MainLayout() : const LoginScreen());

    await Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 650),
        pageBuilder: (_, _, _) => destination,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );

    final key = widget.navigatorKey;
    if (key != null) {
      await NotificationNavigationService.consumeAndNavigate(key);
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _steam.dispose();
    super.dispose();
  }

  double _t(double begin, double end, [Curve curve = Curves.easeOutCubic]) =>
      Interval(begin, end, curve: curve).transform(_intro.value);

  Widget _layer(String name) => Image.asset(
    'assets/logo/$name.png',
    fit: BoxFit.contain,
    filterQuality: FilterQuality.medium,
  );

  Widget _steamLayer(int i) {
    final t = _t(0.55 + i * 0.07, 0.75 + i * 0.07);
    final wave = math.sin(_steam.value * 2 * math.pi - i * 1.3);
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(wave * 1.5, (1 - t) * 22 + wave * 3),
        child: _layer('steam${i + 1}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = math.min(MediaQuery.sizeOf(context).width * 0.6, 280.0);
    return Scaffold(
      backgroundColor: _background,
      body: Center(
        child: AnimatedBuilder(
          animation: Listenable.merge([_intro, _steam]),
          builder: (context, _) {
            final cup = _t(0.30, 0.58, Curves.easeOutBack);
            final wave = _t(0.45, 0.72, Curves.easeInOutCubic);
            final text = _t(0.72, 1.0);
            final settle = _t(0.90, 1.0, Curves.easeInOutCubic);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: width,
                  child: AspectRatio(
                    aspectRatio: 369 / 330,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Opacity(
                          opacity: 1 - settle,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipPath(
                                clipper: _SweepClipper(
                                  _t(0.0, 0.5, Curves.easeInOutCubic),
                                ),
                                child: _layer('ring'),
                              ),
                              Opacity(
                                opacity: cup.clamp(0.0, 1.0),
                                child: Transform.translate(
                                  offset: Offset(0, (1 - cup) * 30),
                                  child: _layer('cup'),
                                ),
                              ),
                              ClipRect(
                                clipper: _WipeClipper(wave),
                                child: _layer('wave'),
                              ),
                              for (var i = 0; i < 3; i++) _steamLayer(i),
                            ],
                          ),
                        ),
                        Opacity(
                          opacity: settle,
                          child: Image.asset(
                            _logo,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.medium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Opacity(
                  opacity: text,
                  child: Text(
                    widget.name,
                    style: TextStyle(
                      color: _ink,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1 + (1 - text) * 6,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SweepClipper extends CustomClipper<Path> {
  _SweepClipper(this.t);
  final double t;

  @override
  Path getClip(Size size) {
    if (t >= 1) return Path()..addRect(Offset.zero & size);
    final center = Offset(size.width * 0.453, size.height * 0.50);
    return Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: size.longestSide),
        -40 * math.pi / 180,
        -2 * math.pi * t,
        false,
      )
      ..close();
  }

  @override
  bool shouldReclip(_SweepClipper old) => old.t != t;
}

class _WipeClipper extends CustomClipper<Rect> {
  _WipeClipper(this.t);
  final double t;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * (0.33 + 0.33 * t), size.height);
  }

  @override
  bool shouldReclip(_WipeClipper old) => old.t != t;
}
