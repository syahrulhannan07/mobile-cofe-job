// lib/features/auth/screens/register_screen.dart
import 'package:flutter/material.dart';

import '../../../../core/constants/colors.dart';
import '../../main_layout.dart';
import '../services/auth_service.dart';
import '../widgets/coffee_auth_backdrop.dart';
import '../widgets/custom_text_field.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  final AuthService _authService = AuthService();
  bool _isLoading = false;
  bool _sendingOtp = false;

  static final RegExp _emailPattern = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9\-]+(?:\.[a-zA-Z0-9\-]+)+$',
  );

  Future<void> _showOtpDialog() async {
    _otpController.clear();
    await showDialog<void>(
      context: context,
      barrierDismissible: !_isLoading,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> submitOtp() async {
              final otp = _otpController.text.trim();
              if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
                _showSnackBar('Masukkan kode OTP 6 digit');
                return;
              }
              setState(() => _isLoading = true);
              setDialogState(() {});

              final result = await _authService.registerPelamar(
                nama: _usernameController.text.trim(),
                email: _emailController.text.trim(),
                password: _passwordController.text.trim(),
                konfirmasi_password: _confirmPasswordController.text.trim(),
                peran: 'Pelamar',
                kodeOtp: otp,
              );

              if (!mounted) return;
              setState(() => _isLoading = false);
              if (dialogContext.mounted) {
                setDialogState(() {});
              }

              if (result['status'] == true) {
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
                _showSnackBar(
                  'Registrasi berhasil! Silakan masuk dengan akun Anda.',
                  isSuccess: true,
                );
                if (!mounted) return;
                if (Navigator.canPop(this.context)) {
                  Navigator.pop(this.context);
                } else {
                  Navigator.pushReplacement(
                    this.context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                }
              } else {
                _showSnackBar(result['message'] ?? 'Registrasi gagal');
              }
            }

            Future<void> resendOtp() async {
              final name = _usernameController.text.trim();
              final email = _emailController.text.trim();
              setState(() => _sendingOtp = true);
              setDialogState(() {});

              final send = await _authService.kirimOtpRegistrasi(
                email: email,
                nama: name.isEmpty ? 'Calon Pelamar' : name,
                tipe: 'pelamar',
              );

              if (!mounted) return;
              setState(() => _sendingOtp = false);
              if (dialogContext.mounted) {
                setDialogState(() {});
              }
              _showSnackBar(
                send['message'] ?? 'Gagal mengirim kode OTP',
                isSuccess: send['status'] == true,
              );
            }

            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 24,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  color: const Color(0xFFFFFCF8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header Espresso Modal OTP
                      Container(
                        padding: const EdgeInsets.fromLTRB(20, 18, 16, 16),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF4A3428),
                              Color(0xFF704F39),
                            ],
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.mark_email_read_outlined,
                                color: Color(0xFFF6DFC2),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Verifikasi Kode OTP',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Satu langkah lagi untuk menyelesaikan akun',
                                    style: TextStyle(
                                      color: Color(0xFFF3DEC6),
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: _isLoading
                                  ? null
                                  : () => Navigator.of(dialogContext).pop(),
                              icon: const Icon(
                                Icons.close_rounded,
                                color: Color(0xFFF3DEC6),
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: Color(0xFF5D4638),
                                  height: 1.45,
                                ),
                                children: [
                                  const TextSpan(
                                    text: 'Masukkan 6 digit kode OTP yang dikirim ke ',
                                  ),
                                  TextSpan(
                                    text: _emailController.text.trim(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF3B261C),
                                    ),
                                  ),
                                  const TextSpan(text: '.'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _otpController,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 8,
                                color: Color(0xFF3B261C),
                              ),
                              decoration: InputDecoration(
                                hintText: '000000',
                                hintStyle: const TextStyle(
                                  color: Color(0xFFCBB69F),
                                  letterSpacing: 8,
                                ),
                                counterText: '',
                                filled: true,
                                fillColor: const Color(0xFFFAF5EE),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 16,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFE4D1B9),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: Color(0xFF7B5E43),
                                    width: 1.6,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Cek inbox/spam. Berlaku 10 menit.',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFF8C6B54),
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: (_isLoading || _sendingOtp)
                                      ? null
                                      : resendOtp,
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    _sendingOtp ? 'Mengirim...' : 'Kirim ulang',
                                    style: const TextStyle(
                                      color: Color(0xFF7B5E43),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                OutlinedButton(
                                  onPressed: _isLoading
                                      ? null
                                      : () => Navigator.of(dialogContext).pop(),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF4A3428),
                                    side: const BorderSide(
                                      color: Color(0xFFE0C9A6),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text('Batal'),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _isLoading ? null : submitOtp,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF7B5E43),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: _isLoading
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Text(
                                            'Verifikasi & Daftar',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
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
          },
        );
      },
    );
  }

  Future<void> _handleRegister() async {
    final String name = _usernameController.text.trim();
    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();
    final String confirmPassword = _confirmPasswordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showSnackBar('Semua field harus diisi');
      return;
    }

    if (!_emailPattern.hasMatch(email)) {
      _showSnackBar('Format email tidak valid');
      return;
    }

    if (password != confirmPassword) {
      _showSnackBar('Konfirmasi password tidak cocok');
      return;
    }

    setState(() => _sendingOtp = true);
    final send = await _authService.kirimOtpRegistrasi(
      email: email,
      nama: name,
      tipe: 'pelamar',
    );
    if (!mounted) return;
    setState(() => _sendingOtp = false);

    if (send['status'] == true) {
      _showSnackBar(
        send['message'] ?? 'Kode OTP dikirim ke email.',
        isSuccess: true,
      );
      await _showOtpDialog();
    } else {
      _showSnackBar(send['message'] ?? 'Gagal mengirim kode OTP');
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);

    final result = await _authService.signInWithGoogle();

    if (mounted) {
      setState(() => _isLoading = false);
    }

    if (!mounted) return;

    if (result['status'] == true) {
      _showSnackBar('Login Google berhasil', isSuccess: true);

      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainLayout()),
      );
    } else {
      _showSnackBar(result['message'] ?? 'Login Google gagal');
    }
  }

  void _showSnackBar(String message, {bool isSuccess = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isSuccess ? Colors.green.shade700 : Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isBusy = _isLoading || _sendingOtp;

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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  const SizedBox(height: 12),

                  // Medallion Logo
                  Container(
                    width: 92,
                    height: 92,
                    padding: const EdgeInsets.all(12),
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
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.coffee_rounded,
                          size: 46,
                          color: Color(0xFF7B5E43),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'Buat Akun Baru',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF3B261C),
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Mulai langkah pertamamu bersama CAFE JOB',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF8C6B54),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Card Form Daftar
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFCF8),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: const Color(0xFFE7D7C2),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF3B261C).withValues(alpha: 0.08),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        CustomTextField(
                          label: 'Username',
                          controller: _usernameController,
                          hintText: 'Masukkan nama lengkap',
                          prefixIcon: Icons.person_outline_rounded,
                        ),
                        const SizedBox(height: 15),
                        CustomTextField(
                          label: 'Email',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          hintText: 'nama@email.com',
                          prefixIcon: Icons.email_outlined,
                        ),
                        const SizedBox(height: 15),
                        CustomTextField(
                          label: 'Password',
                          isPassword: true,
                          controller: _passwordController,
                          hintText: 'Buat password',
                          prefixIcon: Icons.lock_outline_rounded,
                        ),
                        const SizedBox(height: 15),
                        CustomTextField(
                          label: 'Konfirmasi Password',
                          isPassword: true,
                          controller: _confirmPasswordController,
                          hintText: 'Ulangi password',
                          prefixIcon: Icons.lock_outline_rounded,
                        ),
                        const SizedBox(height: 22),

                        // Tombol Daftar (selalu membuka popup OTP setelah OTP dikirim)
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: isBusy
                                  ? null
                                  : const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF8A6546),
                                        Color(0xFF66462F),
                                      ],
                                    ),
                              color: isBusy ? Colors.grey.shade400 : null,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: isBusy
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
                              onPressed: isBusy ? null : _handleRegister,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                disabledBackgroundColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              child: isBusy
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.2,
                                      ),
                                    )
                                  : const Text(
                                      'Daftar',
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
                        const SizedBox(height: 18),

                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: const Color(0xFFE4D1B9)
                                    .withValues(alpha: 0.9),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                'atau daftar dengan',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF9C7E68),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: const Color(0xFFE4D1B9)
                                    .withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Tombol Google
                        OutlinedButton.icon(
                          onPressed: _isLoading ? null : _handleGoogleSignIn,
                          icon: _isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF7B5E43),
                                  ),
                                )
                              : Container(
                                  width: 26,
                                  height: 26,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFF5ECE0),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.g_mobiledata_rounded,
                                      color: Color(0xFF4A3428),
                                      size: 24,
                                    ),
                                  ),
                                ),
                          label: Text(
                            _isLoading
                                ? 'Memproses...'
                                : 'Daftar dengan Google',
                            style: const TextStyle(
                              color: Color(0xFF3B261C),
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            side: const BorderSide(
                              color: Color(0xFFE0C9A6),
                              width: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Navigasi ke Login
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Sudah punya akun? ',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF7A6151),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Text(
                          'Masuk di sini',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF6B4C35),
                            decoration: TextDecoration.underline,
                            decorationColor: Color(0xFF6B4C35),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
          ),
        ],
      ),
    );
  }
}
