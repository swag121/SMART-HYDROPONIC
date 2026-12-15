import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/device.dart';
import '../../models/sensor_data.dart';
import '../../services/api_client.dart';
import '../../services/device_service.dart';
import '../../services/sensor_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/design_canvas.dart';
import '../garden/tambah_tanaman_screen.dart';
import '../settings/panduan_bantuan_screen.dart';

/// Beranda sesuai kanvas desain resmi.
///
/// Acuan: `beranda.png` (kosong) dan `kebun marry.png` (terisi). Semua x/y di
/// bawah adalah piksel desain 412x921 hasil pengukuran PNG; angka bertanda
/// "ukur" berasal dari pita piksel/OCR, bukan perkiraan.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.sensorService,
    this.deviceService,
    this.userName,
  });

  final SensorService? sensorService;
  final DeviceService? deviceService;

  /// Nama pengguna untuk sapaan desain ("Selamat pagi, Mary"). Null = belum
  /// diketahui, dan sapaan tetap ditampilkan tanpa nama.
  final String? userName;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final SensorService _sensorService =
      widget.sensorService ?? SensorService();
  late final DeviceService _deviceService =
      widget.deviceService ?? DeviceService();

  List<Device> _devices = const [];
  SensorData? _latest;
  bool _loading = true;

  /// Galat muat terakhir. `null` = tidak ada galat.
  ///
  /// `statusCode == null` berarti tidak ada respons HTTP sama sekali (koneksi
  /// gagal) — itu satu-satunya dasar layar "tidak ada koneksi internet".
  ApiException? _error;

  /// Waktu sukses muat terakhir di sesi ini; dipakai label "Terakhir sinkron".
  DateTime? _lastSyncedAt;

  /// Tinggi kanvas = 921 px desain dikurangi bilah navigasi 84 px.
  static const double _canvasHeight = 921 - 84;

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
      final devices = await _deviceService.list();
      // Pembacaan harus dari perangkat pertama yang ditampilkan, bukan
      // pembacaan terbaru seluruh kebun.
      final latest = devices.isEmpty
          ? null
          : await _sensorService.getLatestReading(deviceId: devices.first.id);
      if (!mounted) return;
      setState(() {
        _devices = devices;
        _latest = latest;
        _lastSyncedAt = DateTime.now();
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      // Data lama sengaja tidak dibuang: refresh gagal bukan alasan menghapus
      // angka yang memang pernah dimuat di sesi ini.
      setState(() {
        _error = error;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = ApiException('Tidak dapat terhubung ke server');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: RefreshIndicator(
        color: AppColors.buttonPrimary,
        onRefresh: _load,
        child: DesignCanvas(
          height: _canvasHeight,
          children: [
            if (_loading)
              ..._loadingState()
            else if (_error != null)
              ...(_devices.isEmpty && _error!.statusCode == null
                  // Tanpa respons HTTP dan tanpa data: benar-benar offline.
                  ? _noInternetState()
                  : _syncFailedState())
            else if (_devices.isEmpty)
              ..._emptyState()
            else if (!_devices.first.isOnline)
              ..._offlineState(_devices.first)
            else
              ..._filledState(_devices.first),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------- teks/aksi

  /// Satu baris teks pada y pita desain.
  ///
  /// Kotak teks diberi tinggi 1,0 x fontSize sehingga titik atas glyph jatuh di
  /// `y + 0,22 x fontSize`; karena itu y pita digeser 0,22 x fontSize.
  Widget _text(
    String value,
    double x,
    double y,
    double size, {
    Color color = AppColors.inkStrong,
    FontWeight weight = FontWeight.w400,
    double width = 340,
    TextAlign align = TextAlign.left,
    double lineHeight = 1.0,
    int maxLines = 1,
  }) {
    return DesignAt(
      x: x,
      y: y - size * 0.22,
      width: width,
      height: size * lineHeight * maxLines + 4,
      child: Text(
        value,
        maxLines: maxLines,
        textAlign: align,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: size,
          height: lineHeight,
          color: color,
          fontWeight: weight,
        ),
      ),
    );
  }

  Widget _pillButton({
    required String label,
    required double x,
    required double y,
    required double w,
    required double h,
    required Color fill,
    required Color ink,
    Color? outline,
    double fontSize = 15,
    VoidCallback? onTap,
  }) {
    return DesignAt(
      x: x,
      y: y,
      width: w,
      height: h,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(h / 2),
            border:
                outline == null ? null : Border.all(color: outline, width: 1.5),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: fontSize,
              height: 1,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(double x, double y, double w, double h, Color fill) => DesignAt(
        x: x,
        y: y,
        width: w,
        height: h,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(26), // ukur: radius kartu 26
          ),
        ),
      );

  // ----------------------------------------------------------------- keadaan

  /// `beranda 2.png`: kerangka skeleton + teks "Memuat data kebun," di bawah.
  /// Pita diukur dari PNG (412x921): blok-blok samar lalu teks di y763.
  List<Widget> _loadingState() => [
        for (final band in const [
          [82.0, 101.0],
          [117.0, 124.0],
          [154.0, 294.0],
          [323.0, 398.0],
          [426.0, 589.0],
          [611.0, 668.0],
          [688.0, 745.0],
        ])
          DesignAt(
            x: 35,
            y: band[0],
            width: 341,
            height: band[1] - band[0],
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.skeleton,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        _text('Memuat data kebun,', 61, 763, 13,
            color: AppColors.emptyBody, width: 290, align: TextAlign.center),
      ];

  /// `Beranda · Kebun Mary.png`: server menjawab galat, atau refresh gagal.
  ///
  /// Kode yang ditampilkan berasal dari respons sebenarnya (`HTTP-<status>`),
  /// bukan kode karangan. Tanpa respons HTTP sama sekali, baris kode diganti
  /// "Tidak dapat terhubung".
  List<Widget> _syncFailedState() {
    final code = _error?.statusCode;
    final synced = _lastSyncedAt;
    final punyaData = _devices.isNotEmpty;
    return [
      // Kartu putih + ilustrasi: diukur dari PNG (kartu y227-626, gambar
      // 150..261 x 271..382).
      _card(31, 227, 349, 400, AppColors.surface),
      // Ilustrasi galat: potongan PNG resmi 150..261 x 271..382 di atas kartu
      // putih (latar potongan juga putih).
      DesignAt(
        x: 150,
        y: 271,
        width: 112,
        height: 112,
        child: Image.asset('assets/images/dashboard/illus_sync_failed.png',
            fit: BoxFit.contain),
      ),
      _text('Beranda', 43, 182, 18,
          color: AppColors.headingGreen,
          weight: FontWeight.w700,
          width: 200),
      _text('Gagal menyinkronkan data', 61, 415, 20,
          color: AppColors.headingGreen,
          weight: FontWeight.w700,
          width: 290,
          align: TextAlign.center),
      _text(
          'Kami tidak dapat mengambil data terbaru\ndari kebunmu. Silakan coba lagi.',
          61,
          447,
          13,
          color: AppColors.emptyBody,
          width: 290,
          align: TextAlign.center,
          lineHeight: 1.38,
          maxLines: 2),
      // Chip kode: PNG y491-516, x135-276, isi #F3F1EA.
      DesignAt(
        x: 135,
        y: 491,
        width: 141,
        height: 25,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.codeChip,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Center(
            child: Text(
              code == null ? 'Tidak dapat terhubung' : 'Kode: HTTP-$code',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 11, height: 1, color: AppColors.emptyBody),
            ),
          ),
        ),
      ),
      _pillButton(
        label: 'Coba Lagi',
        x: 61,
        y: 539,
        w: 289,
        h: 49,
        fill: AppColors.buttonPrimary,
        ink: Colors.white,
        onTap: _load,
      ),
      DesignAt(
        x: 61,
        y: 596,
        width: 290,
        height: 26,
        child: Center(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const PanduanBantuanScreen(),
            )),
            child: Text('Hubungi Bantuan',
                style: TextStyle(
                    fontSize: 12,
                    height: 1,
                    color: AppColors.inkLink,
                    fontWeight: FontWeight.w600)),
          ),
        ),
      ),
      if (punyaData) ...[
        // Kotak catatan krem: PNG y647-702, teks #7A4B05 di y664 & y680.
        _card(31, 647, 349, 55, AppColors.bannerFill),
        _text('Menampilkan data tersimpan', 61, 664, 12,
            color: AppColors.noteInk, width: 290, align: TextAlign.center),
        _text(
            synced == null
                ? 'Terakhir sinkron --'
                : 'Terakhir sinkron hari ini, ${DateFormat('HH:mm').format(synced)}',
            61,
            680,
            11,
            color: AppColors.noteInk,
            width: 290,
            align: TextAlign.center),
      ],
    ];
  }

  /// `Beranda · Kebun Mary-1.png`: perangkat terdaftar tapi tidak online.
  List<Widget> _offlineState(Device device) {
    final since = device.lastSeen?.toLocal();
    final readAt = _latest?.recordedAt?.toLocal();
    return [
      _text(device.name, 36, 143, 20,
          color: AppColors.inkLink, weight: FontWeight.w700, width: 340),
      _text('SmartHydro Kebun', 36, 169, 12,
          color: AppColors.inkMuted, width: 300),
      DesignAt(
        x: 33,
        y: 196,
        width: 346,
        height: 98,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.bannerFill,
            border: Border.all(color: AppColors.bannerBorder, width: 1.5),
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      DesignAt(
        x: 56,
        y: 212,
        width: 26,
        height: 26,
        child: Icon(Icons.wifi_off, size: 24, color: AppColors.bannerInk),
      ),
      _text('Perangkat offline', 96, 215, 15,
          color: AppColors.inkStrong, weight: FontWeight.w700, width: 240),
      _text(
          since == null
              ? 'Perangkat belum pernah terhubung.'
              : 'Terputus sejak ${DateFormat('HH:mm').format(since)}. Data yang tampil\nbelum diperbarui.',
          96,
          234,
          11.5,
          color: AppColors.inkMuted,
          width: 264,
          lineHeight: 1.35,
          maxLines: 2),
      _pillButton(
        label: 'Periksa Koneksi',
        x: 53,
        y: 267,
        w: 112,
        h: 26,
        fill: AppColors.bannerInk,
        ink: Colors.white,
        fontSize: 11,
        onTap: _load,
      ),
      _card(31, 326, 349, 96, AppColors.staleCard),
      _text('pH Larutan', 48, 328, 12,
          color: AppColors.inkMuted, width: 200),
      _text(_fmt(_latest?.ph, 1), 48, 352, 26,
          color: _latest?.ph == null ? AppColors.inkMuted : AppColors.inkStrong,
          weight: FontWeight.w700,
          width: 160),
      _text(
          readAt == null
              ? 'Terakhir --'
              : 'Terakhir ${DateFormat('HH:mm').format(readAt)}',
          89,
          408,
          10,
          color: AppColors.inkMuted,
          width: 250),
      _card(31, 455, 349, 70, AppColors.staleCard),
      _SensorCell('Suhu', _fmt(_latest?.waterTemp, 1), '°C', 167, 473,
          width: 110),
      _SensorCell('Level air', '--', null, 288, 473, width: 100),
      _card(31, 562, 349, 150, Colors.white),
      _text('Kontrol Perangkat', 48, 581, 15,
          color: AppColors.inkStrong, weight: FontWeight.w600, width: 240),
      ..._offlineControlRow(
          'assets/images/dashboard/ctrl_pompa.png', 'Pompa Nutrisi', 612),
      ..._offlineControlRow(
          'assets/images/dashboard/ctrl_lampu.png', 'Lampu Grow', 648),
      _text('Kontrol aktif kembali saat perangkat online.', 48, 682, 11,
          color: AppColors.inkMuted, width: 300),
    ];
  }

  /// Baris kontrol tanpa status palsu: perangkat tidak mengirim keadaan
  /// aktuator, jadi yang ditampilkan garis "—", bukan sakelar mati.
  List<Widget> _offlineControlRow(String icon, String label, double y) => [
        DesignAt(
          x: 48,
          y: y,
          width: 20,
          height: 20,
          child: Image.asset(icon, fit: BoxFit.contain),
        ),
        _text(label, 88, y + 2, 13,
            color: AppColors.inkStrong, weight: FontWeight.w600, width: 200),
        _text('—', 320, y + 2, 13,
            color: AppColors.inkMuted, width: 40, align: TextAlign.right),
      ];

  /// `Beranda · Kebun Mary-2.png`: tidak ada respons HTTP sama sekali.
  List<Widget> _noInternetState() => [
        // Ilustrasi: dipotong dari PNG resmi (128..283 x 152..307), latar
        // kremnya sama dengan latar layar jadi menyatu tanpa edit.
        DesignAt(
          x: 128,
          y: 152,
          width: 155,
          height: 155,
          child: Image.asset('assets/images/dashboard/illus_no_internet.png',
              fit: BoxFit.contain),
        ),
        _text('Tidak ada koneksi internet', 61, 337, 20,
            color: AppColors.headingGreen,
            weight: FontWeight.w700,
            width: 290,
            align: TextAlign.center),
        _text('Periksa Wi-Fi atau data seluler mu, lalu\ncoba lagi.', 61, 372, 13,
            color: AppColors.emptyBody,
            width: 290,
            align: TextAlign.center,
            lineHeight: 1.35,
            maxLines: 2),
        _pillButton(
          label: 'Coba Lagi',
          x: 61,
          y: 428,
          w: 290,
          h: 50,
          fill: AppColors.buttonPrimary,
          ink: Colors.white,
          onTap: _load,
        ),
        _text('Coba langkah berikut', 47, 528, 13,
            color: AppColors.inkStrong, weight: FontWeight.w600, width: 260),
        for (var i = 0; i < 3; i++)
          ..._stepRow(i, const [
            'Nyalakan Wi-Fi atau data seluler',
            'Matikan mode pesawat',
            'Dekatkan ke router lalu muat ulang',
          ][i], 555 + i * 28.0),
        DesignAt(
          x: 31,
          y: 760,
          width: 350,
          height: 32,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.darkBar,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  const Text('Menunggu koneksi...',
                      style: TextStyle(
                          fontSize: 11.5, height: 1, color: Colors.white)),
                  const Spacer(),
                  Text('Offline',
                      style: TextStyle(
                          fontSize: 11.5,
                          height: 1,
                          color: AppColors.darkBarMuted)),
                ],
              ),
            ),
          ),
        ),
      ];

  List<Widget> _stepRow(int index, String text, double y) => [
        DesignAt(
          x: 44,
          y: y,
          width: 20,
          height: 20,
          child: DecoratedBox(
            decoration: const BoxDecoration(
                color: AppColors.softCard, shape: BoxShape.circle),
            child: Center(
              child: Text('${index + 1}',
                  style: const TextStyle(
                      fontSize: 11,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkStrong)),
            ),
          ),
        ),
        _text(text, 74, y + 3, 12.5,
            color: AppColors.inkMuted, width: 280),
      ];

  /// `beranda.png`: kanvas kosong saat belum ada perangkat.
  List<Widget> _emptyState() => [
        _text('Beranda', 36, 79, 22,
            color: AppColors.headingGreen,
            weight: FontWeight.w700,
            width: 200),
        _text('Selamat datang di SmartHydro', 35, 109, 13,
            color: AppColors.emptyBody, width: 300),
        DesignAt(
          x: 108,
          y: 219,
          width: 196, // ukur: ilustrasi x110..301, y221..428
          height: 212,
          child: Image.asset(
            'assets/images/dashboard/empty_garden.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
        _text('Belum ada perangkat', 103, 484, 19,
            color: AppColors.headingGreen,
            weight: FontWeight.w700,
            width: 206,
            align: TextAlign.center),
        _text(
            'Hubungkan perangkat SmartHydro pertamamu\nuntuk mulai memantau kebun dan tanamanmu.',
            63,
            521,
            14,
            color: AppColors.emptyBody,
            width: 290,
            align: TextAlign.center,
            lineHeight: 1.45,
            maxLines: 2),
        _pillButton(
          label: '+ Tambah Perangkat',
          x: 61,
          y: 591,
          w: 290,
          h: 55,
          fill: AppColors.buttonPrimary,
          ink: Colors.white,
          onTap: () => Navigator.pushNamed(context, '/device-connect'),
        ),
        _pillButton(
          label: 'Tambah Tanaman Manual',
          // Membuka form tanaman sungguhan (lihat screens/garden).
          x: 60,
          y: 660,
          w: 292,
          h: 56,
          fill: AppColors.surface,
          ink: AppColors.buttonPrimaryInk,
          outline: AppColors.buttonOutline,
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const TambahTanamanScreen(),
          )),
        ),
      ];

  /// `kebun marry.png`: struktur beranda saat perangkat sudah terdaftar.
  List<Widget> _filledState(Device device) {
    final updated = _latest?.recordedAt;
    return [
      // PNG: "Selamat pagi, Mary" y50; nama kebun y75; tagline y112.
      _text(sapaanBeranda(DateTime.now(), widget.userName), 34, 51, 13,
          color: AppColors.inkMuted, width: 300),
      _text(device.name, 35, 75, 20,
          color: AppColors.inkLink, weight: FontWeight.w700, width: 300),
      _text('Kebun kecil tumbuh bersama.', 35, 112, 12,
          color: AppColors.inkMuted, width: 300),
      _card(33, 136, 348, 222, AppColors.surface),
      // Kartu "Kondisi air" membuka Detail Sensor; sasaran ketuk tidak
      // mengubah gambar karena duduk di bawah teks kartu.
      Positioned(
        left: 33,
        top: 136,
        width: 348,
        height: 222,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.pushNamed(
            context,
            '/sensor-detail',
            arguments: {'id': device.id, 'name': device.name},
          ),
        ),
      ),
      _text('Kondisi air', 54, 157, 16,
          color: AppColors.inkStrong, weight: FontWeight.w600, width: 200),
      _text(
          updated == null
              ? 'Belum ada data sensor'
              : 'Diperbarui ${DateFormat('HH:mm').format(updated.toLocal())}',
          53,
          180,
          12,
          color: AppColors.inkMuted,
          width: 260),
      _SensorCell('pH air', _fmt(_latest?.ph, 1), null, 53, 216),
      _SensorCell('Suhu air', _fmt(_latest?.waterTemp, 1), '°C', 53, 289),
      _SensorCell('Nutrisi', _fmt(_latest?.tds, 0, thousands: true), 'ppm', 217,
          216),
      _SensorCell('Level air', '--', null, 217, 289),
      _card(33, 374, 348, 176, AppColors.softCard),
      _text('Tanaman pertamamu', 91, 392, 16,
          color: AppColors.inkStrong,
          weight: FontWeight.w600,
          width: 232,
          align: TextAlign.center),
      _text(
          'Tambahkan tanaman untuk mendapatkan\npanduan nutrisi dan jadwal perawatan.',
          53,
          430,
          12,
          color: AppColors.inkMuted,
          width: 300,
          lineHeight: 1.45,
          maxLines: 2),
      _pillButton(
        label: 'Tambahkan tanaman',
        x: 53,
        y: 488,
        w: 308,
        h: 46,
        fill: AppColors.primary,
        ink: Colors.white,
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const TambahTanamanScreen(),
        )),
      ),
      _text('Kontrol cepat', 34, 559, 13,
          color: AppColors.inkStrong, weight: FontWeight.w600, width: 160),
      _text('Lihat semua', 316, 561, 11,
          color: AppColors.inkLink, width: 80),
      for (var i = 0; i < 4; i++)
        _controlTile(
          x: 35 + i * 90.0, // ukur: ubin 74 px di x=35/125/215/305
          icon: const [
            'assets/images/dashboard/ctrl_pompa.png',
            'assets/images/dashboard/ctrl_lampu.png',
            'assets/images/dashboard/ctrl_kipas.png',
            'assets/images/dashboard/ctrl_dosing.png',
          ][i],
          label: const ['Pompa', 'Lampu', 'Kipas', 'Dosing'][i],
        ),
      _card(32, 736, 348, 76, AppColors.surface),
      DesignAt(
        x: 48,
        y: 760,
        width: 26,
        height: 26,
        child: Image.asset('assets/images/dashboard/device_leaf.png',
            fit: BoxFit.contain),
      ),
      // PNG: "SmartHydro" y754, "Terhubung <kebun>" y775, status y791.
      _text('SmartHydro', 86, 754, 12,
          color: AppColors.inkMuted, width: 220),
      _text(
          device.isOnline
              ? 'Terhubung ${device.name}'
              : 'Belum terhubung',
          86,
          775,
          12,
          color: AppColors.inkStrong,
          width: 220),
      _text(
          device.isOnline
              ? 'Siap menerima pengaturan'
              : (device.lastSeen == null
                  ? 'Belum pernah terhubung'
                  : 'Terakhir online ${DateFormat('dd/MM HH:mm').format(device.lastSeen!.toLocal())}'),
          86,
          791,
          12,
          color: AppColors.inkMuted,
          width: 220),
    ];
  }

  Widget _controlTile({
    required double x,
    required String icon,
    required String label,
  }) =>
      DesignAt(
        x: x,
        y: 590,
        width: 74,
        height: 88,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Image.asset(icon, width: 20, height: 20, fit: BoxFit.contain),
              const SizedBox(height: 8),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkStrong)),
              const SizedBox(height: 6),
              const Text('--',
                  style: TextStyle(
                      fontSize: 11, height: 1, color: AppColors.inkMuted)),
            ],
          ),
        ),
      );

  String _fmt(double? value, int digits, {bool thousands = false}) {
    if (value == null) return '--';
    if (!thousands) return value.toStringAsFixed(digits);
    final raw = value.toStringAsFixed(0);
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      if (i > 0 && (raw.length - i) % 3 == 0) buffer.write('.');
      buffer.write(raw[i]);
    }
    return buffer.toString();
  }
}

/// Sapaan beranda sesuai desain `kebun marry.png` ("Selamat pagi, Mary").
///
/// Tanpa nama, sapaan tetap ditampilkan tanpa koma — bukan nama karangan.
String sapaanBeranda(DateTime waktu, String? nama) {
  final jam = waktu.hour;
  final bagian = jam >= 4 && jam < 11
      ? 'pagi'
      : jam < 15
          ? 'siang'
          : jam < 19
              ? 'sore'
              : 'malam';
  final sapaan = 'Selamat $bagian';
  return nama == null || nama.isEmpty ? sapaan : '$sapaan, $nama';
}

/// Sel nilai sensor di dalam kartu "Kondisi air".
///
/// Label di y pita, nilai 28 px mulai 20 px di bawah label (ukur: label
/// y216..227, nilai y236..258).
class _SensorCell extends StatelessWidget {
  const _SensorCell(this.label, this.value, this.unit, this.x, this.y,
      {this.width = 160});

  final String label;
  final String value;
  final String? unit;
  final double x;
  final double y;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Positioned(
        left: x,
        top: y - 13 * 0.22,
        width: width,
        height: 20,
        child: Text(label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 13, height: 1, color: AppColors.inkMuted)),
      ),
      Positioned(
        left: x,
        top: y + 20 - 28 * 0.22,
        height: 36,
        child: Text.rich(
          TextSpan(children: [
            TextSpan(
              text: value,
              style: TextStyle(
                fontSize: 28,
                height: 1,
                fontWeight: FontWeight.w700,
                color: value == '--' ? AppColors.inkMuted : AppColors.inkStrong,
              ),
            ),
            if (unit != null && value != '--')
              TextSpan(
                text: ' $unit',
                style: const TextStyle(
                    fontSize: 11, height: 1, color: AppColors.inkMuted),
              ),
          ]),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ]);
  }
}
