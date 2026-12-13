import 'package:flutter/material.dart';

import '../../models/device.dart';
import '../../services/device_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';
import 'ganti_wifi_screen.dart';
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
    final controller = TextEditingController(text: _device.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ganti nama perangkat'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nama perangkat'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty || name == _device.name) return;

    setState(() => _busy = true);
    try {
      await _devices.rename(_device.id, name);
      if (!mounted) return;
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
        _busy = false;
      });
      _toast('Nama perangkat disimpan.');
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      _toast('Gagal menyimpan nama. Periksa koneksi server.');
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus perangkat?'),
        content: Text(
          '${_device.name} akan dilepas dari kebunmu. '
          'Perangkat harus dihubungkan ulang untuk dipakai lagi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _busy = true);
    try {
      await _devices.remove(_device.id);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      _toast('Gagal menghapus perangkat. Periksa koneksi server.');
    }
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
            left: 250,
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
          DText(_device.name, x: 42, y: 200, width: 320, size: 17,
              weight: FontWeight.w700),
          DText('ID. #${_device.id}', x: 42, y: 228, width: 320, size: 10.5,
              color: DColor.label),
          DText(
            online
                ? 'Terhubung • ${_device.lastSeen == null ? 'waktu tidak dilaporkan' : 'Diperbarui ${_relative(_device.lastSeen!)}'}'
                : 'Offline • ${_device.lastSeen == null ? 'belum pernah terhubung' : 'terakhir ${_relative(_device.lastSeen!)}'}',
            x: 42,
            y: 252,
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

          const DBox(x: 24, y: 496, width: 364, height: 144),
          _SettingRow(
            y: 508,
            label: 'Ganti nama',
            onTap: _busy ? null : _rename,
          ),
          _SettingRow(
            y: 550,
            label: 'Ganti Wi-Fi',
            onTap: _busy
                ? null
                : () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                          builder: (_) => GantiWifiScreen(device: widget.device)),
                    ),
          ),
          _SettingRow(
            y: 592,
            label: 'Update firmware',
            note: 'Versi firmware belum dilaporkan perangkat',
            onTap: _busy
                ? null
                : () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) =>
                          UpdateFirmwareScreen(device: widget.device)),
                    ),
          ),

          Positioned(
            left: 24,
            top: 812,
            width: 364,
            height: 32,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _busy ? null : _delete,
              child: const Center(
                child: Text(
                  'Hapus Perangkat',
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
            y: 852,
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
