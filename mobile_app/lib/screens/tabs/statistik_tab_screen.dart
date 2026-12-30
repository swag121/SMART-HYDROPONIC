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
  const StatistikTabScreen({super.key, this.plantService});

  final PlantService? plantService;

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

  /// Indeks batang dengan berat tertinggi (disorot seperti desain).
  int _maxBucketIndex(List<_Bucket> buckets) {
    var idx = -1;
    var best = 0.0;
    for (var i = 0; i < buckets.length; i++) {
      if (buckets[i].kg > best) {
        best = buckets[i].kg;
        idx = i;
      }
    }
    return idx;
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
          const DText('Laporan Panen',
              x: 33, y: 69, size: 18, weight: FontWeight.w700),

          const DBox(x: 29, y: 118, width: 348, height: 44, radius: 22),
          for (var i = 0; i < _periods.length; i++)
            Positioned(
              left: 34 + i * 84,
              top: 122,
              width: 80,
              height: 36,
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
                    color: _period == i
                        ? const Color(0xFF1E9E64)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Center(
                    child: Text(
                      _periods[i],
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1,
                        fontWeight:
                            _period == i ? FontWeight.w700 : FontWeight.w500,
                        color: _period == i ? Colors.white : DColor.body,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // Kotak tanggal hijau muda (x32..381 y185..225).
          const DBox(
            x: 32, y: 185, width: 349, height: 40, radius: 14,
            color: Color(0xFFDCEFE3),
          ),
          const Positioned(
            left: 45, top: 197,
            child: Icon(Icons.calendar_today_outlined,
                size: 15, color: Color(0xFF2F7B53)),
          ),
          DText(
            '${TanggalId.panjang(_from)} - ${TanggalId.panjang(_to)}',
            x: 32,
            y: 201,
            width: 349,
            size: 11,
            weight: FontWeight.w700,
            align: TextAlign.center,
            color: const Color(0xFF166B3F),
          ),
          const Positioned(
            left: 345, top: 199,
            child: Icon(Icons.keyboard_arrow_down,
                size: 15, color: Color(0xFF2F7B53)),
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
            x: 49,
            y: 291,
            width: 42,
            height: 44,
            radius: 12,
            color: Color(0xFF4BB183),
          ),
          const Positioned(
            left: 58,
            top: 300,
            child: Icon(Icons.spa_outlined, size: 24, color: Colors.white),
          ),
          const DText('Total Panen',
              x: 107, y: 298, size: 11.5, color: Color(0xFFCDEBDC)),
          DText(
              _loading
                  ? '…'
                  : total == null
                      ? '--'
                      : '${_angka(total)} kg',
              x: 107,
              y: 313,
              size: 22,
              weight: FontWeight.w700,
              letterSpacing: (total == null && !_loading) ? -1.8 : null,
              color: Colors.white),
          Positioned(
            left: 230,
            top: 295,
            width: 138,
            height: 26,
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF59B88D),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  '${_rows.length} catatan panen',
                  maxLines: 1,
                  style: const TextStyle(
                      fontSize: 9.5,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      color: Colors.white),
                ),
              ),
            ),
          ),

          // Kartu Jumlah Tanaman (x32..201 y373..457).
          const DBox(x: 32, y: 373, width: 169, height: 84),
          const DBox(
            x: 46,
            y: 387,
            width: 36,
            height: 36,
            radius: 11,
            color: Color(0xFFDCEFE3),
          ),
          const Positioned(
            left: 54,
            top: 395,
            child:
                Icon(Icons.spa_outlined, size: 20, color: Color(0xFF1E9E64)),
          ),
          const DText('Jumlah Tanaman',
              x: 93, y: 394, width: 104, size: 12, color: Color(0xFF6B7280)),
          Positioned(
            left: 47,
            top: 424,
            child: _NilaiSatuan(
              nilai: _loading ? '…' : '$_plantCount',
              satuan: _loading ? '' : 'tanaman',
            ),
          ),

          // Kartu Rata-rata Durasi (x213..382 y373..457).
          const DBox(x: 213, y: 373, width: 169, height: 84),
          const DBox(
            x: 226,
            y: 387,
            width: 36,
            height: 36,
            radius: 11,
            color: Color(0xFFFFF3DF),
          ),
          const Positioned(
            left: 234,
            top: 395,
            child: Icon(Icons.schedule, size: 20, color: Color(0xFFE39A1B)),
          ),
          const DText('Rata-rata Durasi',
              x: 273, y: 394, width: 104, size: 12, color: Color(0xFF6B7280)),
          Positioned(
            left: 228,
            top: 424,
            child: _NilaiSatuan(
              nilai: _loading
                  ? '…'
                  : (_avgDuration == null ? '--' : '$_avgDuration'),
              satuan: _loading ? '' : 'hari',
            ),
          ),

          const DBox(x: 32, y: 489, width: 350, height: 238),
          const DText('Grafik Hasil Panen',
              x: 49, y: 504, width: 240, size: 13, weight: FontWeight.w700,
              color: Color(0xFF14532D)),
          const DText('Berat panen per hari (kg)',
              x: 49, y: 526, width: 240, size: 10.5, color: Color(0xFF7E8490)),
          const DBox(
            x: 308, y: 503, width: 58, height: 26, radius: 13,
            color: Color(0xFFF3F1EA),
          ),
          const DText('Harian', x: 310, y: 511, width: 44,
              align: TextAlign.center, size: 10,
              weight: FontWeight.w700, color: Color(0xFF166B3F)),
          const Positioned(
            left: 353, top: 512,
            child: Icon(Icons.arrow_drop_down, size: 12,
                color: Color(0xFF166B3F)),
          ),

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
              y: 606,
              width: 316,
              align: TextAlign.center,
              size: 11,
              maxLines: 3,
              lineHeight: 1.5,
              color: DColor.body,
            )
          else if (!_loading) ...[
            Positioned(
              left: 42,
              top: 560,
              width: 16,
              height: 122,
              child: _YAxisLabels(_maxBucketKg(buckets)),
            ),
            Positioned(
              left: 62,
              top: 560,
              width: 304,
              height: 122,
              child: CustomPaint(
                painter: _HarvestBarPainter(
                  buckets,
                  highlight: _maxBucketIndex(buckets),
                  maxKg: _YAxisLabels._niceMax(_maxBucketKg(buckets)),
                ),
              ),
            ),
            if (maxBucketIndex != null) _valueBubble(buckets, maxBucketIndex!),
            if (total == null)
              const DText('Berat belum ditimbang pada catatan ini.',
                  x: 49, y: 552, width: 300, size: 9, color: DColor.inkSoft),
          ],

          if (!_loading && _error == null && buckets.isNotEmpty)
            for (var i = 0; i < buckets.length && i < 14; i++)
              DText(
                  _label(buckets[i].date, buckets.length <= 7),
                  x: 66 + i * (296 / buckets.length),
                  y: 694,
                  width: 296 / buckets.length,
                  align: TextAlign.center,
                  size: 9,
                  weight: i == maxBucketIndex
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: i == maxBucketIndex
                      ? const Color(0xFF14532D)
                      : const Color(0xFF7E8490)),

          const DText('Data diperbarui otomatis dari catatan panen.',
              x: 32,
              y: 754,
              width: 350,
              align: TextAlign.center,
              size: 9,
              color: DColor.inkSoft),

          DButton(
            x: 32,
            y: 814,
            width: 349,
            height: 52,
            radius: 26,
            fontSize: 15,
            color: const Color(0xFF1E9E64),
            icon: Icons.download_outlined,
            label: _mengekspor ? 'Menyiapkan PDF…' : 'Ekspor PDF',
            filled: true,
            onPressed: _mengekspor || _loading ? null : _ekspor,
          ),
        ],
      ),
    );
  }

  int? get maxBucketIndex {
    final list = _buckets;
    final i = _maxBucketIndex(list);
    return i < 0 ? null : i;
  }

  double _maxBucketKg(List<_Bucket> buckets) =>
      buckets.fold<double>(0, (m, b) => b.kg > m ? b.kg : m);

  /// Bubble nilai di atas batang tertinggi (desain: y545..568 di atas batang).
  Widget _valueBubble(List<_Bucket> buckets, int index) {
    final slot = 296 / buckets.length;
    final center = 66 + index * slot + slot / 2;
    const w = 64.0;
    return Positioned(
      left: center - w / 2,
      top: 544,
      width: w,
      height: 24,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF14532D),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            '${_angka(buckets[index].kg)} kg',
            maxLines: 1,
            style: const TextStyle(
                fontSize: 10,
                height: 1,
                fontWeight: FontWeight.w700,
                color: Colors.white),
          ),
        ),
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
    var teks = value.toStringAsFixed(2).replaceAll('.', ',');
    while (teks.endsWith('0')) {
      teks = teks.substring(0, teks.length - 1);
    }
    return teks;
  }
}

class _Bucket {
  const _Bucket(this.date, this.kg);

  final DateTime date;
  final double kg;
}

/// Angka besar + satuan kecil dalam satu baris (baseline sama). Ukuran angka
/// 16 px dan strip "--" dirapatkan agar tidak terlihat kebesaran di kartu.
class _NilaiSatuan extends StatelessWidget {
  const _NilaiSatuan({required this.nilai, required this.satuan});

  final String nilai;
  final String satuan;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            nilai,
            maxLines: 1,
            style: TextStyle(
              fontSize: 16,
              height: 1,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF14532D),
              letterSpacing: nilai == '--' ? -1.5 : null,
            ),
          ),
          if (satuan.isNotEmpty) ...[
            const SizedBox(width: 4),
            Text(
              satuan,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 10.5,
                height: 1,
                color: DColor.body,
              ),
            ),
          ],
        ],
      );
}

/// Label sumbu Y: nilai maksimum di atas sampai 0 di bawah, 4 garis.
class _YAxisLabels extends StatelessWidget {
  const _YAxisLabels(this.maxKg);

  final double maxKg;

  @override
  Widget build(BuildContext context) {
    // Nilai atas dibulatkan ke angka rapi (mis. 1,2 -> 1,5; 5,7 -> 6).
    final top = _niceMax(maxKg);
    final values = [top, top * 2 / 3, top / 3, 0.0];
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final v in values)
          Padding(
            padding: const EdgeInsets.only(right: 2),
            child: Text(
              v == v.roundToDouble()
                  ? v.toStringAsFixed(0)
                  : v.toStringAsFixed(1).replaceAll('.', ','),
              maxLines: 1,
              style: const TextStyle(
                  fontSize: 8,
                  height: 1,
                  color: Color(0xFF9095A0)),
            ),
          ),
      ],
    );
  }

  static double _niceMax(double v) {
    if (v <= 0) return 0;
    if (v <= 1) return 1;
    if (v <= 2) return 2;
    if (v <= 3) return 3;
    if (v <= 4) return 4;
    if (v <= 6) return 6;
    if (v <= 8) return 8;
    if (v <= 10) return 10;
    return (v / 2).ceil() * 2.0;
  }
}

/// Batang berat panen nyata; bukan grafik contoh.
class _HarvestBarPainter extends CustomPainter {
  _HarvestBarPainter(this.buckets, {this.highlight = -1, this.maxKg});

  final List<_Bucket> buckets;
  final int highlight;

  /// Batas atas sumbu Y (nilai rapi); null = puncak data.
  final double? maxKg;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = const Color(0xFFF0F2F0)
      ..strokeWidth = 1;
    // 4 garis = 3 interval, sama dengan label sumbu (top, 2/3, 1/3, 0).
    for (var i = 0; i <= 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final dataMax = buckets.fold<double>(0, (m, b) => b.kg > m ? b.kg : m);
    if (dataMax <= 0) return;
    final scale = (maxKg != null && maxKg! > 0) ? maxKg! : dataMax;

    final slot = size.width / buckets.length;
    final barW = (slot * 0.62).clamp(10.0, 30.0);
    final normal = Paint()..color = const Color(0xFFC9E6D4);
    final accent = Paint()..color = const Color(0xFF1E9E64);
    for (var i = 0; i < buckets.length; i++) {
      final h = buckets[i].kg / scale * size.height;
      if (h <= 0) continue;
      final x = i * slot + (slot - barW) / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, size.height - h, barW, h),
          Radius.circular(barW / 4),
        ),
        i == highlight ? accent : normal,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HarvestBarPainter oldDelegate) =>
      oldDelegate.buckets != buckets ||
      oldDelegate.highlight != highlight ||
      oldDelegate.maxKg != maxKg;
}
