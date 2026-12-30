import 'package:flutter/material.dart';

import '../../models/plant.dart';
import '../../services/api_client.dart';
import '../../services/plant_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';
import 'detail_tanaman_screen.dart';
import 'tambah_tanaman_screen.dart';

/// `kebun saya 1.png` (isi) dan `kebun saya 2.png` (kosong), 390x898.
///
/// Geometri terukur: judul y46 x21; subjudul y75; kolom cari 348x41 di x21
/// y102; tiga pil filter 83/117/132 px di x20/x111/x237 y157 h33; "Tanaman
/// Aktif" y207; kartu 350x141 di y232/388/544; tombol 241x48 di x124 y710;
/// pita putih bawah y829..897.
///
/// Keadaan kosong memakai ilustrasi hasil potong PNG resmi
/// (`assets/images/garden/empty_garden.png`, 210x210 di x90 y285).
class KebunSayaScreen extends StatefulWidget {
  const KebunSayaScreen({super.key, this.plantService});

  final PlantService? plantService;

  @override
  State<KebunSayaScreen> createState() => _KebunSayaScreenState();
}

class _KebunSayaScreenState extends State<KebunSayaScreen> {
  late final PlantService _plants = widget.plantService ?? PlantService();

  final _cari = TextEditingController();

  List<Plant> _semua = const [];
  bool _memuat = true;
  String? _galat;
  int _filter = 0; // 0 Semua, 1 Siap Panen, 2 Perlu Perhatian

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _galat = null;
    });
    try {
      final rows = await _plants.list(status: 'aktif');
      if (!mounted) return;
      setState(() {
        _semua = rows;
        _memuat = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _memuat = false;
        _semua = const [];
        _galat = e.statusCode == 401
            ? 'Sesi berakhir. Masuk ulang untuk memuat kebunmu.'
            : 'Tidak dapat memuat tanaman. ${e.message}';
      });
    }
  }

  List<Plant> get _tampil {
    final kata = _cari.text.trim().toLowerCase();
    var rows = _semua;
    if (_filter == 1) {
      // Siap panen: tujuh hari terakhir sebelum estimasi.
      rows = rows.where((p) => (p.daysToHarvest ?? 99) <= 7).toList();
    } else if (_filter == 2) {
      // Perlu perhatian: estimasi panen belum diketahui, jadi tanaman tidak
      // bisa dijadwalkan panennya.
      rows = rows.where((p) => p.daysToHarvest == null).toList();
    }
    if (kata.isNotEmpty) {
      rows = rows
          .where((p) =>
              p.name.toLowerCase().contains(kata) ||
              p.variety.toLowerCase().contains(kata))
          .toList();
    }
    return rows;
  }

  Future<void> _tambah() async {
    final dibuat =
        await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => TambahTanamanScreen(plantService: _plants),
    ));
    if (dibuat == true) _muat();
  }

  Future<void> _bukaDetail(Plant plant) async {
    await Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => DetailTanamanScreen(plant: plant, plantService: _plants),
    ));
    if (mounted) _muat();
  }

  @override
  Widget build(BuildContext context) {
    final rows = _tampil;
    final kosong = !_memuat && rows.isEmpty;

    return Scaffold(
      backgroundColor: DColor.bgGarden,
      body: DesignCanvas(
        width: 390,
        height: 898,
        children: [
          DBack(x: 21, y: 46, bgColor: const Color(0xFFE7F1EB), bgSize: 34),
          const DText('Kebun Saya',
              x: 62, y: 46, width: 220, size: 21, weight: FontWeight.w700),
          const DText('Pantau pertumbuhan tanamanmu',
              x: 62, y: 75, width: 260, size: 10.5, color: DColor.paleText),

          // Kolom cari.
          DBox(
            x: 21,
            y: 102,
            width: 348,
            height: 41,
            radius: 14,
            child: Row(
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 13, right: 8),
                  child: Icon(Icons.search, size: 16, color: DColor.inkSoft),
                ),
                Expanded(
                  child: TextField(
                    controller: _cari,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(fontSize: 12, color: DColor.ink),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'Cari',
                      hintStyle:
                          TextStyle(fontSize: 12, color: DColor.inkSoft),
                      contentPadding: EdgeInsets.only(top: 12, bottom: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Tiga pil filter.
          for (var i = 0; i < 3; i++)
            _FilterPill(
              label: const ['Semua', 'Siap Panen', 'Perlu Perhatian'][i],
              x: [20.0, 111.0, 237.0][i],
              width: [83.0, 117.0, 132.0][i],
              aktif: _filter == i,
              onTap: () => setState(() => _filter = i),
            ),

          const DText('Tanaman Aktif',
              x: 20, y: 207, width: 200, size: 12.5, weight: FontWeight.w700),
          DText('${rows.length} tanaman',
              x: 250,
              y: 209,
              width: 120,
              align: TextAlign.right,
              size: 9.5,
              color: DColor.inkSoft),

          if (_memuat)
            const DText('Memuat tanaman…',
                x: 20, y: 246, width: 350, size: 11, color: DColor.body)
          else if (_galat != null) ...[
            DText(_galat!,
                x: 24,
                y: 300,
                width: 342,
                align: TextAlign.center,
                size: 11,
                maxLines: 3,
                lineHeight: 1.4,
                color: DColor.body),
            DButton(
              x: 110,
              y: 380,
              width: 170,
              height: 42,
              radius: 21,
              fontSize: 11.5,
              label: 'Coba Lagi',
              onPressed: _muat,
            ),
          ] else if (kosong) ...[
            // Keadaan kosong dari `kebun saya 2.png`.
            Positioned(
              left: 90,
              top: 285,
              width: 210,
              height: 210,
              child: Image.asset('assets/images/garden/empty_garden.png',
                  fit: BoxFit.contain),
            ),
            const DText('Belum Ada Tanaman',
                x: 20,
                y: 522,
                width: 350,
                align: TextAlign.center,
                size: 16,
                weight: FontWeight.w700,
                color: DColor.inkDeep),
            const DText('Kebunmu masih kosong.',
                x: 20,
                y: 551,
                width: 350,
                align: TextAlign.center,
                size: 11.5,
                color: DColor.body),
            const DText('Yuk, tambahkan tanaman pertamamu!',
                x: 20,
                y: 567,
                width: 350,
                align: TextAlign.center,
                size: 11.5,
                color: DColor.body),
            DButton(
              x: 83,
              y: 601,
              width: 224,
              height: 46,
              radius: 23,
              fontSize: 12.5,
              label: 'Tambah Tanaman',
              onPressed: _tambah,
            ),
          ] else ...[
            // Kartu digulir di area tetap 462 px supaya desain 3 kartu tetap
            // sama, tetapi semua tanaman pengguna tetap bisa dijangkau.
            Positioned(
              left: 20,
              top: 232,
              width: 350,
              height: 462,
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: rows.length,
                separatorBuilder: (_, __) => const SizedBox(height: 15),
                itemBuilder: (_, i) => _PlantCard(
                  plant: rows[i],
                  onTap: () => _bukaDetail(rows[i]),
                ),
              ),
            ),
          ],

          // Desain `kebun saya 2.png` (kosong) hanya punya satu CTA di y601;
          // tombol bawah y710 milik desain berisi. Menampilkan keduanya =
          // dua tombol "Tambah Tanaman" (UI-GARD-002).
          if (!kosong)
            DButton(
              x: 124,
              y: 710,
              width: 241,
              height: 48,
              radius: 24,
              fontSize: 12,
              label: 'Tambah Tanaman',
              onPressed: _tambah,
            ),

        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.x,
    required this.width,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final double x;
  final double width;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Positioned(
        left: x,
        top: 157,
        width: width,
        height: 33,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: aktif ? DColor.green : Colors.white,
              borderRadius: BorderRadius.circular(16.5),
            ),
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1,
                  fontWeight: aktif ? FontWeight.w600 : FontWeight.w500,
                  color: aktif ? Colors.white : DColor.label,
                ),
              ),
            ),
          ),
        ),
      );
}

class _PlantCard extends StatelessWidget {
  const _PlantCard({required this.plant, required this.onTap});

  final Plant plant;
  final VoidCallback onTap;

  static const _thumbs = [
    'assets/images/garden/thumb_selada.png',
    'assets/images/garden/thumb_pakcoy.png',
    'assets/images/garden/thumb_kangkung.png',
  ];

  @override
  Widget build(BuildContext context) {
    final stems = plant.name.toLowerCase();
    final thumb = stems.contains('pakcoy')
        ? _thumbs[1]
        : stems.contains('kangkung')
            ? _thumbs[2]
            : _thumbs[0];
    final persen = plant.progressPercent > 0
        ? plant.progressPercent
        : (plant.harvestDays != null && plant.harvestDays! > 0
            ? (plant.ageInDays / plant.harvestDays! * 100).round().clamp(0, 100)
            : 0);
    final tahapPanen = plant.stage.toLowerCase() == 'panen';
    final badgeBg =
        tahapPanen ? const Color(0xFFFFF3DF) : const Color(0xFFE5F4E9);
    final badgeInk =
        tahapPanen ? const Color(0xFF5A3D0B) : const Color(0xFF167B5B);

    return SizedBox(
      width: 350,
      height: 141,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              children: [
                Positioned(
                  left: 12,
                  top: 12,
                  width: 104,
                  height: 117,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(thumb, fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  left: 130,
                  top: 20,
                  width: 204,
                  child: Text(
                    '${plant.name} ${plant.variety}'.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        color: DColor.inkDeep),
                  ),
                ),
                Positioned(
                  left: 130,
                  top: 39,
                  child: Container(
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(plant.stage,
                        style: TextStyle(
                            fontSize: 9.5,
                            height: 1.1,
                            fontWeight: FontWeight.w600,
                            color: badgeInk)),
                  ),
                ),
                const Positioned(
                  left: 130,
                  top: 71,
                  width: 200,
                  child: Text('Umur tanaman',
                      style: TextStyle(
                          fontSize: 9, height: 1.1, color: DColor.muted)),
                ),
                Positioned(
                  left: 130,
                  top: 86,
                  width: 200,
                  child: Text('${plant.ageInDays} hari',
                      style: const TextStyle(
                          fontSize: 12,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                          color: DColor.inkDeep)),
                ),
                const Positioned(
                  left: 130,
                  top: 108,
                  width: 200,
                  child: Text('Progres panen',
                      style: TextStyle(
                          fontSize: 9, height: 1.1, color: DColor.muted)),
                ),
                Positioned(
                  left: 130,
                  top: 108,
                  width: 195,
                  child: Text('$persen%',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                          fontSize: 10.5,
                          height: 1.1,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF167B5B))),
                ),
                Positioned(
                  left: 130,
                  top: 122,
                  width: 195,
                  height: 5,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9EFE9),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: persen / 100,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFF15966F),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
