// lib/features/auth/services/auth_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/network/api_config.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ================= SIGN IN / REGISTER WITH GOOGLE =================
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      UserCredential userCredential;

      if (kIsWeb) {
        // ── WEB ──────────────────────────────────────────────────────
        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.setCustomParameters({'prompt': 'select_account'});
        userCredential = await _auth.signInWithPopup(googleProvider);

      } else {
        // ── MOBILE (Android / iOS) ────────────────────────────────────
        // Paksa sign out dulu agar dialog pilih akun selalu muncul
        final GoogleSignIn googleSignIn = GoogleSignIn();
        debugPrint("GOOGLE SIGN IN START");
        await googleSignIn.signOut();
  
        // Mulai alur autentikasi Google
        final GoogleSignInAccount? googleUser =
        await googleSignIn.signIn();
        debugPrint("GOOGLE USER : ${googleUser?.email}");

        if (googleUser == null) {
          return {
            "status": false,
            "message": "Login Google dibatalkan",
          };
        }
        
        // Minta token autentikasi
        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;

        debugPrint("ACCESS TOKEN : ${googleAuth.accessToken != null}");
        debugPrint("ID TOKEN     : ${googleAuth.idToken != null}");
        
        // idToken wajib ada untuk Firebase
        if (googleAuth.idToken == null) {
          return {
            "status": false,
            "message":
                "Gagal mendapatkan token dari Google. Pastikan koneksi internet stabil.",
          };
        }

        // Buat credential Firebase dari token Google
        final OAuthCredential credential = GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
          // accessToken opsional di versi baru, tidak selalu tersedia
          accessToken: googleAuth.accessToken,
        );

        userCredential = await _auth.signInWithCredential(credential);
        debugPrint("FIREBASE SIGN IN WITH CREDENTIAL");
        debugPrint(
          "FIREBASE USER UID : ${userCredential.user?.uid}"
        );
      }

      final User? firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        return {
          "status": false,
          "message": "Gagal memperoleh data akun dari Firebase.",
        };
      }

      // Ambil Firebase ID token sebagai bukti identitas ke backend Laravel.
      // Aplikasi mobile tidak dapat memuat Cloudflare Turnstile, sehingga
      // backend memverifikasi ID token Firebase ini sebagai gantinya.
      final String? idToken = await firebaseUser.getIdToken();
      if (idToken == null || idToken.isEmpty) {
        return {
          "status": false,
          "message":
              "Gagal mendapatkan token keamanan dari Google. Silakan coba masuk kembali.",
        };
      }

      // Kirim ke backend Laravel
      final response = await http.post(
        Uri.parse(ApiConfig.googleAuth),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "nama_pengguna": firebaseUser.displayName ?? "Pengguna Google",
          "email": firebaseUser.email,
          "fcm_token": "",
          "id_token": idToken,
        }),
      );

      debugPrint("DEBUG Google Auth Status: ${response.statusCode}");
      debugPrint("DEBUG Google Auth Body: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final prefs = await SharedPreferences.getInstance();
        var responseData = data['data'];

        String? token =
            data['token'] ??
            (responseData != null
                ? responseData['token']?.toString()
                : null);

        if (token != null) {
          await prefs.setString("token", token);
          await prefs.setBool("isLoggedIn", true);
          await prefs.setString("auth_method", "google");

          if (responseData != null) {
            if (responseData['id_pengguna'] != null) {
              int? idInt =
                  int.tryParse(responseData['id_pengguna'].toString());
              if (idInt != null) await prefs.setInt("user_id", idInt);
            }
            await prefs.setString(
                "user_name", responseData['nama_pengguna'] ?? '');
            await prefs.setString(
                "userName", responseData['nama_pengguna'] ?? '');
            await prefs.setString("userEmail", responseData['email'] ?? '');
            await prefs.setString(
                "userRole", responseData['peran'] ?? 'Pelamar');
          }

          return {
            "status": true,
            "message": data["message"] ?? "Berhasil masuk dengan Google",
            "token": token,
            "user": responseData,
          };
        } else {
          return {
            "status": false,
            "message":
                "Sinkronisasi berhasil, namun token session tidak ditemukan.",
          };
        }
      } else {
        return {
          "status": false,
          "message": data["message"] ??
              "Gagal mensinkronisasikan data ke database utama.",
        };
      }
    } catch (e, stackTrace) {
      debugPrint("========== GOOGLE AUTH ERROR ==========");
      debugPrint("ERROR TYPE : ${e.runtimeType}");
      debugPrint("ERROR      : $e");
      debugPrint("STACKTRACE :");
      debugPrint(stackTrace.toString());
      debugPrint("======================================");

      String pesanError = "Terjadi kesalahan saat login dengan Google.";
      final errStr = e.toString();

      if (errStr.contains('network_error') ||
          errStr.contains('NetworkException')) {
        pesanError = "Tidak ada koneksi internet. Periksa jaringan Anda.";
      } else if (errStr.contains('sign_in_canceled') ||
          errStr.contains('canceled')) {
        pesanError = "Login Google dibatalkan.";
      } else if (errStr.contains('sign_in_failed')) {
        pesanError =
            "Login Google gagal. Pastikan Google Play Services aktif.";
      } else if (e is FirebaseAuthException) {
        pesanError = "Firebase Error: ${e.message}";
      }

      return {"status": false, "message": pesanError};
    }
  }

  // ================= LOGIN MANUAL =================
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.login),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"email": email, "kata_sandi": password, "skip_turnstile": true}),
      );

      print("DEBUG Status: ${response.statusCode}");
      print("DEBUG Body: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        var responseData = data['data'];

        String? token = responseData != null ? responseData['token']?.toString() : null;

        if (token != null) {
          var userProfile = responseData['pengguna'] ?? {};

          await prefs.setString("token", token);
          await prefs.setBool("isLoggedIn", true);
          await prefs.setString("auth_method", "manual");

          if (userProfile['id_pengguna'] != null) {
            int? idInt = int.tryParse(userProfile['id_pengguna'].toString());
            if (idInt != null) {
              await prefs.setInt("user_id", idInt);
            }
          }

          await prefs.setString("user_name", userProfile['nama_pengguna'] ?? '');
          await prefs.setString("userName", userProfile['nama_pengguna'] ?? '');
          await prefs.setString("userEmail", userProfile['email'] ?? '');
          await prefs.setString("userRole", userProfile['peran'] ?? '');

          return {
            "status": true,
            "message": data["message"] ?? "Login Berhasil",
            "token": token,
            "user": userProfile,
          };
        } else {
          return {
            "status": false,
            "message": "Login berhasil, namun token tidak ditemukan.",
          };
        }
      } else {
        return {
          "status": false,
          "message": data["message"] ?? "Email atau Password salah",
        };
      }
    } catch (e) {
      print("CRITICAL ERROR: $e");
      return {
        "status": false,
        "message": "Terjadi kesalahan sistem saat memproses data akun.",
      };
    }
  }

  // ================= KIRIM OTP REGISTRASI =================
  Future<Map<String, dynamic>> kirimOtpRegistrasi({
    required String email,
    required String nama,
    String tipe = "pelamar",
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.kirimOtpRegistrasi),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"email": email, "nama": nama, "tipe": tipe}),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {"status": true, "message": data["message"] ?? "Kode OTP terkirim."};
      }
      return {
        "status": false,
        "message": data["message"] ?? "Gagal mengirim kode OTP.",
        "errors": data["errors"],
      };
    } catch (e) {
      return {"status": false, "message": "Gagal terhubung ke server."};
    }
  }

  // ================= REGISTER PELAMAR MANUAL =================
  Future<Map<String, dynamic>> registerPelamar({
    required String nama,
    required String email,
    required String password,
    required String konfirmasi_password,
    required String peran,
    required String kodeOtp,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.registerPelamar),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "nama_pengguna": nama,
          "email": email,
          "kata_sandi": password,
          "konfirmasi_kata_sandi": konfirmasi_password,
          "peran": peran,
          "kode_otp": kodeOtp,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          "status": true,
          "message": data["message"] ?? "Registrasi berhasil",
        };
      } else {
        if (data["errors"] != null) {
          return {
            "status": false,
            "message": data["errors"].values.first[0].toString(),
          };
        }
        return {
          "status": false,
          "message": data["message"] ?? "Registrasi gagal",
        };
      }
    } catch (e) {
      return {"status": false, "message": "Gagal terhubung ke server."};
    }
  }

  // ================= FORGOT PASSWORD =================
  /// Langkah 1: Kirim email berisi link reset password.
  /// Memanggil endpoint yang sama dengan website:
  ///   POST /api/forgot-password
  ///   Body: { "email": "..." }
  ///
  /// Tambahkan di ApiConfig:
  ///   static const String forgotPassword = '$baseUrl/forgot-password';
  Future<Map<String, dynamic>> forgotPassword({
    required String email,
  }) async {
    try {
      debugPrint("FORGOT PASSWORD REQUEST → email: $email");

      final response = await http.post(
        Uri.parse(ApiConfig.forgotPassword),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"email": email}),
      );

      debugPrint("FORGOT PASSWORD Status : ${response.statusCode}");
      debugPrint("FORGOT PASSWORD Body   : ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          "status": true,
          "message": data["message"] ??
              "Link reset password telah dikirim ke email Anda.",
        };
      } else {
        String errorMessage =
            "Email tidak terdaftar atau terjadi kesalahan.";
        if (data is Map) {
          if (data["errors"] is Map && (data["errors"] as Map).isNotEmpty) {
            final firstError = (data["errors"] as Map).values.first;
            if (firstError is List && firstError.isNotEmpty) {
              errorMessage = firstError.first.toString();
            } else if (firstError != null) {
              errorMessage = firstError.toString();
            }
          } else if (data["message"] != null &&
              data["message"].toString().trim().isNotEmpty) {
            errorMessage = data["message"].toString();
          }
        }
        return {
          "status": false,
          "message": errorMessage,
        };
      }
    } catch (e) {
      debugPrint("FORGOT PASSWORD ERROR: $e");
      return {
        "status": false,
        "message": "Gagal terhubung ke server. Periksa koneksi internet Anda.",
      };
    }
  }

  // ================= RESET PASSWORD =================
  /// Langkah 2: Simpan password baru menggunakan token dari email.
  /// Memanggil endpoint yang sama dengan website:
  ///   POST /api/reset-password
  ///   Body: {
  ///     "token": "...",
  ///     "email": "...",
  ///     "password": "...",
  ///     "password_confirmation": "..."
  ///   }
  ///
  /// Tambahkan di ApiConfig:
  ///   static const String resetPassword = '$baseUrl/reset-password';
  Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      debugPrint("RESET PASSWORD REQUEST → email: $email");

      final response = await http.post(
        Uri.parse(ApiConfig.resetPassword),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "token": token,
          "email": email,
          "password": password,
          "password_confirmation": passwordConfirmation,
        }),
      );

      debugPrint("RESET PASSWORD Status : ${response.statusCode}");
      debugPrint("RESET PASSWORD Body   : ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          "status": true,
          "message": data["message"] ?? "Kata sandi berhasil diubah.",
        };
      } else {
        return {
          "status": false,
          // Pesan dari backend — biasanya "Token tidak valid" atau "Token kadaluarsa"
          "message": data["message"] ?? "Gagal mengatur ulang kata sandi. Link mungkin sudah kadaluarsa.",
        };
      }
    } catch (e) {
      debugPrint("RESET PASSWORD ERROR: $e");
      return {
        "status": false,
        "message": "Gagal terhubung ke server. Periksa koneksi internet Anda.",
      };
    }
  }

  static Future<String?>? _refreshInFlight;

  /// Cek apakah JWT sudah kedaluwarsa (atau akan kedaluwarsa dalam [leeway]).
  /// Jika bukan JWT 3-segmen (misal token Sanctum opaque), kembalikan false.
  static bool isTokenExpired(
    String? token, {
    Duration leeway = const Duration(minutes: 5),
  }) {
    if (token == null || token.trim().isEmpty) return true;
    final parts = token.trim().split('.');
    if (parts.length != 3) return false;

    try {
      final normalized = base64Url.normalize(parts[1]);
      final payloadJson = utf8.decode(base64Url.decode(normalized));
      final payload = jsonDecode(payloadJson);
      if (payload is! Map) return false;
      final expRaw = payload['exp'];
      final int? exp = expRaw is num
          ? expRaw.toInt()
          : int.tryParse(expRaw?.toString() ?? '');
      if (exp == null) return false;
      final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      return nowSeconds >= (exp - leeway.inSeconds);
    } catch (_) {
      return false;
    }
  }

  /// Kembalikan token yang valid; jika kadaluarsa coba perbarui diam-diam.
  static Future<String?> ensureValidToken() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    if (!isLoggedIn) return null;

    final token = prefs.getString('token');
    if (token != null && token.isNotEmpty && !isTokenExpired(token)) {
      return token;
    }

    return refreshSessionToken();
  }

  /// Perbarui token backend diam-diam menggunakan sesi Firebase Google aktif.
  static Future<String?> refreshSessionToken() {
    final inFlight = _refreshInFlight;
    if (inFlight != null) return inFlight;

    final future = _performRefreshSessionToken().whenComplete(() {
      _refreshInFlight = null;
    });
    _refreshInFlight = future;
    return future;
  }

  static Future<String?> _performRefreshSessionToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      if (!isLoggedIn) return null;

      User? firebaseUser = FirebaseAuth.instance.currentUser;
      firebaseUser ??= await FirebaseAuth.instance
          .authStateChanges()
          .first
          .timeout(const Duration(seconds: 3), onTimeout: () => null);
      if (firebaseUser == null) return null;

      final String? idToken = await firebaseUser.getIdToken(true);
      if (idToken == null || idToken.isEmpty) return null;

      final response = await http
          .post(
            Uri.parse(ApiConfig.googleAuth),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'nama_pengguna': firebaseUser.displayName ??
                  prefs.getString('user_name') ??
                  'Pengguna Google',
              'email': firebaseUser.email ?? prefs.getString('userEmail') ?? '',
              'fcm_token': prefs.getString('fcm_token') ?? '',
              'id_token': idToken,
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200 && response.statusCode != 201) {
        return null;
      }

      final data = jsonDecode(response.body);
      final responseData = data['data'];
      final String? newToken = data['token']?.toString() ??
          (responseData is Map ? responseData['token']?.toString() : null);
      if (newToken == null || newToken.isEmpty) return null;

      await prefs.setString('token', newToken);
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('auth_method', 'google');

      if (responseData is Map) {
        if (responseData['id_pengguna'] != null) {
          final idInt = int.tryParse(responseData['id_pengguna'].toString());
          if (idInt != null) await prefs.setInt('user_id', idInt);
        }
        final nama = responseData['nama_pengguna']?.toString() ?? '';
        if (nama.isNotEmpty) {
          await prefs.setString('user_name', nama);
          await prefs.setString('userName', nama);
        }
        await prefs.setString(
          'userEmail',
          responseData['email']?.toString() ?? '',
        );
        await prefs.setString(
          'userRole',
          responseData['peran']?.toString() ?? 'Pelamar',
        );
      }

      return newToken;
    } catch (e) {
      debugPrint('Silent session refresh error: $e');
      return null;
    }
  }

  /// Bersihkan sesi lokal saat logout atau saat sesi benar-benar tidak dapat dipulihkan.
  static Future<void> clearSession({bool signOutFirebase = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.setBool('isLoggedIn', false);
    await prefs.remove('auth_method');

    if (signOutFirebase) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
      try {
        await GoogleSignIn().signOut();
      } catch (_) {}
    }
  }

  // ================= LOGOUT =================
  Future<void> logout() async {
    await clearSession(signOutFirebase: true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}