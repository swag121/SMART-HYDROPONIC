// Regresi Tahap 4: layar Perangkat & Onboarding.
//
// Yang dijaga:
// - entri galeri "Detail Perangkat" membuka layar nyata (bukan dialog
//   "Belum diimplementasikan");
// - kartu perangkat tidak bertentangan (Online + "Belum pernah terhubung");
// - navigasi Manajemen -> Detail -> Ganti nama / Hapus, dan Batal kembali;
// - tautan bawah tidak menempel ke navigation bar;
// - onboarding tidak mengklaim terhubung tanpa perangkat nyata;
// - 5 layar perangkat aman pada 5 lebar x 3 skala teks.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_app/dev/device_preview_states.dart';
import 'package:mobile_app/dev/ui_preview_catalog.dart';
import 'package:mobile_app/models/device.dart';
import 'package:mobile_app/screens/devices/detail_perangkat_screen.dart';
import 'package:mobile_app/screens/devices/ganti_nama_perangkat_screen.dart';
import 'package:mobile_app/screens/devices/hapus_perangkat_screen.dart';
import 'package:mobile_app/screens/devices/manajemen_perangkat_screen.dart';
import 'package:mobile_app/screens/onboarding/onboarding_screen.dart';
import 'package:mobile_app/theme/app_theme.dart';

const _device = Device(id: 0, name: 'SmartHydro Kebun', status: 'online');

Widget _app(Widget home, {Size size = const Size(412, 915), double skala = 1.0}) {
  return MediaQuery(
    data: MediaQueryData(size: size, textScaler: TextScaler.linear(skala)),
    child: MaterialApp(theme: AppTheme.data, home: home),
  );
}

void main() {
  testWidgets('galeri: Detail Perangkat membuka layar, bukan dialog', (tester) async {
    final entry = previewCatalog
        .expand((g) => g.entries)
        .firstWhere((e) => e.png == 'detail perangkat.png');
    expect(entry.builder, isNotNull,
        reason: 'entri 24 tidak boleh kosong -> dialog "Belum diimplementasikan"');
  });

  testWidgets('kartu perangkat online tidak "Belum pernah terhubung"', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // PreviewDevices: perangkat online dengan lastSeen null (kasus bug).
    await tester.pumpWidget(_app(ManajemenPerangkatScreen(deviceService: PreviewDevices())));
    await tester.pumpAndSettle();

    expect(find.text('Online'), findsWidgets);
    expect(find.text('Terhubung sekarang'), findsOneWidget);
    // Sebelum perbaikan kartu online menampilkan "Belum pernah terhubung"
    // bersamaan dengan chip "Online"; sekarang teks itu hanya untuk perangkat
    // offline yang memang belum pernah melapor (1 perangkat bibit di preview).
    expect(find.text('Belum pernah terhubung'), findsOneWidget);
  });

  testWidgets('Manajemen -> Detail -> Ganti nama', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(ManajemenPerangkatScreen(deviceService: PreviewDevices())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('SmartHydro Kebun').first);
    await tester.pumpAndSettle();
    expect(find.byType(DetailPerangkatScreen), findsOneWidget);

    await tester.tap(find.text('Ganti nama'));
    await tester.pumpAndSettle();
    expect(find.byType(GantiNamaPerangkatScreen), findsOneWidget);
  });

  testWidgets('Detail -> Hapus -> Batal kembali ke Detail', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(DetailPerangkatScreen(device: _device)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hapus perangkat').first);
    await tester.pumpAndSettle();
    expect(find.byType(HapusPerangkatScreen), findsOneWidget);

    // Teks & tombol batal tidak boleh berada di area navigation bar (24 dp).
    final batal = tester.getRect(find.text('Batal, pertahankan perangkat'));
    expect(batal.bottom, lessThanOrEqualTo(915 - 24),
        reason: 'tautan batal menempel ke navigation bar: ${batal.bottom}');

    await tester.tap(find.text('Batal, pertahankan perangkat'));
    await tester.pumpAndSettle();
    expect(find.byType(HapusPerangkatScreen), findsNothing);
    expect(find.byType(DetailPerangkatScreen), findsOneWidget);
  });

  testWidgets('Onboarding: tidak mengklaim terhubung tanpa perangkat', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const OnboardingScreen(initialStep: OnboardingStep.siap)));
    await tester.pumpAndSettle();

    expect(find.text('Menunggu perangkat terhubung'), findsOneWidget);
    expect(find.text('Berhasil terhubung'), findsNothing);
    expect(find.text('Belum terhubung ke jaringan'), findsOneWidget);
  });

  testWidgets('Perangkat: 5 lebar x 3 skala teks tanpa overflow', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const ukuran = [
      Size(320, 568),
      Size(360, 800),
      Size(393, 851),
      Size(412, 915),
      Size(600, 960),
    ];
    final layar = <String, Widget>{
      'Manajemen': ManajemenPerangkatScreen(deviceService: PreviewDevices()),
      'Detail': const DetailPerangkatScreen(device: _device),
      'GantiNama': const GantiNamaPerangkatScreen(device: _device),
      'Hapus': const HapusPerangkatScreen(device: _device),
      'Onboarding': const OnboardingScreen(initialStep: OnboardingStep.siap),
    };

    final gagal = <String>[];
    for (final entry in layar.entries) {
      for (final uk in ukuran) {
        for (final skala in const [1.0, 1.3, 1.5]) {
          tester.view.physicalSize = uk;
          await tester.pumpWidget(_app(entry.value, size: uk, skala: skala));
          await tester.pump(const Duration(milliseconds: 120));
          final err = tester.takeException();
          if (err != null) gagal.add('${entry.key} @${uk.width.toInt()}dp x$skala: $err');
        }
      }
    }
    expect(gagal, isEmpty, reason: gagal.join('\n'));
  });
}
