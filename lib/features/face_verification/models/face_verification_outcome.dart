enum FaceVerificationMode { application, attendance }

class FaceVerificationOutcome {
  final bool success;
  final String message;
  final int? statusCode;
  final bool? faceDetected;
  final Map<String, dynamic>? presensi;
  final String? statusJadwal;

  const FaceVerificationOutcome({
    required this.success,
    required this.message,
    this.statusCode,
    this.faceDetected,
    this.presensi,
    this.statusJadwal,
  });

  factory FaceVerificationOutcome.failure(
    String message, {
    int? statusCode,
    bool? faceDetected,
  }) {
    return FaceVerificationOutcome(
      success: false,
      message: _sanitizeMessage(message, success: false),
      statusCode: statusCode,
      faceDetected: faceDetected,
    );
  }

  factory FaceVerificationOutcome.fromResponse(
    int statusCode,
    Map<String, dynamic> body,
  ) {
    final data = body['data'] is Map
        ? Map<String, dynamic>.from(body['data'] as Map)
        : null;
    final success = statusCode == 200 && body['status'] == 'success';
    final rawMessage = body['message']?.toString() ?? '';

    return FaceVerificationOutcome(
      success: success,
      message: _sanitizeMessage(rawMessage, success: success),
      statusCode: statusCode,
      faceDetected: body['face_detected'] is bool
          ? body['face_detected'] as bool
          : null,
      presensi: data?['presensi'] is Map
          ? Map<String, dynamic>.from(data!['presensi'] as Map)
          : null,
      statusJadwal: data?['status_jadwal']?.toString(),
    );
  }

  static final RegExp _scoreLeakPattern = RegExp(
    r'(kemiripan|similarity|confidence|threshold|score|skor|\d+(?:[.,]\d+)?\s*%)',
    caseSensitive: false,
  );

  static String _sanitizeMessage(String raw, {required bool success}) {
    if (success) {
      return 'Verifikasi berhasil.';
    }
    final trimmed = raw.trim();
    if (trimmed.isEmpty || _scoreLeakPattern.hasMatch(trimmed)) {
      return 'Verifikasi gagal. Wajah belum sesuai atau belum terlihat jelas, silakan coba lagi.';
    }
    return trimmed;
  }
}
