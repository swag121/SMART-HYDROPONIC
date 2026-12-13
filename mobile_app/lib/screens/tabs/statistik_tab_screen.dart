import 'package:flutter/material.dart';

import '../../models/harvest.dart';
import '../../services/api_client.dart';
import '../../services/plant_service.dart';
import '../../services/harvest_pdf.dart';
import '../../utils/format_tanggal.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// Tab Statistik memakai kerangka `laporan panen.png` (412x921).
///
/// Semua angka berasal dari `GET /harvests` milik pengguna. Berat yang belum
/// ditimbang tetap kosong (tidak diisi contoh); total kg hanya dijumlah dari
/// catatan yang benar-benar punya berat.
class StatistikTabScreen extends StatefulWidget {
  const StatistikTabScreen({super.key, this.plantService, this.onOpenBeranda});

  final PlantService? plantService;
  final VoidCallback? onOpenBeranda;

  @override
  State<StatistikTabScreen> createState() => _StatistikTabScreenState();
}

class _StatistikTabScreenState extends State<StatistikTabScreen> {
  late final PlantService _plants = widget.plantService ?? PlantService();

  static const _periods = ['7 Hari', '30 Hari', '3 Bulan', 'Kustom'];
  static const _days = [7, 30, 90];

  int _period = 0;
  DateTime _to = DateTime.now();
  DateTime _from = DateTime.now().subtract(const Duration(days: 6));
  List<Harvest> _rows = const [];
  bool _loading = true;
  bool _mengekspor = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_period < _days.length) {
      _to = DateTime.now();
      _from = _to.subtract(Duration(days: _days[_period] - 1));
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await _plants.history(from: _from, to: _to);
      if (!mounted) return;
      setState(() {
        _rows = rows;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _rows = const [];
        _loading = false;
        _error = e.statusCode == 401
            ? 'Sesi berakhir. Masuk ulang untuk memuat laporan panen.'
            : 'Tidak dapat memuat laporan panen. ${e.message}';
      });
    }
  }

  Future<void> _pilihKustom() async {
    final hasil = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _from, end: _to),
      helpText: 'Rentang laporan panen',
    );
    if (hasil == null || !mounted) return;
    setState(() {
      _period = 3;
      _from = hasil.start;
      _to = hasil.end;
    });
    _load();
  }

  Future<void> _ekspor() async {
    if (_rows.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Belum ada catatan panen pada periode ini.')));
      return;
    }
    setState(() => _mengekspor = true);
    try {
      await shareHarvestPdf(rows: _rows, from: _from, to: _to);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('PDF gagal dibuat atau dibagikan. $e')));
      }
    } finally {
      if (mounted) setState(() => _mengekspor = false);
    }
  }

  double? get _totalKg {
    final values = _rows.map((r) => r.weightKg).whereType<double>().toList();
    if (values.isEmpty) return null;
    return values.reduce((a, b) => a + b);
  }

  int get _plantCount => _rows.map((r) => r.plantId).toSet().length;

  int? get _avgDuration {
    final values = _rows.map((r) => r.durationDays).whereType<int>().toList();
    if (values.isEmpty) return null;
    return (values.reduce((a, b) => a + b) / values.length).round();
  }

  /// Satu batang per hari (maksimal 14 batang supaya terbaca).
  List<_Bucket> get _buckets {
    final days = _to.difference(_from).inDays + 1;
    if (days <= 0) return const [];
    final step = (days / 14).ceil().clamp(1, 365);
    final out = <_Bucket>[];
    for (var i = 0; i < days; i += step) {
      final start = DateTime(_from.year, _from.month, _from.day)
          .add(Duration(days: i));
      final end = start.add(Duration(days: step));
      final rows = _rows.where((r) {
        final t = DateTime(
            r.harvestedAt.year, r.harvestedAt.month, r.harvestedAt.day);
        return !t.isBefore(start) && t.isBefore(end);
      });
      final kg = rows
          .map((r) => r.weightKg)
          .whereType<double>()
          .fold<double>(0, (a, b) => a + b);
      out.add(_Bucket(start, kg));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final total = _totalKg;
    final buckets = _buckets;

    return ColoredBox(
      color: DColor.bg,
      child: DesignCanvas(
        height: 866,
        children: [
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
          const DText('Laporan Panen',
              x: 101, y: 69, size: 18, weight: FontWeight.w700),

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
                  if (i == 3) {
                    _pilihKustom();
                  } else {
                    setState(() => _period = i);
                    _load();
                  }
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
          DText(
            '- ${TanggalId.panjang(_from)} s.d. ${TanggalId.panjang(_to)}',
            x: 37,
            y: 196,
            width: 338,
            size: 9,
            color: DColor.body,
          ),

          const DText('RINGKASAN',
              x: 37, y: 253, size: 9.5, letterSpacing: 0.6,
              weight: FontWeight.w600, color: DColor.label),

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
            child: Icon(Icons.agriculture_outlined,
                size: 24, color: Colors.white),
          ),
          const DText('Total Panen',
              x: 106, y: 296, size: 11, color: Color(0xFFCDEBDC)),
          DText(
              _loading
                  ? '…'
                  : total == null
                      ? '--'
                      : '${_angka(total)} kg',
              x: 106,
              y: 312,
              size: 22,
              weight: FontWeight.w700,
              color: Colors.white),
          DText('${_rows.length} catatan panen',
              x: 220, y: 322, width: 150, align: TextAlign.right, size: 10,
              color: const Color(0xFFCDEBDC)),

          const DBox(x: 32, y: 373, width: 169, height: 84),
          const DText('Jumlah Tanaman',
              x: 47, y: 391, size: 10.5, color: DColor.body),
          DText(_loading ? '…' : '$_plantCount',
              x: 47, y: 414, size: 20, weight: FontWeight.w700),
          const DText('tanaman', x: 88, y: 428, size: 9, color: DColor.body),

          const DBox(x: 213, y: 373, width: 169, height: 84),
          const DText('Rata-rata Durasi',
              x: 228, y: 391, size: 10.5, color: DColor.body),
          DText(
              _loading
                  ? '…'
                  : _avgDuration == null
                      ? '--'
                      : '$_avgDuration',
              x: 228, y: 414, size: 20, weight: FontWeight.w700),
          const DText('hari', x: 278, y: 428, size: 9, color: DColor.body),

          const DBox(x: 32, y: 489, width: 350, height: 238),
          const DText('Grafik Hasil Panen',
              x: 49, y: 504, width: 240, size: 12, weight: FontWeight.w600),
          const DText('Berat panen per hari (kg)',
              x: 49, y: 526, width: 240, size: 9.5, color: DColor.body),
          const DText('Harian', x: 300, y: 508, width: 76,
              align: TextAlign.right, size: 9.5, color: DColor.greenLink),

          if (_error != null) ...[
            DText(_error!,
                x: 49, y: 590, width: 300, size: 11,
                maxLines: 3, lineHeight: 1.4, color: DColor.body),
            DButton(
              x: 130, y: 664, width: 140, height: 38, radius: 19,
              fontSize: 11, label: 'Coba Lagi', onPressed: _load,
            ),
          ] else if (!_loading && _rows.isEmpty)
            const DText(
              'Belum ada catatan panen pada periode ini.\nGrafik tampil setelah kamu menandai panen.',
              x: 49,
              y: 590,
              width: 300,
              size: 11,
              maxLines: 3,
              lineHeight: 1.4,
              color: DColor.body,
            )
          else if (!_loading) ...[
            Positioned(
              left: 49,
              top: 556,
              width: 316,
              height: 150,
              child: CustomPaint(painter: _HarvestBarPainter(buckets)),
            ),
            if (total == null)
              const DText('Berat belum ditimbang pada catatan ini.',
                  x: 49, y: 552, width: 300, size: 9, color: DColor.inkSoft),
          ],

          if (!_loading && _error == null)
            for (var i = 0; i < buckets.length && i < 14; i++)
              DText(
                  _label(buckets[i].date, buckets.length <= 7),
                  x: 49 + i * (316 / buckets.length),
                  y: 716,
                  width: 316 / buckets.length,
                  align: TextAlign.center,
                  size: 8,
                  color: DColor.body),

          const DText('Data diperbarui otomatis dari catatan panen.',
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
            label: _mengekspor ? 'Menyiapkan PDF…' : 'Ekspor PDF',
            filled: true,
            onPressed: _mengekspor || _loading ? null : _ekspor,
          ),
        ],
      ),
    );
  }

  static String _label(DateTime date, bool weekday) {
    if (weekday) {
      return const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min']
          [date.weekday - 1];
    }
    return '${date.day}/${date.month}';
  }

  static String _angka(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toStringAsFixed(2).replaceAll('.', ',');
  }
}

class _Bucket {
  const _Bucket(this.date, this.kg);

  final DateTime date;
  final double kg;
}

/// Batang berat panen nyata; bukan grafik contoh.
class _HarvestBarPainter extends CustomPainter {
  _HarvestBarPainter(this.buckets);

  final List<_Bucket> buckets;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = const Color(0xFFE6EBE4)
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final maxKg = buckets.fold<double>(0, (m, b) => b.kg > m ? b.kg : m);
    if (maxKg <= 0) return;

    final slot = size.width / buckets.length;
    final barW = slot * 0.55;
    final paint = Paint()..color = const Color(0xFF1E9E64);
    for (var i = 0; i < buckets.length; i++) {
      final h = buckets[i].kg / maxKg * size.height * 0.92;
      if (h <= 0) continue;
      final x = i * slot + (slot - barW) / 2;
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
  bool shouldRepaint(covariant _HarvestBarPainter oldDelegate) =>
      oldDelegate.buckets != buckets;
}
