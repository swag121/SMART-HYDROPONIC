import 'package:flutter/material.dart';

import '../../models/care_log.dart';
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
  Plant? _tanaman;
  List<CareLog> _careLogs = const [];
  bool _memuatSensor = true;
  bool _memuatCare = true;
  bool _tanpaPerangkat = false;
  bool _menandai = false;
  String? _galat;

  static const _phIdeal = '5,5 - 6,5';
  static const _tdsIdeal = '800 - 1.200';
  static const _suhuIdeal = '20 - 28 °C';

  @override
  void initState() {
    super.initState();
    _tanaman = widget.plant;
    _tanpaPerangkat = widget.plant?.deviceId == null;
    _muatSensor();
    _muatPerawatan();
  }

  Future<void> _muatPerawatan() async {
    final id = _tanaman?.id;
    if (id == null) {
      setState(() => _memuatCare = false);
      return;
    }
    try {
      final rows = await _plants.careLogs(id);
      if (!mounted) return;
      setState(() {
        _careLogs = rows;
        _memuatCare = false;
      });
    } on ApiException {
      if (!mounted) return;
      setState(() {
        _careLogs = const [];
        _memuatCare = false;
      });
    }
  }

  Future<void> _muatSensor() async {
    final deviceId = _tanaman?.deviceId;
    if (deviceId == null) {
      setState(() {
        _reading = null;
        _tanpaPerangkat = true;
        _memuatSensor = false;
      });
      return;
    }
    try {
      final data = await _sensors.getLatestReading(deviceId: deviceId);
      if (!mounted) return;
      setState(() {
        _reading = data;
        _tanpaPerangkat = false;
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
    final plant = _tanaman;
    if (plant?.id == null) {
      setState(() => _galat =
          'Tanaman ini belum tersimpan di backend, jadi belum bisa ditandai '
          'panen.');
      return;
    }
    if (plant!.isHarvested) {
      setState(() => _galat = 'Tanaman ini sudah ditandai panen.');
      return;
    }

    final data = await _dialogPanen();
    if (data == null || !mounted) return;

    setState(() {
      _menandai = true;
      _galat = null;
    });
    try {
      await _plants.markHarvested(plant.id!,
          weightKg: data.berat, note: data.catatan);
      if (!mounted) return;
      Navigator.of(context).pop(true);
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
        _galat = e.statusCode == 422
            ? (e.body is Map && e.body['message'] is String
                ? e.body['message']
                : 'Panen tidak dapat dicatat. Periksa kembali.')
            : 'Gagal menandai panen. ${e.message}';
      });
    }
  }

  /// Berat opsional: kalau belum ditimbang, biarkan kosong (jangan dikarang).
  Future<_DataPanen?> _dialogPanen() async {
    final berat = TextEditingController();
    final catatan = TextEditingController();
    final hasil = await showDialog<_DataPanen>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tandai Panen'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Berat panen (kg, opsional)',
                style: TextStyle(fontSize: 12)),
            TextField(
              controller: berat,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(hintText: 'mis. 1,25'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: catatan,
              maxLength: 500,
              decoration: const InputDecoration(
                  hintText: 'Catatan panen (opsional)', counterText: ''),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              final teks = berat.text.trim().replaceAll(',', '.');
              if (teks.isEmpty) {
                Navigator.pop(context, _DataPanen(null, catatan.text));
                return;
              }
              final nilai = double.tryParse(teks);
              if (nilai == null || nilai < 0) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Berat harus angka 0 atau lebih.')));
                return;
              }
              Navigator.pop(context, _DataPanen(nilai, catatan.text));
            },
            child: const Text('Tandai'),
          ),
        ],
      ),
    );
    return hasil;
  }

  String _nilai(double? value, {String satuan = '', int desimal = 0}) {
    if (_memuatSensor) return '…';
    if (value == null || _tanpaPerangkat) return '--';
    final text = desimal == 0
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(desimal).replaceAll('.', ',');
    return satuan.isEmpty ? text : '$text $satuan';
  }

  Future<void> _bukaRiwayat() async {
    if (_tanaman?.id == null) {
      setState(() => _galat =
          'Tanaman ini belum tersimpan, jadi riwayat perawatan belum ada.');
      return;
    }
    final tambah = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DColor.bgGarden,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Riwayat Perawatan',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: DColor.ink)),
              const SizedBox(height: 8),
              if (_careLogs.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 18),
                  child: Text('Belum ada catatan perawatan untuk tanaman ini.',
                      style: TextStyle(fontSize: 12, color: DColor.body)),
                )
              else
                SizedBox(
                  height: 260,
                  child: ListView.separated(
                    itemCount: _careLogs.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 16, color: Color(0xFFE6EBE4)),
                    itemBuilder: (_, i) {
                      final log = _careLogs[i];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(log.label,
                              style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: DColor.ink)),
                          if (log.note?.trim().isNotEmpty == true)
                            Text(log.note!.trim(),
                                style: const TextStyle(
                                    fontSize: 11, color: DColor.body)),
                          Text(TanggalId.panjang(log.loggedAt),
                              style: const TextStyle(
                                  fontSize: 10, color: DColor.muted)),
                        ],
                      );
                    },
                  ),
                ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Tambah catatan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (tambah == true && mounted) await _dialogCatatan();
  }

  Future<void> _dialogCatatan() async {
    final plant = _tanaman;
    if (plant?.id == null) return;
    final plantId = plant!.id!;
    var kind = 'nutrisi';
    final catatan = TextEditingController();
    final hasil = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tambah Catatan Perawatan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: kind,
                decoration: const InputDecoration(labelText: 'Jenis'),
                items: CareLog.labels.entries
                    .map((e) => DropdownMenuItem(
                        value: e.key, child: Text(e.value)))
                    .toList(),
                onChanged: (v) => setDialogState(() => kind = v ?? 'nutrisi'),
              ),
              TextField(
                controller: catatan,
                maxLength: 1000,
                decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)', counterText: ''),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal')),
            FilledButton(
              onPressed: () async {
                try {
                  await _plants.addCareLog(plantId,
                      kind: kind, note: catatan.text);
                  if (context.mounted) Navigator.pop(context, true);
                } on ApiException catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Catatan gagal disimpan. ${e.message}')));
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (hasil == true) {
      await _muatPerawatan();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Catatan perawatan tersimpan.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final plant = _tanaman;
    final judul = plant == null ? 'Belum ada tanaman' : plant.name;
    final varietas = plant?.variety ?? '';

    return Scaffold(
      backgroundColor: DColor.bgGarden,
      body: DesignCanvas(
        width: 390,
        height: 844,
        children: [
          DBack(x: 21.5, y: 44.5, bgColor: const Color(0xFFE7F1EB), bgSize: 32),
          const DText('Detail Tanaman',
              x: 47, y: 50, width: 220, size: 17.5, weight: FontWeight.w700),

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
                : _tanpaPerangkat
                    ? 'Belum ada data sensor'
                    : _reading?.recordedAt == null
                        ? 'Belum ada data sensor'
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

          // Kartu riwayat perawatan: data nyata; ketuk untuk daftar + tambah.
          DBox(
            x: 20,
            y: 686,
            width: 350,
            height: 72,
            radius: 18,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _bukaRiwayat,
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
                  if (_memuatCare)
                    const Positioned(
                      left: 50,
                      top: 25,
                      child: Text('Memuat riwayat…',
                          style:
                              TextStyle(fontSize: 10.5, color: DColor.muted)),
                    )
                  else if (_careLogs.isEmpty) ...[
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
                          'Ketuk untuk menambah catatan pemupukan atau '
                          'pengecekan.',
                          style:
                              TextStyle(fontSize: 9, color: DColor.inkSoft)),
                    ),
                  ] else ...[
                    Positioned(
                      left: 50,
                      top: 12,
                      width: 260,
                      child: Text(_careLogs.first.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: DColor.inkDeep)),
                    ),
                    Positioned(
                      left: 50,
                      top: 29,
                      width: 280,
                      child: Text(
                          _careLogs.first.note?.trim().isNotEmpty == true
                              ? _careLogs.first.note!.trim()
                              : 'Tanpa catatan tambahan',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 9, color: DColor.inkSoft)),
                    ),
                    Positioned(
                      left: 50,
                      top: 47,
                      child: Text(
                          '${TanggalId.panjang(_careLogs.first.loggedAt)} · '
                          '${_careLogs.length} catatan',
                          style: const TextStyle(
                              fontSize: 9, color: DColor.greenPale)),
                    ),
                  ],
                  const Positioned(
                    right: 14,
                    top: 26,
                    child: Icon(Icons.chevron_right,
                        size: 18, color: DColor.muted),
                  ),
                ],
              ),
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
            label: _menandai
                ? 'Menandai…'
                : (plant?.isHarvested == true
                    ? 'Sudah Dipanen'
                    : 'Tandai Panen'),
            onPressed:
                _menandai || plant?.isHarvested == true ? null : _tandaiPanen,
          ),

          const DBox(x: 0, y: 826, width: 390, height: 18, radius: 0),
        ],
      ),
    );
  }

  int _tahapAktif() {
    final stage = _tanaman?.stage.toLowerCase() ?? '';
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

class _DataPanen {
  const _DataPanen(this.berat, this.catatan);

  final double? berat;
  final String? catatan;
}
