import 'package:latlong2/latlong.dart';

class CompanyCoordinates {
  final double latitude;
  final double longitude;

  const CompanyCoordinates({
    required this.latitude,
    required this.longitude,
  });

  LatLng toLatLng() => LatLng(latitude, longitude);

  String format({int fractionDigits = 6}) =>
      '${latitude.toStringAsFixed(fractionDigits)}, ${longitude.toStringAsFixed(fractionDigits)}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompanyCoordinates &&
          runtimeType == other.runtimeType &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}

final RegExp _coordinatePairRegex = RegExp(
  r'^\s*[+-]?(?:\d+(?:\.\d+)?|\.\d+)\s*[,;]\s*[+-]?(?:\d+(?:\.\d+)?|\.\d+)\s*$',
);

/// Mengecek apakah string hanya berisi pasangan koordinat (mis. "-6.3274, 108.3249"),
/// selaras dengan NotCoordinatePair di backend & parseLocationCoordinates di web.
bool isCoordinatePairString(String value) => _coordinatePairRegex.hasMatch(value);

/// Mengambil alamat teks perusahaan yang valid (mengabaikan nilai kosong atau
/// legacy alamat yang hanya berisi pasangan koordinat), selaras dengan
/// getCompanyAddress pada website_cofe_job.
String? getCompanyAddress(Map<String, dynamic> company) {
  final raw = company['alamat_perusahaan'];
  if (raw == null) return null;
  final address = raw.toString().trim();
  if (address.isEmpty || isCoordinatePairString(address)) return null;
  return address;
}

/// Membentuk alamat lengkap perusahaan untuk tampilan mobile dengan kecamatan
/// dan Indramayu jika alamat teks tersedia, atau fallback yang jelas.
String formatCompanyFullAddress(Map<String, dynamic> company) {
  final address = getCompanyAddress(company);
  final kecamatanRaw = company['kecamatan']?.toString().trim();
  final kecamatan =
      (kecamatanRaw != null && kecamatanRaw.isNotEmpty) ? kecamatanRaw : null;

  if (address == null) {
    if (kecamatan == null) return 'Alamat kafe belum tersedia.';
    return kecamatan.toLowerCase().contains('indramayu')
        ? kecamatan
        : '$kecamatan, Indramayu';
  }

  var full = address;
  if (kecamatan != null && !full.toLowerCase().contains(kecamatan.toLowerCase())) {
    full += ', $kecamatan';
  }
  if (!full.toLowerCase().contains('indramayu')) {
    full += ', Indramayu';
  }
  return full;
}

/// Mengekstrak koordinat perusahaan secara aman dari field `latitude` dan
/// `longitude`, mencegah fallback ke (0, 0) saat data kosong atau tidak valid.
/// Selaras dengan getCompanyCoordinates pada website_cofe_job.
CompanyCoordinates? getCompanyCoordinates(Map<String, dynamic> company) {
  final rawLat = company['latitude'];
  final rawLng = company['longitude'];

  final lat = _parseFiniteCoord(rawLat);
  final lng = _parseFiniteCoord(rawLng);
  if (lat == null || lng == null) return null;
  if (lat.abs() > 90 || lng.abs() > 180) return null;

  return CompanyCoordinates(latitude: lat, longitude: lng);
}

double? _parseFiniteCoord(dynamic value) {
  if (value == null) return null;
  double? parsed;
  if (value is num) {
    parsed = value.toDouble();
  } else if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    parsed = double.tryParse(trimmed);
  }
  if (parsed == null || !parsed.isFinite) return null;
  return parsed;
}
