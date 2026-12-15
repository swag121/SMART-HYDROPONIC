import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/device.dart';
import 'package:mobile_app/screens/devices/detail_perangkat_screen.dart';
import 'package:mobile_app/screens/devices/ganti_wifi_screen.dart';
import 'package:mobile_app/screens/devices/manajemen_perangkat_screen.dart';
import 'package:mobile_app/screens/onboarding/onboarding_screen.dart';
import 'package:mobile_app/services/device_service.dart';

class _FakeDevices extends DeviceService {
  _FakeDevices({this.rows = const []});

  final List<Device> rows;

  @override
  Future<List<Device>> list() async => rows;
}

/// `detail perangkat bibit.png` / `menejemen perangkat.png`: perangkat offline.
final _bibit = Device(
  id: 2948,
  name: 'SmartHydro Bibit',
  type: 'bibit',
  status: 'offline',
  lastSeen: DateTime.now().subtract(const Duration(hours: 2)),
);

void main() {
  void ukuran(WidgetTester tester, {double width = 412}) {
    tester.view.physicalSize = Size(width, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('Detail Perangkat (offline)', () {
    testWidgets('menampilkan catatan "Perangkat harus online" dan penjelasan',
        (tester) async {
      ukuran(tester);
      await tester.pumpWidget(MaterialApp(
        home: DetailPerangkatScreen(
          device: _bibit,
          deviceService: _FakeDevices(rows: [_bibit]),
        ),
      ));
      await tester.pump();

      expect(find.text('SmartHydro Bibit'), findsOneWidget);
      // Dua baris pengaturan yang butuh perangkat online.
      expect(find.text('Perangkat harus online'), findsNWidgets(2));
      expect(
        find.textContaining('Nyalakan perangkat dan periksa jaringan Wi-Fi'),
        findsOneWidget,
      );
      // Nilai yang belum dilaporkan perangkat tidak dikarang.
      expect(find.text('Belum dilaporkan'), findsNWidgets(4));
    });

    testWidgets('baris Ganti Wi-Fi tidak membuka layar saat offline',
        (tester) async {
      ukuran(tester);
      await tester.pumpWidget(MaterialApp(
        home: DetailPerangkatScreen(
          device: _bibit,
          deviceService: _FakeDevices(rows: [_bibit]),
        ),
      ));
      await tester.pump();

      await tester.tap(find.text('Ganti Wi-Fi'));
      await tester.pumpAndSettle();

      expect(find.byType(GantiWifiScreen), findsNothing);
    });

    testWidgets('tanpa overflow pada 320 px', (tester) async {
      ukuran(tester, width: 320);
      await tester.pumpWidget(MaterialApp(
        home: DetailPerangkatScreen(
          device: _bibit,
          deviceService: _FakeDevices(rows: [_bibit]),
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('Manajemen Perangkat', () {
    testWidgets('kartu offline menulis "Tidak terhubung"', (tester) async {
      ukuran(tester);
      await tester.pumpWidget(MaterialApp(
        home: ManajemenPerangkatScreen(
            deviceService: _FakeDevices(rows: [_bibit])),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Tidak terhubung'), findsOneWidget);
      expect(find.text('1 perangkat'), findsOneWidget);
    });

    testWidgets('subjudul "Perangkat berhasil dihapus" tampil sebagai state',
        (tester) async {
      ukuran(tester);
      await tester.pumpWidget(const MaterialApp(
        home: ManajemenPerangkatScreen(
          initialNotice: 'Perangkat berhasil dihapus',
        ),
      ));
      await tester.pump();

      expect(find.text('Perangkat berhasil dihapus'), findsOneWidget);
      expect(find.text('Perangkat kebunmu'), findsNothing);
    });
  });

  group('Onboarding Wi-Fi', () {
    testWidgets('memuat judul, tip 2,4 GHz, dan keadaan kosong jujur',
        (tester) async {
      ukuran(tester);
      await tester.pumpWidget(const MaterialApp(
        home: OnboardingScreen(initialStep: OnboardingStep.wifi),
      ));
      await tester.pump();

      expect(find.text('Sambungkan ke Wi-Fi'), findsOneWidget);
      expect(find.text('Jaringan tersedia'), findsOneWidget);
      expect(find.text('Daftar jaringan belum tersedia'), findsOneWidget);
      expect(find.text('Gunakan Wi-Fi 2,4 GHz'), findsOneWidget);
      expect(find.text('Jaringan 5 GHz belum didukung'), findsOneWidget);
      expect(find.text('Kata sandi Wi-Fi'), findsOneWidget);
      // Judul kecil + label tombol sama-sama "Sambungkan".
      expect(find.text('Sambungkan'), findsNWidgets(2));
    });

    testWidgets('tombol Kembali mengembalikan ke langkah 1', (tester) async {
      ukuran(tester);
      await tester.pumpWidget(const MaterialApp(
        home: OnboardingScreen(initialStep: OnboardingStep.wifi),
      ));
      await tester.pump();

      await tester.tap(find.text('Kembali'));
      await tester.pumpAndSettle();

      expect(find.text('Sebelum mulai'), findsOneWidget);
      expect(find.text('Jaringan tersedia'), findsNothing);
    });
  });
}
