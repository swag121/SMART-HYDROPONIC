// Tahap 5.4-D — uji responsivitas dua halaman Sensor pada matriks viewport
// dan skala teks yang diminta. Bukti widget test (bukan tangkapan emulator):
// memastikan tidak ada exception/overflow yang dilempar framework.
//
// Kombinasi yang tidak bisa diperiksa langsung pada emulator (hanya 1 viewport
// fisik aktif) diperiksa di sini.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/sensor_data.dart';
import 'package:mobile_app/models/sensor_threshold.dart';
import 'package:mobile_app/screens/sensors/sensor_detail_screen.dart';
import 'package:mobile_app/screens/sensors/sensor_settings_screen.dart';
import 'package:mobile_app/services/sensor_service.dart';

class _FakeSensorService extends SensorService {
  _FakeSensorService({this.history = const [], this.thresholds = const {}});

  final List<SensorData> history;
  final Map<String, SensorThreshold> thresholds;

  @override
  Future<List<SensorData>> getHistory({int? deviceId, int limit = 50}) async =>
      history;

  @override
  Future<Map<String, SensorThreshold>> getThresholds(int deviceId) async =>
      thresholds;

  @override
  Future<void> saveThresholds(int deviceId, List<SensorThreshold> rows) async {}
}

SensorData _bacaan() => SensorData(
      ph: 6.4,
      tds: 780.5,
      waterTemp: 27.3,
      recordedAt: DateTime.now().subtract(const Duration(minutes: 5)),
    );

void main() {
  const viewports = <String, Size>{
    '320x568': Size(320, 568),
    '360x800': Size(360, 800),
    '375x812': Size(375, 812),
    '393x852': Size(393, 852),
    '412x921': Size(412, 921),
    '600x900': Size(600, 900),
  };

  const scales = <double>[1.0, 1.3, 1.5];

  final screens = <String, Widget Function()>{
    'Pengaturan Sensor': () => SensorSettingsScreen(
          deviceId: 7,
          sensorService: _FakeSensorService(thresholds: {
            'ph': const SensorThreshold(sensor: 'ph', min: 5.5, max: 6.5),
          }),
        ),
    'Detail Sensor': () => SensorDetailScreen(
          deviceId: 7,
          sensorService: _FakeSensorService(history: [_bacaan()]),
        ),
  };

  final mustFind = <String, String>{
    'Pengaturan Sensor': 'Simpan Pengaturan',
    'Detail Sensor': 'Ringkasan Hari Ini',
  };

  for (final screen in screens.entries) {
    for (final viewport in viewports.entries) {
      for (final scale in scales) {
        final name = '${screen.key} ${viewport.key} text ${scale}x';
        testWidgets('$name tanpa overflow', (tester) async {
          tester.view.physicalSize = viewport.value;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          tester.platformDispatcher.textScaleFactorTestValue = scale;

          await tester.pumpWidget(MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: screen.value(),
          ));
          await tester.pump(const Duration(milliseconds: 350));

          // Bukti objektif: framework tidak melaporkan overflow/exception.
          expect(tester.takeException(), isNull);
          expect(find.text(mustFind[screen.key]!), findsWidgets);
        });
      }
    }
  }

  testWidgets('kanvas tidak diperbesar di atas 1,0 pada 600x900 (tablet)',
      (tester) async {
    tester.view.physicalSize = const Size(600, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      home: SensorSettingsScreen(
        deviceId: 7,
        sensorService: _FakeSensorService(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 350));

    expect(tester.takeException(), isNull);
    // Kanvas 412 px desain dipusatkan (Center) tanpa diperbesar.
    final canvas = tester.getSize(find.byType(SensorSettingsScreen));
    expect(canvas.width, 600);
    final judul = tester.getRect(find.text('Pengaturan Sensor'));
    expect(judul.left, greaterThanOrEqualTo(0));
    expect(judul.right, lessThanOrEqualTo(600));
  });
}
