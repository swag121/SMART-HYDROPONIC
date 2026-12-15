import 'package:flutter/material.dart';

import '../../models/device.dart';
import '../../services/device_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';
import 'ganti_nama_perangkat_screen.dart';
import 'ganti_wifi_screen.dart';
import 'hapus_perangkat_screen.dart';
import 'update_firmware_screen.dart';

/// `detail perangkat.png` (412x921).
/// Terukur: tombol kembali bundar + judul y65..82 x77; kartu status 364x159
/// y128; kartu info 364x138 y303 (baris Wi-Fi/Sinyal/Baterai/Firmware);
/// judul bagian y462..477; kartu pengaturan 364x144 y496 (Ganti nama,
/// Ganti Wi-Fi, Update firmware); tautan bahaya y820..835; catatan y856..867.
///
/// Backend `devices` hanya menyimpan name/type/status/last_seen/ip/port, jadi
/// SSID, kekuatan sinyal, baterai, dan versi firmware ditulis "Belum
/// dilaporkan" — bukan angka karangan.
class DetailPerangkatScreen extends StatefulWidget {
  const DetailPerangkatScreen({
    super.key,
    required this.device,
    this.deviceService,
  });

  final Device device;
  final DeviceService? deviceService;

  @override
  State<DetailPerangkatScreen> createState() => _DetailPerangkatScreenState();
}

class _DetailPerangkatScreenState extends State<DetailPerangkatScreen> {
  late final DeviceService _devices = widget.deviceService ?? DeviceService();
  late Device _device = widget.device;
  bool _busy = false;

  Future<void> _rename() async {
    final name = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => GantiNamaPerangkatScreen(
          device: _device,
          deviceService: _devices,
        ),
      ),
    );
    if (name == null || name.isEmpty || name == _device.name || !mounted) return;

    setState(() {
      _device = Device(
        id: _device.id,
        name: name,
        type: _device.type,
        status: _device.status,
        lastSeen: _device.lastSeen,
        ipAddress: _device.ipAddress,
        port: _device.port,
      );
    });
    _toast('Nama perangkat disimpan.');
  }

  Future<void> _delete() async {
    final removed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => HapusPerangkatScreen(
          device: _device,
          deviceService: _devices,
        ),
      ),
    );
    if (removed != true || !mounted) return;
    Navigator.of(context).pop(true);
  }

  void _toast(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final online = _device.isOnline;
    return ColoredBox(
      color: DColor.bg,
      child: DesignCanvas(
        height: 921,
        children: [
          DBack(x: 28, y: 57, onTap: () => Navigator.of(context).pop()),
          const DText('Detail Perangkat',
              x: 77, y: 65, size: 18, weight: FontWeight.w700),

          // Kartu status
          const DBox(x: 24, y: 128, width: 364, height: 159),
          DIconBox(
            x: 42,
            y: 148,
            size: 44,
            asset: 'assets/images/kontrol/act_pompa.png',
          ),
          Positioned(
            left: 92,
            top: 150,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: online ? DColor.greenSoft : const Color(0xFFEFEFEA),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                online ? 'Online' : 'Offline',
                style: TextStyle(
                  fontSize: 9.5,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  color: online ? DColor.greenText : DColor.inkSoft,
                ),
              ),
            ),
          ),
          DText(_device.name, x: 42, y: 194, width: 320, size: 17,
              weight: FontWeight.w700),
          DText('ID. #${_device.id}', x: 42, y: 230, width: 320, size: 10.5,
              color: DColor.label),
          DText(
            online
                ? 'Terhubung • ${_device.lastSeen == null ? 'waktu tidak dilaporkan' : 'Diperbarui ${_relative(_device.lastSeen!)}'}'
                : 'Offline • ${_device.lastSeen == null ? 'belum pernah terhubung' : 'terakhir ${_relative(_device.lastSeen!)}'}',
            x: 42,
            y: 254,
            width: 320,
            size: 10,
            color: DColor.body,
          ),

          // Kartu info perangkat
          const DBox(x: 24, y: 303, width: 364, height: 138),
          const _InfoRow(y: 320, label: 'Jaringan Wi-Fi'),
          const _InfoRow(y: 350, label: 'Sinyal'),
          const _InfoRow(y: 380, label: 'Baterai'),
          const _InfoRow(y: 410, label: 'Firmware', note: 'Belum dilaporkan'),

          const DText('Pengaturan Perangkat',
              x: 26, y: 462, size: 12, weight: FontWeight.w600),

          const DBox(x: 24, y: 496, width: 364, height: 159),
          _SettingRow(
            y: 515,
            label: 'Ganti nama',
            onTap: _busy ? null : _rename,
          ),
          _SettingRow(
            y: 555,
            label: 'Ganti Wi-Fi',
            // PNG: perangkat offline diberi catatan "Perangkat harus online".
            note: online ? null : 'Perangkat harus online',
            onTap: _busy || !online
                ? null
                : () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                          builder: (_) => GantiWifiScreen(device: widget.device)),
                    ),
          ),
          _SettingRow(
            y: 598,
            label: 'Update firmware',
            note: online
                ? 'Versi firmware belum dilaporkan perangkat'
                : 'Perangkat harus online',
            onTap: _busy || !online
                ? null
                : () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) =>
                          UpdateFirmwareScreen(device: widget.device)),
                    ),
          ),

          if (!online)
            const DText(
              'Nyalakan perangkat dan periksa jaringan Wi-Fi sebelum '
              'mengganti koneksi atau memperbarui firmware.',
              x: 60,
              y: 686,
              width: 320,
              align: TextAlign.center,
              size: 10,
              maxLines: 2,
              lineHeight: 1.5,
              color: DColor.body,
            ),
          Positioned(
            left: 24,
            top: 806,
            width: 364,
            height: 32,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _busy ? null : _delete,
              child: const Center(
                child: Text(
                  'Hapus perangkat',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: DColor.danger,
                  ),
                ),
              ),
            ),
          ),
          const DText(
            'Menghapus perangkat melepasnya dari kebun ini. '
            'Hubungkan ulang untuk memakainya lagi.',
            x: 24,
            y: 857,
            width: 364,
            align: TextAlign.center,
            size: 9.5,
            color: DColor.inkSoft,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.y, required this.label, this.note});

  final double y;
  final String label;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        DText(label, x: 70, y: y, width: 140, size: 11, color: DColor.body),
        DText(note ?? 'Belum dilaporkan',
            x: 200,
            y: y,
            width: 172,
            align: TextAlign.right,
            size: 11,
            color: DColor.inkSoft),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.y,
    required this.label,
    this.note,
    this.onTap,
  });

  final double y;
  final String label;
  final String? note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 24,
      top: y,
      width: 364,
      height: 36,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          children: [
            Positioned(
              left: 46,
              top: 6,
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 12.5, height: 1.2, color: DColor.cardTitle)),
            ),
            if (note != null)
              Positioned(
                left: 46,
                top: 21,
                child: Text(note!,
                    style: const TextStyle(
                        fontSize: 9, height: 1.2, color: DColor.inkSoft)),
              ),
            const Positioned(
              right: 12,
              top: 6,
              child: Icon(Icons.chevron_right,
                  size: 18, color: DColor.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}

String _relative(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return 'beberapa detik lalu';
  if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
  if (diff.inHours < 24) return '${diff.inHours} jam lalu';
  return '${diff.inDays} hari lalu';
}
