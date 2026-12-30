import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/sensor_data.dart';
import '../../models/sensor_threshold.dart';
import '../../services/sensor_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// `detail sensor.png` (412x921). Bilah tab y838 tidak digambar: layar ini
/// dibuka dari Detail Perangkat, bukan tab (pola sama dengan Notifikasi).
///
/// Terukur: chip sensor y86..120 (pH x22 w67 terpilih, Suhu x95 w80,
/// Kelembapan x184 w93, TDS x286 w59, Air x353 w38); kartu nilai hijau
/// x22..385 y142..276; kartu grafik x24..387 y293..608 (plot x61..366
/// y395..538); ringkasan x24..387 y647..723; riwayat x24..387 y761..818.
class SensorDetailScreen extends StatefulWidget {
  const SensorDetailScreen({
    super.key,
    this.sensorService,
    this.deviceId,
    this.deviceName,
  });

  final SensorService? sensorService;
  final int? deviceId;
  final String? deviceName;

  @override
  State<SensorDetailScreen> createState() => _SensorDetailScreenState();
}

typedef _Titik = ({DateTime waktu, double nilai});

class _Metrik {
  const _Metrik(this.label, this.unit, this.ambil);

  final String label;
  final String unit;

  /// Null = perangkat tidak punya kolom ini; layar menampilkan "--".
  final double? Function(SensorData row) ambil;
}

final _metrik = <_Metrik>[
  _Metrik('pH', '', (r) => r.ph),
  _Metrik('Suhu', '°C', (r) => r.waterTemp),
  _Metrik('Kelembapan', '%', (_) => null),
  _Metrik('TDS', 'ppm', (r) => r.tds),
  _Metrik('Air', 'cm', (_) => null),
];

const _chipWidth = <double>[67, 80, 93, 59, 38];
const _chipLeft = <double>[22, 95, 184, 286, 353];

class _SensorDetailScreenState extends State<SensorDetailScreen> {
  late final SensorService _service = widget.sensorService ?? SensorService();

  List<SensorData> _riwayat = const [];
  Map<String, SensorThreshold> _ambang = const {};
  int _metrikTerpilih = 0;
  int _rentang = 0; // 0 hari, 1 minggu, 2 bulan
  bool _memuat = true;
  String? _galat;

  _Metrik get _aktif => _metrik[_metrikTerpilih];

  // Rute bernama `/sensor-detail` membawa {id, name} dari Detail Perangkat.
  int? _deviceId;
  String? _deviceName;
  bool _argsLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsLoaded) return;
    _argsLoaded = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      _deviceId = args['id'] as int?;
      _deviceName = args['name'] as String?;
    }
    _deviceId ??= widget.deviceId;
    _deviceName ??= widget.deviceName;
    _muat();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _muat(hening: true));
  }

  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _muat({bool hening = false}) async {
    if (!hening) {
      setState(() {
        _memuat = true;
        _galat = null;
      });
    }

    try {
      final rows =
          await _service.getHistory(deviceId: _deviceId, limit: 200);
      final deviceId = _deviceId;
      final ambang = deviceId == null
          ? <String, SensorThreshold>{}
          : await _service.getThresholds(deviceId);
      if (!mounted) return;
      setState(() {
        _riwayat = rows;
        _ambang = ambang;
        _memuat = false;
        _galat = null;
      });
    } catch (e) {
      if (!mounted) return;
      if (hening) return;
      setState(() {
        _memuat = false;
        _galat = e.toString().replaceFirst('ApiException: ', '');
      });
    }
  }

  static String _angka(double v) =>
      v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  int get _hariRentang => const [1, 7, 30][_rentang];

  /// Hari = sejak 00:00 hari ini (label jam 00.00..24.00 seperti PNG),
  /// Minggu/Bulan = jendela bergerak.
  DateTime get _mulai {
    final sekarang = DateTime.now();
    if (_rentang == 0) return DateTime(sekarang.year, sekarang.month, sekarang.day);
    return sekarang.subtract(Duration(days: _hariRentang));
  }

  Duration get _panjangRentang =>
      _rentang == 0 ? const Duration(days: 1) : Duration(days: _hariRentang);

  /// Pembacaan pada rentang terpilih untuk metrik aktif, terlama dulu.
  List<_Titik> get _seri {
    final ambil = _aktif.ambil;
    final mulai = _mulai;
    final rows = _riwayat
        .where((r) => r.recordedAt != null && r.recordedAt!.isAfter(mulai))
        .toList()
      ..sort((a, b) => a.recordedAt!.compareTo(b.recordedAt!));

    return [
      for (final row in rows)
        if (ambil(row) != null) (waktu: row.recordedAt!, nilai: ambil(row)!),
    ];
  }

  SensorData? get _terbaru => _riwayat.isEmpty ? null : _riwayat.first;

  String get _ambangKey => switch (_metrikTerpilih) {
        1 => 'temp',
        3 => 'tds',
        _ => 'ph',
      };

  SensorThreshold? get _ambangAktif => _ambang[_ambangKey];

  double? get _nilaiTerbaru => _aktif.ambil(_terbaru ?? SensorData());

  String get _statusTeks {
    if (_memuat) return 'Memuat…';
    if (_galat != null) return 'Gagal memuat';
    final nilai = _nilaiTerbaru;
    if (nilai == null) return 'Belum ada data';
    final ambang = _ambangAktif;
    if (ambang == null || !ambang.isConfigured) return 'Ambang belum diatur';
    return ambang.contains(nilai)! ? 'Normal' : 'Di luar ambang';
  }

  String get _diperbaruiTeks {
    final waktu = _terbaru?.recordedAt;
    if (waktu == null) return 'Belum ada pembacaan';
    return 'Diperbarui ${DateFormat('HH:mm:ss').format(waktu.toLocal())}';
  }

  @override
  Widget build(BuildContext context) {
    final seri = _seri;
    final baris = seri.isEmpty ? 1 : math.min(seri.length, 3);
    final tinggi = math.max<double>(830, 761 + baris * 66 + 14);

    return Scaffold(
      backgroundColor: DColor.bg,
      body: ColoredBox(
        color: DColor.bg,
        child: DesignCanvas(
          height: tinggi,
          children: [
            _kepala(),
            const DText('PILIH SENSOR',
                x: 24, y: 66, size: 8.5, weight: FontWeight.w600,
                letterSpacing: 0.6, color: DColor.muted),
            for (var i = 0; i < _metrik.length; i++) _chip(i),
            _kartuNilai(),
            ..._kartuGrafik(seri),
            ..._ringkasan(seri),
            ..._riwayatKartu(seri),
            if (_galat != null)
              DText(_galat!, x: 24, y: 792, width: 364, size: 9.5,
                  maxLines: 2, color: DColor.danger),
          ],
        ),
      ),
    );
  }

  Widget _kepala() => Stack(children: [
        const DBox(x: 20, y: 13, width: 35, height: 36, radius: 12,
            color: Color(0xFFE7F1EB)),
        Positioned(
          left: 27,
          top: 20,
          width: 22,
          height: 22,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).maybePop(),
            child: const Icon(Icons.arrow_back_ios_new,
                size: 16, color: Color(0xFF167D5E)),
          ),
        ),
        const DText('Detail Sensor',
            x: 68, y: 19, size: 18, weight: FontWeight.w700, color: DColor.ink),
        const DText('Pantau kondisi kebunmu',
            x: 68, y: 39, size: 11, color: DColor.inkSoft),
        // PNG punya ikon di x355..390 y28..63; di sini diisi tombol
        // Pengaturan Sensor (satu-satunya jalan masuk layar itu dari desain).
        Positioned(
          left: 355,
          top: 28,
          width: 36,
          height: 36,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _bukaPengaturan,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xFFE7F1EB),
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              child: Center(
                child: Icon(Icons.tune, size: 18, color: Color(0xFF167D5E)),
              ),
            ),
          ),
        ),
      ]);

  void _bukaPengaturan() {
    if (_deviceId == null) return;
    Navigator.pushNamed(context, '/sensor-settings',
        arguments: {'id': _deviceId, 'name': _deviceName});
  }

  Widget _chip(int i) {
    final aktif = i == _metrikTerpilih;
    return Positioned(
      left: _chipLeft[i],
      top: 86,
      width: _chipWidth[i],
      height: 35,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _metrikTerpilih = i),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: aktif ? DColor.green : Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Center(
            child: Text(_metrik[i].label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 11,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  color: aktif ? Colors.white : DColor.greenMuted,
                )),
          ),
        ),
      ),
    );
  }

  Widget _kartuNilai() {
    final nilai = _nilaiTerbaru;

    return Stack(children: [
      const DBox(
        x: 22,
        y: 142,
        width: 364,
        height: 120,
        radius: 20,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(20)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1B8E69), Color(0xFF0F8360)],
            ),
          ),
        ),
      ),
      DText('NILAI ${_aktif.label.toUpperCase()} SAAT INI',
          x: 42, y: 145, size: 8.5, weight: FontWeight.w600,
          letterSpacing: 0.6, color: const Color(0xCCFFFFFF)),
      Positioned(
        left: 42,
        top: 178,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(nilai == null ? '--' : _angka(nilai),
                style: const TextStyle(
                  fontSize: 44,
                  height: 1.05,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                )),
            if (_aktif.unit.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text(_aktif.unit,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1,
                    fontWeight: FontWeight.w600,
                    color: Color(0xCCFFFFFF),
                  )),
            ],
          ],
        ),
      ),
      Positioned(
        left: 42,
        top: 238,
        height: 23,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFD7F4E5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Text(_statusTeks,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 9.5,
                    height: 1,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E6E52),
                  )),
            ),
          ),
        ),
      ),
      DText(_diperbaruiTeks,
          x: 180, y: 249, width: 188, size: 9.5,
          align: TextAlign.right, color: const Color(0xB3FFFFFF)),
    ]);
  }

  List<Widget> _kartuGrafik(List<_Titik> seri) {
    final ambang = _ambangAktif;
    final adaAmbang = ambang != null && ambang.isConfigured;

    var nilaiMin =
        seri.isEmpty ? 0.0 : seri.map((p) => p.nilai).reduce(math.min);
    var nilaiMax =
        seri.isEmpty ? 1.0 : seri.map((p) => p.nilai).reduce(math.max);
    if (adaAmbang) {
      nilaiMin = math.min(nilaiMin, ambang.min!);
      nilaiMax = math.max(nilaiMax, ambang.max!);
    }
    final pad = math.max((nilaiMax - nilaiMin) * 0.15, 0.2);
    final atas = nilaiMax + pad;
    final bawah = nilaiMin - pad;

    return [
      const DBox(x: 24, y: 293, width: 364, height: 316, radius: 18),
      DText('Grafik ${_aktif.label}',
          x: 43, y: 312, size: 13, weight: FontWeight.w600,
          color: DColor.cardTitle),
      const DBox(x: 194, y: 307, width: 174, height: 24, radius: 12,
          color: Color(0xFFEAF4ED)),
      for (var i = 0; i < 3; i++)
        Positioned(
          left: 194 + i * 58,
          top: 307,
          width: 58,
          height: 24,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _rentang = i),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _rentang == i ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(const ['Hari', 'Minggu', 'Bulan'][i],
                    style: TextStyle(
                      fontSize: 9.5,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      color: _rentang == i ? DColor.greenText : DColor.greenPale,
                    )),
              ),
            ),
          ),
        ),
      const DText('Perubahan nilai sensor dari waktu ke waktu',
          x: 43, y: 334, size: 9.5, color: DColor.inkSoft, width: 300),
      _legenda(43, 363, DColor.green, 'Nilai ${_aktif.label}'),
      if (adaAmbang) _legenda(133, 363, const Color(0xFFD9A64B), 'Batas normal'),
      DText(atas.toStringAsFixed(1),
          x: 24, y: 388, width: 32, size: 8.5, align: TextAlign.right,
          color: DColor.hintFaint),
      DText(((atas + bawah) / 2).toStringAsFixed(1),
          x: 24, y: 466, width: 32, size: 8.5, align: TextAlign.right,
          color: DColor.hintFaint),
      DText(bawah.toStringAsFixed(1),
          x: 24, y: 528, width: 32, size: 8.5, align: TextAlign.right,
          color: DColor.hintFaint),
      Positioned(
        left: 61,
        top: 395,
        width: 306,
        height: 140,
        child: CustomPaint(
          painter: _GrafikPainter(
            seri: seri,
            mulai: _mulai,
            selesai: _mulai.add(_panjangRentang),
            bawah: bawah,
            atas: atas,
            bandBawah: adaAmbang ? ambang.min : null,
            bandAtas: adaAmbang ? ambang.max : null,
          ),
        ),
      ),
      if (seri.isEmpty)
        DText(
            _memuat
                ? 'Memuat pembacaan…'
                : 'Belum ada pembacaan pada rentang ini.',
            x: 61, y: 452, width: 306, size: 9.5,
            align: TextAlign.center, color: DColor.hintFaint),
      for (var i = 0; i < 5; i++)
        DText(
          DateFormat('HH.mm').format(_mulai.add(
              Duration(minutes: (_panjangRentang.inMinutes * i / 4).round()))),
          x: 43 + i * 70,
          y: 538,
          width: 70,
          size: 8.5,
          align: i == 0
              ? TextAlign.left
              : (i == 4 ? TextAlign.right : TextAlign.center),
          color: DColor.hintFaint,
        ),
      if (adaAmbang)
        const DText('Rentang ideal', x: 300, y: 556, width: 76, size: 8,
            align: TextAlign.right, color: Color(0xFFC89A45)),
      const DText('Grafik memakai pembacaan nyata dari perangkat.',
          x: 43, y: 580, width: 320, size: 8.5, color: DColor.hintFaint),
    ];
  }

  Widget _legenda(double x, double y, Color color, String label) =>
      Stack(children: [
        DBox(x: x, y: y + 4, width: 9, height: 3, radius: 2, color: color),
        DText(label, x: x + 14, y: y, width: 100, size: 8.5,
            color: DColor.muted),
      ]);

  List<Widget> _ringkasan(List<_Titik> seri) {
    final sekarang = DateTime.now();
    final hariIni = seri
        .where((p) {
          final w = p.waktu.toLocal();
          return w.year == sekarang.year &&
              w.month == sekarang.month &&
              w.day == sekarang.day;
        })
        .map((p) => p.nilai)
        .toList();

    final isi = [
      hariIni.isEmpty
          ? '--'
          : _angka(hariIni.reduce((a, b) => a + b) / hariIni.length),
      hariIni.isEmpty ? '--' : _angka(hariIni.reduce(math.max)),
      hariIni.isEmpty ? '--' : _angka(hariIni.reduce(math.min)),
    ];
    const label = ['Rata-rata', 'Tertinggi', 'Terendah'];
    const kolomX = [24.0, 152.0, 278.0];

    return [
      const DText('Ringkasan Hari Ini',
          x: 24, y: 622, size: 12, weight: FontWeight.w600,
          color: DColor.cardTitle),
      const DBox(x: 24, y: 647, width: 364, height: 77, radius: 16),
      for (var i = 0; i < 3; i++) ...[
        DText(label[i],
            x: kolomX[i] + 14, y: 662, size: 9.5, color: DColor.muted),
        DText(isi[i],
            x: kolomX[i] + 14, y: 681, size: 13, weight: FontWeight.w700,
            color: DColor.inkDeep),
      ],
      const DBox(x: 133, y: 660, width: 1, height: 51, radius: 0,
          color: Color(0xFFEDF0EC)),
      const DBox(x: 259, y: 660, width: 1, height: 51, radius: 0,
          color: Color(0xFFEDF0EC)),
    ];
  }

  List<Widget> _riwayatKartu(List<_Titik> seri) {
    final terbaru = seri.reversed.take(3).toList();
    final widgets = <Widget>[
      const DText('Riwayat Pembacaan',
          x: 24, y: 737, size: 12, weight: FontWeight.w600,
          color: DColor.cardTitle),
      if (seri.length > 3)
        Positioned(
          left: 300,
          top: 735,
          width: 87,
          height: 20,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _lihatSemua(seri),
            child: const Align(
              alignment: Alignment.centerRight,
              child: Text('Lihat semua',
                  style: TextStyle(
                      fontSize: 9.5,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      color: DColor.greenText)),
            ),
          ),
        ),
    ];

    if (terbaru.isEmpty) {
      // DEmptyRow setinggi 112 tidak muat di kartu 58 px; dipakai dua baris
      // teks pada kotak yang sama.
      widgets.addAll(const [
        DBox(x: 24, y: 761, width: 364, height: 58, radius: 16),
        DText('Belum ada pembacaan',
            x: 42, y: 779, size: 10.5, color: DColor.muted),
        DText('Riwayat muncul setelah perangkat mengirim data sensor.',
            x: 42, y: 796, width: 320, size: 9, color: DColor.hintFaint),
      ]);
      return widgets;
    }

    for (var i = 0; i < terbaru.length; i++) {
      final titik = terbaru[i];
      final y = 761.0 + i * 66;
      widgets.addAll([
        DBox(x: 24, y: y, width: 364, height: 58, radius: 16),
        DText(DateFormat('HH:mm:ss').format(titik.waktu.toLocal()),
            x: 70, y: y + 16, size: 9.5, weight: FontWeight.w600,
            color: DColor.cardTitle),
        DText('Pembacaan sensor ${_aktif.label}',
            x: 160, y: y + 22, width: 150, size: 9, color: DColor.hintFaint),
        DText(_angka(titik.nilai),
            x: 320, y: y + 18, width: 56, size: 13,
            align: TextAlign.right, weight: FontWeight.w700,
            color: DColor.inkDeep),
      ]);
    }

    return widgets;
  }

  void _lihatSemua(List<_Titik> seri) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: DColor.bg,
      builder: (_) => ListView.builder(
        itemCount: seri.length,
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemBuilder: (_, i) {
          final titik = seri[seri.length - 1 - i];
          return ListTile(
            dense: true,
            title: Text(_angka(titik.nilai),
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700,
                    color: DColor.inkDeep)),
            subtitle: Text(
                DateFormat('d MMM yyyy · HH:mm:ss')
                    .format(titik.waktu.toLocal()),
                style: const TextStyle(fontSize: 11, color: DColor.muted)),
          );
        },
      ),
    );
  }
}

/// Grid + pita rentang ideal + garis data pada skala [bawah]..[atas].
class _GrafikPainter extends CustomPainter {
  _GrafikPainter({
    required this.seri,
    required this.mulai,
    required this.selesai,
    required this.bawah,
    required this.atas,
    this.bandBawah,
    this.bandAtas,
  });

  final List<_Titik> seri;
  final DateTime mulai;
  final DateTime selesai;
  final double bawah;
  final double atas;
  final double? bandBawah;
  final double? bandAtas;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = const Color(0xFFEDF3ED)
      ..strokeWidth = 1;

    for (var i = 0; i < 3; i++) {
      final y = size.height * i / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    for (var i = 0; i < 4; i++) {
      final x = size.width * i / 3;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }

    double keY(double nilai) =>
        (size.height * (1 - (nilai - bawah) / (atas - bawah)))
            .clamp(0.0, size.height);

    if (bandBawah != null && bandAtas != null) {
      canvas.drawRect(
        Rect.fromLTRB(0, keY(bandAtas!), size.width, keY(bandBawah!)),
        Paint()..color = const Color(0x22D9A64B),
      );
    }

    if (seri.length < 2) return;

    final total = selesai.difference(mulai).inSeconds.toDouble();
    final path = Path();
    for (var i = 0; i < seri.length; i++) {
      final fx = total <= 0
          ? 0.0
          : (seri[i].waktu.difference(mulai).inSeconds / total)
              .clamp(0.0, 1.0);
      final point = Offset(fx * size.width, keY(seri[i].nilai));
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF15956D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_GrafikPainter old) =>
      old.seri != seri ||
      old.bawah != bawah ||
      old.atas != atas ||
      old.bandBawah != bandBawah ||
      old.bandAtas != bandAtas;
}
