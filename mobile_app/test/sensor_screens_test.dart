import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/app_setting.dart';
import 'package:mobile_app/models/sensor_data.dart';
import 'package:mobile_app/screens/devices/device_detail_screen.dart';
import 'package:mobile_app/screens/sensors/sensor_detail_screen.dart';
import 'package:mobile_app/screens/sensors/sensor_settings_screen.dart';
import 'package:mobile_app/routes/app_routes.dart';
import 'package:mobile_app/services/api_client.dart';
import 'package:mobile_app/services/sensor_service.dart';
import 'package:mobile_app/services/setting_service.dart';

class _FakeSensorService extends SensorService {
  _FakeSensorService({this.history = const [], this.error});

  final List<SensorData> history;
  final Object? error;

  @override
  Future<List<SensorData>> getHistory({int? deviceId, int limit = 50}) async {
    if (error != null) throw error!;
    return history;
  }
}

class _FakeSettingService extends SettingService {
  _FakeSettingService({this.items = const [], this.error});

  final List<AppSetting> items;
  final Object? error;

  @override
  Future<List<AppSetting>> list() async {
    if (error != null) throw error!;
    return items;
  }
}

Future<void> _tapSave(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Simpan'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.text('Simpan'));
  await tester.pumpAndSettle();
}

void main() {
  group('detail sensor', () {
    testWidgets('tanpa pembacaan menampilkan -- dan status belum terhubung', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorDetailScreen(sensorService: _FakeSensorService()),
      ));
      await tester.pumpAndSettle();

      expect(find.text('--'), findsNWidgets(4));
      expect(find.text('Belum terhubung'), findsOneWidget);
      expect(find.text('Belum ada data sensor'), findsWidgets);
      expect(find.text('Belum ada riwayat pembacaan'), findsOneWidget);
    });

    testWidgets('menampilkan nilai nyata dari API', (tester) async {
      final reading = SensorData(
        ph: 6.4,
        tds: 780.5,
        waterTemp: 27.3,
        recordedAt: DateTime(2026, 12, 12, 9, 15),
      );

      await tester.pumpWidget(MaterialApp(
        home: SensorDetailScreen(sensorService: _FakeSensorService(history: [reading])),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Terhubung'), findsOneWidget);
      expect(find.text('6.40'), findsOneWidget);
      expect(find.text('780.50 ppm'), findsOneWidget);
      expect(find.text('27.30 °C'), findsOneWidget);
      expect(find.text('Belum ada riwayat pembacaan'), findsNothing);
    });

    testWidgets('server mati menampilkan pesan dan tombol coba lagi', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorDetailScreen(
          sensorService: _FakeSensorService(error: ApiException('Tidak dapat terhubung ke server')),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Tidak dapat terhubung ke server'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
    });
  });

  group('pengaturan sensor', () {
    testWidgets('tanpa nilai tersimpan, field kosong dan penyimpanan dijelaskan', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorSettingsScreen(settingService: _FakeSettingService()),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Penyimpanan pengaturan belum tersedia di server. Anda dapat melihat nilai yang tersimpan, '
          'tetapi perubahan belum bisa dikirim.'), findsOneWidget);
    });

    testWidgets('nilai tersimpan ditampilkan pada field', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorSettingsScreen(
          settingService: _FakeSettingService(items: const [
            AppSetting(key: 'sensor.ph.min', value: '5.5'),
            AppSetting(key: 'sensor.ph.max', value: '6.5'),
          ]),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('5.5'), findsOneWidget);
      expect(find.text('6.5'), findsOneWidget);
    });

    testWidgets('simpan tidak mengklaim berhasil, hanya memberi penjelasan', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorSettingsScreen(settingService: _FakeSettingService()),
      ));
      await tester.pumpAndSettle();

      await _tapSave(tester);

      expect(find.text('Belum dapat disimpan'), findsOneWidget);
      expect(find.textContaining('Endpoint untuk menyimpan ambang batas belum ada'), findsOneWidget);
    });

    testWidgets('input di luar rentang ditolak dengan pesan jelas', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorSettingsScreen(settingService: _FakeSettingService()),
      ));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'pH minimum'), '20');
      await _tapSave(tester);

      expect(find.text('Harus antara 0 dan 14'), findsOneWidget);
      expect(find.text('Belum dapat disimpan'), findsNothing);
    });

    testWidgets('galat server ditampilkan dengan tombol coba lagi', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: SensorSettingsScreen(
          settingService: _FakeSettingService(error: ApiException('Tidak dapat terhubung ke server')),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Tidak dapat terhubung ke server'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
    });
  });

  group('navigasi', () {
    testWidgets('detail perangkat membuka detail sensor dan kembali', (tester) async {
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
                builder: (_) => SensorDetailScreen(sensorService: _FakeSensorService()),
              );
            case AppRoutes.sensorSettings:
              return MaterialPageRoute(
                builder: (_) => SensorSettingsScreen(settingService: _FakeSettingService()),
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
      expect(find.text('Nilai terbaru'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Detail Perangkat'), findsOneWidget);

      await tester.tap(find.text('Pengaturan Sensor'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Simpan'), 300, scrollable: find.byType(Scrollable).first);
      expect(find.text('Simpan'), findsOneWidget);
    });
  });

  group('responsivitas', () {
    final screens = <String, Widget Function()>{
      'SensorDetailScreen': () => SensorDetailScreen(sensorService: _FakeSensorService()),
      'SensorSettingsScreen': () => SensorSettingsScreen(settingService: _FakeSettingService()),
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
        testWidgets('${screen.key} tanpa overflow di ${size.key}', (tester) async {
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
