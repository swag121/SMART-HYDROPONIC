import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/device.dart';
import 'package:mobile_app/models/sensor_data.dart';
import 'package:mobile_app/screens/dashboard/dashboard_screen.dart';
import 'package:mobile_app/screens/devices/device_list_screen.dart';
import 'package:mobile_app/services/api_client.dart';
import 'package:mobile_app/services/device_service.dart';
import 'package:mobile_app/services/sensor_service.dart';

class _FakeSensorService extends SensorService {
  _FakeSensorService({this.reading, this.error});

  final SensorData? reading;
  final Object? error;
  int? askedDeviceId;

  @override
  Future<SensorData?> getLatestReading({int? deviceId}) async {
    askedDeviceId = deviceId;
    if (error != null) throw error!;
    return reading;
  }
}

class _FakeDeviceService extends DeviceService {
  _FakeDeviceService({this.devices = const [], this.error});

  final List<Device> devices;
  final Object? error;

  @override
  Future<List<Device>> list() async {
    if (error != null) throw error!;
    return devices;
  }
}

void main() {
  testWidgets('dashboard shows the empty state while no device is paired', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: DashboardScreen(
        sensorService: _FakeSensorService(),
        deviceService: _FakeDeviceService(),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada perangkat'), findsOneWidget);
    expect(find.text('+ Tambah Perangkat'), findsOneWidget);
    // Tanpa perangkat tidak boleh ada angka sensor sama sekali.
    expect(find.text('--'), findsNothing);
  });

  testWidgets('dashboard shows -- for every sensor while the device reports nothing', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: DashboardScreen(
        sensorService: _FakeSensorService(),
        deviceService: _FakeDeviceService(devices: const [
          Device(id: 1, name: 'ESP32-Kebun', status: 'online'),
        ]),
      ),
    ));
    await tester.pumpAndSettle();

    // 4 sel sensor (pH, suhu, nutrisi, level air) + 4 ubin kontrol cepat.
    expect(find.text('--'), findsNWidgets(8));
    expect(find.text('Belum ada data sensor'), findsOneWidget);
    expect(find.textContaining('Terhubung'), findsOneWidget);
  });

  testWidgets('dashboard renders real values from the API', (tester) async {
    final sensor = _FakeSensorService(
      reading: SensorData(
          ph: 6.4,
          tds: 780.5,
          waterTemp: 27.3,
          recordedAt: DateTime.now()),
    );
    await tester.pumpWidget(MaterialApp(
      home: DashboardScreen(
        sensorService: sensor,
        deviceService: _FakeDeviceService(devices: const [
          Device(id: 1, name: 'ESP32-Kebun', status: 'online'),
        ]),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.textContaining('6.4', findRichText: true), findsOneWidget);
    expect(find.textContaining('781', findRichText: true), findsOneWidget);
    expect(find.textContaining('27.3', findRichText: true), findsOneWidget);
    expect(find.textContaining('Terhubung'), findsOneWidget);
    expect(sensor.askedDeviceId, 1);
  });

  testWidgets('dashboard reports an unreachable server instead of fake data', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: DashboardScreen(
        sensorService: _FakeSensorService(
            error: ApiException('Tidak dapat terhubung ke server')),
        deviceService: _FakeDeviceService(devices: const [
          Device(id: 1, name: 'ESP32-Kebun', status: 'online'),
        ]),
      ),
    ));
    await tester.pumpAndSettle();

    // Tanpa respons HTTP sama sekali = layar "tidak ada koneksi internet"
    // (Beranda · Kebun Mary-2.png), bukan klaim perangkat offline.
    expect(find.text('Tidak ada koneksi internet'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
  });

  testWidgets('device list shows server error with a retry action', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: DeviceListScreen(
        deviceService: _FakeDeviceService(error: ApiException('Tidak dapat terhubung ke server')),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Tidak dapat terhubung ke server'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Coba lagi'), findsOneWidget);
  });

  testWidgets('device list renders devices returned by the API', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: DeviceListScreen(
        deviceService: _FakeDeviceService(devices: const [
          Device(id: 1, name: 'ESP32-Kebun', status: 'online', ipAddress: '192.168.1.50'),
        ]),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('ESP32-Kebun'), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);
    expect(find.text('192.168.1.50'), findsOneWidget);
  });
}
