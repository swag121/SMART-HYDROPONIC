import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/ai_analysis.dart';
import 'package:mobile_app/models/device.dart';
import 'package:mobile_app/models/sensor_data.dart';
import 'package:mobile_app/screens/ai/analisis_ai_screen.dart';
import 'package:mobile_app/services/ai_analysis_service.dart';
import 'package:mobile_app/services/api_client.dart';
import 'package:mobile_app/services/device_service.dart';
import 'package:mobile_app/services/sensor_service.dart';

class _Devices extends DeviceService {
  _Devices(this.rows, {this.error});

  final List<Device> rows;
  final Object? error;

  @override
  Future<List<Device>> list() async {
    if (error != null) throw error!;
    return rows;
  }
}

class _Sensors extends SensorService {
  _Sensors({this.reading, this.history = const []});

  final SensorData? reading;
  final List<SensorData> history;

  @override
  Future<SensorData?> getLatestReading({int? deviceId}) async => reading;

  @override
  Future<List<SensorData>> getHistory({int? deviceId, int limit = 50}) async =>
      history;
}

class _Ai extends AiAnalysisService {
  _Ai({this.error});

  final Object? error;

  @override
  Future<AiAnalysis> get({int? deviceId}) async {
    if (error != null) throw error!;
    return const AiAnalysis(
      available: false,
      reason: 'Layanan analisis AI belum dikonfigurasi di server.',
    );
  }
}

Future<void> _pump(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(home: screen));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('menampilkan sensor perangkat dan status AI jujur',
      (tester) async {
    await _pump(
      tester,
      AnalisisAiScreen(
        deviceService: _Devices(const [
          Device(id: 1, name: 'ESP32 Alpha', status: 'online'),
        ]),
        sensorService: _Sensors(
          reading: SensorData(
            ph: 6.4,
            tds: 1450,
            waterTemp: 26,
            humidity: 65,
            recordedAt: DateTime.now(),
          ),
          history: [
            SensorData(ph: 6.1, tds: 750, recordedAt: DateTime.now()),
            SensorData(ph: 6.4, tds: 800, recordedAt: DateTime.now()),
          ],
        ),
        aiService: _Ai(),
      ),
    );

    expect(find.text('Analisis AI'), findsOneWidget);
    expect(find.text('ESP32 Alpha'), findsOneWidget);
    expect(find.text('6,4'), findsWidgets);
    expect(find.text('1.450'), findsWidgets);
    expect(find.text('Tinggi · Target 560–840 ppm'), findsOneWidget);
    expect(find.text('Layanan AI belum tersedia'), findsOneWidget);
    expect(find.textContaining('Belum ada rekomendasi'), findsOneWidget);
    expect(find.textContaining('pH air terus menurun'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty state saat belum ada perangkat', (tester) async {
    await _pump(
      tester,
      AnalisisAiScreen(
        deviceService: _Devices(const []),
        sensorService: _Sensors(),
        aiService: _Ai(),
      ),
    );

    expect(find.text('Belum ada perangkat'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('offline state saat server tidak terjangkau', (tester) async {
    await _pump(
      tester,
      AnalisisAiScreen(
        deviceService: _Devices(const [],
            error: ApiException('Tidak dapat terhubung ke server')),
        sensorService: _Sensors(),
        aiService: _Ai(),
      ),
    );

    expect(find.text('Kamu sedang offline'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('galat status AI tidak mengosongkan data sensor',
      (tester) async {
    await _pump(
      tester,
      AnalisisAiScreen(
        deviceService: _Devices(const [
          Device(id: 1, name: 'ESP32 Alpha', status: 'online'),
        ]),
        sensorService: _Sensors(
          reading: SensorData(ph: 5.6, tds: 600, recordedAt: DateTime.now()),
        ),
        aiService: _Ai(error: ApiException('Status gagal')),
      ),
    );

    expect(find.text('5,6'), findsWidgets);
    expect(find.textContaining('Status layanan AI tidak dapat dimuat'),
        findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('responsif tanpa overflow di 4 ukuran', (tester) async {
    for (final size in const [
      Size(320, 568),
      Size(390, 844),
      Size(412, 915),
      Size(600, 960),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(MaterialApp(
        home: AnalisisAiScreen(
          deviceService: _Devices(const [
            Device(id: 1, name: 'ESP32 Alpha', status: 'online'),
          ]),
          sensorService: _Sensors(
            reading: SensorData(
              ph: 6.4,
              tds: 800,
              waterTemp: 26,
              humidity: 65,
              recordedAt: DateTime.now(),
            ),
          ),
          aiService: _Ai(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull,
          reason: 'overflow di ${size.width}x${size.height}');
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
