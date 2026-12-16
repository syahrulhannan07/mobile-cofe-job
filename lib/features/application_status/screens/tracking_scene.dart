// lib/features/application_status/screens/tracking_scene.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';

const _dark = Color(0xFF3D2722);
const _amber = Color(0xFFFBB041);
const _skin = Color(0xFFF6C9A0);
const _green = Color(0xFF4C9A52);

/// Adegan ilustrasi + judul + progress step sesuai status lamaran.
class TrackingScene extends StatefulWidget {
  const TrackingScene({
    super.key,
    required this.status,
    required this.namaKafe,
    this.riwayat = const {},
    this.jadwal,
  });
  final String status;
  final String namaKafe;
  final Set<String> riwayat; // status yang pernah dilalui (huruf kecil)
  final String? jadwal;

  @override
  State<TrackingScene> createState() => _TrackingSceneState();
}

class _TrackingSceneState extends State<TrackingScene>
    with TickerProviderStateMixin {
  late final _loop =
      AnimationController(vsync: this, duration: const Duration(seconds: 4));
  late final _tap = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 500));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _loop.stop();
      _loop.value = 0.5;
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    _tap.dispose();
    super.dispose();
  }

  // 0 Dikirim, 1 Review, 2 Wawancara, 3 Hasil
  int get _step {
    final s = widget.status.toLowerCase();
    if (s.contains('review')) return 1;
    if (s.contains('wawancara')) return 2;
    if (s.contains('diterima') || s.contains('ditolak')) return 3;
    return 0;
  }

  bool get _ditolak => widget.status.toLowerCase().contains('ditolak');

  @override
  Widget build(BuildContext context) {
    final (title, sub) = switch (_step) {
      0 => ('Lamaran dikirim', 'Lamaranmu meluncur ke ${widget.namaKafe}'),
      1 => ('Lagi direview', 'Tim ${widget.namaKafe} sedang membaca CV-mu'),
      2 => ('Tahap wawancara', widget.jadwal ?? 'Tunggu informasi jadwalnya'),
      _ => _ditolak
          ? ('Belum berjodoh', 'Tetap semangat, coba lowongan lainnya')
          : ('Selamat, kamu diterima!', 'Tunggu info dari ${widget.namaKafe}'),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => _tap.forward(from: 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: AspectRatio(
              aspectRatio: 1.2,
              child: CustomPaint(
                painter: _ScenePainter(
                    _loop, _tap, _step, _ditolak, widget.namaKafe),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(title,
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: _dark)),
        const SizedBox(height: 4),
        Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        const SizedBox(height: 18),
        _stepper(),
      ],
    );
  }

  Widget _stepper() {
    const labels = ['Dikirim', 'Review', 'Wawancara', 'Hasil'];
    const keys = ['diproses', 'dalam review', 'wawancara'];
    const icons = [
      Icons.send_rounded,
      Icons.search_rounded,
      Icons.forum_rounded,
      Icons.flag_rounded,
    ];
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: _step.toDouble()),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeInOut,
      builder: (context, progress, _) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(4, (i) {
          final active = i == _step;
          final done = i < _step &&
              (!_ditolak || i == 0 || widget.riwayat.contains(keys[i]));
          final color = active && _ditolak
              ? Colors.redAccent
              : (done || active ? _green : Colors.grey.shade300);
          Widget line(double fill) => Expanded(
                child: LinearProgressIndicator(
                  value: fill.clamp(0.0, 1.0),
                  minHeight: 3,
                  color: _green,
                  backgroundColor: Colors.grey.shade300,
                ),
              );
          return Expanded(
            child: Column(children: [
              Row(children: [
                i == 0
                    ? const Spacer()
                    : line((progress - i + 1) * 2 - 1),
                ScaleTransition(
                  scale: active
                      ? _loop.drive(TweenSequence([
                          TweenSequenceItem(
                              tween: Tween(begin: 1.0, end: 1.18), weight: 1),
                          TweenSequenceItem(
                              tween: Tween(begin: 1.18, end: 1.0), weight: 1),
                        ]))
                      : const AlwaysStoppedAnimation(1.0),
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: color,
                    child: Icon(
                        done
                            ? Icons.check_rounded
                            : (active && _ditolak
                                ? Icons.close_rounded
                                : icons[i]),
                        size: 16,
                        color: Colors.white),
                  ),
                ),
                i == 3 ? const Spacer() : line((progress - i) * 2),
              ]),
              const SizedBox(height: 6),
              Text(labels[i],
                  style: TextStyle(
                      fontSize: 11,
                      color: active ? _dark : Colors.grey,
                      fontWeight:
                          active ? FontWeight.bold : FontWeight.normal)),
            ]),
          );
        }),
      ),
    );
  }
}

// Kanvas desain 360 x 300
class _ScenePainter extends CustomPainter {
  _ScenePainter(this.loop, this.tap, this.step, this.ditolak, this.kafe)
      : super(repaint: Listenable.merge([loop, tap]));
  final Animation<double> loop, tap;
  final int step;
  final bool ditolak;
  final String kafe;
  late Canvas c;

  void box(double x, double y, double w, double h, Color color,
          [double r = 4]) =>
      c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
          Paint()..color = color);
  void dot(double x, double y, double r, Color color) =>
      c.drawCircle(Offset(x, y), r, Paint()..color = color);
  void line(double x1, double y1, double x2, double y2, Color color,
          [double w = 3]) =>
      c.drawLine(
          Offset(x1, y1),
          Offset(x2, y2),
          Paint()
            ..color = color
            ..strokeWidth = w
            ..strokeCap = StrokeCap.round);

  TextPainter text(String s, Color color) => TextPainter(
        text: TextSpan(
            text: s,
            style: TextStyle(
                color: color, fontSize: 13, fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: 200);

  void label(String s, Offset center, Color bg, Color fg, [double scale = 1]) {
    final t = text(s, fg);
    c.save();
    c.translate(center.dx, center.dy);
    c.scale(scale);
    box(-t.width / 2 - 10, -14, t.width + 20, 28, bg, 9);
    t.paint(c, Offset(-t.width / 2, -t.height / 2));
    c.restore();
  }

  // Karakter: (x, y) = tengah badan bagian bawah
  void person(double x, double y, Color shirt,
      {bool apron = false, bool sad = false}) {
    box(x - 22, y - 48, 44, 48, shirt, 16);
    if (apron) box(x - 13, y - 32, 26, 32, _dark);
    dot(x, y - 68, 21, _skin);
    box(x - 21, y - 92, 42, 17, _dark, 10); // rambut
    final blink = (loop.value * 2) % 1 > 0.94;
    for (final dx in [-8.0, 8.0]) {
      blink
          ? line(x + dx - 3, y - 68, x + dx + 3, y - 68, _dark, 2)
          : dot(x + dx, y - 68, 2.5, _dark);
    }
    c.drawArc(
        Rect.fromLTWH(x - 6, y - (sad ? 56 : 66), 12, 9),
        sad ? math.pi : 0,
        math.pi,
        false,
        Paint()
          ..color = _dark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
  }

  @override
  void paint(Canvas canvas, Size size) {
    c = canvas;
    c.scale(size.width / 360);
    final t = loop.value;
    final bob = math.sin(t * math.pi * 4) * 2.5;
    final jump = math.sin(tap.value * math.pi) * 18;
    final y = bob - jump;

    if (step == 0) {
      _street(t, y);
    } else {
      // Interior kafe
      box(0, 0, 360, 300, const Color(0xFFFDF2E2), 0);
      box(24, 40, 70, 80, const Color(0xFFBFE3F5), 8);
      line(59, 40, 59, 120, Colors.white, 4);
      box(262, 95, 76, 6, const Color(0xFFC89B6D));
      for (var i = 0; i < 3; i++) {
        box(268.0 + i * 24, 72, 16, 23, i == 1 ? _green : _amber);
      }
      label(kafe.toUpperCase(), const Offset(180, 30), _dark, Colors.white);

      if (step == 1) {
        person(180, 222 + y, _green, apron: true);
        final x = 180 + math.sin(t * math.pi * 2) * 18;
        box(153, 170, 54, 62, Colors.white, 5); // CV
        for (var i = 0; i < 4; i++) {
          line(162, 184.0 + i * 11, 198, 184.0 + i * 11, Colors.grey.shade400);
        }
        dot(x, 195, 15, _amber.withValues(alpha: 0.45));
        line(x + 10, 205, x + 22, 218, _dark, 6);
      } else if (step == 2) {
        person(95, 222 + (t < 0.5 ? y : 0.0), _green, apron: true);
        person(265, 222 + (t >= 0.5 ? y : 0.0), Colors.blueGrey);
      } else {
        person(180, 222 + (ditolak ? bob / 2 - jump : -bob.abs() * 3 - jump),
            ditolak ? Colors.blueGrey : _green,
            apron: !ditolak, sad: ditolak);
      }
      box(0, 220, 360, 80, const Color(0xFFD9AE7C), 0); // meja
      box(0, 220, 360, 10, const Color(0xFFC89B6D), 0);
      for (var i = 0; i < 3; i++) {
        box(18.0 + i * 114, 244, 96, 42, const Color(0x22000000), 8);
      }
      box(292, 196, 22, 24, Colors.white, 6); // cangkir
      for (var i = 0; i < 2 && !ditolak; i++) {
        final p = (t * 2 + i / 2) % 1;
        dot(298.0 + i * 9, 190 - p * 26, 3 + p * 3,
            Colors.brown.withValues(alpha: (1 - p) * 0.3));
      }
    }

    if (step == 3 && !ditolak) {
      for (var i = 0; i < 24; i++) {
        final p = (t * 2 + i * 0.137) % 1;
        box((i * 47.0) % 360, p * 230 - 10, 6, 9,
            [_amber, _green, Colors.redAccent][i % 3], 2);
      }
    }

    // Balon ucapan muncul bergantian, atau saat adegan diketuk
    final says = switch (step) {
      0 => ['Ngeeng! 🛵', 'CV-ku OTW!'],
      1 => ['Hmm, menarik…', 'Cek dulu ya 👀'],
      2 => ['Ceritakan dirimu', 'Siap, Kak! ✨'],
      _ => ditolak
          ? ['Tetap semangat ☕', 'Coba lagi ya!']
          : ['Yeay! 🎉', 'Selamat bergabung!'],
    };
    final second = t >= 0.5;
    final phase = (t * 2) % 1;
    final pop = tap.isAnimating
        ? 1.0
        : Curves.easeOutBack.transform((phase * 5).clamp(0.0, 1.0));
    final bx = step == 2 ? (second ? 262.0 : 98.0) : 180.0;
    if (phase < 0.85 || tap.isAnimating) {
      label(says[second ? 1 : 0], Offset(bx, step == 0 ? 80 : 100),
          Colors.white, _dark, pop);
    }
  }

  // Diproses: naik motor mengantar lamaran, latar bergerak
  void _street(double t, double y) {
    box(0, 0, 360, 300, const Color(0xFFD6EEF9), 0);
    dot(305, 45, 22, const Color(0xFFFFE08A));
    for (var i = 0; i < 6; i++) {
      final x = (i * 90 - t * 180) % 540 - 80;
      box(x, 110.0 + (i % 2) * 25, 55, 120, const Color(0xFFC9D8E8));
    }
    for (var i = 0; i < 3; i++) {
      final x = (i * 180 - t * 540) % 540 - 80;
      box(x + 26, 190, 8, 40, _dark);
      dot(x + 30, 180, 26, _green);
    }
    box(0, 228, 360, 72, const Color(0xFF5C6066), 0);
    for (var i = 0; i < 6; i++) {
      box((i * 80 - t * 960) % 480 - 60, 270, 40, 6, Colors.white);
    }
    person(175, 225 + y, _amber);
    box(154, 135 + y, 42, 15, Colors.redAccent, 9); // helm
    box(112, 184 + y, 36, 30, Colors.white, 4); // amplop
    line(114, 188 + y, 130, 200 + y, _dark, 2);
    line(146, 188 + y, 130, 200 + y, _dark, 2);
    box(125, 214 + y, 110, 26, _dark, 12);
    line(225, 220 + y, 214, 180 + y, _dark, 7);
    for (final x in [138.0, 225.0]) {
      dot(x, 244, 17, Colors.black87);
      final a = t * math.pi * 16;
      line(x, 244, x + math.cos(a) * 11, 244 + math.sin(a) * 11, Colors.white);
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.step != step || old.ditolak != ditolak || old.kafe != kafe;
}