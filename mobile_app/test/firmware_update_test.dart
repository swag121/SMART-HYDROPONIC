import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/device.dart';
import 'package:mobile_app/screens/devices/device_update_state_screen.dart';
import 'package:mobile_app/screens/devices/update_firmware_screen.dart';

const _perangkat = Device(id: 1826, name: 'SmartHydro Kebun', status: 'online');

void main() {
  void ukuran(WidgetTester tester, {double width = 412}) {
    tester.view.physicalSize = Size(width, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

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
                    builder: (_) => const UpdateFirmwareScreen(device: _perangkat),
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

  testWidgets('halaman update firmware lengkap tanpa versi karangan',
      (tester) async {
    await buka(tester);

    expect(find.text('Update Firmware'), findsOneWidget);
    expect(find.text('Perangkat lebih optimal'), findsOneWidget);
    expect(find.text('Versi saat ini'), findsOneWidget);
    expect(find.text('Versi terbaru'), findsOneWidget);
    expect(find.text('APA YANG BARU'), findsOneWidget);
    expect(find.text('Sebelum memperbarui'), findsOneWidget);
    // Versi tidak dilaporkan perangkat -> dua nilai kosong, bukan v1.2.3/v1.2.4.
    expect(find.text('--'), findsNWidgets(2));
    expect(find.textContaining('v1.2'), findsNothing);
    expect(find.text('Update firmware'), findsOneWidget);
    expect(find.text('Kembali ke detail'), findsOneWidget);
    // Baterai tidak dikarang.
    expect(find.textContaining('Baterai belum dilaporkan'), findsOneWidget);
  });

  testWidgets('tombol update tidak menjalankan OTA dan tidak error',
      (tester) async {
    await buka(tester);

    await tester.tap(find.text('Update firmware'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Update Firmware'), findsOneWidget);
    // Tidak ada klaim berhasil/progres.
    expect(find.text('Firmware sudah terbaru'), findsNothing);
    expect(find.text('Memperbarui firmware'), findsNothing);
  });

  testWidgets('Kembali ke detail menutup layar', (tester) async {
    await buka(tester);

    await tester.tap(find.text('Kembali ke detail'));
    await tester.pumpAndSettle();

    expect(find.text('buka'), findsOneWidget);
  });

  group('state firmware adalah pratinjau, bukan hasil OTA', () {
    for (final fase in DeviceUpdatePhase.values) {
      testWidgets('fase ${fase.name} memakai nilai jujur', (tester) async {
        ukuran(tester);
        await tester.pumpWidget(MaterialApp(
          home: DeviceUpdateStateScreen(
            device: _perangkat,
            kind: DeviceUpdateKind.firmware,
            phase: fase,
          ),
        ));
        await tester.pump();

        expect(tester.takeException(), isNull);
        // Versi hasil unduhan tidak pernah ditampilkan sebagai angka nyata.
        expect(find.textContaining('v1.2'), findsNothing);
      });
    }
  });

  for (final w in [320.0, 412.0, 600.0]) {
    testWidgets('update firmware tanpa overflow di ${w.toInt()} px',
        (tester) async {
      await buka(tester, width: w);
      expect(tester.takeException(), isNull);
    });
  }
}
