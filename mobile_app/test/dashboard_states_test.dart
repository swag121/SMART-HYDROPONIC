import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/device.dart';
import 'package:mobile_app/models/sensor_data.dart';
import 'package:mobile_app/screens/dashboard/dashboard_screen.dart';
import 'package:mobile_app/services/api_client.dart';
import 'package:mobile_app/services/device_service.dart';
import 'package:mobile_app/services/sensor_service.dart';

/// Layanan palsu dengan perilaku yang bisa diubah antar pemanggilan.
class _DeviceSvc extends DeviceService {
  _DeviceSvc(this.handler);

  Future<List<Device>> Function() handler;

  @override
  Future<List<Device>> list() => handler();
}

class _SensorSvc extends SensorService {
  _SensorSvc(this.handler);

  Future<SensorData?> Function() handler;

  @override
  Future<SensorData?> getLatestReading({int? deviceId}) => handler();
}

Device _offlineDevice() => Device(
      id: 1,
      name: 'Kebun Mary',
      status: 'offline',
      lastSeen: DateTime(2026, 12, 14, 9, 15),
    );

Widget _app({required DeviceService devices, required SensorService sensor}) =>
    MaterialApp(
      home: Scaffold(
        body: DashboardScreen(deviceService: devices, sensorService: sensor),
      ),
    );

void main() {
  testWidgets('perangkat online: beranda terisi tanpa pita offline',
      (tester) async {
    await tester.pumpWidget(_app(
      devices: _DeviceSvc(() async =>
          const [Device(id: 1, name: 'Kebun Mary', status: 'online')]),
      sensor: _SensorSvc(() async => SensorData(ph: 6.4, waterTemp: 24.5)),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Kondisi air'), findsOneWidget);
    expect(find.text('Perangkat offline'), findsNothing);
    expect(find.text('Tidak ada koneksi internet'), findsNothing);
  });

  testWidgets('perangkat offline: status & last_seen dari backend dipakai',
      (tester) async {
    await tester.pumpWidget(_app(
      devices: _DeviceSvc(() async => [_offlineDevice()]),
      sensor: _SensorSvc(() async => null),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Perangkat offline'), findsOneWidget);
    expect(find.textContaining('Terputus sejak 09:15'), findsOneWidget);
    expect(find.text('Periksa Koneksi'), findsOneWidget);
    expect(find.text('Kontrol Perangkat'), findsOneWidget);
    expect(find.text('Kontrol aktif kembali saat perangkat online.'),
        findsOneWidget);
    // Tanpa pembacaan tersimpan: pH, suhu, dan level air tetap "--",
    // bukan angka desain.
    expect(find.text('--'), findsNWidgets(3));
    expect(find.text('Terakhir --'), findsOneWidget);
    expect(find.text('24,50'), findsNothing);
    expect(find.text('78%'), findsNothing);
  });

  testWidgets('API tidak dapat dihubungi: layar tanpa internet, bukan offline',
      (tester) async {
    await tester.pumpWidget(_app(
      devices: _DeviceSvc(() async => throw ApiException('gagal')),
      sensor: _SensorSvc(() async => null),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada koneksi internet'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
    expect(find.text('Menunggu koneksi...'), findsOneWidget);
    expect(find.text('Coba langkah berikut'), findsOneWidget);
    // Server tidak terjangkau bukan alasan mengklaim perangkat offline.
    expect(find.text('Perangkat offline'), findsNothing);
    expect(find.text('--'), findsNothing);
  });

  testWidgets('HTTP error: kode nyata, bukan SYNC-504', (tester) async {
    await tester.pumpWidget(_app(
      devices: _DeviceSvc(
          () async => throw ApiException('Server menolak', 503)),
      sensor: _SensorSvc(() async => null),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Gagal menyinkronkan data'), findsOneWidget);
    expect(find.text('Kode: HTTP-503'), findsOneWidget);
    expect(find.textContaining('SYNC'), findsNothing);
    // Belum ada data sesi: klaim "data tersimpan" tidak boleh muncul.
    expect(find.text('Menampilkan data tersimpan'), findsNothing);
    expect(find.text('Hubungi Bantuan'), findsOneWidget);
  });

  testWidgets('Hubungi Bantuan membuka layar bantuan, bukan rute hilang',
      (tester) async {
    // Kanvas 412x921: tombol ini ada di bawah lipatan layar uji bawaan 800x600.
    tester.view.physicalSize = const Size(412, 921);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: DashboardScreen(
          deviceService: _DeviceSvc(
              () async => throw ApiException('Server menolak', 503)),
          sensorService: _SensorSvc(() async => null),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hubungi Bantuan'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Bagaimana cara menambah perangkat?'), findsOneWidget);
  });

  testWidgets('tombol Coba Lagi benar-benar memuat ulang', (tester) async {
    var panggilan = 0;
    final devices = _DeviceSvc(() async {
      panggilan++;
      if (panggilan == 1) throw ApiException('gagal');
      return const [Device(id: 1, name: 'Kebun Mary', status: 'online')];
    });
    await tester.pumpWidget(_app(
      devices: devices,
      sensor: _SensorSvc(() async => SensorData(ph: 6.1)),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada koneksi internet'), findsOneWidget);

    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(panggilan, 2);
    expect(find.text('Kondisi air'), findsOneWidget);
    expect(find.text('Tidak ada koneksi internet'), findsNothing);
  });

  testWidgets('data kosong: empty state, bukan status offline palsu',
      (tester) async {
    await tester.pumpWidget(_app(
      devices: _DeviceSvc(() async => const []),
      sensor: _SensorSvc(() async => null),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada perangkat'), findsOneWidget);
    expect(find.text('Perangkat offline'), findsNothing);
    expect(find.text('Tidak ada koneksi internet'), findsNothing);
  });

  testWidgets('data lama sesi ditampilkan dengan label & waktu sinkron nyata',
      (tester) async {
    var gagal = false;
    final devices = _DeviceSvc(() async {
      if (gagal) throw ApiException('Server menolak', 500);
      return const [Device(id: 1, name: 'Kebun Mary', status: 'online')];
    });
    await tester.pumpWidget(_app(
      devices: devices,
      sensor: _SensorSvc(() async =>
          SensorData(ph: 6.4, waterTemp: 27.3, tds: 780.5)),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Kondisi air'), findsOneWidget);

    gagal = true;
    // show() menunggu frame; jangan di-await sebelum pump.
    tester
        .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
        .show();
    await tester.pumpAndSettle();

    expect(find.text('Gagal menyinkronkan data'), findsOneWidget);
    expect(find.text('Kode: HTTP-500'), findsOneWidget);
    expect(find.text('Menampilkan data tersimpan'), findsOneWidget);
    expect(find.textContaining('Terakhir sinkron hari ini,'), findsOneWidget);
    // Sesuai PNG: layar gagal-sinkron tidak menampilkan angka sensor lama,
    // hanya catatan bahwa data tersimpan.
    expect(find.textContaining('6.4'), findsNothing);
    expect(find.textContaining('27.3'), findsNothing);
  });

  testWidgets('beranda terisi memakai sapaan, tagline, dan status perangkat dari PNG',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: DashboardScreen(
          userName: 'Mary',
          deviceService: _DeviceSvc(() async =>
              const [Device(id: 1, name: 'Kebun Mary', status: 'online')]),
          sensorService:
              _SensorSvc(() async => SensorData(ph: 6.1, waterTemp: 24.5)),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    // PNG kebun marry.png: "Selamat pagi, Mary" / tagline / kartu perangkat.
    expect(find.textContaining(', Mary'), findsOneWidget);
    expect(find.text('Kebun kecil tumbuh bersama.'), findsOneWidget);
    expect(find.text('SmartHydro'), findsOneWidget);
    expect(find.text('Terhubung Kebun Mary'), findsOneWidget);
    expect(find.text('Siap menerima pengaturan'), findsOneWidget);
  });

  test('sapaan beranda mengikuti jam dan memakai nama bila ada', () {
    expect(sapaanBeranda(DateTime(2026, 12, 15, 8), 'Mary'),
        'Selamat pagi, Mary');
    expect(sapaanBeranda(DateTime(2026, 12, 15, 13), 'Mary'),
        'Selamat siang, Mary');
    expect(sapaanBeranda(DateTime(2026, 12, 15, 17), 'Mary'),
        'Selamat sore, Mary');
    expect(sapaanBeranda(DateTime(2026, 12, 15, 21), 'Mary'),
        'Selamat malam, Mary');
    // Tanpa nama: tidak ada nama karangan.
    expect(sapaanBeranda(DateTime(2026, 12, 15, 8), null), 'Selamat pagi');
  });

  testWidgets('loading menampilkan teks "Memuat data kebun," seperti PNG',
      (tester) async {
    await tester.pumpWidget(_app(
      devices: _DeviceSvc(() => Completer<List<Device>>().future),
      sensor: _SensorSvc(() async => null),
    ));
    await tester.pump();

    expect(find.text('Memuat data kebun,'), findsOneWidget);
    expect(find.text('Kondisi air'), findsNothing);
  });

  testWidgets('tiga keadaan beranda tidak overflow di empat ukuran layar',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;

    for (final lebar in [320.0, 360.0, 412.0, 600.0]) {
      tester.view.physicalSize = Size(lebar, lebar * 2);

      for (final kasus in [
        _app(
          devices: _DeviceSvc(() async => [_offlineDevice()]),
          sensor: _SensorSvc(() async => null),
        ),
        _app(
          devices: _DeviceSvc(() async => throw ApiException('gagal')),
          sensor: _SensorSvc(() async => null),
        ),
        _app(
          devices: _DeviceSvc(() async =>
              const [Device(id: 1, name: 'Kebun Mary', status: 'online')]),
          sensor: _SensorSvc(() async => SensorData(ph: 6.4, waterTemp: 24.5)),
        ),
      ]) {
        await tester.pumpWidget(kasus);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull,
            reason: 'overflow/galat di lebar $lebar');
      }
    }
  });
}
