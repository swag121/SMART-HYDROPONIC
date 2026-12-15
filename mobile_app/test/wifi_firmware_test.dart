import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/device.dart';
import 'package:mobile_app/screens/devices/device_update_state_screen.dart';
import 'package:mobile_app/screens/devices/ganti_wifi_screen.dart';
import 'package:mobile_app/screens/devices/update_firmware_screen.dart';

const _device = Device(id: 0, name: 'Perangkat', status: 'offline');

Widget _state(DeviceUpdateKind kind, DeviceUpdatePhase phase) => MaterialApp(
      home: DeviceUpdateStateScreen(
        device: _device,
        kind: kind,
        phase: phase,
      ),
    );

void main() {
  testWidgets('ganti wifi jujur: tanpa jaringan karangan', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: GantiWifiScreen(device: _device)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ganti Wi-Fi'), findsOneWidget);
    expect(find.text('Daftar jaringan belum tersedia'), findsOneWidget);
    expect(find.textContaining('endpoint provisioning'), findsWidgets);
    // Tidak boleh ada SSID contoh.
    expect(find.text('SmartHome'), findsNothing);
  });

  testWidgets('update firmware tidak mengaku versi terbaru', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: UpdateFirmwareScreen(device: _device)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Update Firmware'), findsOneWidget);
    expect(find.text('--'), findsNWidgets(2));
    // Label tombol mengikuti PNG: "Update firmware".
    expect(find.text('Update firmware'), findsOneWidget);
  });

  testWidgets('enam state perangkat dirender tanpa data karangan',
      (tester) async {
    for (final kind in DeviceUpdateKind.values) {
      for (final phase in DeviceUpdatePhase.values) {
        await tester.pumpWidget(_state(kind, phase));
        await tester.pump(const Duration(milliseconds: 120));
        expect(tester.takeException(), isNull, reason: '$kind $phase');
        expect(find.text('SmartHome'), findsNothing, reason: '$kind $phase');
        expect(find.text('Rumah Mary'), findsNothing, reason: '$kind $phase');
      }
    }
  });

  testWidgets('state sukses menampilkan nilai jujur tanpa laporan perangkat',
      (tester) async {
    await tester.pumpWidget(
        _state(DeviceUpdateKind.wifi, DeviceUpdatePhase.success));
    await tester.pumpAndSettle();

    expect(find.text('Wi-Fi berhasil diganti'), findsOneWidget);
    expect(find.text('Jaringan baru'), findsOneWidget);
    expect(find.text('--'), findsNWidgets(2));
    expect(find.text('Belum dilaporkan'), findsOneWidget);
    expect(find.text('Kembali ke Detail Perangkat'), findsOneWidget);
  });

  testWidgets('state gagal memakai tip dan catatan jujur', (tester) async {
    await tester.pumpWidget(
        _state(DeviceUpdateKind.wifi, DeviceUpdatePhase.failed));
    await tester.pumpAndSettle();

    expect(find.text('Belum bisa terhubung'), findsOneWidget);
    expect(find.text('1. Pastikan kata sandi Wi-Fi benar.'), findsOneWidget);
    expect(find.textContaining('Status koneksi terakhir belum'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
    expect(find.text('Pilih jaringan lain'), findsOneWidget);
  });

  testWidgets('state progres menyebut langkah yang sedang berjalan',
      (tester) async {
    await tester.pumpWidget(
        _state(DeviceUpdateKind.firmware, DeviceUpdatePhase.working));
    await tester.pumpAndSettle();

    expect(find.text('Memperbarui firmware'), findsOneWidget);
    expect(find.text('Memasang pembaruan'), findsNWidgets(2));
    expect(find.text('Di proses'), findsOneWidget);
    expect(find.text('Menunggu'), findsOneWidget);
  });
}
