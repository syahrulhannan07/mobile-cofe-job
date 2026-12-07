// lib/features/auth/screens/register_screen.dart
import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../widgets/custom_text_field.dart';
import '../services/auth_service.dart';
import '../../main_layout.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // 1. Inisialisasi Controller
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  final AuthService _authService = AuthService();
  bool _isLoading = false;
  bool _otpSent = false;
  bool _sendingOtp = false;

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
                _showSnackBar("Masukkan kode OTP 6 digit");
                return;
              }
              setState(() => _isLoading = true);
              setDialogState(() {});
              final result = await _authService.registerPelamar(
                nama: _usernameController.text.trim(),
                email: _emailController.text.trim(),
                password: _passwordController.text.trim(),
                konfirmasi_password: _confirmPasswordController.text.trim(),
                peran: "Pelamar",
                kodeOtp: otp,
              );
              if (!mounted) return;
              setState(() => _isLoading = false);
              setDialogState(() {});
              if (result['status'] == true) {
                Navigator.of(dialogContext).pop();
                _showSnackBar("Registrasi berhasil! Silakan login.", isSuccess: true);
                Future.delayed(const Duration(seconds: 2), () {
                  if (mounted) Navigator.pop(context);
                });
              } else {
                _showSnackBar(result['message'] ?? "Registrasi gagal");
              }
            }

            Future<void> resendOtp() async {
              final name = _usernameController.text.trim();
              final email = _emailController.text.trim();
              setState(() => _sendingOtp = true);
              setDialogState(() {});
              final send = await _authService.kirimOtpRegistrasi(
                email: email,
                nama: name.isEmpty ? "Calon Pelamar" : name,
                tipe: "pelamar",
              );
              if (!mounted) return;
              setState(() => _sendingOtp = false);
              setDialogState(() {});
              _showSnackBar(send['message'] ?? "Gagal mengirim kode OTP", isSuccess: send['status'] == true);
            }

            return AlertDialog(
              backgroundColor: AppColors.cardBackground,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text("Verifikasi Kode OTP", style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Masukkan 6 digit kode OTP yang dikirim ke ${_emailController.text.trim()}.",
                      style: const TextStyle(fontSize: 13, color: AppColors.textMain)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: InputDecoration(
                      hintText: "Masukkan 6 digit kode",
                      counterText: "",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text("Cek inbox/spam. Kode berlaku 10 menit.", style: TextStyle(fontSize: 11, color: AppColors.textAccent)),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: (_isLoading || _sendingOtp) ? null : resendOtp,
                  child: Text(_sendingOtp ? "Mengirim..." : "Kirim ulang", style: const TextStyle(color: AppColors.textAccent)),
                ),
                TextButton(
                  onPressed: _isLoading ? null : () => Navigator.of(dialogContext).pop(),
                  child: const Text("Batal", style: TextStyle(color: AppColors.textMain)),
                ),
                ElevatedButton(
                  onPressed: _isLoading ? null : submitOtp,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.buttonMain, foregroundColor: AppColors.textOnButton),
                  child: _isLoading
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text("Verifikasi & Daftar"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // 2. Fungsi Register
  Future<void> _handleRegister() async {
    final String name = _usernameController.text.trim();
    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();
    final String confirmPassword = _confirmPasswordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showSnackBar("Semua field harus diisi");
      return;
    }

    if (password != confirmPassword) {
      _showSnackBar("Konfirmasi password tidak cocok");
      return;
    }

    setState(() => _sendingOtp = true);
    final send = await _authService.kirimOtpRegistrasi(
      email: email,
      nama: name,
      tipe: "pelamar",
    );
    if (!mounted) return;
    setState(() => _sendingOtp = false);
    if (send['status'] == true) {
      setState(() => _otpSent = true);
      _showSnackBar(send['message'] ?? "Kode OTP dikirim ke email.", isSuccess: true);
      await _showOtpDialog();
    } else {
      _showSnackBar(send['message'] ?? "Gagal mengirim kode OTP");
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
    _showSnackBar(
      "Login Google berhasil",
      isSuccess: true,
    );

    Future.delayed(const Duration(milliseconds: 500), () {
      Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const MainLayout(),
      ),
    );
    });
  } else {
    _showSnackBar(
      result['message'] ?? "Login Google gagal",
    );
  }
}

  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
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
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 40),

                // Logo
                Center(
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Image.asset(
                      'assets/logo_cofe_job.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.coffee_rounded,
                          size: 50,
                          color: Color(0xFF7B5E43),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Judul
                const Text(
                  "Selamat Datang di CAFE JOB",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMain,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Buat Akun untuk Careermu",
                  style: TextStyle(fontSize: 14, color: AppColors.textMain),
                ),
                const SizedBox(height: 24),

                // Container Putih (Form)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        spreadRadius: 2,
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      CustomTextField(
                        label: "Username",
                        controller: _usernameController,
                        hintText: "Masukkan username",
                        prefixIcon: Icons.person_outline,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: "Email",
                        controller: _emailController,
                        hintText: "Masukkan email",
                        prefixIcon: Icons.email_outlined,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: "Password",
                        isPassword: true,
                        controller: _passwordController,
                        hintText: "Masukkan password",
                        prefixIcon: Icons.lock_outline,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: "Konfirmasi Password",
                        isPassword: true,
                        controller: _confirmPasswordController,
                        hintText: "Masukkan ulang password",
                        prefixIcon: Icons.lock_outline,
                      ),
                      if (_otpSent) ...[
                        const SizedBox(height: 8),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Kode OTP sudah dikirim. Klik tombol daftar untuk membuka popup verifikasi.",
                            style: TextStyle(fontSize: 11, color: AppColors.textAccent),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),

                      // Navigasi ke Login
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text(
                            "Sudah punya akun? Masuk disini",
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textAccent,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Tombol Daftar
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: (_isLoading || _sendingOtp) ? null : _handleRegister,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.buttonMain,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 0,
                          ),
                          child: (_isLoading || _sendingOtp)
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Text(
                                  _otpSent ? "Masukkan Kode OTP" : "Daftar",
                                  style: const TextStyle(
                                    color: AppColors.textOnButton,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                      ),
                      if (_otpSent) ...[
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _sendingOtp ? null : () async {
                            await _showOtpDialog();
                          },
                          child: const Text("Buka popup kode OTP", style: TextStyle(color: AppColors.textAccent)),
                        ),
                      ],

                      const SizedBox(height: 16),
                      const Text(
                        "Atau",
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMain,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Tombol Google
                      OutlinedButton.icon(
                      onPressed: _isLoading
                          ? null
                          : _handleGoogleSignIn,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.g_mobiledata,
                              color: Color.fromRGBO(
                                74,
                                52,
                                40,
                                1,
                              ),
                              size: 30,
                            ),
                      label: Text(
                        _isLoading
                            ? "Memproses..."
                            : "Daftar dengan Google",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(
                          double.infinity,
                          50,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(30),
                        ),
                        side: const BorderSide(
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}