// lib/features/application_status/screens/status_animation.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';

const _dark = Color(0xFF3D2722);
const _amber = Color(0xFFFBB041);
const _cream = Color(0xFFFDF2E2);

/// Animasi kopi untuk setiap status lamaran (tanpa package tambahan).
class StatusAnimation extends StatefulWidget {
  const StatusAnimation({super.key, required this.status, this.size = 120});
  final String status;
  final double size;

  @override
  State<StatusAnimation> createState() => _StatusAnimationState();
}

class _StatusAnimationState extends State<StatusAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Hormati pengaturan "kurangi animasi" di perangkat
    if (MediaQuery.of(context).disableAnimations) {
      _c.stop();
      _c.value = 0.7;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Status ${widget.status}',
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _StatusPainter(_c, widget.status.toLowerCase()),
        ),
      ),
    );
  }
}

class _StatusPainter extends CustomPainter {
  _StatusPainter(this.anim, this.status) : super(repaint: anim);
  final Animation<double> anim;
  final String status;

  Paint _fill(Color c) => Paint()..color = c;
  Paint _line(Color c, [double w = 4]) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    final wave = math.sin(t * math.pi * 2);
    canvas.scale(size.width / 100);
    canvas.drawCircle(const Offset(50, 50), 50, _fill(_cream));

    if (status.contains('review')) {
      _review(canvas, t);
    } else if (status.contains('wawancara')) {
      _interview(canvas, t);
    } else if (status.contains('diterima')) {
      _cup(canvas, 1);
      _steam(canvas, t);
      _accepted(canvas, t);
    } else if (status.contains('ditolak')) {
      // Cangkir bergoyang pelan, tanpa uap
      canvas.save();
      canvas.translate(46, 78);
      canvas.rotate(wave * 0.07);
      canvas.translate(-46, -78);
      _cup(canvas, 0.25);
      canvas.restore();
      _badge(canvas, Colors.redAccent, 1);
      canvas.drawLine(const Offset(70, 22), const Offset(82, 34), _line(Colors.white));
      canvas.drawLine(const Offset(82, 22), const Offset(70, 34), _line(Colors.white));
    } else {
      // Diproses: kopi menetes dan cangkir terisi
      _cup(canvas, t);
      for (var i = 0; i < 2; i++) {
        final p = (t * 3 + i / 2) % 1;
        canvas.drawCircle(Offset(46, 14 + p * 30), 3, _fill(_dark));
      }
    }
  }

  void _cup(Canvas canvas, double level) {
    final body = RRect.fromRectAndCorners(
      const Rect.fromLTRB(26, 46, 66, 78),
      topLeft: const Radius.circular(3),
      topRight: const Radius.circular(3),
      bottomLeft: const Radius.circular(18),
      bottomRight: const Radius.circular(18),
    );
    canvas.drawArc(const Rect.fromLTWH(56, 50, 22, 18), -math.pi / 2, math.pi,
        false, _line(_dark, 5));
    canvas.drawRRect(body, _fill(Colors.white));
    canvas.save();
    canvas.clipRRect(body);
    canvas.drawRect(Rect.fromLTRB(26, 78 - 28 * level, 66, 78), _fill(_amber));
    canvas.restore();
    canvas.drawRRect(body, _line(_dark));
    canvas.drawLine(const Offset(22, 85), const Offset(70, 85), _line(_dark));
  }

  void _steam(Canvas canvas, double t) {
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3) % 1;
      final x = 35.0 + i * 11;
      final y = 40 - p * 14;
      final path = Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x - 5, y - 5, x, y - 10)
        ..quadraticBezierTo(x + 5, y - 15, x, y - 20);
      canvas.drawPath(
          path, _line(_dark.withValues(alpha: math.sin(p * math.pi) * 0.5), 3));
    }
  }

  // Dalam Review: kaca pembesar memindai berkas lamaran
  void _review(Canvas canvas, double t) {
    final paper = RRect.fromRectAndRadius(
        const Rect.fromLTWH(27, 18, 44, 62), const Radius.circular(6));
    canvas.drawRRect(paper, _fill(Colors.white));
    canvas.drawRRect(paper, _line(_dark, 3));
    for (var i = 0; i < 5; i++) {
      canvas.drawLine(Offset(35, 30.0 + i * 10),
          Offset(i.isEven ? 63 : 54, 30.0 + i * 10), _line(_amber, 3));
    }
    final a = t * math.pi * 2;
    final c = Offset(52 + math.cos(a) * 12, 49 + math.sin(a) * 14);
    canvas.drawCircle(c, 13, _fill(_amber.withValues(alpha: 0.25)));
    canvas.drawCircle(c, 13, _line(_dark));
    canvas.drawLine(
        c + const Offset(10, 10), c + const Offset(20, 20), _line(_dark, 6));
  }

  // Wawancara: dua balon percakapan bergantian
  void _interview(Canvas canvas, double t) {
    void bubble(Rect r, Color color, bool active, double tailX) {
      final rect = r.translate(0, active ? -3 : 0);
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(12)), _fill(color));
      canvas.drawPath(
          Path()
            ..moveTo(tailX - 6, rect.bottom - 1)
            ..lineTo(tailX, rect.bottom + 10)
            ..lineTo(tailX + 8, rect.bottom - 1),
          _fill(color));
      for (var i = 0; i < 3; i++) {
        final hop = active ? math.max(0, math.sin(t * math.pi * 8 - i)) * 4 : 0;
        canvas.drawCircle(Offset(rect.center.dx - 11 + i * 11, rect.center.dy - hop),
            3.2, _fill(_cream));
      }
    }

    bubble(const Rect.fromLTWH(13, 20, 50, 28), _dark, t < 0.5, 24);
    bubble(const Rect.fromLTWH(38, 54, 50, 28), _amber, t >= 0.5, 74);
  }

  // Diterima: centang muncul membal dan biji kopi menyebar
  void _accepted(Canvas canvas, double t) {
    final pop = Curves.elasticOut.transform((t * 2).clamp(0.0, 1.0));
    _badge(canvas, Colors.green, pop);
    canvas.drawPath(
        Path()
          ..moveTo(69, 28)
          ..lineTo(74, 33)
          ..lineTo(83, 23),
        _line(Colors.white));
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final r = 20 + t * 26;
      canvas.drawCircle(Offset(50 + math.cos(a) * r, 55 + math.sin(a) * r), 2.5,
          _fill((i.isEven ? _amber : _dark).withValues(alpha: 1 - t)));
    }
  }

  void _badge(Canvas canvas, Color color, double scale) =>
      canvas.drawCircle(const Offset(76, 28), 15 * scale, _fill(color));

  @override
  bool shouldRepaint(_StatusPainter old) => old.status != status;
}