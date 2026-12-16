// Regresi Sub-Tahap 5.1 — reflow Hapus Perangkat & Ganti Nama Perangkat.
//
// Yang dijaga:
// - kedua layar tidak lagi memakai DesignCanvas (kanvas absolut 412 px yang
//   menskalakan seluruh isi termasuk huruf);
// - ukuran huruf tetap seukuran desain di 320 dp (bukan 0,777);
// - 5 lebar x 3 skala teks tanpa overflow;
// - keyboard tidak menutupi tombol (halaman dapat digulir);
// - tautan batal tidak masuk area navigation bar (24 dp).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_app/models/device.dart';
import 'package:mobile_app/screens/devices/ganti_nama_perangkat_screen.dart';
import 'package:mobile_app/screens/devices/hapus_perangkat_screen.dart';
import 'package:mobile_app/theme/app_theme.dart';
import 'package:mobile_app/widgets/design_canvas.dart';

const _device = Device(id: 7, name: 'SmartHydro Utama', status: 'online');

Widget _app(
  Widget home, {
  Size size = const Size(412, 915),
  double skala = 1.0,
  double keyboard = 0,
  double bawah = 0,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: size,
      textScaler: TextScaler.linear(skala),
      viewInsets: EdgeInsets.only(bottom: keyboard),
      viewPadding: EdgeInsets.only(top: 24, bottom: bawah),
    ),
    child: MaterialApp(theme: AppTheme.data, home: home),
  );
}

void _layar(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('kedua layar tidak memakai kanvas absolut', (tester) async {
    _layar(tester, const Size(412, 915));
    for (final layar in <Widget>[
      const HapusPerangkatScreen(device: _device),
      const GantiNamaPerangkatScreen(device: _device),
    ]) {
      await tester.pumpWidget(_app(layar));
      expect(find.byType(DesignCanvas), findsNothing);
    }
  });

  testWidgets('320 dp: huruf tidak mengecil 0,777 seperti kanvas lama',
      (tester) async {
    _layar(tester, const Size(320, 568));

    await tester.pumpWidget(_app(const HapusPerangkatScreen(device: _device),
        size: const Size(320, 568)));
    // Judul 18 px, tinggi baris 1,2 -> 21,6. Kanvas lama: 16,8 (0,777).
    expect(tester.getRect(find.text('Hapus Perangkat')).height,
        greaterThanOrEqualTo(18 * 1.2 * 0.95));
    expect(tester.getRect(find.text('Apa yang akan terjadi?')).height,
        greaterThanOrEqualTo(16 * 1.3 * 0.95));

    await tester.pumpWidget(_app(const GantiNamaPerangkatScreen(device: _device),
        size: const Size(320, 568)));
    expect(tester.getRect(find.text('Ganti Nama Perangkat')).height,
        greaterThanOrEqualTo(18 * 1.2 * 0.95));
    expect(tester.getRect(find.text('Beri nama yang mudah dikenali')).height,
        greaterThanOrEqualTo(24 * 1.3 * 0.95));
  });

  testWidgets('5 lebar x 3 skala teks tanpa overflow', (tester) async {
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
      'Hapus': const HapusPerangkatScreen(device: _device),
      'GantiNama': const GantiNamaPerangkatScreen(device: _device),
    };

    final gagal = <String>[];
    for (final entry in layar.entries) {
      for (final uk in ukuran) {
        for (final skala in const [1.0, 1.3, 1.5]) {
          tester.view.physicalSize = uk;
          await tester.pumpWidget(_app(entry.value, size: uk, skala: skala));
          await tester.pump(const Duration(milliseconds: 120));
          final err = tester.takeException();
          if (err != null) {
            gagal.add('${entry.key} @${uk.width.toInt()}dp x$skala: $err');
          }
        }
      }
    }
    expect(gagal, isEmpty, reason: gagal.join('\n'));
  });

  testWidgets('keyboard 280 px: tombol tercapai setelah digulir',
      (tester) async {
    _layar(tester, const Size(320, 568));
    await tester.pumpWidget(_app(const GantiNamaPerangkatScreen(device: _device),
        size: const Size(320, 568), keyboard: 280));
    await tester.pump();

    expect(tester.takeException(), isNull);
    final gulir = find.byType(SingleChildScrollView);
    expect(gulir, findsOneWidget);

    // Tanpa gulir tombol ada di bawah keyboard; setelah digulir harus terlihat.
    await tester.drag(gulir, const Offset(0, -600));
    await tester.pump();
    final tombol = tester.getRect(find.text('Simpan Nama'));
    expect(tombol.bottom, lessThanOrEqualTo(568));
    expect(tombol.top, greaterThanOrEqualTo(0));
  });

  testWidgets('tautan batal tidak masuk navigation bar 24 dp', (tester) async {
    _layar(tester, const Size(412, 915));

    await tester.pumpWidget(_app(const HapusPerangkatScreen(device: _device)));
    final hapus = tester.getRect(find.text('Batal, pertahankan perangkat'));
    expect(hapus.bottom, lessThanOrEqualTo(915 - 24));

    await tester.pumpWidget(_app(const GantiNamaPerangkatScreen(device: _device)));
    final ganti = tester.getRect(find.text('Batal'));
    expect(ganti.bottom, lessThanOrEqualTo(915 - 24));
    expect(ganti.bottom, greaterThanOrEqualTo(915 - 80),
        reason: 'tautan tidak boleh naik terlalu jauh dari desain (y895)');
  });
}
