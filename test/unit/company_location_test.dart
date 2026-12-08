import 'package:cofe_job/core/utils/company_location_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('getCompanyCoordinates', () {
    test('returns coordinates when latitude and longitude are valid numbers', () {
      final coords = getCompanyCoordinates({
        'latitude': -6.3274,
        'longitude': 108.3249,
      });

      expect(coords, isNotNull);
      expect(coords!.latitude, closeTo(-6.3274, 1e-6));
      expect(coords.longitude, closeTo(108.3249, 1e-6));
      expect(coords.format(), '-6.327400, 108.324900');
    });

    test('parses numeric string coordinates', () {
      final coords = getCompanyCoordinates({
        'latitude': '-6.3312345',
        'longitude': '108.3198765',
      });

      expect(coords, isNotNull);
      expect(coords!.latitude, closeTo(-6.3312345, 1e-7));
      expect(coords.longitude, closeTo(108.3198765, 1e-7));
    });

    test('returns null when either coordinate is null or empty', () {
      expect(getCompanyCoordinates({'latitude': null, 'longitude': 108.3}), isNull);
      expect(getCompanyCoordinates({'latitude': -6.3, 'longitude': ''}), isNull);
      expect(getCompanyCoordinates({}), isNull);
    });

    test('returns null when coordinates are out of range or invalid', () {
      expect(getCompanyCoordinates({'latitude': 95.0, 'longitude': 108.3}), isNull);
      expect(getCompanyCoordinates({'latitude': -6.3, 'longitude': 185.0}), isNull);
      expect(getCompanyCoordinates({'latitude': 'abc', 'longitude': '108.3'}), isNull);
    });
  });

  group('getCompanyAddress & formatCompanyFullAddress', () {
    test('ignores legacy coordinate-pair string in alamat_perusahaan', () {
      expect(
        getCompanyAddress({'alamat_perusahaan': '-6.3274, 108.3249'}),
        isNull,
      );
      expect(
        formatCompanyFullAddress({'alamat_perusahaan': '-6.3274, 108.3249'}),
        'Alamat kafe belum tersedia.',
      );
    });

    test('formats address with kecamatan and Indramayu without duplication', () {
      expect(
        formatCompanyFullAddress({
          'alamat_perusahaan': 'Jl. Sudirman No. 10',
          'kecamatan': 'Indramayu',
        }),
        'Jl. Sudirman No. 10, Indramayu',
      );

      expect(
        formatCompanyFullAddress({
          'alamat_perusahaan': 'Jl. Kartini No. 5',
          'kecamatan': 'Sindang',
        }),
        'Jl. Kartini No. 5, Sindang, Indramayu',
      );
    });
  });
}
