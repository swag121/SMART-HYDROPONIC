import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/sensor_data.dart';
import 'package:mobile_app/models/sensor_threshold.dart';
import 'package:mobile_app/routes/app_routes.dart';
import 'package:mobile_app/screens/devices/device_detail_screen.dart';
import 'package:mobile_app/screens/sensors/sensor_detail_screen.dart';
import 'package:mobile_app/screens/sensors/sensor_settings_screen.dart';
import 'package:mobile_app/services/api_client.dart';
import 'package:mobile_app/services/sensor_service.dart';

class _FakeSensorService extends SensorService {
  _FakeSensorService({
    this.history = const [],
    this.thresholds = const {},
    this.error,
  });

  final List<SensorData> history;
  final Map<String, SensorThreshold> thresholds;
  final Object? error;
  List<SensorThreshold>? saved;

  @override
  Future<List<SensorData>> getHistory({int? deviceId, int limit = 50}) async {
    if (error != null) throw error!;
    return history;
  }

  @override
  Future<Map<String, SensorThreshold>> getThresholds(int deviceId) async {
    if (error != null) throw error!;
    return thresholds;
  }

  @override
  Future<void> saveThresholds(int deviceId, List<SensorThreshold> rows) async {
    if (error != null) throw error!;
    saved = rows;
  }
}

SensorData _bacaan({double? ph = 6.4, double? tds = 780.5, double? suhu = 27.3}) =>
    SensorData(
      ph: ph,
      tds: tds,
      waterTemp: suhu,
      recordedAt: DateTime.now().subtract(const Duration(minutes: 5)),
    );

Future<void> _tapSimpan(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Simpan Pengaturan'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.text('Simpan Pengaturan'));
  await tester.pumpAndSettle();
}

void main() {
  group('detail sensor', () {
    testWidgets('tanpa pembacaan menampilkan -- dan status jujur',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorDetailScreen(sensorService: _FakeSensorService()),
      ));
      await tester.pumpAndSettle();

      expect(find.text('--'), findsWidgets);
      expect(find.text('Belum ada data'), findsOneWidget);
      expect(find.text('Belum ada pembacaan pada rentang ini.'), findsOneWidget);
      expect(find.text('Belum ada pembacaan'), findsWidgets); // badge + kartu
    });

    testWidgets('menampilkan nilai nyata dari API', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorDetailScreen(
          sensorService: _FakeSensorService(history: [_bacaan()]),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('6.4'), findsWidgets);
      expect(find.text('Ambang belum diatur'), findsOneWidget);
      expect(find.text('Memuat pembacaan…'), findsNothing);
    });

    testWidgets('status Normal hanya bila ambang tersimpan terpenuhi',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorDetailScreen(
          deviceId: 7,
          sensorService: _FakeSensorService(
            history: [_bacaan()],
            thresholds: {
              'ph': const SensorThreshold(sensor: 'ph', min: 6, max: 7),
            },
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Normal'), findsOneWidget);
    });

    testWidgets('nilai di luar ambang diberi label apa adanya',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorDetailScreen(
          deviceId: 7,
          sensorService: _FakeSensorService(
            history: [_bacaan(ph: 4.2)],
            thresholds: {
              'ph': const SensorThreshold(sensor: 'ph', min: 6, max: 7),
            },
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Di luar ambang'), findsOneWidget);
    });

    testWidgets('chip sensor berpindah metrik', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorDetailScreen(
          sensorService: _FakeSensorService(history: [_bacaan()]),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('TDS'));
      await tester.pumpAndSettle();

      expect(find.text('Grafik TDS'), findsOneWidget);
      expect(find.text('780.5'), findsWidgets);
    });

    testWidgets('server mati menampilkan pesan galat', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorDetailScreen(
          sensorService: _FakeSensorService(
            error: ApiException('Tidak dapat terhubung ke server'),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.textContaining('Tidak dapat terhubung ke server'),
          findsOneWidget);
      expect(find.text('Gagal memuat'), findsOneWidget);
    });
  });

  group('pengaturan sensor', () {
    testWidgets('tanpa perangkat: isian mati dan alasan ditampilkan',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorSettingsScreen(sensorService: _FakeSensorService()),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Pilih perangkat dulu untuk mengatur ambang batas.'),
          findsOneWidget);
      final simpan = tester.widget<Text>(find.text('Simpan Pengaturan'));
      expect(simpan, isNotNull);
    });

    testWidgets('nilai tersimpan ditampilkan pada isian', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorSettingsScreen(
          deviceId: 7,
          sensorService: _FakeSensorService(thresholds: {
            'ph': const SensorThreshold(sensor: 'ph', min: 5.5, max: 6.5),
          }),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('5.5'), findsOneWidget);
      expect(find.text('6.5'), findsOneWidget);
    });

    testWidgets('simpan mengirim tiga ambang ke server', (tester) async {
      final fake = _FakeSensorService();
      await tester.pumpWidget(MaterialApp(
        home: SensorSettingsScreen(deviceId: 7, sensorService: fake),
      ));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), '6');
      await tester.enterText(find.byType(TextField).at(1), '7');
      await _tapSimpan(tester);

      expect(fake.saved, isNotNull);
      expect(fake.saved!.length, 3);
      final ph = fake.saved!.firstWhere((t) => t.sensor == 'ph');
      expect(ph.min, 6);
      expect(ph.max, 7);
      expect(find.text('Ambang batas tersimpan di server.'), findsOneWidget);
    });

    testWidgets('nilai di luar rentang ditolak sebelum dikirim',
        (tester) async {
      final fake = _FakeSensorService();
      await tester.pumpWidget(MaterialApp(
        home: SensorSettingsScreen(deviceId: 7, sensorService: fake),
      ));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), '20');
      await _tapSimpan(tester);

      expect(fake.saved, isNull);
      expect(find.text('pH Air harus antara 0 dan 14.'), findsOneWidget);
    });

    testWidgets('minimum yang lebih besar dari maksimum ditolak',
        (tester) async {
      final fake = _FakeSensorService();
      await tester.pumpWidget(MaterialApp(
        home: SensorSettingsScreen(deviceId: 7, sensorService: fake),
      ));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), '7');
      await tester.enterText(find.byType(TextField).at(1), '6');
      await _tapSimpan(tester);

      expect(fake.saved, isNull);
      expect(find.text('pH Air: minimum harus lebih kecil dari maksimum.'),
          findsOneWidget);
    });

    testWidgets('reset mengosongkan ambang di server', (tester) async {
      final fake = _FakeSensorService(thresholds: {
        'ph': const SensorThreshold(sensor: 'ph', min: 5.5, max: 6.5),
      });
      await tester.pumpWidget(MaterialApp(
        home: SensorSettingsScreen(deviceId: 7, sensorService: fake),
      ));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Reset ke Default Tanaman'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Reset ke Default Tanaman'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();

      expect(fake.saved, isNotNull);
      expect(fake.saved!.every((t) => t.min == null && t.max == null), isTrue);
      expect(find.text('Ambang batas dikosongkan di server.'), findsOneWidget);
    });

    testWidgets('galat server ditampilkan apa adanya', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorSettingsScreen(
          deviceId: 7,
          sensorService: _FakeSensorService(
            error: ApiException('Tidak dapat terhubung ke server'),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.textContaining('Tidak dapat terhubung ke server'),
          findsOneWidget);
    });
  });

  group('navigasi', () {
    testWidgets('detail perangkat membuka detail sensor dan pengaturan',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        initialRoute: '/device-detail',
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/device-detail':
              return MaterialPageRoute(
                settings: const RouteSettings(
                  name: '/device-detail',
                  arguments: {'id': 1, 'name': 'ESP32-Kebun', 'online': false},
                ),
                builder: (_) => const DeviceDetailScreen(),
              );
            case AppRoutes.sensorDetail:
              return MaterialPageRoute(
                builder: (_) =>
                    SensorDetailScreen(sensorService: _FakeSensorService()),
              );
            case AppRoutes.sensorSettings:
              return MaterialPageRoute(
                builder: (_) =>
                    SensorSettingsScreen(sensorService: _FakeSensorService()),
              );
          }
          return null;
        },
      ));
      await tester.pumpAndSettle();

      expect(find.text('Detail Sensor'), findsOneWidget);
      expect(find.text('Pengaturan Sensor'), findsOneWidget);

      await tester.tap(find.text('Detail Sensor'));
      await tester.pumpAndSettle();
      expect(find.text('Ringkasan Hari Ini'), findsOneWidget);

      // Layar desain tidak memakai AppBar, jadi kembali lewat chevron sendiri.
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pumpAndSettle();
      expect(find.text('Detail Perangkat'), findsOneWidget);

      await tester.tap(find.text('Pengaturan Sensor'));
      await tester.pumpAndSettle();
      expect(find.text('Simpan Pengaturan'), findsOneWidget);
    });
  });

  group('responsivitas', () {
    final screens = <String, Widget Function()>{
      'SensorDetailScreen': () => SensorDetailScreen(
            sensorService: _FakeSensorService(history: [_bacaan()]),
          ),
      'SensorSettingsScreen': () => SensorSettingsScreen(
            deviceId: 7,
            sensorService: _FakeSensorService(),
          ),
    };

    final sizes = <String, Size>{
      '320x568': const Size(320, 568),
      '360x800': const Size(360, 800),
      '375x812': const Size(375, 812),
      '390x844': const Size(390, 844),
      '412x915': const Size(412, 915),
    };

    for (final screen in screens.entries) {
      for (final size in sizes.entries) {
        testWidgets('${screen.key} tanpa overflow di ${size.key}',
            (tester) async {
          tester.view.physicalSize = size.value;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(MaterialApp(home: screen.value()));
          await tester.pump(const Duration(milliseconds: 300));

          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
