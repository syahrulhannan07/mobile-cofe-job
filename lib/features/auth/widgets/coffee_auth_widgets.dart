// lib/features/auth/widgets/coffee_auth_widgets.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _coffee = Color(0xFF66462F);
const _coffeeLight = Color(0xFF8A6546);
const _text = Color(0xFF3B261C);
const _hint = Color(0xFFA68B77);

/// Header dengan lelehan kopi di bagian bawah.
class CoffeeHeader extends StatelessWidget {
  const CoffeeHeader({
    super.key,
    required this.title,
    this.height = 280,
    this.onBack,
  });
  final String title;
  final double height;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: SizedBox(
        width: double.infinity,
        height: height + top,
        child: CustomPaint(
          painter: _DripPainter(),
          child: Stack(children: [
            if (onBack != null)
              Positioned(
                top: top + 4,
                left: 8,
                child: IconButton(
                  tooltip: 'Kembali',
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white),
                ),
              ),
            Positioned(
              top: top + 20,
              left: 0,
              right: 0,
              child: Column(children: [
                Container(
                  width: 68,
                  height: 68,
                  padding: const EdgeInsets.all(9),
                  decoration: const BoxDecoration(
                      color: Color(0xFFFFFCF8), shape: BoxShape.circle),
                  child: Image.asset(
                    'assets/logo_cofe_job.png',
                    errorBuilder: (context, error, stack) => const Icon(Icons.coffee_rounded,
                        color: _coffee, size: 36),
                  ),
                ),
                const SizedBox(height: 12),
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _DripPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final b = size.height - 72; // garis dasar lelehan
    final path = Path()
      ..lineTo(w, 0)
      ..lineTo(w, b + 14)
      ..cubicTo(w * .95, b + 18, w * .95, b, w * .90, b + 2)
      ..cubicTo(w * .83, b + 4, w * .81, b + 56, w * .72, b + 56)
      ..cubicTo(w * .62, b + 56, w * .64, b + 10, w * .55, b + 10)
      ..cubicTo(w * .47, b + 10, w * .42, b + 50, w * .33, b + 50)
      ..cubicTo(w * .24, b + 50, w * .23, b + 10, w * .15, b + 10)
      ..cubicTo(w * .09, b + 10, w * .02, b + 26, 0, b - 4)
      ..close();
    // bayangan lembut di bawah cairan
    canvas.drawPath(
      path.shift(const Offset(0, 10)),
      Paint()
        ..color = _coffee.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_coffeeLight, _coffee],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_DripPainter old) => false;
}

/// Gaya input garis bawah seperti desain contoh.
InputDecoration coffeeInput(String hint, IconData icon, {Widget? suffix}) {
  UnderlineInputBorder line(Color c, [double w = 1]) =>
      UnderlineInputBorder(borderSide: BorderSide(color: c, width: w));
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: _hint, fontSize: 13.5),
    prefixIcon: Icon(icon, size: 19, color: _coffeeLight),
    suffixIcon: suffix,
    contentPadding: const EdgeInsets.symmetric(vertical: 14),
    enabledBorder: line(_hint),
    focusedBorder: line(_coffee, 2),
    errorBorder: line(Colors.red),
    focusedErrorBorder: line(Colors.red, 2),
  );
}

class CoffeeField extends StatefulWidget {
  const CoffeeField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.keyboardType,
    this.isPassword = false,
  });
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final TextInputType? keyboardType;
  final bool isPassword;

  @override
  State<CoffeeField> createState() => _CoffeeFieldState();
}

class _CoffeeFieldState extends State<CoffeeField> {
  late bool _hidden = widget.isPassword;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      obscureText: _hidden,
      style: const TextStyle(color: _text, fontSize: 14.5),
      decoration: coffeeInput(
        widget.hintText,
        widget.prefixIcon,
        suffix: widget.isPassword
            ? IconButton(
                tooltip: _hidden ? 'Tampilkan password' : 'Sembunyikan password',
                onPressed: () => setState(() => _hidden = !_hidden),
                icon: Icon(
                    _hidden
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 19,
                    color: _coffeeLight),
              )
            : null,
      ),
    );
  }
}