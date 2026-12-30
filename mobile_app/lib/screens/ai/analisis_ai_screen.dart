import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../models/ai_analysis.dart';
import '../../models/device.dart';
import '../../models/sensor_data.dart';
import '../../services/ai_analysis_service.dart';
import '../../services/api_client.dart';
import '../../services/device_service.dart';
import '../../services/sensor_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// Analisis AI · Kebun Mary.png (412x2258). Bagian "AI" hanya menampilkan
/// status jujur dari server; kondisi dan tren sensor memakai data perangkat.
class AnalisisAiScreen extends StatefulWidget {
  const AnalisisAiScreen({
    super.key,
    this.deviceService,
    this.sensorService,
    this.aiService,
  });

  final DeviceService? deviceService;
  final SensorService? sensorService;
  final AiAnalysisService? aiService;

  @override
  State<AnalisisAiScreen> createState() => _AnalisisAiScreenState();
}

class _AnalisisAiScreenState extends State<AnalisisAiScreen> {
  late final DeviceService _devices = widget.deviceService ?? DeviceService();
  late final SensorService _sensors = widget.sensorService ?? SensorService();
  late final AiAnalysisService _ai = widget.aiService ?? AiAnalysisService();

  List<Device> _daftar = const [];
  Device? _device;
  SensorData? _latest;
  List<SensorData> _history7 = const [];
  AiAnalysis? _status;
  bool _loading = true;
  bool _aiLoading = false;
  bool _offline = false;
  String? _error;
  String? _aiError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({int? pilih}) async {
    setState(() {
      _loading = true;
      _error = null;
      _offline = false;
    });
    try {
      final rows = await _devices.list();
      if (!mounted) return;
      if (rows.isEmpty) {
        setState(() {
          _daftar = rows;
          _device = null;
          _latest = null;
          _history7 = const [];
          _loading = false;
        });
        return;
      }
      final device = rows.firstWhere(
        (d) => d.id == (pilih ?? _device?.id),
        orElse: () => rows.first,
      );
      final latest = await _sensors.getLatestReading(deviceId: device.id);
      List<SensorData> history = const [];
      try {
        history = await _sensors.getHistory(deviceId: device.id, limit: 200);
      } on ApiException {
        history = const [];
      }
      if (!mounted) return;
      setState(() {
        _daftar = rows;
        _device = device;
        _latest = latest;
        _history7 = _lastSevenDays(history);
        _loading = false;
      });
      _loadAi(device.id);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _offline = e.statusCode == null;
        _error = e.message;
      });
    }
  }

  Future<void> _loadAi(int deviceId) async {
    setState(() {
      _aiLoading = true;
      _aiError = null;
    });
    try {
      final status = await _ai.get(deviceId: deviceId);
      if (!mounted) return;
      setState(() {
        _status = status;
        _aiLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = null;
        _aiError = 'Status layanan AI tidak dapat dimuat.';
        _aiLoading = false;
      });
    }
  }

  List<SensorData> _lastSevenDays(List<SensorData> rows) {
    final batas = DateTime.now().subtract(const Duration(days: 7));
    return rows
        .where((r) => r.recordedAt == null || !r.recordedAt!.isBefore(batas))
        .toList()
        .reversed
        .toList();
  }

  Future<void> _pilihPerangkat() async {
    if (_daftar.isEmpty) return;
    final id = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: DColor.bg,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Pilih perangkat',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: DColor.ink)),
              ),
            ),
            for (final d in _daftar)
              ListTile(
                title: Text(d.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13)),
                subtitle: Text(d.isOnline ? 'Online' : 'Offline',
                    style: const TextStyle(fontSize: 10)),
                trailing: d.id == _device?.id
                    ? const Icon(Icons.check, size: 18, color: DColor.green)
                    : null,
                onTap: () => Navigator.pop(context, d.id),
              ),
          ],
        ),
      ),
    );
    if (id != null && mounted) _load(pilih: id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DColor.bg,
      body: DesignCanvas(
        height: 2180,
        children: [
          DBack(
            x: 28.5,
            y: 60.5,
            bgColor: Colors.white,
            bgRadius: 11,
            bgSize: 38,
          ),
          const DText('Analisis AI',
              x: 74, y: 57, width: 260, size: 24, weight: FontWeight.w700,
              color: Color(0xFF2F7651)),
          const DText('Insight cerdas untuk kebunmu',
              x: 75, y: 87, width: 260, size: 13, color: DColor.body),
          if (_loading) ..._loadingState()
          else if (_error != null) ..._errorState()
          else if (_device == null) ..._emptyState()
          else ..._content(),
        ],
      ),
    );
  }

  List<Widget> _loadingState() => [
        const DesignAt(
          x: 20,
          y: 300,
          width: 372,
          height: 100,
          child: Center(child: CircularProgressIndicator()),
        ),
        const DText('Memuat analisis…',
            x: 20, y: 410, width: 372, size: 11, color: DColor.body,
            align: TextAlign.center),
      ];

  List<Widget> _errorState() => [
        DBox(
          x: 20,
          y: 300,
          width: 372,
          height: 150,
          radius: 18,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_offline ? 'Kamu sedang offline' : 'Gagal memuat analisis',
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: DColor.inkDeep)),
                const SizedBox(height: 6),
                Text(_error!, style: const TextStyle(fontSize: 10)),
              ],
            ),
          ),
        ),
        DButton(
          x: 20,
          y: 470,
          width: 170,
          height: 44,
          label: 'Coba Lagi',
          onPressed: () => _load(pilih: _device?.id),
        ),
      ];

  List<Widget> _emptyState() => [
        DBox(
          x: 20,
          y: 300,
          width: 372,
          height: 140,
          radius: 18,
          child: const Padding(
            padding: EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Belum ada perangkat',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: DColor.inkDeep)),
                SizedBox(height: 6),
                Text('Hubungkan ESP32 dan kirim pembacaan sensor sebelum '
                    'analisis dapat ditampilkan.',
                    style: TextStyle(fontSize: 10, color: DColor.body)),
              ],
            ),
          ),
        ),
      ];

  List<Widget> _content() => [
        _devicePill(),
        _ringkasan(),
        const DText('Kondisi saat ini',
            x: 25, y: 300, width: 220, size: 11, weight: FontWeight.w700,
            color: DColor.inkDeep),
        DText('${_sensorCount()} sensor',
            x: 300, y: 302, width: 90, size: 8.5, color: DColor.muted,
            align: TextAlign.right),
        ..._kondisi(),
        const DText('Tren sensor',
            x: 24, y: 534, width: 200, size: 11, weight: FontWeight.w700,
            color: DColor.inkDeep),
        _trendCard(
          y: 560,
          judul: 'pH air',
          satuan: '',
          color: DColor.green,
          ambil: (r) => r.ph,
          desimal: 1,
        ),
        _trendCard(
          y: 770,
          judul: 'Nutrisi (TDS)',
          satuan: 'ppm',
          color: const Color(0xFFD68A2E),
          ambil: (r) => r.tds,
          desimal: 0,
        ),
        const DText(
          'Garis memakai pembacaan sensor 7 hari terakhir; bukan simulasi.',
          x: 24, y: 990, width: 360, size: 8.5, color: DColor.muted,
        ),
        const DText('Mengapa ini terjadi?',
            x: 25, y: 1103, width: 260, size: 11, weight: FontWeight.w700,
            color: DColor.inkDeep),
        _aiKosongCard(
          y: 1135,
          height: 300,
          label: 'Dugaan AI · perlu diperiksa di kebun',
          pesan: _aiLoading
              ? 'Memeriksa layanan AI…'
              : _aiError ?? _status?.reason ??
                  'Layanan analisis AI belum dikonfigurasi di server.',
          warna: const Color(0xFFFFF3D9),
        ),
        const DText('Rekomendasi AI',
            x: 25, y: 1497, width: 260, size: 11, weight: FontWeight.w700,
            color: DColor.inkDeep),
        _aiKosongCard(
          y: 1525,
          height: 130,
          label: 'Rekomendasi',
          pesan: _aiLoading
              ? 'Memeriksa layanan AI…'
              : 'Belum ada rekomendasi karena model AI belum tersedia. '
                  'Gunakan pembacaan sensor di atas untuk pengecekan manual.',
          warna: Colors.white,
        ),
        const DText('Prediksi panen',
            x: 25, y: 1691, width: 260, size: 11, weight: FontWeight.w700,
            color: DColor.inkDeep),
        _aiKosongCard(
          y: 1720,
          height: 200,
          label: 'Prediksi panen',
          pesan: 'Belum tersedia. Prediksi akan dibuat hanya setelah model AI '
              'dan data pertumbuhan nyata tersedia; angka contoh tidak dipakai.',
          warna: Colors.white,
        ),
        const DText(
          'Bagian AI tidak menampilkan temuan, rekomendasi, atau prediksi '
          'yang dikarang. Status diambil dari kontrak GET /api/ai-analysis.',
          x: 24, y: 1945,
          width: 365, size: 8.5, color: DColor.muted, maxLines: 3,
        ),
        DButton(
          x: 20,
          y: 2060,
          width: 372,
          height: 48,
          label: _loading ? 'Memuat…' : 'Analisis ulang',
          onPressed: _loading ? null : () => _load(pilih: _device?.id),
        ),
        const DText(
          'Saran AI bersifat dugaan, bukan pengganti pengecekan langsung.',
          x: 24, y: 2125,
          width: 365, size: 8, color: DColor.paleText,
          align: TextAlign.center,
        ),
      ];

  Widget _devicePill() => DesignAt(
        x: 20,
        y: 112,
        width: 190,
        height: 34,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _pilihPerangkat,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Icon(Icons.yard_outlined,
                      size: 15, color: DColor.green),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(_device?.name ?? 'Pilih perangkat',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: DColor.ink)),
                  ),
                  const Icon(Icons.expand_more,
                      size: 15, color: DColor.muted),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _ringkasan() => DBox(
        x: 20,
        y: 158,
        width: 372,
        height: 118,
        radius: 18,
        color: const Color(0xFF2F7651),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('RINGKASAN AI',
                  style: TextStyle(
                      fontSize: 8.5,
                      letterSpacing: 0.7,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70)),
              const SizedBox(height: 8),
              Text(
                _aiLoading
                    ? 'Memeriksa layanan AI…'
                    : _status?.available == true
                        ? 'Analisis tersedia'
                        : 'Layanan AI belum tersedia',
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white),
              ),
              const SizedBox(height: 5),
              Text(
                _aiLoading
                    ? 'Menunggu status dari server.'
                    : _aiError ??
                        _status?.reason ??
                        'Kontrak API siap; model AI belum dikonfigurasi.',
                maxLines: 3,
                style: const TextStyle(
                    fontSize: 9, height: 1.35, color: Colors.white70),
              ),
            ],
          ),
        ),
      );

  int _sensorCount() {
    var n = 0;
    if (_latest?.ph != null) n++;
    if (_latest?.tds != null) n++;
    if (_latest?.waterTemp != null) n++;
    if (_latest?.humidity != null) n++;
    return n;
  }

  List<Widget> _kondisi() => [
        _metric('pH air', _fmt(_latest?.ph, 1), _latest?.ph, 5.5, 6.5,
            'Target 5,5–6,5', 20, 325),
        _metric('Nutrisi (TDS)', _fmt(_latest?.tds, 0, ribu: true), _latest?.tds,
            560, 840, 'Target 560–840 ppm', 216, 325),
        _metric('Suhu air', _fmt(_latest?.waterTemp, 1, satuan: '°C'),
            _latest?.waterTemp, 18, 26, 'Target 18–26 °C', 20, 420),
        _metric('Kelembapan', _fmt(_latest?.humidity, 0, satuan: '%'),
            _latest?.humidity, 60, 70, 'Target 60–70%', 216, 420),
      ];

  Widget _metric(
    String judul,
    String nilai,
    double? angka,
    double min,
    double max,
    String target,
    double x,
    double y,
  ) {
    final status = angka == null
        ? '--'
        : angka < min
            ? 'Rendah'
            : angka > max
                ? 'Tinggi'
                : 'Ideal';
    final warna = status == 'Ideal'
        ? DColor.green
        : status == '--'
            ? DColor.muted
            : DColor.danger;
    return DBox(
      x: x,
      y: y,
      width: 176,
      height: 85,
      radius: 14,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judul, style: const TextStyle(fontSize: 9, color: DColor.muted)),
            const SizedBox(height: 4),
            Text(nilai,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: DColor.inkDeep)),
            const Spacer(),
            Text('$status · $target',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 8, color: warna)),
          ],
        ),
      ),
    );
  }

  Widget _trendCard({
    required double y,
    required String judul,
    required String satuan,
    required Color color,
    required double? Function(SensorData) ambil,
    required int desimal,
  }) {
    final points = <FlSpot>[];
    final dates = <DateTime?>[];
    for (final row in _history7) {
      final value = ambil(row);
      if (value == null) continue;
      points.add(FlSpot(points.length.toDouble(), value));
      dates.add(row.recordedAt);
    }
    final label = points.isEmpty
        ? '--'
        : _fmt(points.last.y, desimal, satuan: satuan);
    return DBox(
      x: 20,
      y: y,
      width: 372,
      height: 200,
      radius: 16,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(judul,
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: DColor.inkDeep)),
                const Spacer(),
                Text(label,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: color)),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: points.length < 2
                  ? const Center(
                      child: Text('Belum ada data tren 7 hari',
                          style: TextStyle(fontSize: 9, color: DColor.muted)),
                    )
                  : LineChart(
                      LineChartData(
                        minX: 0,
                        maxX: (points.length - 1).toDouble(),
                        minY: points.map((p) => p.y).reduce((a, b) => a < b ? a : b) - 1,
                        maxY: points.map((p) => p.y).reduce((a, b) => a > b ? a : b) + 1,
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(),
                          topTitles: const AxisTitles(),
                          rightTitles: const AxisTitles(),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 18,
                              getTitlesWidget: (value, meta) {
                                if (value != 0 &&
                                    value != (points.length - 1).toDouble()) {
                                  return const SizedBox.shrink();
                                }
                                final d = dates[value.toInt().clamp(0, dates.length - 1)];
                                return Text(
                                  d == null ? '' : '${d.day}/${d.month}',
                                  style: const TextStyle(
                                      fontSize: 7.5, color: DColor.muted),
                                );
                              },
                            ),
                          ),
                        ),
                        lineTouchData: const LineTouchData(enabled: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: points,
                            isCurved: false,
                            barWidth: 2,
                            color: color,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: color.withValues(alpha: 0.08),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _aiKosongCard({
    required double y,
    required double height,
    required String label,
    required String pesan,
    required Color warna,
  }) =>
      DBox(
        x: 20,
        y: y,
        width: 372,
        height: height,
        radius: 18,
        color: warna,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: DColor.inkDeep)),
              const SizedBox(height: 7),
              Text(pesan,
                  style: const TextStyle(
                      fontSize: 9.5, height: 1.4, color: DColor.body)),
              const Spacer(),
              const Text('Tidak ada hasil AI yang ditampilkan.',
                  style: TextStyle(fontSize: 8, color: DColor.muted)),
            ],
          ),
        ),
      );

  String _fmt(double? value, int desimal, {String satuan = '', bool ribu = false}) {
    if (value == null) return '--';
    var text = desimal == 0
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(desimal).replaceAll('.', ',');
    if (ribu) {
      final parts = text.split(',');
      final digits = parts.first;
      final buffer = StringBuffer();
      for (var i = 0; i < digits.length; i++) {
        if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
        buffer.write(digits[i]);
      }
      text = parts.length > 1 ? '$buffer,${parts[1]}' : buffer.toString();
    }
    return satuan.isEmpty ? text : '$text $satuan';
  }
}
