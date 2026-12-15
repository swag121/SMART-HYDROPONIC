import 'package:flutter/material.dart';

import '../../models/device.dart';
import '../../services/device_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// `hapus perangkat.png` (412x921).
/// Terukur dari PNG: judul y65 x77; ikon peringatan di tengah y150; judul
/// y218; keterangan 2 baris y303; kartu perangkat 364x74 y380; "Apa yang akan
/// terjadi?" y496; tiga butir y536/557/578; catatan 364x62 y646; tombol bahaya
/// y817; "Batal, pertahankan perangkat" y884.
///
/// Mengembalikan `true` lewat `Navigator.pop` setelah perangkat terhapus.
class HapusPerangkatScreen extends StatefulWidget {
  const HapusPerangkatScreen({
    super.key,
    required this.device,
    this.deviceService,
  });

  final Device device;
  final DeviceService? deviceService;

  @override
  State<HapusPerangkatScreen> createState() => _HapusPerangkatScreenState();
}

class _HapusPerangkatScreenState extends State<HapusPerangkatScreen> {
  late final DeviceService _devices = widget.deviceService ?? DeviceService();
  bool _deleting = false;
  String? _error;

  Future<void> _delete() async {
    setState(() {
      _deleting = true;
      _error = null;
    });
    try {
      await _devices.remove(widget.device.id);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _error = 'Gagal menghapus perangkat. Periksa koneksi server.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final online = widget.device.isOnline;
    return ColoredBox(
      color: DColor.bg,
      child: DesignCanvas(
        height: 921,
        children: [
          DBack(x: 28, y: 57, onTap: () => Navigator.of(context).pop()),
          const DText('Hapus Perangkat',
              x: 77, y: 65, size: 18, weight: FontWeight.w700),

          const Positioned(
            left: 0,
            top: 144,
            right: 0,
            child: Center(
              child: Icon(Icons.warning_amber_rounded,
                  size: 46, color: DColor.danger),
            ),
          ),
          const DText('Hapus perangkat dari kebun?',
              x: 49, y: 214, width: 314, size: 18, maxLines: 2,
              lineHeight: 1.9, weight: FontWeight.w700),
          const DText(
            'Perangkat ini tidak lagi terhubung dengan akun dan kebunmu.',
            x: 49, y: 303, width: 314, size: 10.5, maxLines: 2,
            lineHeight: 1.5, color: DColor.body,
          ),

          const DBox(x: 24, y: 380, width: 364, height: 74),
          DIconBox(
            x: 42,
            y: 397,
            size: 40,
            asset: 'assets/images/kontrol/act_pompa.png',
          ),
          DText(widget.device.name,
              x: 96, y: 401, width: 250, size: 13.5, weight: FontWeight.w700),
          DText(
            'ID. #${widget.device.id}  •  ${online ? 'Online' : 'Offline'}',
            x: 96,
            y: 424,
            width: 250,
            size: 10,
            color: DColor.label,
          ),

          const DText('Apa yang akan terjadi?',
              x: 45, y: 496, size: 12, weight: FontWeight.w600),
          const DText('•  Pemantauan dan kontrol perangkat berhenti.',
              x: 44, y: 536, width: 344, size: 10.5, color: DColor.body),
          const DText('•  Jadwal otomatis perangkat dinonaktifkan.',
              x: 44, y: 557, width: 344, size: 10.5, color: DColor.body),
          const DText(
            '•  Perangkat dapat ditambahkan kembali melalui pengaturan awal.',
            x: 44, y: 578, width: 344, size: 10.5, maxLines: 2,
            lineHeight: 1.5, color: DColor.body,
          ),

          const DBox(x: 24, y: 646, width: 364, height: 62,
              color: Color(0xFFFFF7E6)),
          const DText(
            'Data historis kebun tetap tersimpan. Pastikan perangkat tidak '
            'sedang menjalankan penyiraman.',
            x: 44, y: 664, width: 324, size: 10, maxLines: 2,
            lineHeight: 1.5, color: Color(0xFF8A6A28),
          ),

          if (_error != null)
            DText(_error!,
                x: 24,
                y: 760,
                width: 364,
                align: TextAlign.center,
                size: 10.5,
                color: DColor.danger),

          DButton(
            x: 25,
            y: 817,
            width: 362,
            height: 48,
            label: _deleting ? 'Menghapus…' : 'Ya, Hapus Perangkat',
            filled: true,
            color: DColor.danger,
            onPressed: _deleting ? null : _delete,
          ),
          // 884 -> 868: frame Figma tidak menyisakan ruang navigation bar
          // Android; 16 px ke atas supaya tautan tidak menempel ke area sistem.
          Positioned(
            left: 24,
            top: 862,
            width: 364,
            height: 32,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _deleting ? null : () => Navigator.of(context).pop(),
              child: const Center(
                child: Text('Batal, pertahankan perangkat',
                    style: TextStyle(fontSize: 11, color: DColor.body)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
