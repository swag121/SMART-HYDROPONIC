import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/device.dart';
import 'package:mobile_app/screens/devices/ganti_wifi_screen.dart';

const _perangkat = Device(id: 1826, name: 'SmartHydro Kebun', status: 'online');

void main() {
  void ukuran(WidgetTester tester, {double width = 412}) {
    tester.view.physicalSize = Size(width, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  // Halaman dibuka lewat rute supaya tombol Batal punya tujuan pop.
  Future<void> buka(WidgetTester tester, {double width = 412}) async {
    ukuran(tester, width: width);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const GantiWifiScreen(device: _perangkat),
                  ),
                ),
                child: const Text('buka'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
  }

  testWidgets('form Wi-Fi menampilkan seluruh bagian tanpa SSID karangan',
      (tester) async {
    await buka(tester);

    expect(find.text('Ganti Wi-Fi'), findsOneWidget);
    expect(find.text('Hubungkan ke jaringan baru'), findsOneWidget);
    expect(find.text('Jaringan saat ini'), findsOneWidget);
    expect(find.text('SSID belum dilaporkan perangkat'), findsOneWidget);
    expect(find.text('Jaringan tersedia'), findsOneWidget);
    expect(find.text('Daftar jaringan belum tersedia'), findsOneWidget);
    expect(find.text('Kata sandi Wi-Fi'), findsOneWidget);
    // Kolom sandi menunggu pilihan jaringan, bukan nama jaringan karangan.
    expect(find.text('Pilih jaringan dulu'), findsOneWidget);
    expect(find.textContaining('Rumah Mary'), findsNothing);
    expect(find.textContaining('SmartHome'), findsNothing);
  });

  testWidgets('tombol sambung nonaktif dan tidak menimbulkan exception',
      (tester) async {
    await buka(tester);

    await tester.tap(find.text('Sambungkan ke Wi-Fi'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // Tetap di layar yang sama: tidak ada klaim berhasil berganti jaringan.
    expect(find.text('Ganti Wi-Fi'), findsOneWidget);
  });

  testWidgets('Batal kembali ke layar sebelumnya', (tester) async {
    await buka(tester);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(find.text('buka'), findsOneWidget);
    expect(find.text('Kata sandi Wi-Fi'), findsNothing);
  });

  for (final w in [320.0, 412.0, 600.0]) {
    testWidgets('tanpa overflow di ${w.toInt()} px', (tester) async {
      await buka(tester, width: w);
      expect(tester.takeException(), isNull);
    });
  }
}
