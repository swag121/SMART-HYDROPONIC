import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/harvest.dart';
import 'package:mobile_app/models/plant.dart';
import 'package:mobile_app/screens/tabs/statistik_tab_screen.dart';
import 'package:mobile_app/services/plant_service.dart';
import 'package:mobile_app/services/harvest_pdf.dart';

class _PanenFake extends PlantService {
  _PanenFake(this.rows);

  final List<Harvest> rows;

  @override
  Future<List<Harvest>> history({
    required DateTime from,
    required DateTime to,
  }) async =>
      rows;
}

void main() {
  Future<void> pump(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(412, 921);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: screen)));
    await tester.pump(const Duration(milliseconds: 200));
  }

  group('model tanaman & panen', () {
    test('stage huruf kecil dari server ditampilkan berkapital', () {
      final plant = Plant.fromJson({
        'id': 3,
        'name': 'Selada',
        'variety': 'Keriting',
        'stage': 'vegetatif',
        'planted_at': '2026-12-01',
        'slot_count': 24,
        'rack_position': 'Rak A',
        'harvest_days': 35,
        'progress_percent': 37,
        'harvested_at': null,
      });

      expect(plant.id, 3);
      expect(plant.stage, 'Vegetatif');
      expect(plant.isHarvested, isFalse);
    });

    test('berat panen kosong tetap null, bukan nol', () {
      final harvest = Harvest.fromJson({
        'id': 9,
        'plant_id': 3,
        'plant_name': 'Selada',
        'weight_kg': null,
        'harvested_at': '2026-12-13T09:00:00+07:00',
        'duration_days': 35,
      });

      expect(harvest.weightKg, isNull);
      expect(harvest.durationDays, 35);
      expect(harvest.plantName, 'Selada');
    });
  });

  group('Ekspor PDF', () {
    test('membuat PDF dari catatan nyata tanpa angka contoh', () async {
      final bytes = await buildHarvestPdf(
        from: DateTime(2026, 12, 8),
        to: DateTime(2026, 12, 14),
        rows: [
          Harvest(
            id: 1,
            plantId: 10,
            plantName: 'Selada',
            weightKg: 1.5,
            harvestedAt: DateTime(2026, 12, 13),
            durationDays: 30,
          ),
          Harvest(
            id: 2,
            plantId: 11,
            plantName: 'Pakcoy',
            weightKg: null,
            harvestedAt: DateTime(2026, 12, 14),
            durationDays: 20,
          ),
        ],
      );

      expect(bytes.length, greaterThan(1000));
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });
  });

  group('Laporan Panen', () {
    testWidgets('menghitung total, jumlah tanaman, dan durasi dari catatan nyata',
        (tester) async {
      final rows = [
        Harvest(
          id: 1,
          plantId: 10,
          plantName: 'Selada',
          weightKg: 1.25,
          harvestedAt: DateTime(2026, 12, 12),
          durationDays: 30,
        ),
        Harvest(
          id: 2,
          plantId: 11,
          plantName: 'Pakcoy',
          weightKg: 3.5,
          harvestedAt: DateTime(2026, 12, 13),
          durationDays: 40,
        ),
      ];
      await pump(tester, StatistikTabScreen(plantService: _PanenFake(rows)));

      expect(find.text('Laporan Panen'), findsOneWidget);
      expect(find.text('4,75 kg'), findsOneWidget);
      expect(find.text('2 catatan panen'), findsOneWidget);
      expect(find.text('2'), findsOneWidget); // jumlah tanaman
      expect(find.text('35'), findsOneWidget); // rata-rata durasi
      expect(tester.takeException(), isNull);
    });

    testWidgets('tanpa catatan menampilkan keadaan kosong, bukan angka contoh',
        (tester) async {
      await pump(tester, StatistikTabScreen(plantService: _PanenFake(const [])));

      expect(find.text('--'), findsNWidgets(2)); // total berat & durasi
      expect(find.text('Belum ada catatan panen pada periode ini.\n'
          'Grafik tampil setelah kamu menandai panen.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('berat yang belum ditimbang tidak dijumlah menjadi 0 kg',
        (tester) async {
      final rows = [
        Harvest(
          id: 3,
          plantId: 10,
          plantName: 'Selada',
          weightKg: null,
          harvestedAt: DateTime(2026, 12, 12),
          durationDays: 30,
        ),
      ];
      await pump(tester, StatistikTabScreen(plantService: _PanenFake(rows)));

      expect(find.text('--'), findsOneWidget);
      expect(find.text('Berat belum ditimbang pada catatan ini.'),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
