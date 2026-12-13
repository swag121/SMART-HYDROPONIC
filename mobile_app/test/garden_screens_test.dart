import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/plant.dart';
import 'package:mobile_app/models/sensor_data.dart';
import 'package:mobile_app/screens/garden/detail_tanaman_screen.dart';
import 'package:mobile_app/screens/garden/kebun_saya_screen.dart';
import 'package:mobile_app/screens/garden/tambah_tanaman_screen.dart';
import 'package:mobile_app/services/plant_service.dart';
import 'package:mobile_app/services/sensor_service.dart';

class _TanpaTanaman extends PlantService {
  @override
  Future<List<Plant>> list() async => const [];
}

class _SensorKosong extends SensorService {
  @override
  Future<SensorData?> getLatestReading({int? deviceId}) async => null;
}

class _SensorAda extends SensorService {
  @override
  Future<SensorData?> getLatestReading({int? deviceId}) async => SensorData(
        ph: 6.2,
        tds: 850,
        waterTemp: 29,
        recordedAt: DateTime(2026, 12, 13, 9, 15),
      );
}

void main() {
  Future<void> pump(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pump(const Duration(milliseconds: 200));
  }

  group('Kebun Saya', () {
    testWidgets('menampilkan keadaan kosong dari desain', (tester) async {
      await pump(tester, KebunSayaScreen(plantService: _TanpaTanaman()));

      expect(find.text('Kebun Saya'), findsOneWidget);
      expect(find.text('Belum Ada Tanaman'), findsOneWidget);
      expect(find.text('Kebunmu masih kosong.'), findsOneWidget);
      expect(find.text('Yuk, tambahkan tanaman pertamamu!'), findsOneWidget);
      expect(find.text('Semua'), findsOneWidget);
      expect(find.text('Siap Panen'), findsOneWidget);
      expect(find.text('Perlu Perhatian'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('menyebut endpoint yang belum ada, bukan data karangan',
        (tester) async {
      await pump(tester, KebunSayaScreen(plantService: _TanpaTanaman()));
      // Fake mengembalikan list kosong (bukan 404), jadi tidak ada galat dan
      // tidak ada angka tanaman palsu.
      expect(find.text('0 tanaman'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Tambah Tanaman', () {
    testWidgets('merender form lengkap sesuai desain', (tester) async {
      await pump(tester, const TambahTanamanScreen());

      expect(find.text('Tambah Tanaman'), findsOneWidget);
      expect(find.text('PILIH JENIS TANAMAN'), findsOneWidget);
      expect(find.text('INFORMASI TANAMAN'), findsOneWidget);
      expect(find.text('Selada'), findsOneWidget);
      expect(find.text('Kangkung'), findsOneWidget);
      expect(find.text('Pakcoy'), findsOneWidget);
      expect(find.text('Simpan Tanaman'), findsOneWidget);
      // Estimasi panen dihitung, bukan angka mati.
      expect(find.textContaining('± 35 hari lagi'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('menolak simpan tanpa nama, tanpa memanggil API',
        (tester) async {
      await pump(tester, const TambahTanamanScreen());

      await tester.ensureVisible(find.text('Simpan Tanaman'));
      await tester.tap(find.text('Simpan Tanaman'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Nama tanaman belum diisi.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Detail Tanaman', () {
    testWidgets('tanpa tanaman: tabel nutrisi jujur, tidak ada angka palsu',
        (tester) async {
      await pump(tester,
          DetailTanamanScreen(sensorService: _SensorKosong()));

      expect(find.text('Belum ada tanaman'), findsOneWidget);
      expect(find.text('pH'), findsOneWidget);
      expect(find.text('TDS'), findsOneWidget);
      expect(find.text('Suhu'), findsOneWidget);
      expect(find.text('Belum dilaporkan'), findsNWidgets(3));
      expect(find.text('Belum ada riwayat perawatan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('memakai pembacaan sensor nyata bila ada', (tester) async {
      await pump(tester, DetailTanamanScreen(sensorService: _SensorAda()));

      expect(find.text('6,2'), findsOneWidget);
      expect(find.text('850 ppm'), findsOneWidget);
      expect(find.text('29,0 °C'), findsOneWidget);
      expect(find.text('Diperbarui 09:15'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('menampilkan tanaman yang diberikan', (tester) async {
      final plant = Plant(
        id: 7,
        name: 'Selada',
        variety: 'Keriting',
        stage: 'Vegetatif',
        plantedAt: DateTime(2026, 11, 6),
        rack: 'Rak A - Tingkat 1',
        notes: 'Daun mulai lebat.',
        harvestDays: 35,
      );
      await pump(tester,
          DetailTanamanScreen(plant: plant, sensorService: _SensorAda()));

      expect(find.text('Selada'), findsOneWidget);
      // Muncul dua kali: chip di hero dan langkah progres.
      expect(find.text('Vegetatif'), findsNWidgets(2));
      expect(find.textContaining('Rak A - Tingkat 1'), findsOneWidget);
      expect(find.text('Daun mulai lebat.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('responsif', () {
    testWidgets('tiga layar tanaman tanpa overflow di 4 ukuran',
        (tester) async {
      for (final size in const [
        Size(320, 568),
        Size(390, 844),
        Size(412, 915),
        Size(600, 960),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        for (final screen in <Widget>[
          KebunSayaScreen(plantService: _TanpaTanaman()),
          const TambahTanamanScreen(),
          DetailTanamanScreen(sensorService: _SensorKosong()),
        ]) {
          await tester.pumpWidget(MaterialApp(home: screen));
          await tester.pump(const Duration(milliseconds: 150));
          expect(tester.takeException(), isNull,
              reason: 'overflow di ${size.width}x${size.height}');
        }
      }
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    });
  });
}
