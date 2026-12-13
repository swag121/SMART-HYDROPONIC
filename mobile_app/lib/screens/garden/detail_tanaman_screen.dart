import 'package:flutter/material.dart';

import '../../models/plant.dart';
import '../../models/sensor_data.dart';
import '../../services/api_client.dart';
import '../../services/plant_service.dart';
import '../../services/sensor_service.dart';
import '../../utils/format_tanggal.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// `smarthydro_detail_tanaman 1.png` (390x844).
///
/// Geometri terukur: judul y50; hero 350x126 di x20 y88; "Progres
/// Pertumbuhan" y235; kartu progres 350x100 y258; "Kondisi Nutrisi &
/// Lingkungan" y378; kartu tabel 350x139 y401 (baris pH y445, TDS y480, Suhu
/// y515); "Catatan Tanaman" y560; kartu 350x66 y582; "Riwayat Perawatan"
/// y664; kartu 350x72 y686; tombol 350x43 y775.
///
/// Nilai pH/TDS/suhu dibaca dari `/sensor-readings` milik pengguna. Bila
/// belum ada pembacaan, sel bernilai `Belum dilaporkan` — tidak diisi angka.
class DetailTanamanScreen extends StatefulWidget {
  const DetailTanamanScreen({
    super.key,
    this.plant,
    this.plantService,
    this.sensorService,
  });

  /// Null berarti belum ada tanaman yang dipilih (mis. dibuka dari galeri
  /// sebelum tabel `plants` tersedia).
  final Plant? plant;
  final PlantService? plantService;
  final SensorService? sensorService;

  @override
  State<DetailTanamanScreen> createState() => _DetailTanamanScreenState();
}

class _DetailTanamanScreenState extends State<DetailTanamanScreen> {
  late final PlantService _plants = widget.plantService ?? PlantService();
  late final SensorService _sensors = widget.sensorService ?? SensorService();

  SensorData? _reading;
  bool _memuatSensor = true;
  bool _menandai = false;
  String? _galat;

  static const _phIdeal = '5,5 - 6,5';
  static const _tdsIdeal = '800 - 1.200';
  static const _suhuIdeal = '20 - 28 °C';

  @override
  void initState() {
    super.initState();
    _muatSensor();
  }

  Future<void> _muatSensor() async {
    try {
      final data = await _sensors.getLatestReading();
      if (!mounted) return;
      setState(() {
        _reading = data;
        _memuatSensor = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _memuatSensor = false;
        _reading = null;
      });
    }
  }

  Future<void> _tandaiPanen() async {
    final plant = widget.plant;
    if (plant?.id == null) {
      setState(() => _galat =
          'Tanaman ini belum tersimpan di backend, jadi belum bisa ditandai '
          'panen.');
      return;
    }
    setState(() {
      _menandai = true;
      _galat = null;
    });
    try {
      await _plants.markHarvested(plant!.id!);
      if (!mounted) return;
      Navigator.of(context).pop();
    } on PreviewWriteBlocked catch (e) {
      if (!mounted) return;
      setState(() {
        _menandai = false;
        _galat = e.message;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _menandai = false;
        _galat = e.statusCode == 404
            ? 'Endpoint panen belum tersedia di backend. Status tanaman tidak '
                'berubah.'
            : 'Gagal menandai panen. ${e.message}';
      });
    }
  }

  String _nilai(double? value, {String satuan = '', int desimal = 0}) {
    if (_memuatSensor) return '…';
    if (value == null) return 'Belum dilaporkan';
    final text = desimal == 0
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(desimal).replaceAll('.', ',');
    return satuan.isEmpty ? text : '$text $satuan';
  }

  @override
  Widget build(BuildContext context) {
    final plant = widget.plant;
    final judul = plant == null ? 'Belum ada tanaman' : plant.name;
    final varietas = plant?.variety ?? '';

    return Scaffold(
      backgroundColor: DColor.bgGarden,
      body: DesignCanvas(
        width: 390,
        height: 844,
        children: [
          DBack(x: 18, y: 44),
          const DText('Detail Tanaman',
              x: 47, y: 50, width: 220, size: 15, weight: FontWeight.w600),

          // Hero tanaman (gradien hijau terukur dari PNG).
          Positioned(
            left: 20,
            top: 88,
            width: 350,
            height: 126,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFA9D18B), Color(0xFF5B8B61)],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      top: 14,
                      width: 350,
                      child: Text(judul,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 19,
                              height: 1.1,
                              fontWeight: FontWeight.w700,
                              color: DColor.ink)),
                    ),
                    Positioned(
                      left: 0,
                      top: 42,
                      width: 350,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7F3E6),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                              plant == null
                                  ? 'Tanaman belum dipilih'
                                  : plant.stage,
                              style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w600,
                                  color: DColor.greenMuted)),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 72,
                      width: 350,
                      child: Text(
                        plant == null
                            ? 'Tanpa data tanaman'
                            : '${plant.ageInDays} hari  •  '
                                '${plant.rack.isEmpty ? "Rak belum diatur" : plant.rack}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 10, height: 1.1, color: DColor.inkDeep),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 90,
                      width: 350,
                      child: Text(
                        plant == null
                            ? '—'
                            : 'Mulai tanam: ${TanggalId.panjang(plant.plantedAt)}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 9.5, height: 1.1, color: DColor.inkDeep),
                      ),
                    ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Text(varietas,
                          style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                              color: DColor.greenMuted)),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const DText('Progres Pertumbuhan',
              x: 21, y: 235, width: 250, size: 11, weight: FontWeight.w700,
              color: DColor.inkDeep),

          // Kartu progres: Semai - Vegetatif - Panen.
          DBox(
            x: 20,
            y: 258,
            width: 350,
            height: 100,
            radius: 18,
            child: Stack(
              children: [
                Positioned(
                  left: 38,
                  right: 38,
                  top: 32,
                  child: Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: DColor.trackOff,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                for (var i = 0; i < 3; i++)
                  Positioned(
                    left: 78.3 + i * 116.7 - 7,
                    top: 25,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: _tahapAktif() >= i
                            ? DColor.green
                            : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: _tahapAktif() >= i
                                ? DColor.green
                                : DColor.trackOff,
                            width: 2),
                      ),
                    ),
                  ),
                for (var i = 0; i < 3; i++)
                  Positioned(
                    left: 78.3 + i * 116.7 - 45,
                    top: 47,
                    width: 90,
                    child: Text(const ['Semai', 'Vegetatif', 'Panen'][i],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 10,
                            height: 1.1,
                            fontWeight: _tahapAktif() == i
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: _tahapAktif() >= i
                                ? DColor.inkDeep
                                : DColor.inkSoft)),
                  ),
                for (var i = 0; i < 3; i++)
                  Positioned(
                    left: 78.3 + i * 116.7 - 45,
                    top: 63,
                    width: 90,
                    child: Text(const ['Selesai', 'Berjalan', 'Menunggu'][i],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 8.5, height: 1.1, color: DColor.muted)),
                  ),
              ],
            ),
          ),

          const DText('Kondisi Nutrisi & Lingkungan',
              x: 20, y: 378, width: 240, size: 11, weight: FontWeight.w700,
              color: DColor.inkDeep),
          DText(
            _memuatSensor
                ? 'Memuat…'
                : _reading?.recordedAt == null
                    ? 'Belum ada pembacaan'
                    : 'Diperbarui ${TanggalId.jam(_reading!.recordedAt!)}',
            x: 220,
            y: 381,
            width: 150,
            align: TextAlign.right,
            size: 8.5,
            color: DColor.greenLink,
          ),

          // Tabel nutrisi: nilai nyata dari /sensor-readings, rentang ideal
          // adalah target agronomis dari desain.
          DBox(
            x: 20,
            y: 401,
            width: 350,
            height: 139,
            radius: 18,
            child: Stack(
              children: [
                const Positioned(
                  left: 14,
                  top: 12,
                  child: Text('PARAMETER',
                      style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: DColor.inkSoft)),
                ),
                const Positioned(
                  left: 138,
                  top: 12,
                  child: Text('SAAT INI',
                      style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: DColor.inkSoft)),
                ),
                const Positioned(
                  left: 276,
                  top: 12,
                  child: Text('IDEAL',
                      style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: DColor.inkSoft)),
                ),
                for (var i = 0; i < 3; i++)
                  Positioned(
                    left: 14,
                    top: 60 + i * 35,
                    width: 330,
                    child: Container(height: 1, color: const Color(0xFFF0F0EA)),
                  ),
                _row('pH', _nilai(_reading?.ph, desimal: 1), _phIdeal, 34),
                _row('TDS', _nilai(_reading?.tds, satuan: 'ppm'), _tdsIdeal, 69),
                _row('Suhu', _nilai(_reading?.waterTemp, satuan: '°C', desimal: 1),
                    _suhuIdeal, 104),
              ],
            ),
          ),

          const DText('Catatan Tanaman',
              x: 20, y: 560, width: 240, size: 11, weight: FontWeight.w700,
              color: DColor.inkDeep),
          DBox(
            x: 20,
            y: 582,
            width: 350,
            height: 66,
            radius: 18,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              child: Text(
                plant?.notes?.trim().isNotEmpty == true
                    ? plant!.notes!.trim()
                    : 'Belum ada catatan tanaman.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 10, height: 1.35, color: DColor.body),
              ),
            ),
          ),

          const DText('Riwayat Perawatan',
              x: 20, y: 664, width: 220, size: 11, weight: FontWeight.w700,
              color: DColor.inkDeep),

          // Kartu riwayat: belum ada endpoint riwayat perawatan, jadi isinya
          // menyatakan ketiadaan data, bukan contoh.
          DBox(
            x: 20,
            y: 686,
            width: 350,
            height: 72,
            radius: 18,
            child: Stack(
              children: [
                Positioned(
                  left: 14,
                  top: 14,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: DColor.panelSoft,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(Icons.history,
                        size: 15, color: DColor.green),
                  ),
                ),
                const Positioned(
                  left: 50,
                  top: 14,
                  width: 250,
                  child: Text('Belum ada riwayat perawatan',
                      style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: DColor.inkDeep)),
                ),
                const Positioned(
                  left: 50,
                  top: 31,
                  width: 280,
                  child: Text(
                      'Catatan pemupukan dan pengecekan belum tersimpan.',
                      style: TextStyle(fontSize: 9, color: DColor.inkSoft)),
                ),
                const Positioned(
                  left: 50,
                  top: 48,
                  child: Text('Riwayat butuh endpoint baru',
                      style: TextStyle(
                          fontSize: 9, color: DColor.greenPale)),
                ),
              ],
            ),
          ),

          if (_galat != null)
            DText(_galat!,
                x: 20,
                y: 762,
                width: 350,
                size: 9,
                maxLines: 1,
                color: DColor.danger),

          DButton(
            x: 20,
            y: 775,
            width: 350,
            height: 43,
            radius: 22,
            fontSize: 13,
            label: _menandai ? 'Menandai…' : 'Tandai Panen',
            onPressed: _menandai ? null : _tandaiPanen,
          ),

          const DBox(x: 0, y: 826, width: 390, height: 18, radius: 0),
        ],
      ),
    );
  }

  int _tahapAktif() {
    final stage = widget.plant?.stage.toLowerCase() ?? '';
    if (stage.contains('panen')) return 2;
    if (stage.contains('vegetatif')) return 1;
    return 0;
  }

  Widget _row(String label, String value, String ideal, double top) =>
      Stack(
        children: [
          Positioned(
            left: 14,
            top: top,
            width: 110,
            child: Text(label,
                style: const TextStyle(fontSize: 10, color: DColor.body)),
          ),
          Positioned(
            left: 118,
            top: top,
            width: 150,
            child: Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: DColor.inkDeep)),
          ),
          Positioned(
            left: 276,
            top: top,
            width: 72,
            child: Text(ideal,
                style: const TextStyle(fontSize: 9.5, color: DColor.inkSoft)),
          ),
        ],
      );
}
