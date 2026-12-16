import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/device.dart';
import 'package:mobile_app/screens/devices/ganti_nama_perangkat_screen.dart';
import 'package:mobile_app/screens/devices/hapus_perangkat_screen.dart';
import 'package:mobile_app/screens/devices/manajemen_perangkat_screen.dart';
import 'package:mobile_app/services/device_service.dart';
import 'package:mobile_app/theme/app_theme.dart';

class _FakeDevices extends DeviceService {
  _FakeDevices({this.fail = false, this.rows = const []});

  final bool fail;
  final List<Device> rows;
  final renamed = <String>[];
  final removed = <int>[];

  @override
  Future<List<Device>> list() async => rows;

  @override
  Future<void> rename(int id, String name) async {
    if (fail) throw Exception('offline');
    renamed.add(name);
  }

  @override
  Future<void> remove(int id) async {
    if (fail) throw Exception('offline');
    removed.add(id);
  }
}

const _perangkat = Device(
  id: 7,
  name: 'SmartHydro Utama',
  status: 'online',
);

void main() {
  // Kanvas desain setinggi 921 px; layar uji bawaan 800x600 membuat tombol di
  // y817 berada di luar viewport.
  void ukuranDesain(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('Ganti Nama Perangkat', () {
    testWidgets('menyimpan nama baru lewat layar penuh', (tester) async {
      ukuranDesain(tester);
      final fake = _FakeDevices();
      String? hasil;

      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.data,
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              hasil = await Navigator.of(context).push<String>(
                MaterialPageRoute<String>(
                  builder: (_) => GantiNamaPerangkatScreen(
                    device: _perangkat,
                    deviceService: fake,
                  ),
                ),
              );
            },
            child: const Text('buka'),
          ),
        ),
      ));
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();

      expect(find.text('Ganti Nama Perangkat'), findsOneWidget);
      expect(find.text('Beri nama yang mudah dikenali'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Kebun Belakang');
      // Layar kini digulir (bukan kanvas absolut): gulir tombol ke dalam
      // viewport seperti pengguna sebelum menekan.
      await tester.ensureVisible(find.text('Simpan Nama'));
      await tester.tap(find.text('Simpan Nama'));
      await tester.pumpAndSettle();

      expect(fake.renamed, ['Kebun Belakang']);
      expect(hasil, 'Kebun Belakang');
    });

    testWidgets('menolak nama kosong tanpa memanggil server', (tester) async {
      ukuranDesain(tester);
      final fake = _FakeDevices();
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.data,
        home: GantiNamaPerangkatScreen(
          device: _perangkat,
          deviceService: fake,
        ),
      ));

      await tester.enterText(find.byType(TextField), '   ');
      await tester.ensureVisible(find.text('Simpan Nama'));
      await tester.tap(find.text('Simpan Nama'));
      await tester.pumpAndSettle();

      expect(find.text('Nama perangkat tidak boleh kosong.'), findsOneWidget);
      expect(fake.renamed, isEmpty);
    });

    testWidgets('menampilkan pesan gagal saat server tidak terjangkau',
        (tester) async {
      ukuranDesain(tester);
      final fake = _FakeDevices(fail: true);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.data,
        home: GantiNamaPerangkatScreen(
          device: _perangkat,
          deviceService: fake,
        ),
      ));

      await tester.enterText(find.byType(TextField), 'Nama Baru');
      await tester.ensureVisible(find.text('Simpan Nama'));
      await tester.tap(find.text('Simpan Nama'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Gagal menyimpan nama'), findsOneWidget);
    });
  });

  group('Hapus Perangkat', () {
    testWidgets('batal mempertahankan perangkat', (tester) async {
      ukuranDesain(tester);
      final fake = _FakeDevices();
      bool? hasil;
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.data,
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              hasil = await Navigator.of(context).push<bool>(
                MaterialPageRoute<bool>(
                  builder: (_) => HapusPerangkatScreen(
                    device: _perangkat,
                    deviceService: fake,
                  ),
                ),
              );
            },
            child: const Text('buka'),
          ),
        ),
      ));
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();

      expect(find.text('Apa yang akan terjadi?'), findsOneWidget);
      await tester.ensureVisible(find.text('Batal, pertahankan perangkat'));
      await tester.tap(find.text('Batal, pertahankan perangkat'));
      await tester.pumpAndSettle();

      expect(fake.removed, isEmpty);
      expect(hasil, isNull);
    });

    testWidgets('konfirmasi menghapus dan mengembalikan true', (tester) async {
      ukuranDesain(tester);
      final fake = _FakeDevices();
      bool? hasil;
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.data,
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              hasil = await Navigator.of(context).push<bool>(
                MaterialPageRoute<bool>(
                  builder: (_) => HapusPerangkatScreen(
                    device: _perangkat,
                    deviceService: fake,
                  ),
                ),
              );
            },
            child: const Text('buka'),
          ),
        ),
      ));
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Ya, Hapus Perangkat'));
      await tester.tap(find.text('Ya, Hapus Perangkat'));
      await tester.pumpAndSettle();

      expect(fake.removed, [7]);
      expect(hasil, isTrue);
    });

    testWidgets('gagal menghapus menampilkan pesan dan layar tetap terbuka',
        (tester) async {
      ukuranDesain(tester);
      final fake = _FakeDevices(fail: true);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.data,
        home: HapusPerangkatScreen(
          device: _perangkat,
          deviceService: fake,
        ),
      ));

      await tester.ensureVisible(find.text('Ya, Hapus Perangkat'));
      await tester.tap(find.text('Ya, Hapus Perangkat'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Gagal menghapus perangkat'), findsOneWidget);
      expect(find.text('Hapus Perangkat'), findsOneWidget);
    });
  });

  group('Manajemen Perangkat setelah hapus', () {
    testWidgets('menampilkan "Perangkat berhasil dihapus"', (tester) async {
      ukuranDesain(tester);

      final fake = _FakeDevices(rows: const [_perangkat]);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.data,
        home: ManajemenPerangkatScreen(deviceService: fake),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('SmartHydro Utama'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
          find.text('Hapus perangkat'), 200,
          scrollable: find.byType(Scrollable).last);
      await tester.tap(find.text('Hapus perangkat'));
      await tester.pumpAndSettle();

      expect(find.text('Ya, Hapus Perangkat'), findsOneWidget);
      await tester.ensureVisible(find.text('Ya, Hapus Perangkat'));
      await tester.tap(find.text('Ya, Hapus Perangkat'));
      await tester.pumpAndSettle();

      expect(fake.removed, [7]);
      expect(find.text('Perangkat berhasil dihapus'), findsOneWidget);
    });
  });
}
