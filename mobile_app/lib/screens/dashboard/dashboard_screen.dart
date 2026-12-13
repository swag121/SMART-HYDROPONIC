import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/device.dart';
import '../../models/sensor_data.dart';
import '../../services/device_service.dart';
import '../../services/sensor_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/design_canvas.dart';
import '../garden/tambah_tanaman_screen.dart';

/// Beranda sesuai kanvas desain resmi.
///
/// Acuan: `beranda.png` (kosong) dan `kebun marry.png` (terisi). Semua x/y di
/// bawah adalah piksel desain 412x921 hasil pengukuran PNG; angka bertanda
/// "ukur" berasal dari pita piksel/OCR, bukan perkiraan.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.sensorService, this.deviceService});

  final SensorService? sensorService;
  final DeviceService? deviceService;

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
  bool _failed = false;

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
      _failed = false;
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
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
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
            else if (_failed)
              ..._failedState()
            else if (_devices.isEmpty)
              ..._emptyState()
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
              fontSize: 15,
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

  List<Widget> _loadingState() => [
        _text('Beranda', 36, 79, 22,
            color: AppColors.headingGreen,
            weight: FontWeight.w700,
            width: 200),
        _text('Memuat data kebun...', 63, 470, 14,
            color: AppColors.emptyBody, width: 290, align: TextAlign.center),
      ];

  List<Widget> _failedState() => [
        _text('Beranda', 36, 79, 22,
            color: AppColors.headingGreen,
            weight: FontWeight.w700,
            width: 200),
        _text('Gagal menyinkronkan data', 63, 466, 19,
            color: AppColors.headingGreen,
            weight: FontWeight.w700,
            width: 290,
            align: TextAlign.center),
        _text(
            'Kami tidak dapat mengambil data terbaru dari kebunmu.\nSilakan coba lagi.',
            63,
            517,
            14,
            color: AppColors.emptyBody,
            width: 290,
            align: TextAlign.center,
            lineHeight: 1.45,
            maxLines: 2),
        _pillButton(
          label: 'Coba Lagi',
          x: 61,
          y: 591,
          w: 290,
          h: 55,
          fill: AppColors.buttonPrimary,
          ink: Colors.white,
          onTap: _load,
        ),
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
      _text('Selamat datang', 34, 51, 13,
          color: AppColors.inkMuted, width: 300),
      _text(device.name, 35, 75, 20,
          color: AppColors.inkLink, weight: FontWeight.w700, width: 300),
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
      _text(device.name, 86, 754, 13,
          color: AppColors.inkStrong, weight: FontWeight.w600, width: 220),
      _text(
          device.isOnline
              ? 'Terhubung${device.ipAddress == null ? '' : ' ${device.ipAddress}'}'
              : 'Tidak terhubung',
          86,
          775,
          12,
          color: AppColors.inkMuted,
          width: 220),
      _text(
          device.lastSeen == null
              ? 'Belum pernah terhubung'
              : 'Terakhir online ${DateFormat('dd/MM HH:mm').format(device.lastSeen!.toLocal())}',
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

/// Sel nilai sensor di dalam kartu "Kondisi air".
///
/// Label di y pita, nilai 28 px mulai 20 px di bawah label (ukur: label
/// y216..227, nilai y236..258).
class _SensorCell extends StatelessWidget {
  const _SensorCell(this.label, this.value, this.unit, this.x, this.y);

  final String label;
  final String value;
  final String? unit;
  final double x;
  final double y;

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Positioned(
        left: x,
        top: y - 13 * 0.22,
        width: 160,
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
