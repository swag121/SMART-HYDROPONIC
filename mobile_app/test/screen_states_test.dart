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

  @override
  Future<SensorData?> getLatestReading({int? deviceId}) async {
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
  testWidgets('dashboard shows -- and Belum terhubung while no sensor reports', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: DashboardScreen(sensorService: _FakeSensorService()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('--'), findsNWidgets(4));
    expect(find.text('Belum terhubung'), findsNWidgets(2));
    expect(find.text('Belum ada data sensor'), findsWidgets);
  });

  testWidgets('dashboard renders real values from the API', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: DashboardScreen(
        sensorService: _FakeSensorService(
          reading: SensorData(ph: 6.4, tds: 780.5, waterTemp: 27.3, recordedAt: DateTime.now()),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('6.40'), findsOneWidget);
    expect(find.text('780.50 ppm'), findsOneWidget);
    expect(find.text('27.30 °C'), findsOneWidget);
    expect(find.text('Terhubung'), findsNWidgets(2));
  });

  testWidgets('dashboard reports an unreachable server instead of fake data', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: DashboardScreen(
        sensorService: _FakeSensorService(error: ApiException('Tidak dapat terhubung ke server')),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Gagal terhubung ke server'), findsNWidgets(2));
    expect(find.text('--'), findsNWidgets(4));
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
