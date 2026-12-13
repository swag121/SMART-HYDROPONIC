import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/device.dart';
import '../../services/api_client.dart';
import '../../services/device_service.dart';
import '../../services/plant_service.dart';
import '../../utils/format_tanggal.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// Jenis tanaman yang tampil di kartu pemilihan (terukur dari
/// `smarthydro_tambah_tanaman 1.png`: tiga kartu 106x89 di x21/x142/x263).
class JenisTanaman {
  const JenisTanaman(this.nama, this.varietas, this.aset, this.hariPanen);

  final String nama;
  final String varietas;
  final String aset;

  /// Estimasi total hari sampai panen. Angka agronomis default; bukan data
  /// sensor, dan ditampilkan sebagai estimasi (PNG juga menandainya
  /// `*Estimasi`).
  final int hariPanen;
}

const daftarJenis = [
  JenisTanaman('Selada', 'Keriting', 'assets/images/garden/plant_selada.png', 35),
  JenisTanaman(
      'Kangkung', 'Daun', 'assets/images/garden/plant_kangkung.png', 30),
  JenisTanaman('Pakcoy', 'Hijau', 'assets/images/garden/plant_pakcoy.png', 30),
];

const daftarRak = ['Rak A - Tingkat 1', 'Rak A - Tingkat 2', 'Rak B - Tingkat 1'];

/// `smarthydro_tambah_tanaman 1.png` (390x844).
///
/// Geometri terukur: judul y45 x71; subjudul y66; banner 349x46 di x20 y95;
/// label "PILIH JENIS TANAMAN" y166; kartu jenis 106x89 di y188; petunjuk
/// y291; "INFORMASI TANAMAN" y325; field nama 348x41 y366; dua field 164/166
/// px y444; field rak y524; panel estimasi 349x85 y590; tombol 349x48 y699;
/// catatan kaki y764.
class TambahTanamanScreen extends StatefulWidget {
  const TambahTanamanScreen({super.key, this.plantService, this.deviceService});

  final PlantService? plantService;
  final DeviceService? deviceService;

  @override
  State<TambahTanamanScreen> createState() => _TambahTanamanScreenState();
}

class _TambahTanamanScreenState extends State<TambahTanamanScreen> {
  late final PlantService _plants = widget.plantService ?? PlantService();
  late final DeviceService _devices = widget.deviceService ?? DeviceService();

  final _nama = TextEditingController();
  final _lubang = TextEditingController(text: '24');
  final _tanggal = TextEditingController();
  final _rak = TextEditingController();
  final _perangkat = TextEditingController();

  JenisTanaman _jenis = daftarJenis.first;
  DateTime _tanggalTanam = DateTime.now();
  String _posisiRak = daftarRak.first;
  List<Device> _daftarPerangkat = const [];
  int? _perangkatId;
  bool _menyimpan = false;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _tanggal.text = TanggalId.panjang(_tanggalTanam);
    _rak.text = _posisiRak;
    _muatPerangkat();
  }

  Future<void> _muatPerangkat() async {
    try {
      final rows = await _devices.list();
      if (!mounted) return;
      setState(() {
        _daftarPerangkat = rows;
        if (rows.length == 1) {
          _perangkatId = rows.first.id;
          _perangkat.text = rows.first.name;
        } else if (rows.isEmpty) {
          _perangkat.text = 'Tanpa perangkat';
        }
      });
    } on ApiException {
      if (!mounted) return;
      _perangkat.text = 'Tidak dapat dimuat';
    }
  }

  Future<void> _pilihPerangkat() async {
    if (_daftarPerangkat.isEmpty) {
      setState(() => _galat = 'Belum ada perangkat. Hubungkan ESP32 lebih '
          'dulu, atau simpan tanpa perangkat.');
      return;
    }
    final hasil = await showModalBottomSheet<int?>(
      context: context,
      backgroundColor: DColor.bgGarden,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Perangkat tanaman',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: DColor.ink)),
              ),
            ),
            ListTile(
              title: const Text('Tanpa perangkat',
                  style: TextStyle(fontSize: 13, color: DColor.ink)),
              trailing: _perangkatId == null
                  ? const Icon(Icons.check, size: 18, color: DColor.green)
                  : null,
              onTap: () => Navigator.pop(context, -1),
            ),
            for (final d in _daftarPerangkat)
              ListTile(
                title: Text(d.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(fontSize: 13, color: DColor.ink)),
                subtitle: Text(d.isOnline ? 'Online' : 'Offline',
                    style: const TextStyle(fontSize: 10)),
                trailing: d.id == _perangkatId
                    ? const Icon(Icons.check, size: 18, color: DColor.green)
                    : null,
                onTap: () => Navigator.pop(context, d.id),
              ),
          ],
        ),
      ),
    );
    if (hasil == null || !mounted) return;
    setState(() {
      if (hasil == -1) {
        _perangkatId = null;
        _perangkat.text = 'Tanpa perangkat';
      } else {
        _perangkatId = hasil;
        _perangkat.text =
            _daftarPerangkat.firstWhere((d) => d.id == hasil).name;
      }
    });
  }

  @override
  void dispose() {
    _nama.dispose();
    _lubang.dispose();
    _tanggal.dispose();
    _rak.dispose();
    _perangkat.dispose();
    super.dispose();
  }

  DateTime get _perkiraanPanen =>
      DateTime(_tanggalTanam.year, _tanggalTanam.month, _tanggalTanam.day)
          .add(Duration(days: _jenis.hariPanen));

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggalTanam,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      helpText: 'Tanggal tanam',
    );
    if (hasil == null || !mounted) return;
    setState(() {
      _tanggalTanam = hasil;
      _tanggal.text = TanggalId.panjang(hasil);
    });
  }

  Future<void> _pilihRak() async {
    final hasil = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: DColor.bgGarden,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Posisi rak',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: DColor.ink)),
              ),
            ),
            for (final rak in daftarRak)
              ListTile(
                title: Text(rak,
                    style: const TextStyle(fontSize: 13, color: DColor.ink)),
                trailing: rak == _posisiRak
                    ? const Icon(Icons.check, size: 18, color: DColor.green)
                    : null,
                onTap: () => Navigator.pop(context, rak),
              ),
          ],
        ),
      ),
    );
    if (hasil == null || !mounted) return;
    setState(() {
      _posisiRak = hasil;
      _rak.text = hasil;
    });
  }

  Future<void> _simpan() async {
    final nama = _nama.text.trim();
    final lubang = int.tryParse(_lubang.text.trim());

    if (nama.isEmpty) {
      setState(() => _galat = 'Nama tanaman belum diisi.');
      return;
    }
    if (lubang == null || lubang <= 0 || lubang > 512) {
      setState(() => _galat = 'Jumlah lubang harus 1 sampai 512.');
      return;
    }
    if (_tanggalTanam.isAfter(DateTime.now())) {
      setState(() => _galat = 'Tanggal tanam tidak boleh di masa depan.');
      return;
    }

    setState(() {
      _menyimpan = true;
      _galat = null;
    });

    try {
      await _plants.create(
        name: nama,
        variety: _jenis.varietas,
        plantedAt: _tanggalTanam,
        slotCount: lubang,
        rack: _posisiRak,
        harvestDays: _jenis.hariPanen,
        deviceId: _perangkatId,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on PreviewWriteBlocked catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _galat = e.message;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _galat = e.statusCode == 422
            ? _pesanValidasi(e)
            : 'Tanaman gagal disimpan. ${e.message}';
      });
    }
  }

  String _pesanValidasi(ApiException e) {
    final body = e.body;
    final errors = body is Map ? body['errors'] : null;
    if (errors is Map) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return '${first.first}';
    }
    return 'Data tanaman belum valid. Periksa kembali isian.';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_menyimpan,
      child: Scaffold(
        backgroundColor: DColor.bgGarden,
        body: DesignCanvas(
          width: 390,
          height: 844,
          children: [
            DBack(x: 18, y: 43),
            const DText('Tambah Tanaman',
                x: 71, y: 45, width: 220, size: 16, weight: FontWeight.w700),
            const DText('Lengkapi informasi tanaman barumu',
                x: 67,
                y: 66,
                width: 260,
                size: 10,
                color: DColor.paleText),

            // Banner "Data tanaman baru".
            DBox(
              x: 20,
              y: 95,
              width: 349,
              height: 46,
              radius: 14,
              color: DColor.banner,
              child: Stack(
                children: [
                  Positioned(
                    left: 13,
                    top: 11,
                    child: Container(
                      width: 22,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Icon(Icons.eco_outlined,
                          size: 14, color: DColor.green),
                    ),
                  ),
                  const Positioned(
                    left: 46,
                    top: 8,
                    child: Text('Data tanaman baru',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: DColor.greenMuted)),
                  ),
                  const Positioned(
                    left: 46,
                    top: 24,
                    child: Text('Estimasi panen dihitung otomatis',
                        style:
                            TextStyle(fontSize: 9, color: DColor.label)),
                  ),
                ],
              ),
            ),

            const DText('PILIH JENIS TANAMAN',
                x: 21,
                y: 166,
                width: 240,
                size: 9,
                weight: FontWeight.w700,
                color: DColor.label,
                letterSpacing: 0.7),

            for (var i = 0; i < daftarJenis.length; i++)
              _JenisCard(
                jenis: daftarJenis[i],
                x: 21 + i * 121,
                terpilih: daftarJenis[i].nama == _jenis.nama,
                onTap: () => setState(() => _jenis = daftarJenis[i]),
              ),

            const DText(
              'Jenis lain seperti bayam dan sawi dapat ditambahkan.',
              x: 20,
              y: 291,
              width: 350,
              align: TextAlign.center,
              size: 9,
              color: DColor.inkSoft,
            ),

            const DText('INFORMASI TANAMAN',
                x: 21,
                y: 325,
                width: 240,
                size: 9,
                weight: FontWeight.w700,
                color: DColor.label,
                letterSpacing: 0.7),
            const DText('Nama Tanaman',
                x: 20, y: 350, width: 160, size: 9.5, color: DColor.muted),
            DField(
              x: 21,
              y: 366,
              width: 348,
              height: 41,
              controller: _nama,
              hint: 'Contoh: Selada Rak A',
            ),
            const DText('Tanggal tanam',
                x: 20, y: 428, width: 150, size: 9.5, color: DColor.muted),
            const DText('Jumlah lubang / pot',
                x: 202, y: 428, width: 170, size: 9.5, color: DColor.muted),
            DField(
              x: 21,
              y: 444,
              width: 164,
              height: 44,
              controller: _tanggal,
              hint: 'Pilih tanggal',
              readOnly: true,
              onTap: _pilihTanggal,
            ),
            DField(
              x: 203,
              y: 444,
              width: 166,
              height: 44,
              controller: _lubang,
              hint: '24',
              keyboard: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              suffix: 'unit',
            ),
            const DText('Posisi rak',
                x: 20, y: 508, width: 160, size: 9.5, color: DColor.muted),
            const DText('Perangkat',
                x: 202, y: 508, width: 170, size: 9.5, color: DColor.muted),
            DField(
              x: 21,
              y: 524,
              width: 164,
              height: 43,
              controller: _rak,
              hint: 'Pilih rak',
              readOnly: true,
              onTap: _pilihRak,
              showChevron: true,
            ),
            DField(
              x: 203,
              y: 524,
              width: 166,
              height: 43,
              controller: _perangkat,
              hint: 'Pilih perangkat',
              readOnly: true,
              onTap: _pilihPerangkat,
              showChevron: true,
            ),

            // Panel estimasi panen.
            DBox(
              x: 20,
              y: 590,
              width: 349,
              height: 85,
              radius: 14,
              color: DColor.panelSoft,
              child: Stack(
                children: [
                  Positioned(
                    left: 14,
                    top: 14,
                    child: Container(
                      width: 28,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.event_available_outlined,
                          size: 17, color: DColor.green),
                    ),
                  ),
                  const Positioned(
                    left: 55,
                    top: 15,
                    child: Text('Estimasi waktu panen',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: DColor.greenMuted)),
                  ),
                  Positioned(
                    left: 55,
                    top: 31,
                    child: Text('± ${_jenis.hariPanen} hari lagi',
                        style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: DColor.ink)),
                  ),
                  Positioned(
                    left: 55,
                    top: 54,
                    child: Text(
                        'Perkiraan panen: ${TanggalId.panjang(_perkiraanPanen)}',
                        style: const TextStyle(
                            fontSize: 9.5, color: DColor.label)),
                  ),
                  const Positioned(
                    right: 14,
                    top: 15,
                    child: Text('*Estimasi',
                        style: TextStyle(
                            fontSize: 8.5,
                            fontStyle: FontStyle.italic,
                            color: DColor.greenPale)),
                  ),
                ],
              ),
            ),

            if (_galat != null)
              DText(_galat!,
                  x: 20,
                  y: 676,
                  width: 349,
                  size: 9.5,
                  maxLines: 2,
                  lineHeight: 1.35,
                  color: DColor.danger),

            DButton(
              x: 20,
              y: 699,
              width: 349,
              height: 48,
              label: _menyimpan ? 'Menyimpan…' : 'Simpan Tanaman',
              onPressed: _menyimpan ? null : _simpan,
            ),
            const DText('Pastikan informasi tanaman sudah benar',
                x: 20,
                y: 764,
                width: 350,
                align: TextAlign.center,
                size: 9.5,
                color: DColor.inkSoft),

            // Pita putih bawah pada PNG (y829..843).
            const DBox(
                x: 0, y: 829, width: 390, height: 15, radius: 0),
          ],
        ),
      ),
    );
  }
}

class _JenisCard extends StatelessWidget {
  const _JenisCard({
    required this.jenis,
    required this.x,
    required this.terpilih,
    required this.onTap,
  });

  final JenisTanaman jenis;
  final double x;
  final bool terpilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Positioned(
        left: x,
        top: 188,
        width: 106,
        height: 89,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: terpilih ? DColor.selectedSoft : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: terpilih ? DColor.green : const Color(0x00000000),
                width: 1.2,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 31,
                  top: 12,
                  width: 39,
                  height: 32,
                  child: Image.asset(jenis.aset, fit: BoxFit.contain),
                ),
                Positioned(
                  left: 0,
                  top: 55,
                  width: 106,
                  child: Text(jenis.nama,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: DColor.ink)),
                ),
                Positioned(
                  left: 0,
                  top: 72,
                  width: 106,
                  child: Text(jenis.varietas,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 9, color: DColor.body)),
                ),
              ],
            ),
          ),
        ),
      );
}

