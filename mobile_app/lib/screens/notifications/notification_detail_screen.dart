import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/app_notification.dart';
import '../../models/device.dart';
import '../../models/sensor_data.dart';
import '../../models/sensor_threshold.dart';
import '../../services/api_client.dart';
import '../../services/device_service.dart';
import '../../services/notification_service.dart';
import '../../services/sensor_service.dart';
import '../../services/token_store.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';
import '../../widgets/pump_off_dialog.dart';
import '../tabs/kontrol_tab_screen.dart';

/// `detail peringatan.png` (412x921). Isi berasal dari server: notifikasi
/// (`GET /notifications/{id}`), perangkat (`GET /devices`), pembacaan terakhir
/// (`GET /sensor-readings`) dan ambang (`GET /devices/{id}/sensor-settings`).
/// Bagian tanpa data tampil "--", bukan angka contoh.
class NotificationDetailScreen extends StatefulWidget {
  const NotificationDetailScreen({
    super.key,
    this.notificationService,
    this.notificationId,
    this.deviceService,
    this.sensorService,
  });

  final NotificationService? notificationService;
  final int? notificationId;
  final DeviceService? deviceService;
  final SensorService? sensorService;

  @override
  State<NotificationDetailScreen> createState() =>
      _NotificationDetailScreenState();
}

class _NotificationDetailScreenState extends State<NotificationDetailScreen> {
  late final NotificationService _notif =
      widget.notificationService ?? NotificationService();
  late final DeviceService _devices = widget.deviceService ?? DeviceService();
  late final SensorService _sensors = widget.sensorService ?? SensorService();

  AppNotification? _item;
  String? _namaPerangkat;
  SensorData? _terakhir;
  SensorThreshold? _ambang;
  bool _memuat = true;
  String? _galat;
  int? _id;

  @override
  void initState() {
    super.initState();
    _id = widget.notificationId;
    if (_id != null) _muat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_id != null) return;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args['id'] is int) {
      _id = args['id'] as int;
      _muat();
    } else {
      _memuat = false;
    }
  }

  /// Nama sensor dari `alert_key` ("ph.high" -> ph).
  String get _sensor {
    final key = _item?.alertKey;
    if (key == null || key.isEmpty) return '';
    return key.split('.').first;
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _galat = null;
    });

    try {
      var item = await _notif.show(_id!);
      if (!mounted) return;
      setState(() => _item = item);

      // Dibuka berarti dibaca; gagal menandai tidak menggagalkan tampilan.
      if (!item.isRead) {
        try {
          item = await _notif.markRead(item.id);
          if (mounted) setState(() => _item = item);
        } catch (_) {}
      }

      // Data pelengkap: kegagalan satu sumber tidak menggagalkan layar.
      final deviceId = item.deviceId;
      if (deviceId != null) {
        try {
          final daftar = await _devices.list();
          if (mounted) {
            _namaPerangkat = daftar
                .where((Device d) => d.id == deviceId)
                .map((Device d) => d.name)
                .firstOrNull;
          }
        } catch (_) {}

        try {
          final riwayat =
              await _sensors.getHistory(deviceId: deviceId, limit: 1);
          if (riwayat.isNotEmpty) _terakhir = riwayat.first;
        } catch (_) {}

        try {
          final s = _sensor;
          if (s.isNotEmpty) _ambang = (await _sensors.getThresholds(deviceId))[s];
        } catch (_) {}
      }

      if (!mounted) return;
      setState(() => _memuat = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _galat = '$e';
        _memuat = false;
      });
    }
  }

  double? get _nilai {
    final d = _terakhir;
    if (d == null) return null;
    return switch (_sensor) {
      'ph' => d.ph,
      'tds' => d.tds,
      'temp' => d.waterTemp,
      _ => null,
    };
  }

  String get _labelSensor => switch (_sensor) {
        'ph' => 'pH',
        'tds' => 'Nutrisi',
        'temp' => 'Suhu',
        _ => 'Nilai',
      };

  String get _unitSensor => switch (_sensor) {
        'tds' => 'ppm',
        'temp' => '°C',
        _ => '',
      };

  String? get _statusNilai {
    final nilai = _nilai;
    final ambang = _ambang;
    if (nilai == null || ambang == null || !ambang.isConfigured) return null;
    if (nilai < ambang.min!) return 'Di bawah batas';
    if (nilai > ambang.max!) return 'Di atas batas';
    return 'Dalam rentang';
  }

  bool get _bahaya => _statusNilai == 'Di bawah batas' || _statusNilai == 'Di atas batas';

  String _format(double? v, {int desimal = 1}) =>
      v == null ? '--' : v.toStringAsFixed(desimal);

  Future<void> _matikanPompa() async {
    final deviceId = _item?.deviceId;
    if (deviceId == null) return;
    if (!await showPumpOffDialog(context)) return;
    if (!mounted) return;
    try {
      final hasil = await ApiClient().post(
        '/devices/$deviceId/control',
        body: {'command': 'pompa_off'},
        token: await SecureTokenStore().read(),
      );
      if (!mounted) return;
      // 202 hanya berarti masuk antrean; relay belum tentu berubah.
      _pesan(pesanPerintahKontrol(hasil));
    } catch (e) {
      if (!mounted) return;
      _pesan('Perintah gagal dikirim: $e');
    }
  }

  void _pesan(String teks) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(teks)));

  Future<void> _abaikan() async {
    final id = _id;
    if (id != null && _item?.isRead != true) {
      try {
        await _notif.markRead(id);
      } catch (_) {}
    }
    if (mounted) Navigator.maybePop(context);
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
        // Tanpa latar opak layar ini dirender transparan -> tampil hitam di
        // perangkat (UI-NOTIF-006).
        color: DColor.bg,
        child: DesignCanvas(
          height: 921,
          children: [
            DBack(x: 17.5, y: 103, onTap: () => Navigator.maybePop(context)),
            const DText('Detail Peringatan',
                x: 56, y: 112, size: 13, weight: FontWeight.w600,
                color: Color(0xFF263A30)),
            ..._isi(),
          ],
        ),
      );

  List<Widget> _isi() {
    if (_memuat) {
      return const [
        DText('Memuat peringatan...', x: 31, y: 200, size: 12),
      ];
    }
    if (_galat != null) {
      return [
        DBox(x: 31, y: 147, width: 349, height: 120),
        const DText('Peringatan tidak dapat dimuat', x: 47, y: 180, size: 14),
        DText(_galat!, x: 47, y: 205,
            width: 317, size: 10.5, color: DColor.muted, maxLines: 3),
      ];
    }

    if (_item == null) {
      return const [
        DText('Pilih peringatan dari daftar notifikasi untuk melihat detailnya.',
            x: 31, y: 200, width: 349, size: 12, maxLines: 3),
      ];
    }

    final item = _item!;
    final jam = item.createdAt?.toLocal();
    final meta = [
      if (jam != null)
        'Terdeteksi ${DateFormat('d MMM').format(jam)} '
            '${DateFormat('HH.mm').format(jam)}',
      if (_namaPerangkat != null) _namaPerangkat!,
    ].join(' · ');

    final nilai = _nilai;
    final status = _statusNilai;
    final ambang = _ambang;

    return [
      DBox(x: 31, y: 147, width: 349, height: 144, radius: 18),
      DBox(
        x: 47,
        y: 164,
        width: 78,
        height: 22,
        radius: 11,
        color: _bahaya ? const Color(0xFFFCE9E6) : DColor.panelSoft,
      ),
      DText(
        _bahaya ? 'BAHAYA' : 'INFORMASI',
        x: 47,
        y: 170,
        width: 78,
        size: 8.5,
        align: TextAlign.center,
        weight: FontWeight.w700,
        color: _bahaya ? const Color(0xFFC65348) : DColor.green,
      ),
      DText(item.title, x: 47, y: 197,
          width: 317, size: 17, weight: FontWeight.w700,
          color: DColor.inkDeep, maxLines: 2),
      DText(item.message, x: 47, y: 226,
          width: 317, size: 11.5, color: DColor.body,
          maxLines: 3, lineHeight: 1.45),
      DText(meta, x: 47, y: 266, width: 317, size: 10, color: DColor.muted),

      const DText('Data sensor', x: 31, y: 315, size: 12.5,
          weight: FontWeight.w700),
      const DText('Saat peringatan muncul',
          x: 200, y: 317, width: 181, align: TextAlign.right,
          size: 9.5, color: DColor.muted),
      DBox(x: 31, y: 337, width: 349, height: 111, radius: 18),
      const DText('NILAI TERDETEKSI',
          x: 48, y: 352, size: 8.5, color: DColor.muted, letterSpacing: 0.4),
      DText(_format(nilai, desimal: _sensor == 'tds' ? 0 : 1),
          x: 48, y: 372, size: 22, weight: FontWeight.w700,
          color: _bahaya ? const Color(0xFFC65348) : DColor.inkDeep),
      DText('$_labelSensor $_unitSensor'.trim(),
          x: 48, y: 405, size: 9, color: DColor.muted),
      if (status != null) ...[
        DBox(
          x: 48,
          y: 419,
          width: 120,
          height: 18,
          radius: 9,
          color: _bahaya ? const Color(0xFFFCE9E6) : DColor.panelSoft,
        ),
        DText(status, x: 48, y: 423,
            width: 120, align: TextAlign.center,
            size: 8.5, weight: FontWeight.w600,
            color: _bahaya ? const Color(0xFFC65348) : DColor.green),
      ],

      const DText('BATAS IDEAL',
          x: 210, y: 352, size: 8.5, color: DColor.muted, letterSpacing: 0.4),
      DText('Rentang $_labelSensor',
          x: 210, y: 372, size: 9.5, color: DColor.muted),
      DText(
        ambang != null && ambang.isConfigured
            ? '${_format(ambang.min)} - ${_format(ambang.max)}'
            : '--',
        x: 210, y: 392, size: 13, weight: FontWeight.w700,
        color: DColor.inkDeep,
      ),
      if (ambang == null || !ambang.isConfigured)
        const DText('Ambang belum diatur untuk perangkat ini',
            x: 210, y: 412, width: 160, size: 8.5,
            color: DColor.muted, maxLines: 2),

      const DText('Saran tindakan', x: 31, y: 471, size: 12.5,
          weight: FontWeight.w700),
      DBox(x: 31, y: 494, width: 349, height: 110, radius: 18),
      _langkah(
        1,
        512,
        _bahaya ? 'Periksa kondisi larutan' : 'Pantau kondisi kebun',
        _bahaya
            ? 'Ukur ulang $_labelSensor di tandon dan sesuaikan larutan nutrisi.'
            : 'Tidak ada tindakan mendesak; nilai masih dalam rentang ideal.',
      ),
      _langkah(2, 567, 'Catat dan pantau',
          'Ulangi pengukuran setelah penyesuaian agar nilai kembali ke batas ideal.'),

      const DText('Aksi cepat', x: 31, y: 627, size: 12.5,
          weight: FontWeight.w700),
      _chip(x: 30, y: 648, width: 168, teks: 'Matikan pompa',
          warna: const Color(0xFFFCE9E6), teksWarna: const Color(0xFFC65348),
          ikon: Icons.power_settings_new, onTap: _matikanPompa),
      _chip(x: 209, y: 648, width: 171, teks: 'Buka Kontrol',
          warna: const Color(0xFFEAF2EA), teksWarna: const Color(0xFF2F7651),
          ikon: Icons.add, onTap: _bukaKontrol),

      Positioned(
        left: 31,
        top: 718,
        width: 166,
        height: 47,
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFE4E8E1)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _abaikan,
            child: const Center(
              child: Text('Abaikan',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF263A30))),
            ),
          ),
        ),
      ),
      Positioned(
        left: 209,
        top: 719,
        width: 172,
        height: 46,
        child: Material(
          color: const Color(0xFF2F7651),
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            borderRadius: BorderRadius.circular(13),
            onTap: _abaikan,
            child: const Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check, size: 15, color: Colors.white),
                  SizedBox(width: 6),
                  Text('Selesai',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                ],
              ),
            ),
          ),
        ),
      ),
      const DText('Status peringatan dapat diperbarui dari halaman ini.',
          x: 31, y: 795, width: 349, size: 9.5, color: DColor.muted),
    ];
  }

  Widget _langkah(int nomor, double y, String judul, String isi) => Stack(
        children: [
          DBox(x: 48, y: y, width: 20, height: 20, radius: 10,
              color: DColor.panelSoft),
          DText('$nomor', x: 48, y: y + 4, width: 20, size: 9,
              align: TextAlign.center, weight: FontWeight.w700,
              color: DColor.green),
          DText(judul, x: 78, y: y + 1, width: 285, size: 11,
              weight: FontWeight.w600, color: DColor.inkDeep),
          DText(isi, x: 78, y: y + 16, width: 285, size: 9.5,
              color: DColor.muted, maxLines: 2, lineHeight: 1.35),
        ],
      );

  Widget _chip({
    required double x,
    required double y,
    required double width,
    required String teks,
    required Color warna,
    required Color teksWarna,
    required IconData ikon,
    required VoidCallback onTap,
  }) =>
      Positioned(
        left: x,
        top: y,
        width: width,
        height: 48,
        child: Material(
          color: warna,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(ikon, size: 14, color: teksWarna),
                const SizedBox(width: 6),
                Text(teks,
                    style: TextStyle(fontSize: 10.5,
                        fontWeight: FontWeight.w600, color: teksWarna)),
              ],
            ),
          ),
        ),
      );

  void _bukaKontrol() => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const KontrolTabScreen()),
      );
}

/// Pesan setelah `POST /devices/{id}/control`.
///
/// 202 hanya berarti perintah masuk antrean; jangan pernah mengklaim pompa
/// sudah mati sebelum perangkat mengirim acknowledgment.
String pesanPerintahKontrol(dynamic body) {
  final status = body is Map ? body['status'] : null;
  if (status == 'pending') {
    return 'Perintah dikirim. Menunggu konfirmasi perangkat — pompa belum tentu mati.';
  }
  return 'Perintah dikirim ke server. Status relay menunggu konfirmasi perangkat.';
}
