import 'package:flutter_test/flutter_test.dart';
import 'package:cofe_job/features/jobs/utils/apply_job_utils.dart';

void main() {
  group('profileEmailOf', () {
    test('email top-level dipakai apa adanya', () {
      expect(
        profileEmailOf({'email': 'pelamar@contoh.id'}),
        'pelamar@contoh.id',
      );
    });

    test('email nested di pengguna dipakai bila top-level kosong', () {
      expect(
        profileEmailOf({
          'nama_lengkap': 'Pelamar',
          'pengguna': {'email': 'nested@contoh.id'},
        }),
        'nested@contoh.id',
      );
    });

    test('email nested di user dipakai bila pengguna tidak ada', () {
      expect(
        profileEmailOf({
          'user': {'email': 'user@contoh.id'},
        }),
        'user@contoh.id',
      );
    });

    test('email top-level menang atas nested dan fallback', () {
      expect(
        profileEmailOf(
          {
            'email': 'utama@contoh.id',
            'pengguna': {'email': 'nested@contoh.id'},
          },
          fallback: 'sesi@contoh.id',
        ),
        'utama@contoh.id',
      );
    });

    test('payload profil tanpa email jatuh ke fallback sesi login', () {
      expect(
        profileEmailOf(
          {'nama_lengkap': 'Pelamar', 'nomor_telepon': '0812'},
          fallback: 'sesi@contoh.id',
        ),
        'sesi@contoh.id',
      );
    });

    test('whitespace di-trim, string kosong dianggap tidak ada', () {
      expect(
        profileEmailOf({'email': '  spasi@contoh.id  '}),
        'spasi@contoh.id',
      );
      expect(
        profileEmailOf({'email': '   '}, fallback: 'sesi@contoh.id'),
        'sesi@contoh.id',
      );
      expect(
        profileEmailOf({
          'email': '',
          'pengguna': {'email': 'nested@contoh.id'},
        }),
        'nested@contoh.id',
      );
    });

    test('semua sumber kosong menghasilkan string kosong', () {
      expect(profileEmailOf({'nama_lengkap': 'Pelamar'}), '');
      expect(profileEmailOf(null), '');
      expect(profileEmailOf('bukan map'), '');
      expect(
        profileEmailOf({
          'pengguna': 'bukan map',
          'user': {'nama': 'tanpa email'},
        }),
        '',
      );
    });

    test('fallback juga di-trim', () {
      expect(
        profileEmailOf({}, fallback: '  sesi@contoh.id '),
        'sesi@contoh.id',
      );
    });
  });
}
