import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/activity_log.dart';
import 'package:mobile_app/models/app_notification.dart';
import 'package:mobile_app/models/device.dart';
import 'package:mobile_app/models/plant.dart';
import 'package:mobile_app/models/schedule.dart';
import 'package:mobile_app/models/sensor_data.dart';
import 'package:mobile_app/models/sensor_threshold.dart';
import 'package:mobile_app/screens/dashboard/dashboard_screen.dart';
import 'package:mobile_app/services/activity_service.dart';
import 'package:mobile_app/services/device_service.dart';
import 'package:mobile_app/services/notification_service.dart';
import 'package:mobile_app/services/plant_service.dart';
import 'package:mobile_app/services/schedule_service.dart';
import 'package:mobile_app/services/sensor_service.dart';

class _Devices extends DeviceService {
  _Devices(this.rows);
  final List<Device> rows;
  @override
  Future<List<Device>> list() async => rows;
}

class _Sensor extends SensorService {
  _Sensor(this.reading, {this.thresholds = const {}});
  final SensorData? reading;
  final Map<String, SensorThreshold> thresholds;
  @override
  Future<SensorData?> getLatestReading({int? deviceId}) async => reading;
  @override
  Future<Map<String, SensorThreshold>> getThresholds(int deviceId) async =>
      thresholds;
}

class _Activity extends ActivityService {
  _Activity(this.rows);
  final List<ActivityLog> rows;
  @override
  Future<List<ActivityLog>> list({int? deviceId}) async => rows;
}

class _Plants extends PlantService {
  _Plants(this.rows);
  final List<Plant> rows;
  @override
  Future<List<Plant>> list({String? status, String? stage, int? deviceId}) async =>
      rows;
}

class _Schedules extends ScheduleService {
  _Schedules(this.rows);
  final List<Schedule> rows;
  @override
  Future<List<Schedule>> list() async => rows;
}

class _Notifications extends NotificationService {
  _Notifications(this.rows);
  final List<AppNotification> rows;
  @override
  Future<List<AppNotification>> list() async => rows;
}

Plant _plant(String name, {int harvestDays = 30}) => Plant(
      id: 1,
      name: name,
      variety: 'Pakcoy',
      plantedAt: DateTime.now().subtract(const Duration(days: 5)),
      harvestDays: harvestDays,
    );

AppNotification _notif(int id, {required bool read}) => AppNotification(
      id: id,
      title: 'Pompa mati',
      message: 'Pompa tidak menyala',
      type: 'error',
      isRead: read,
    );

void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(412, 921);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
    await tester.pumpAndSettle();
  }

  testWidgets('state kosong memakai sapaan personal dari sesi', (tester) async {
    await pump(
      tester,
      DashboardScreen(
        userName: 'Ayat',
        deviceService: _Devices(const []),
        sensorService: _Sensor(null),
      ),
    );

    expect(find.textContaining('Selamat'), findsOneWidget);
    expect(find.textContaining('Ayat'), findsOneWidget);
    // Panduan 3 langkah mengisi ruang kosong.
    expect(find.text('Cara memulai'), findsOneWidget);
    expect(find.text('Hubungkan perangkat SmartHydro'), findsOneWidget);
  });

  testWidgets('lonceng menampilkan badge belum dibaca dan membuka Notifikasi',
      (tester) async {
    await pump(
      tester,
      DashboardScreen(
        deviceService:
            _Devices(const [Device(id: 1, name: 'Kebun', status: 'online')]),
        sensorService: _Sensor(null),
        plantService: _Plants(const []),
        scheduleService: _Schedules(const []),
        notificationService: _Notifications([
          _notif(1, read: false),
          _notif(2, read: false),
          _notif(3, read: true),
        ]),
      ),
    );

    expect(find.text('2'), findsOneWidget, reason: 'badge 2 belum dibaca');

    await tester.tap(find.byIcon(Icons.notifications_none));
    await tester.pumpAndSettle();
    expect(find.text('Notifikasi'), findsWidgets);
  });

  testWidgets('kartu tanaman menampilkan tanaman nyata dari server',
      (tester) async {
    await pump(
      tester,
      DashboardScreen(
        deviceService:
            _Devices(const [Device(id: 1, name: 'Kebun', status: 'online')]),
        sensorService: _Sensor(SensorData(ph: 6.4, waterTemp: 24.5)),
        plantService: _Plants([_plant('Pakcoy A'), _plant('Sawi B')]),
        scheduleService: _Schedules(const []),
        notificationService: _Notifications(const []),
      ),
    );

    expect(find.text('Tanamanmu'), findsOneWidget);
    expect(find.text('2 aktif'), findsOneWidget);
    expect(find.text('Pakcoy A'), findsWidgets);
    expect(find.text('Sawi B'), findsWidgets);
    expect(find.text('Tanaman pertamamu'), findsNothing);
    // Bagian progres juga muncul untuk tiap tanaman aktif.
    expect(find.text('Perkembangan Tanaman'), findsOneWidget);
  });

  testWidgets('jadwal aktif berikutnya tampil di Beranda', (tester) async {
    await pump(
      tester,
      DashboardScreen(
        deviceService:
            _Devices(const [Device(id: 1, name: 'Kebun', status: 'online')]),
        sensorService: _Sensor(null),
        plantService: _Plants(const []),
        scheduleService: _Schedules([
          Schedule(
            id: 1,
            deviceId: 1,
            name: 'Pagi',
            cronExpression: '0 6 * * *',
            durationMinutes: 10,
            isActive: true,
          ),
          Schedule(
            id: 2,
            deviceId: 1,
            name: 'Siang',
            cronExpression: '0 12 * * *',
            durationMinutes: 5,
            isActive: true,
          ),
        ]),
        notificationService: _Notifications(const []),
      ),
    );

    expect(find.text('Jadwal berikutnya 06:00 · 10 menit'), findsOneWidget);
  });

  testWidgets('ubin kontrol cepat dan Lihat semua memanggil onOpenKontrol',
      (tester) async {
    var dibuka = 0;
    await pump(
      tester,
      DashboardScreen(
        deviceService:
            _Devices(const [Device(id: 1, name: 'Kebun', status: 'online')]),
        sensorService: _Sensor(null),
        plantService: _Plants(const []),
        scheduleService: _Schedules(const []),
        notificationService: _Notifications(const []),
        onOpenKontrol: () => dibuka++,
      ),
    );

    await tester.tap(find.text('Lihat semua'));
    await tester.pump();
    expect(dibuka, 1);

    await tester.tap(find.text('Pompa'));
    await tester.pump();
    expect(dibuka, 2);
  });

  testWidgets('chip status Terpantau tampil saat perangkat online',
      (tester) async {
    await pump(
      tester,
      DashboardScreen(
        deviceService:
            _Devices(const [Device(id: 1, name: 'Kebun', status: 'online')]),
        sensorService: _Sensor(null),
        plantService: _Plants(const []),
        scheduleService: _Schedules(const []),
        notificationService: _Notifications(const []),
      ),
    );

    expect(find.text('Terpantau'), findsOneWidget);
  });

  testWidgets('perkembangan tiap tanaman tampil dengan persentase',
      (tester) async {
    await pump(
      tester,
      DashboardScreen(
        deviceService:
            _Devices(const [Device(id: 1, name: 'Kebun', status: 'online')]),
        sensorService: _Sensor(null),
        plantService: _Plants([
          Plant(
            id: 1,
            name: 'Pakcoy A',
            plantedAt: DateTime.now().subtract(const Duration(days: 15)),
            harvestDays: 30,
            progressPercent: 50,
          ),
          Plant(
            id: 2,
            name: 'Sawi B',
            plantedAt: DateTime.now().subtract(const Duration(days: 9)),
            harvestDays: 30,
            progressPercent: 30,
          ),
        ]),
        scheduleService: _Schedules(const []),
        notificationService: _Notifications(const []),
        activityService: _Activity(const []),
      ),
    );

    expect(find.text('Perkembangan Tanaman'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('30%'), findsOneWidget);
  });

  testWidgets('pemeriksaan pompa memakai perintah terakhir yang dikonfirmasi',
      (tester) async {
    await pump(
      tester,
      DashboardScreen(
        deviceService:
            _Devices(const [Device(id: 1, name: 'Kebun', status: 'online')]),
        sensorService: _Sensor(null),
        plantService: _Plants(const []),
        scheduleService: _Schedules(const []),
        notificationService: _Notifications(const []),
        activityService: _Activity([
          ActivityLog(
            id: 1,
            deviceId: 1,
            status: 'acknowledged',
            command: 'pompa_on',
            loggedAt: DateTime(2026, 12, 18, 9),
          ),
          ActivityLog(
            id: 2,
            deviceId: 1,
            status: 'pending',
            command: 'pompa_off',
            loggedAt: DateTime(2026, 12, 18, 10),
          ),
        ]),
      ),
    );

    expect(find.text('Pemeriksaan'), findsOneWidget);
    expect(find.text('Menunggu perangkat'), findsOneWidget,
        reason: 'perintah terakhir masih pending, bukan sukses');
  });

  testWidgets('pemeriksaan pH menilai kadar air terhadap ambang tersimpan',
      (tester) async {
    await pump(
      tester,
      DashboardScreen(
        deviceService:
            _Devices(const [Device(id: 1, name: 'Kebun', status: 'online')]),
        sensorService: _Sensor(
          SensorData(ph: 5.1),
          thresholds: {
            'ph': const SensorThreshold(sensor: 'ph', min: 6, max: 7),
          },
        ),
        plantService: _Plants(const []),
        scheduleService: _Schedules(const []),
        notificationService: _Notifications(const []),
        activityService: _Activity(const []),
      ),
    );

    expect(find.text('Kadar pH Air'), findsOneWidget);
    expect(find.text('pH 5,1 · Di luar ambang'), findsOneWidget);
  });
}
