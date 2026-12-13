import 'package:flutter/material.dart';

import '../../models/sensor_data.dart';
import '../../services/sensor_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// Tab Statistik memakai kerangka `laporan panen.png` (412x921) apa adanya:
/// filter periode, kartu ringkasan hijau, dua kartu angka, kartu grafik,
/// catatan, dan satu tombol lebar. Angka panen TIDAK dibuat karena tabel panen
/// belum ada di backend; isinya data sensor nyata (rata-rata pH/TDS, jumlah
/// pembacaan, grafik pH per pembacaan).
class StatistikTabScreen extends StatefulWidget {
  const StatistikTabScreen({super.key, this.sensorService, this.onOpenBeranda});

  final SensorService? sensorService;
  final VoidCallback? onOpenBeranda;

  @override
  State<StatistikTabScreen> createState() => _StatistikTabScreenState();
}

class _StatistikTabScreenState extends State<StatistikTabScreen> {
  late final SensorService _sensors = widget.sensorService ?? SensorService();

  static const _periods = ['7 Hari', '30 Hari', '3 Bulan', 'Kustom'];
  static const _limits = [50, 200, 500, 1000];

  int _period = 0;
  List<SensorData> _rows = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await _sensors.getHistory(limit: _limits[_period]);
      if (!mounted) return;
      setState(() {
        _rows = rows;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat data sensor.';
        _loading = false;
      });
    }
  }

  double? get _avgPh {
    final values = _rows.map((r) => r.ph).whereType<double>().toList();
    if (values.isEmpty) return null;
    return values.reduce((a, b) => a + b) / values.length;
  }

  double? get _avgTds {
    final values = _rows.map((r) => r.tds).whereType<double>().toList();
    if (values.isEmpty) return null;
    return values.reduce((a, b) => a + b) / values.length;
  }

  @override
  Widget build(BuildContext context) {
    final ph = _avgPh;
    final tds = _avgTds;

    // Kanvas 866 = tepi bawah tombol Ekspor PDF pada PNG (bbox y1..866), bukan
    // 921-84: `laporan panen.png` adalah halaman penuh tanpa bilah tab, jadi
    // memotong 84 px di sini memotong tombolnya.
    return ColoredBox(
      color: DColor.bg,
      child: DesignCanvas(
        height: 866,
        children: [
          // Tombol kembali bundar putih + judul (terukur y57..96)
          const DBox(x: 28, y: 57, width: 40, height: 40, radius: 20),
          const Positioned(
            left: 40,
            top: 69,
            child: Icon(Icons.arrow_back_ios_new, size: 16, color: DColor.ink),
          ),
          Positioned(
            left: 28,
            top: 57,
            width: 40,
            height: 40,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onOpenBeranda,
            ),
          ),
          const DText('Statistik Kebun',
              x: 84, y: 64, size: 18, weight: FontWeight.w700),

          // Filter periode di dalam kartu putih
          const DBox(x: 29, y: 118, width: 348, height: 44, radius: 22),
          for (var i = 0; i < _periods.length; i++)
            Positioned(
              left: 40 + i * 84,
              top: 128,
              width: 82,
              height: 24,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  setState(() => _period = i);
                  _load();
                },
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _period == i ? DColor.greenSoft : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      _periods[i],
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 10,
                        height: 1,
                        fontWeight:
                            _period == i ? FontWeight.w600 : FontWeight.w500,
                        color: _period == i ? DColor.greenText : DColor.body,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          const DText('RINGKASAN',
              x: 37, y: 253, size: 9.5, letterSpacing: 0.6,
              weight: FontWeight.w600, color: DColor.label),

          // Kartu ringkasan hijau
          const DBox(
            x: 32,
            y: 275,
            width: 350,
            height: 86,
            color: Color(0xFF1E9E64),
            radius: 18,
          ),
          const DBox(
            x: 48,
            y: 297,
            width: 42,
            height: 42,
            radius: 12,
            color: Color(0x33FFFFFF),
          ),
          const Positioned(
            left: 57,
            top: 306,
            child: Icon(Icons.science_outlined, size: 24, color: Colors.white),
          ),
          const DText('Rata-rata pH air',
              x: 106, y: 296, size: 11, color: Color(0xFFCDEBDC)),
          DText(_loading ? '…' : (ph == null ? '--' : ph.toStringAsFixed(2)),
              x: 106,
              y: 312,
              size: 22,
              weight: FontWeight.w700,
              color: Colors.white),
          DText('${_rows.length} pembacaan',
              x: 220, y: 322, width: 150, align: TextAlign.right, size: 10,
              color: const Color(0xFFCDEBDC)),

          // Dua kartu angka
          const DBox(x: 32, y: 373, width: 169, height: 84),
          const DText('Jumlah Pembacaan',
              x: 47, y: 391, size: 10.5, color: DColor.body),
          DText(_loading ? '…' : '${_rows.length}',
              x: 47, y: 414, size: 20, weight: FontWeight.w700),
          const DText('data', x: 88, y: 428, size: 9, color: DColor.body),

          const DBox(x: 213, y: 373, width: 169, height: 84),
          const DText('Rata-rata TDS',
              x: 228, y: 391, size: 10.5, color: DColor.body),
          DText(_loading ? '…' : (tds == null ? '--' : tds.round().toString()),
              x: 228, y: 414, size: 20, weight: FontWeight.w700),
          const DText('ppm', x: 278, y: 428, size: 9, color: DColor.body),

          // Kartu grafik
          const DBox(x: 32, y: 489, width: 350, height: 238),
          const DText('Grafik Sensor',
              x: 49, y: 504, width: 220, size: 12, weight: FontWeight.w600),
          const DText('pH air per pembacaan',
              x: 49, y: 526, width: 220, size: 9.5, color: DColor.body),
          const DText('Realtime', x: 300, y: 508, width: 76,
              align: TextAlign.right, size: 9.5, color: DColor.greenLink),

          if (!_loading && _error == null && _rows.isEmpty)
            const DText(
              'Belum ada data sensor.\nGrafik tampil setelah ESP32 mengirim pembacaan.',
              x: 49,
              y: 590,
              width: 300,
              size: 11,
              maxLines: 3,
              lineHeight: 1.4,
              color: DColor.body,
            )
          else if (!_loading)
            Positioned(
              left: 49,
              top: 556,
              width: 316,
              height: 150,
              child: CustomPaint(painter: _PhBarPainter(_rows)),
            ),

          if (!_loading)
            for (var i = 0; i < 7; i++)
              DText(['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'][i],
                  x: 60 + i * 45,
                  y: 716,
                  width: 34,
                  align: TextAlign.center,
                  size: 8.5,
                  color: DColor.body),

          const DText('Data diperbarui otomatis dari pembacaan sensor kebunmu.',
              x: 32,
              y: 754,
              width: 350,
              align: TextAlign.center,
              size: 9,
              color: DColor.inkSoft),

          DButton(
            x: 38,
            y: 814,
            width: 348,
            height: 52,
            label: 'Ekspor PDF',
            filled: true,
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Ekspor PDF belum ada di backend maupun aplikasi. '
                    'Fitur ini butuh endpoint laporan terlebih dahulu.'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Batang pH nyata dari /sensor-readings (bukan grafik contoh).
class _PhBarPainter extends CustomPainter {
  _PhBarPainter(this.rows);

  final List<SensorData> rows;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = const Color(0xFFE6EBE4)
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final values = rows.map((r) => r.ph).whereType<double>().toList();
    if (values.isEmpty) return;

    // Skala 0..14 (rentang pH) supaya sumbu tidak menyesatkan.
    final barW = size.width / (values.length * 1.8);
    final gap = barW * 0.8;
    final paint = Paint()..color = const Color(0xFF1E9E64);
    for (var i = 0; i < values.length; i++) {
      final h = (values[i] / 14).clamp(0.0, 1.0) * size.height;
      final x = i * (barW + gap);
      if (x + barW > size.width) break;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, size.height - h, barW, h),
          const Radius.circular(4),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PhBarPainter oldDelegate) =>
      oldDelegate.rows != rows;
}
