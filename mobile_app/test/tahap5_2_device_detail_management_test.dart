// Regresi Sub-Tahap 5.2 — Detail Perangkat (24) & Manajemen Perangkat (27/28).
//
// Yang dijaga:
// - kedua layar tidak lagi memakai DesignCanvas (kanvas absolut 412 px);
// - status perangkat jujur: nilai yang belum dilaporkan tetap "Belum
//   dilaporkan", chip Online tidak pernah bertabrakan dengan "Belum pernah
//   terhubung";
// - navigasi Manajemen -> Detail -> (Ganti nama | Hapus) dan tombol kembali;
// - empty state dan state gagal memuat;
// - 5 lebar x 3 skala teks tanpa overflow;
// - tombol utama tidak masuk area navigation bar (24 dp).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_app/models/device.dart';
import 'package:mobile_app/screens/devices/detail_perangkat_screen.dart';
import 'package:mobile_app/screens/devices/ganti_nama_perangkat_screen.dart';
import 'package:mobile_app/screens/devices/hapus_perangkat_screen.dart';
import 'package:mobile_app/screens/devices/manajemen_perangkat_screen.dart';
import 'package:mobile_app/services/device_service.dart';
import 'package:mobile_app/theme/app_theme.dart';
import 'package:mobile_app/widgets/design_canvas.dart';

class _FakeDevices extends DeviceService {
  _FakeDevices({this.rows = const [], this.fail = false});

  final List<Device> rows;
  final bool fail;

  @override
  Future<List<Device>> list() async {
    if (fail) throw Exception('offline');
    return rows;
  }
}

final _online = Device(
  id: 7,
  name: 'SmartHydro Kebun',
  type: 'kebun',
  status: 'online',
  lastSeen: DateTime.now(),
);

final _offline = Device(
  id: 8,
  name: 'SmartHydro Bibit',
  type: 'bibit',
  status: 'offline',
  lastSeen: null,
);

Widget _app(
  Widget home, {
  Size size = const Size(412, 915),
  double skala = 1.0,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: size,
      textScaler: TextScaler.linear(skala),
      viewPadding: const EdgeInsets.only(top: 24),
    ),
    child: MaterialApp(theme: AppTheme.data, home: home),
  );
}

void _layar(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('kedua layar tidak memakai kanvas absolut', (tester) async {
    _layar(tester, const Size(412, 915));
    for (final layar in <Widget>[
      DetailPerangkatScreen(device: _online, deviceService: _FakeDevices()),
      ManajemenPerangkatScreen(deviceService: _FakeDevices(rows: [_online])),
    ]) {
      await tester.pumpWidget(_app(layar));
      await tester.pump();
      expect(find.byType(DesignCanvas), findsNothing);
    }
  });

  group('Detail Perangkat (24)', () {
    testWidgets('identitas, 4 baris info jujur, 3 baris pengaturan',
        (tester) async {
      _layar(tester, const Size(412, 915));
      await tester.pumpWidget(_app(
        DetailPerangkatScreen(device: _online, deviceService: _FakeDevices()),
      ));
      await tester.pump();

      expect(find.text('Detail Perangkat'), findsOneWidget);
      expect(find.text('SmartHydro Kebun'), findsOneWidget);
      expect(find.text('ID. #7'), findsOneWidget);
      expect(find.text('Online'), findsOneWidget);
      expect(find.textContaining('Terhubung •'), findsOneWidget);
      expect(find.text('Pengaturan Perangkat'), findsOneWidget);
      expect(find.text('Ganti nama'), findsOneWidget);
      expect(find.text('Ganti Wi-Fi'), findsOneWidget);
      expect(find.text('Update firmware'), findsOneWidget);
      // SSID/sinyal/baterai/firmware tidak dilaporkan backend -> jujur.
      expect(find.text('Belum dilaporkan'), findsNWidgets(4));
      expect(find.text('Hapus perangkat'), findsOneWidget);
    });

    testWidgets('tombol kembali menutup layar', (tester) async {
      _layar(tester, const Size(412, 915));
      await tester.pumpWidget(_app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => DetailPerangkatScreen(
                device: _online,
                deviceService: _FakeDevices(),
              ),
            )),
            child: const Text('buka'),
          ),
        ),
      ));
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
      expect(find.text('Detail Perangkat'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pumpAndSettle();
      expect(find.text('Detail Perangkat'), findsNothing);
      expect(find.text('buka'), findsOneWidget);
    });

    testWidgets('tautan "Hapus perangkat" membuka layar hapus', (tester) async {
      _layar(tester, const Size(412, 915));
      await tester.pumpWidget(_app(
        DetailPerangkatScreen(device: _online, deviceService: _FakeDevices()),
      ));
      await tester.pump();

      await tester.ensureVisible(find.text('Hapus perangkat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus perangkat'));
      await tester.pumpAndSettle();
      expect(find.byType(HapusPerangkatScreen), findsOneWidget);
    });
  });

  group('Manajemen Perangkat (27/28)', () {
    testWidgets('kepala, statistik, kartu perangkat, catatan, tombol',
        (tester) async {
      _layar(tester, const Size(412, 915));
      await tester.pumpWidget(_app(
        ManajemenPerangkatScreen(
            deviceService: _FakeDevices(rows: [_online, _offline])),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Manajemen Perangkat'), findsOneWidget);
      // Nama kebun (tabel gardens) belum ada: jangan karang nama.
      expect(find.text('Nama kebun belum tersedia'), findsOneWidget);
      expect(find.text('Perangkat kebunmu'), findsOneWidget);
      expect(find.text('2 perangkat  •  1 online  •  1 offline'), findsOneWidget);
      expect(find.text('Perangkat Saya'), findsOneWidget);
      expect(find.text('SmartHydro Kebun'), findsOneWidget);
      expect(find.text('SmartHydro Bibit'), findsOneWidget);
      expect(find.text('Terhubung ke server'), findsOneWidget);
      expect(find.text('Tidak terhubung'), findsOneWidget);
      // Chip Online tidak boleh disertai "Belum pernah terhubung".
      expect(find.text('Terhubung sekarang'), findsOneWidget);
      expect(find.text('Belum pernah terhubung'), findsOneWidget);
      expect(
        find.textContaining('Perangkat offline menampilkan data terakhir'),
        findsOneWidget,
      );
      expect(find.text('+ Tambah Perangkat'), findsOneWidget);
      expect(find.text('Hubungkan SmartHydro baru ke kebunmu'), findsOneWidget);
    });

    testWidgets('kartu membuka detail perangkat yang benar', (tester) async {
      _layar(tester, const Size(412, 915));
      await tester.pumpWidget(_app(
        ManajemenPerangkatScreen(
            deviceService: _FakeDevices(rows: [_online, _offline])),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('SmartHydro Bibit'));
      await tester.pumpAndSettle();
      expect(find.byType(DetailPerangkatScreen), findsOneWidget);
      expect(find.text('ID. #8'), findsOneWidget);
      expect(find.text('Offline'), findsOneWidget);

      // Kembali -> Manajemen.
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pumpAndSettle();
      expect(find.text('Perangkat Saya'), findsOneWidget);
    });

    testWidgets('state setelah hapus: subjudul berganti pemberitahuan',
        (tester) async {
      _layar(tester, const Size(412, 915));
      await tester.pumpWidget(_app(
        ManajemenPerangkatScreen(
          deviceService: _FakeDevices(rows: [_offline]),
          initialNotice: 'Perangkat berhasil dihapus',
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Perangkat berhasil dihapus'), findsOneWidget);
      expect(find.text('Perangkat kebunmu'), findsNothing);
      expect(find.text('1 perangkat  •  0 online  •  1 offline'), findsOneWidget);
    });

    testWidgets('empty state jujur tanpa kartu palsu', (tester) async {
      _layar(tester, const Size(412, 915));
      await tester.pumpWidget(_app(
        ManajemenPerangkatScreen(deviceService: _FakeDevices(rows: const [])),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Belum ada perangkat'), findsOneWidget);
      expect(find.text('0 perangkat  •  0 online  •  0 offline'), findsOneWidget);
      expect(find.text('SmartHydro Kebun'), findsNothing);
    });

    testWidgets('server gagal: pesan galat, bukan daftar kosong palsu',
        (tester) async {
      _layar(tester, const Size(412, 915));
      await tester.pumpWidget(_app(
        ManajemenPerangkatScreen(deviceService: _FakeDevices(fail: true)),
      ));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Tidak dapat memuat perangkat'),
        findsOneWidget,
      );
      expect(find.text('Belum ada perangkat'), findsNothing);
    });
  });

  testWidgets('5 lebar x 3 skala teks: tanpa overflow di ketiga layar',
      (tester) async {
    const widths = <double>[320, 360, 393, 412, 600];
    const scales = <double>[1.0, 1.3, 1.5];
    for (final w in widths) {
      for (final s in scales) {
        _layar(tester, Size(w, 915));
        for (final layar in <Widget>[
          DetailPerangkatScreen(device: _online, deviceService: _FakeDevices()),
          DetailPerangkatScreen(device: _offline, deviceService: _FakeDevices()),
          ManajemenPerangkatScreen(
              deviceService: _FakeDevices(rows: [_online, _offline])),
          ManajemenPerangkatScreen(
              deviceService: _FakeDevices(rows: [_offline]),
              initialNotice: 'x'),
          ManajemenPerangkatScreen(deviceService: _FakeDevices(rows: const [])),
        ]) {
          await tester.pumpWidget(_app(layar, size: Size(w, 915), skala: s));
          await tester.pumpAndSettle();
        }
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('tombol utama Manajemen tidak masuk navigation bar 24 dp',
      (tester) async {
    _layar(tester, const Size(412, 915));
    await tester.pumpWidget(_app(
      ManajemenPerangkatScreen(deviceService: _FakeDevices(rows: [_online])),
    ));
    await tester.pumpAndSettle();

    final tombol = tester.getRect(find.text('+ Tambah Perangkat'));
    expect(tombol.bottom, lessThanOrEqualTo(915 - 24));
    expect(tombol.top, greaterThan(700));
  });

  testWidgets('Detail: Ganti nama terbuka dari baris pengaturan',
      (tester) async {
    _layar(tester, const Size(412, 915));
    await tester.pumpWidget(_app(
      DetailPerangkatScreen(device: _online, deviceService: _FakeDevices()),
    ));
    await tester.pump();

    await tester.tap(find.text('Ganti nama'));
    await tester.pumpAndSettle();
    expect(find.byType(GantiNamaPerangkatScreen), findsOneWidget);
  });
}
