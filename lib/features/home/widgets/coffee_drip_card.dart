// lib/features/home/widgets/coffee_drip_card.dart
import 'package:flutter/material.dart';

const _coffee = Color(0xFF635147);
const _coffeeDark = Color(0xFF4B362B);

/// Bentuk lelehan yang berbeda untuk tiap section.
enum CoffeeShape { tetesTengah, tetesKanan, gelombangBawah, tetesKiri }

/// Container section berlatar cairan kopi.
class CoffeeDripCard extends StatelessWidget {
  const CoffeeDripCard({
    super.key,
    required this.shape,
    required this.title,
    required this.child,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });
  final CoffeeShape shape;
  final String title;
  final Widget child;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final bawah = shape == CoffeeShape.gelombangBawah;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _coffee.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _LiquidPainter(shape),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 10, 16, bawah ? 62 : 16),
          child: Column(children: [
            SizedBox(
              height: bawah ? 52 : 92,
              child: Align(
                alignment: Alignment.topCenter,
                child: Row(children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(title,
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: bawah ? _coffee : Colors.white)),
                    ),
                  ),
                  if (onAction != null)
                    TextButton.icon(
                      onPressed: onAction,
                      style: TextButton.styleFrom(
                          foregroundColor: bawah ? _coffee : Colors.white),
                      icon: Icon(actionIcon, size: 20),
                      label: Text(actionLabel ?? ''),
                    ),
                ]),
              ),
            ),
            child,
          ]),
        ),
      ),
    );
  }
}

class _LiquidPainter extends CustomPainter {
  const _LiquidPainter(this.shape);
  final CoffeeShape shape;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Path();
    final drops = <(Offset, double)>[];

    switch (shape) {
      case CoffeeShape.tetesTengah:
        p
          ..lineTo(w, 0)
          ..lineTo(w, 58)
          ..cubicTo(w * .88, 46, w * .84, 70, w * .74, 68)
          ..cubicTo(w * .66, 66, w * .66, 96, w * .55, 96)
          ..cubicTo(w * .44, 96, w * .47, 58, w * .34, 60)
          ..cubicTo(w * .22, 62, w * .22, 82, w * .13, 80)
          ..cubicTo(w * .05, 78, w * .06, 56, 0, 58);
      case CoffeeShape.tetesKanan:
        p
          ..lineTo(w, 0)
          ..lineTo(w, 82)
          ..cubicTo(w * .93, 100, w * .84, 98, w * .80, 74)
          ..cubicTo(w * .76, 56, w * .66, 58, w * .60, 66)
          ..cubicTo(w * .52, 78, w * .45, 74, w * .40, 60)
          ..cubicTo(w * .30, 46, w * .12, 66, 0, 54);
        drops.addAll([(Offset(w * .72, 80), 4.5), (Offset(w * .53, 85), 3)]);
      case CoffeeShape.tetesKiri:
        p
          ..lineTo(w, 0)
          ..lineTo(w, 46)
          ..cubicTo(w * .80, 70, w * .62, 40, w * .48, 62)
          ..cubicTo(w * .40, 74, w * .32, 58, w * .27, 70)
          ..cubicTo(w * .23, 98, w * .11, 98, w * .10, 72)
          ..cubicTo(w * .09, 58, w * .03, 60, 0, 68);
        drops.add((Offset(w * .33, 84), 4));
      case CoffeeShape.gelombangBawah:
        p
          ..moveTo(0, h - 36)
          ..cubicTo(w * .18, h - 70, w * .34, h - 10, w * .55, h - 32)
          ..cubicTo(w * .74, h - 52, w * .86, h - 54, w, h - 30)
          ..lineTo(w, h)
          ..lineTo(0, h);
        drops.addAll([
          (Offset(w * .80, h - 50), 4.5),
          (Offset(w * .86, h - 60), 3),
        ]);
    }
    p.close();

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [_coffee, _coffeeDark],
      ).createShader(Offset.zero & size);
    canvas.drawPath(p, paint);
    for (final (pos, r) in drops) {
      canvas.drawCircle(pos, r, paint);
    }
  }

  @override
  bool shouldRepaint(_LiquidPainter old) => old.shape != shape;
}

/// Gaya field modern: isian krem, tanpa garis, fokus cokelat.
InputDecoration coffeeFieldDecoration({
  required String label,
  String? hint,
  IconData? icon,
  bool enabled = true,
}) {
  OutlineInputBorder border([Color c = Colors.transparent]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c, width: 1.5),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: const TextStyle(color: Color(0xFF8C7568), fontSize: 13),
    floatingLabelStyle:
        const TextStyle(color: _coffee, fontWeight: FontWeight.w700),
    hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
    prefixIcon: icon == null
        ? null
        : Icon(icon, size: 19, color: enabled ? _coffee : Colors.grey),
    filled: true,
    fillColor: enabled ? const Color(0xFFF8F0E7) : const Color(0xFFF4F2F0),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: border(),
    enabledBorder: border(),
    disabledBorder: border(),
    focusedBorder: border(_coffee),
  );
}

/// Kotak untuk satu data riwayat di dalam section.
final coffeeItemDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: _coffee.withValues(alpha: 0.14)),
  boxShadow: [
    BoxShadow(
      color: _coffee.withValues(alpha: 0.07),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ],
);

class CoffeeInput extends StatelessWidget {
  const CoffeeInput({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.icon,
    this.keyboardType,
    this.isTextArea = false,
    this.readOnly = false,
  });
  final String label, hint;
  final TextEditingController controller;
  final IconData? icon;
  final TextInputType? keyboardType;
  final bool isTextArea, readOnly;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: keyboardType,
        minLines: isTextArea ? 3 : 1,
        maxLines: isTextArea ? 5 : 1,
        style: TextStyle(
            fontSize: 14,
            color: readOnly ? Colors.grey.shade700 : _coffeeDark),
        decoration: coffeeFieldDecoration(
            label: label, hint: hint, icon: icon, enabled: !readOnly),
      ),
    );
  }
}