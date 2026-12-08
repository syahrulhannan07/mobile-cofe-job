// lib/features/auth/screens/forgot_password_screen.dart
import 'package:flutter/material.dart';

import '../../../../core/constants/colors.dart';
import '../../../../features/auth/services/auth_service.dart';
import '../widgets/coffee_auth_backdrop.dart';

/// Halaman Lupa Password — langkah 1: kirim email reset.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  /// Mendukung domain standar maupun multi-subdomain seperti `@sma.belajar.id`.
  static final RegExp _emailPattern = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9\-]+(?:\.[a-zA-Z0-9\-]+)+$',
  );

  String _status = 'form';
  bool _sedangMemproses = false;
  String _pesanGalat = '';

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _kirimLinkReset() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _sedangMemproses = true;
      _pesanGalat = '';
    });

    try {
      final result = await _authService.forgotPassword(
        email: _emailController.text.trim(),
      );

      if (mounted) {
        if (result['status'] == true) {
          setState(() => _status = 'berhasil');
        } else {
          setState(() {
            _pesanGalat = result['message'] ??
                'Gagal mengirim link reset. Periksa email Anda atau coba lagi.';
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _pesanGalat =
              'Gagal mengirim link reset. Periksa email Anda atau coba lagi.';
        });
      }
    } finally {
      if (mounted) setState(() => _sedangMemproses = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CoffeeAuthBackdrop(),
          SizedBox.expand(
            child: SafeArea(
              child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Material(
                      color: const Color(0xFFFFFCF8),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFFE4D1B9),
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Color(0xFF3B261C),
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Medallion Logo / Ikon
                  Container(
                    width: 100,
                    height: 100,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFCF8),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFE4D1B9),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF3B261C).withValues(alpha: 0.10),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/logo_cofe_job.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.lock_reset_rounded,
                        size: 48,
                        color: Color(0xFF7B5E43),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (_status == 'form') _buildFormKirimEmail(),
                  if (_status == 'berhasil') _buildStatusBerhasil(),
                ],
              ),
            ),
          ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormKirimEmail() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFF2E5D5),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE0C9A6)),
            ),
            child: const Text(
              'PEMULIHAN AKUN',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: Color(0xFF7B5E43),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Lupa Password?',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: Color(0xFF3B261C),
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Masukkan email akun Anda. Kami akan mengirimkan tautan untuk mengatur ulang password.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF8C6B54),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 26),

          Container(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF8),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFFE7D7C2)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3B261C).withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alamat Email',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF3B261C),
                    fontSize: 13.5,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(
                    color: Color(0xFF3B261C),
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: const Color(0xFFFAF5EE),
                    hintText: 'contoh@email.com',
                    hintStyle: const TextStyle(
                      color: Color(0xFFA68B77),
                      fontSize: 13.5,
                    ),
                    prefixIcon: const Icon(
                      Icons.email_outlined,
                      size: 20,
                      color: Color(0xFF7B5E43),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xFFE4D1B9),
                        width: 1.1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xFF7B5E43),
                        width: 1.6,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Colors.red),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Colors.red,
                        width: 1.5,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email tidak boleh kosong.';
                    }
                    if (!_emailPattern.hasMatch(value.trim())) {
                      return 'Format email tidak valid.';
                    }
                    return null;
                  },
                ),

                if (_pesanGalat.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          size: 18,
                          color: Colors.red.shade700,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _pesanGalat,
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 12.5,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: _sedangMemproses
                          ? null
                          : const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF8A6546),
                                Color(0xFF66462F),
                              ],
                            ),
                      color: _sedangMemproses ? Colors.grey.shade400 : null,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: _sedangMemproses
                          ? null
                          : [
                              BoxShadow(
                                color: const Color(0xFF66462F)
                                    .withValues(alpha: 0.28),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ],
                    ),
                    child: ElevatedButton(
                      onPressed: _sedangMemproses ? null : _kirimLinkReset,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        disabledBackgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: _sedangMemproses
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Kirim Link Reset',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15.5,
                                letterSpacing: 0.3,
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
    );
  }

  Widget _buildStatusBerhasil() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF8),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE7D7C2)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B261C).withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Icon(
              Icons.mark_email_read_rounded,
              size: 34,
              color: Colors.green.shade700,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Email Terkirim!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF3B261C),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Link reset password telah dikirim ke:\n${_emailController.text.trim()}\n\nSilakan cek inbox (atau folder spam) dan klik link tersebut untuk mengatur ulang password Anda.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF6E584A),
              height: 1.55,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7B5E43),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Kembali ke Halaman Masuk',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => setState(() {
              _status = 'form';
              _pesanGalat = '';
            }),
            child: const Text(
              'Tidak menerima email? Kirim ulang',
              style: TextStyle(
                color: Color(0xFF6B4C35),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
