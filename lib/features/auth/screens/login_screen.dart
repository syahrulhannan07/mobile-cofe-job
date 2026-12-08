import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/network/api_config.dart';
import '../../main_layout.dart';
import '../services/auth_service.dart';
import '../widgets/coffee_auth_backdrop.dart';
import '../widgets/custom_text_field.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final AuthService _authService = AuthService();
  bool _isLoading = false;

  // Menyimpan session login secara lengkap & sinkron
  Future<void> _saveLoginSession(
    Map<String, dynamic> userData,
    String token,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('token', token);

    if (userData['id_pengguna'] != null) {
      final int? idInt = int.tryParse(userData['id_pengguna'].toString());
      if (idInt != null) {
        await prefs.setInt('user_id', idInt);
      }
    }

    await prefs.setString('userEmail', userData['email'] ?? '');
    await prefs.setString('user_name', userData['nama_pengguna'] ?? '');
    await prefs.setString('userName', userData['nama_pengguna'] ?? '');
    await prefs.setString('userRole', userData['peran'] ?? '');
    await prefs.setString('auth_method', 'manual');
  }

  // Mengirim Token FCM ke Laravel Backend menggunakan ApiConfig
  Future<void> _uploadFcmTokenToBackend(String jwtToken) async {
    try {
      final String? fcmToken = await FirebaseMessaging.instance.getToken();

      if (fcmToken != null) {
        debugPrint('FCM Token Perangkat: $fcmToken');

        final dio = Dio();
        final response = await dio.post(
          ApiConfig.updateFcmToken,
          data: {'fcm_token': fcmToken},
          options: Options(
            headers: {
              'Authorization': 'Bearer $jwtToken',
              'Accept': 'application/json',
            },
          ),
        );

        if (response.statusCode == 200) {
          debugPrint('Token FCM berhasil disimpan di database Laravel.');
        }
      }
    } catch (e) {
      debugPrint('Gagal mengirim Token FCM ke backend: $e');
    }
  }

  Future<void> _handleLogin() async {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Email dan Password wajib diisi', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await _authService.login(email, password);

      if (mounted) {
        setState(() => _isLoading = false);
      }

      if (!mounted) return;

      if (result['status'] == true) {
        final userData = result['user'];
        final String token = result['token'] ?? '';

        if (userData == null || token.isEmpty) {
          _showMessage(
            'Gagal memproses data session dari server.',
            isError: true,
          );
          return;
        }

        final String peran = userData['peran'] ?? '';

        // VALIDASI AKTOR: Hanya Pelamar yang boleh masuk ke Mobile App
        if (peran == 'Pelamar') {
          await _saveLoginSession(userData, token);
          await _uploadFcmTokenToBackend(token);

          _showMessage('Login berhasil! Selamat datang', isError: false);

          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainLayout()),
          );
        } else {
          _showMessage(
            'Akses ditolak. Akun Anda terdaftar sebagai $peran. Silakan login melalui Website.',
            isError: true,
          );
        }
      } else {
        _showMessage(result['message'] ?? 'Login gagal', isError: true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      _showMessage(
        'Terjadi kesalahan sistem. Coba lagi nanti.',
        isError: true,
      );
    }
  }

  Future<void> _handleGoogleLogin() async {
    setState(() => _isLoading = true);

    try {
      final result = await _authService.signInWithGoogle();

      if (mounted) {
        setState(() => _isLoading = false);
      }

      if (!mounted) return;

      if (result['status'] == true) {
        final userData = result['user'];
        final String token = result['token'] ?? '';

        if (userData == null || token.isEmpty) {
          _showMessage(
            'Gagal memproses data akun Google',
            isError: true,
          );
          return;
        }

        final String peran = userData['peran'] ?? '';

        if (peran == 'Pelamar') {
          await _saveLoginSession(userData, token);
          await _uploadFcmTokenToBackend(token);

          _showMessage('Login Google berhasil');

          if (!mounted) return;

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MainLayout()),
          );
        } else {
          _showMessage(
            'Akses ditolak. Akun ini terdaftar sebagai $peran',
            isError: true,
          );
        }
      } else {
        _showMessage(
          result['message'] ?? 'Login Google gagal',
          isError: true,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      _showMessage(e.toString(), isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Stack(
        children: [
          // Background gradasi hangat + gelombang cairan kopi
          const CoffeeAuthBackdrop(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Medallion Logo
                    Container(
                      width: 108,
                      height: 108,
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
                            color: const Color(0xFF3B261C)
                                .withValues(alpha: 0.10),
                            blurRadius: 22,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/logo_cofe_job.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.coffee_rounded,
                            size: 56,
                            color: Color(0xFF7B5E43),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Badge Brand
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Headline & Subtitle dengan kontras terbaca nyaman
                    const Text(
                      'Selamat Datang',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF3B261C),
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Masuk dan temukan karier impianmu di CafeJob',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF8C6B54),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 26),

                    // Card Form Login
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
                            color: const Color(0xFF3B261C)
                                .withValues(alpha: 0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          CustomTextField(
                            label: 'Email',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            hintText: 'Masukkan email',
                            prefixIcon: Icons.email_outlined,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            label: 'Password',
                            isPassword: true,
                            controller: _passwordController,
                            hintText: 'Masukkan password',
                            prefixIcon: Icons.lock_outline_rounded,
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const ForgotPasswordScreen(),
                                  ),
                                );
                              },
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 4),
                                child: Text(
                                  'Lupa Password?',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF7B5E43),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Tombol Masuk
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: _isLoading
                                    ? null
                                    : const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFF8A6546),
                                          Color(0xFF66462F),
                                        ],
                                      ),
                                color: _isLoading ? Colors.grey.shade400 : null,
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: _isLoading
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
                                onPressed: _isLoading ? null : _handleLogin,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  disabledBackgroundColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.2,
                                        ),
                                      )
                                    : const Text(
                                        'Masuk',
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

                          // Divider "Atau"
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
                                  'atau',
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
                            onPressed: _isLoading ? null : _handleGoogleLogin,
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
                                        size: 24,
                                        color: Color(0xFF4A3428),
                                      ),
                                    ),
                                  ),
                            label: Text(
                              _isLoading
                                  ? 'Memproses...'
                                  : 'Masuk dengan Google',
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
                    const SizedBox(height: 22),

                    // Footer ke Daftar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Belum punya akun? ',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFF7A6151),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RegisterScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Daftar Sekarang',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF6B4C35),
                              decorationColor: Color(0xFF6B4C35),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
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
