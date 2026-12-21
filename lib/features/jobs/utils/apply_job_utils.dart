String questionIdOf(dynamic question) {
  if (question is Map) {
    final rawId = question['id_pertanyaan'] ??
        question['id_pertanyaan_lowongan'] ??
        question['id'] ??
        '';
    return rawId.toString();
  }

  return '';
}

String questionTextOf(dynamic question, int number) {
  if (question is Map) {
    final rawText = question['pertanyaan'] ??
        question['pertanyaan_text'] ??
        question['teks_pertanyaan'] ??
        question['text'] ??
        question['question'];

    if (rawText != null && rawText.toString().trim().isNotEmpty) {
      return rawText.toString();
    }
  }

  return 'Pertanyaan $number';
}

String documentIdOf(dynamic document) {
  if (document is Map) {
    return document['id_jenis_dokumen']?.toString() ?? '';
  }

  return '';
}

String documentNameOf(dynamic document) {
  if (document is Map) {
    return document['nama_dokumen']?.toString() ?? 'Berkas';
  }

  return 'Berkas';
}

bool isDocumentRequired(dynamic document) {
  if (document is! Map) return false;
  return document['wajib'] == true || document['wajib'] == 1;
}

/// Resolusi email akun dari payload profil pelamar.
///
/// Endpoint profil tidak selalu mengembalikan email di top-level: email
/// adalah milik akun pengguna dan bisa muncul sebagai `email`,
/// `pengguna.email`, atau `user.email`. Urutan prioritas mengikuti
/// bentuk-bentuk tersebut; bila semuanya kosong, [fallback] dipakai
/// (mis. `userEmail` dari SharedPreferences yang disimpan saat login).
String profileEmailOf(dynamic profile, {String fallback = ''}) {
  String clean(dynamic value) => value?.toString().trim() ?? '';

  if (profile is Map) {
    final direct = clean(profile['email']);
    if (direct.isNotEmpty) return direct;

    for (final key in const ['pengguna', 'user']) {
      final nested = profile[key];
      if (nested is Map) {
        final nestedEmail = clean(nested['email']);
        if (nestedEmail.isNotEmpty) return nestedEmail;
      }
    }
  }

  return fallback.trim();
}
