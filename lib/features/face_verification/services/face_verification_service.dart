import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/network/api_config.dart';
import '../../auth/services/auth_service.dart';
import '../models/face_verification_outcome.dart';

class FaceVerificationService {
  const FaceVerificationService();

  Future<FaceVerificationOutcome> verifyApplication({
    required int idLamaran,
    required String imageBase64,
  }) {
    return _post(
      endpoint: ApiConfig.verifikasiWajah(idLamaran),
      payload: {'image_base64': imageBase64},
    );
  }

  Future<FaceVerificationOutcome> confirmAttendance({
    required int idLamaran,
    required int idWawancara,
    required String imageBase64,
  }) {
    return _post(
      endpoint: ApiConfig.konfirmasiWawancara(idLamaran),
      payload: {'image_base64': imageBase64, 'id_wawancara': idWawancara},
    );
  }

  Future<FaceVerificationOutcome> _post({
    required String endpoint,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final token = await AuthService.ensureValidToken();
      if (token == null || token.isEmpty) {
        return FaceVerificationOutcome.failure(
          'Sesi login berakhir. Silakan login kembali.',
          statusCode: 401,
        );
      }

      Future<http.Response> send(String authToken) {
        return http
            .post(
              Uri.parse(endpoint),
              headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $authToken',
              },
              body: jsonEncode(payload),
            )
            .timeout(const Duration(seconds: 60));
      }

      var response = await send(token);
      if (response.statusCode == 401) {
        final refreshed = await AuthService.refreshSessionToken();
        if (refreshed != null && refreshed.isNotEmpty) {
          response = await send(refreshed);
        }
      }

      Map<String, dynamic> body = {};
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) {
          body = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}

      if (response.statusCode == 429) {
        return FaceVerificationOutcome.failure(
          'Terlalu banyak percobaan verifikasi. Tunggu satu menit sebelum mencoba lagi.',
          statusCode: 429,
        );
      }

      return FaceVerificationOutcome.fromResponse(response.statusCode, body);
    } catch (_) {
      return FaceVerificationOutcome.failure(
        'Tidak dapat terhubung ke layanan verifikasi wajah. Periksa koneksi internet Anda lalu coba lagi.',
      );
    }
  }
}
