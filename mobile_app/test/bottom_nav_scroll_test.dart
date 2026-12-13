import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/device.dart';
import 'package:mobile_app/models/harvest.dart';
import 'package:mobile_app/models/schedule.dart';
import 'package:mobile_app/screens/tabs/jadwal_tab_screen.dart';
import 'package:mobile_app/screens/tabs/kontrol_tab_screen.dart';
import 'package:mobile_app/screens/tabs/statistik_tab_screen.dart';
import 'package:mobile_app/services/device_service.dart';
import 'package:mobile_app/services/plant_service.dart';
import 'package:mobile_app/services/schedule_service.dart';
import 'package:mobile_app/widgets/design_kit.dart';

/// Regresi bug "konten tertutup bottom navigation": kanvas desain yang lebih
/// pendek daripada isinya membuat elemen terakhir terpotong tepat di tepi bilah
/// tab. Tes ini meniru Scaffold MainScreen (body + bilah 84 px) lalu menggulir
/// sampai habis untuk memeriksa tepi bawah elemen terakhir.
const double _screenW = 412;
const double _screenH = 914;
const double _navH = 84;

class _PanenKosong extends PlantService {
  @override
  Future<List<Harvest>> history({
    required DateTime from,
    required DateTime to,
  }) async =>
      const [];
}

class _PerangkatFake extends DeviceService {
  _PerangkatFake(this.items);
  final List<Device> items;

  @override
  Future<List<Device>> list() async => items;
}

class _JadwalFake extends ScheduleService {
  _JadwalFake(this.count);
  final int count;

  @override
  Future<List<Schedule>> list() async => [
        for (var i = 1; i <= count; i++)
          Schedule(
            id: i,
            deviceId: 1,
            name: 'Jadwal $i',
            cronExpression: '0 6 * * *',
            durationMinutes: 10,
            isActive: true,
          ),
      ];
}

void main() {
  Future<void> pumpTab(WidgetTester tester, Widget tab) async {
    tester.view.physicalSize = const Size(_screenW, _screenH);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: tab,
          bottomNavigationBar:
              const SizedBox(height: _navH, width: double.infinity),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<Rect> scrollToEndAndMeasure(WidgetTester tester, Finder target) async {
    await tester.drag(
        find.byType(SingleChildScrollView).first, const Offset(0, -4000));
    await tester.pumpAndSettle();
    return tester.getRect(target);
  }

  testWidgets('Statistik: tombol Ekspor PDF utuh di atas bilah tab',
      (tester) async {
    await pumpTab(tester, StatistikTabScreen(plantService: _PanenKosong()));

    final rect = await scrollToEndAndMeasure(tester, find.byType(DButton));

    expect(tester.takeException(), isNull);
    // 830 = 914 - 84: tepi atas bilah tab. Tombol tidak boleh melewatinya.
    expect(rect.bottom, lessThanOrEqualTo(_screenH - _navH + 0.5),
        reason: 'tombol Ekspor PDF terpotong bilah navigasi');
    expect(rect.top, greaterThan(0));
  });

  testWidgets('Jadwal: kartu terakhir utuh walau daftar lebih panjang dari PNG',
      (tester) async {
    await pumpTab(
      tester,
      JadwalTabScreen(
        scheduleService: _JadwalFake(6),
        deviceService: _PerangkatFake(const []),
      ),
    );

    final rect = await scrollToEndAndMeasure(tester, find.text('Jadwal 6'));

    expect(tester.takeException(), isNull);
    expect(rect.bottom, lessThanOrEqualTo(_screenH - _navH + 0.5),
        reason: 'kartu jadwal terakhir terpotong bilah navigasi');
  });

  testWidgets('Kontrol: catatan aktuator tetap terbaca di atas bilah tab',
      (tester) async {
    await pumpTab(
      tester,
      KontrolTabScreen(
        deviceService: _PerangkatFake(const [
          Device(id: 1, name: 'SmartHydro', status: 'online'),
        ]),
      ),
    );

    final rect = await scrollToEndAndMeasure(
        tester,
        find.text(
            'Sakelar = perintah terakhir dari aplikasi, bukan konfirmasi relay.'));

    expect(tester.takeException(), isNull);
    expect(rect.bottom, lessThanOrEqualTo(_screenH - _navH + 0.5));
  });
}
