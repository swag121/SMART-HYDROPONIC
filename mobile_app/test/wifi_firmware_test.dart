import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/device.dart';
import 'package:mobile_app/screens/devices/ganti_wifi_screen.dart';
import 'package:mobile_app/screens/devices/update_firmware_screen.dart';

const _device = Device(id: 0, name: 'Perangkat', status: 'offline');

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
    expect(find.text('Perbarui sekarang'), findsOneWidget);
  });
}
