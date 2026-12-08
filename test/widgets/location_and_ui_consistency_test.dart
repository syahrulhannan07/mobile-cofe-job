import 'dart:convert';
import 'package:cofe_job/core/constants/colors.dart';
import 'package:cofe_job/features/application_status/screens/status_screen.dart';
import 'package:cofe_job/features/home/screens/beranda_screen.dart';
import 'package:cofe_job/features/home/screens/detail_perusahaan_screen.dart';
import 'package:cofe_job/features/home/screens/perusahaan_screen.dart';
import 'package:cofe_job/features/home/widgets/company_location_card.dart';
import 'package:cofe_job/features/jobs/screens/lowongan_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeTileProvider extends TileProvider {
  static final _transparentPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
  );

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return MemoryImage(_transparentPng);
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'user_name': 'Tester'});
  });

  group('CompanyLocationCard & DetailPerusahaanScreen tests', () {
    testWidgets('renders FlutterMap and coordinates when lat/lng exist', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CompanyLocationCard(
                companyData: const {
                  'nama_perusahaan': 'Kopi Senja Indramayu',
                  'alamat_perusahaan': 'Jl. Jenderal Sudirman No. 12',
                  'kecamatan': 'Indramayu',
                  'latitude': -6.3274,
                  'longitude': 108.3249,
                },
                tileProvider: _FakeTileProvider(),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Lokasi Kafe'), findsOneWidget);
      expect(find.text('Jl. Jenderal Sudirman No. 12, Indramayu'), findsOneWidget);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text('Kopi Senja Indramayu'), findsOneWidget);
      expect(find.text('Titik lokasi tersimpan: -6.327400, 108.324900'), findsOneWidget);
      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    });

    testWidgets('renders fallback message when coordinates are missing', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CompanyLocationCard(
                companyData: {
                  'nama_perusahaan': 'Kopi Pagi',
                  'alamat_perusahaan': 'Jl. Ahmad Yani No. 1',
                  'latitude': null,
                  'longitude': null,
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(FlutterMap), findsNothing);
      expect(
        find.text(
          'Titik lokasi kafe belum tersedia. Peta akan ditampilkan setelah koordinat lokasi tersimpan.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('DetailPerusahaanScreen embeds CompanyLocationCard', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: DetailPerusahaanScreen(
            companyData: {
              'id_perusahaan': 1,
              'nama_perusahaan': 'Kopi Nusantara',
              'alamat_perusahaan': 'Jl. Veteran No. 7',
              'kecamatan': 'Indramayu',
              'latitude': null,
              'longitude': null,
            },
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(CompanyLocationCard), findsOneWidget);
      expect(find.text('Lokasi Kafe'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('UI Consistency Tests', () {
    Finder findCapsuleNavbar() {
      return find.byWidgetPredicate((widget) {
        if (widget is Container && widget.decoration is BoxDecoration) {
          final deco = widget.decoration as BoxDecoration;
          return deco.color == AppColors.brownLight &&
              deco.borderRadius == BorderRadius.circular(30);
        }
        return false;
      });
    }

    testWidgets('Beranda navbar capsule matches Lowongan and Status height', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Future<double> measureCapsuleHeight(Widget screen) async {
        await tester.pumpWidget(MaterialApp(home: screen));
        await tester.pump(const Duration(milliseconds: 100));
        final height = tester.getSize(findCapsuleNavbar().first).height;
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
        return height;
      }

      final berandaHeight = await measureCapsuleHeight(const BerandaScreen());
      final lowonganHeight = await measureCapsuleHeight(const LowonganScreen());
      final statusHeight = await measureCapsuleHeight(const StatusScreen());

      debugPrint(
        'Capsule heights => Beranda: $berandaHeight, Lowongan: $lowonganHeight, Status: $statusHeight',
      );

      expect(berandaHeight, closeTo(lowonganHeight, 1.0));
      expect(berandaHeight, closeTo(statusHeight, 1.0));
    });

    testWidgets('Lowongan search bar matches Perusahaan search bar decoration', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: LowonganScreen()));
      await tester.pump(const Duration(milliseconds: 100));
      final lowonganField = tester.widget<TextField>(find.byType(TextField).first);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));

      await tester.pumpWidget(const MaterialApp(home: PerusahaanScreen()));
      await tester.pump(const Duration(milliseconds: 100));
      final perusahaanField = tester.widget<TextField>(find.byType(TextField).first);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));

      expect(lowonganField.decoration?.filled, perusahaanField.decoration?.filled);
      expect(lowonganField.decoration?.fillColor, perusahaanField.decoration?.fillColor);
      expect(lowonganField.decoration?.border, perusahaanField.decoration?.border);
      expect(
        (lowonganField.decoration?.prefixIcon as Icon?)?.icon,
        (perusahaanField.decoration?.prefixIcon as Icon?)?.icon,
      );
      expect(
        (lowonganField.decoration?.prefixIcon as Icon?)?.color,
        (perusahaanField.decoration?.prefixIcon as Icon?)?.color,
      );
    });
  });
}
