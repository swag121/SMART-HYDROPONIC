import 'package:flutter/material.dart';

import '../../models/device.dart';
import '../../services/device_service.dart';
import '../../widgets/device_form_scaffold.dart';
import '../../widgets/design_kit.dart';
import 'ganti_nama_perangkat_screen.dart';
import 'ganti_wifi_screen.dart';
import 'hapus_perangkat_screen.dart';
import 'update_firmware_screen.dart';

/// `detail perangkat.png` (412x921).
/// Geometri terukur: judul tinta y64..83; kartu status 364x159 y128..286
/// (ikon 44 px x42, chip y148, nama y194, baris id y231, status y256);
/// kartu info 364x137 y303..440 (baris 29 px: 323/352/381/408); judul bagian
/// y462..477; kartu pengaturan 364x143 y496..639 (baris 511/554/594);
/// tautan "Hapus perangkat" tinta y819..835; catatan y857..867.
///
/// Backend `devices` hanya menyimpan name/type/status/last_seen/ip/port, jadi
/// SSID, sinyal, baterai, firmware, dan nomor seri alat ditulis apa adanya
/// ("Belum dilaporkan" / `ID. #id`) — bukan angka karangan.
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
    final lastSeen = _device.lastSeen;

    return DeviceFormScaffold(
      title: 'Detail Perangkat',
      footerGap: 171,
      cancelLabel: 'Hapus perangkat',
      onCancel: _busy ? null : _delete,
      linkColor: DColor.danger,
      linkFontSize: 15,
      footerNote: 'Menghapus perangkat akan memutus dari kebun. Hubungkan ulang',
      children: [
        const SizedBox(height: 43),
        DFormCard(
          minHeight: 159,
          padding: const EdgeInsets.fromLTRB(19, 20, 19, 17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: DColor.greenSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image.asset('assets/images/kontrol/act_pompa.png'),
                  ),
                  const SizedBox(width: 16),
                  _StatusChip(online: online),
                ],
              ),
              Text(
                _device.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 20,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  color: DColor.cardTitle,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'ID. #${_device.id}',
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  color: DColor.label,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                online
                    ? 'Terhubung • ${lastSeen == null ? 'waktu tidak dilaporkan' : 'Diperbarui ${_relative(lastSeen)}'}'
                    : 'Offline • ${lastSeen == null ? 'belum pernah terhubung' : 'terakhir ${_relative(lastSeen)}'}',
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.3,
                  color: DColor.body,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 17),
        const DFormCard(
          minHeight: 137,
          padding: EdgeInsets.fromLTRB(18, 10, 18, 10),
          child: Column(
            children: [
              _InfoRow(label: 'Jaringan Wi-Fi'),
              _InfoRow(label: 'Sinyal'),
              _InfoRow(label: 'Baterai'),
              _InfoRow(label: 'Firmware'),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Pengaturan Perangkat',
          style: TextStyle(
            fontSize: 15,
            height: 1.2,
            fontWeight: FontWeight.w600,
            color: DColor.ink,
          ),
        ),
        const SizedBox(height: 19),
        DFormCard(
          minHeight: 143,
          child: Column(
            children: [
              _SettingRow(
                label: 'Ganti nama',
                onTap: _busy ? null : _rename,
              ),
              _SettingRow(
                label: 'Ganti Wi-Fi',
                // PNG: perangkat offline diberi catatan "Perangkat harus online".
                note: online ? null : 'Perangkat harus online',
                onTap: _busy || !online
                    ? null
                    : () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) => GantiWifiScreen(device: _device)),
                        ),
              ),
              _SettingRow(
                label: 'Update firmware',
                note: online
                    ? 'Versi firmware belum dilaporkan perangkat'
                    : 'Perangkat harus online',
                onTap: _busy || !online
                    ? null
                    : () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) =>
                                  UpdateFirmwareScreen(device: _device)),
                        ),
              ),
            ],
          ),
        ),
        if (!online)
          const Padding(
            padding: EdgeInsets.only(top: 20),
            child: Text(
              'Nyalakan perangkat dan periksa jaringan Wi-Fi sebelum '
              'mengganti koneksi atau memperbarui firmware.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, height: 1.5, color: DColor.body),
            ),
          ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: online ? DColor.greenSoft : const Color(0xFFEFEFEA),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          online ? 'Online' : 'Offline',
          style: TextStyle(
            fontSize: 11,
            height: 1,
            fontWeight: FontWeight.w600,
            color: online ? DColor.greenText : DColor.inkSoft,
          ),
        ),
      );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 29),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 13, height: 1.2, color: DColor.body),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Belum dilaporkan',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 13, height: 1.2, color: DColor.inkSoft),
            ),
          ],
        ),
      );
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.label, this.note, this.onTap});

  final String label;
  final String? note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 43),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 18),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.2,
                          color:
                              onTap == null ? DColor.inkSoft : DColor.cardTitle,
                        ),
                      ),
                      if (note != null)
                        Text(
                          note!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 11,
                              height: 1.2,
                              color: DColor.inkSoft),
                        ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 12),
                child:
                    Icon(Icons.chevron_right, size: 20, color: DColor.inkSoft),
              ),
            ],
          ),
        ),
      );
}

String _relative(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return 'beberapa detik lalu';
  if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
  if (diff.inHours < 24) return '${diff.inHours} jam lalu';
  return '${diff.inDays} hari lalu';
}
