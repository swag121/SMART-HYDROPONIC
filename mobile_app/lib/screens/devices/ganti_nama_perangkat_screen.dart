import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/device.dart';
import '../../services/device_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// `ganti nama perangkat.png` (412x921).
/// Terukur dari PNG: judul y64 x77; kartu perangkat 364x74 y128; judul bagian
/// y226; keterangan 2 baris y267; label field y328; nilai y364; petunjuk y415;
/// catatan 2 baris y460; tombol "Simpan Nama" y817; "Batal" y890.
///
/// Mengembalikan nama baru lewat `Navigator.pop`, atau `null` bila dibatalkan.
class GantiNamaPerangkatScreen extends StatefulWidget {
  const GantiNamaPerangkatScreen({
    super.key,
    required this.device,
    this.deviceService,
  });

  final Device device;
  final DeviceService? deviceService;

  @override
  State<GantiNamaPerangkatScreen> createState() =>
      _GantiNamaPerangkatScreenState();
}

class _GantiNamaPerangkatScreenState extends State<GantiNamaPerangkatScreen> {
  late final DeviceService _devices = widget.deviceService ?? DeviceService();
  late final TextEditingController _name =
      TextEditingController(text: widget.device.name);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Nama perangkat tidak boleh kosong.');
      return;
    }
    if (name == widget.device.name) {
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _devices.rename(widget.device.id, name);
      if (!mounted) return;
      Navigator.of(context).pop(name);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Gagal menyimpan nama. Periksa koneksi server.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final online = widget.device.isOnline;
    return Scaffold(
      backgroundColor: DColor.bg,
      body: DesignCanvas(
        height: 921,
        children: [
          DBack(x: 28, y: 57, onTap: () => Navigator.of(context).pop()),
          const DText('Ganti Nama Perangkat',
              x: 77, y: 64, size: 18, weight: FontWeight.w700),

          const DBox(x: 24, y: 128, width: 364, height: 74),
          DIconBox(
            x: 42,
            y: 145,
            size: 40,
            asset: 'assets/images/kontrol/act_pompa.png',
          ),
          DText(widget.device.name,
              x: 96, y: 149, width: 250, size: 13.5, weight: FontWeight.w700),
          DText(
            'ID. #${widget.device.id}  •  ${online ? 'Online' : 'Offline'}',
            x: 96,
            y: 172,
            width: 250,
            size: 10,
            color: DColor.label,
          ),

          const DText('Beri nama yang mudah dikenali',
              x: 25, y: 226, size: 12, weight: FontWeight.w600),
          const DText(
            'Gunakan nama lokasi atau fungsi agar perangkat mudah ditemukan '
            'di kebunmu.',
            x: 25,
            y: 266,
            width: 362,
            size: 10.5,
            maxLines: 2,
            lineHeight: 1.5,
            color: DColor.body,
          ),

          const DText('Nama perangkat',
              x: 25, y: 326, size: 9.5, color: DColor.label),
          DField(
            x: 24,
            y: 340,
            width: 364,
            height: 52,
            controller: _name,
            hint: 'Nama perangkat',
            autofocus: true,
            inputFormatters: [LengthLimitingTextInputFormatter(30)],
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const DText('Maksimal 30 karakter. Nama dapat diubah kapan saja.',
              x: 25, y: 412, size: 9.5, color: DColor.inkSoft),

          const DBox(x: 24, y: 444, width: 364, height: 60,
              color: DColor.banner),
          const DText(
            'Perubahan nama tidak memengaruhi data sensor maupun jadwal '
            'perangkat.',
            x: 44,
            y: 462,
            width: 324,
            size: 10,
            maxLines: 2,
            lineHeight: 1.5,
            color: DColor.greenMuted,
          ),

          if (_error != null)
            DText(_error!,
                x: 24,
                y: 620,
                width: 364,
                align: TextAlign.center,
                size: 10.5,
                color: DColor.danger),

          DButton(
            x: 25,
            y: 817,
            width: 362,
            height: 48,
            label: _saving ? 'Menyimpan…' : 'Simpan Nama',
            filled: true,
            onPressed: _saving ? null : _save,
          ),
          Positioned(
            left: 24,
            top: 862, // -16: ruang navigation bar (lihat laporan Tahap 4)
            width: 364,
            height: 32,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _saving ? null : () => Navigator.of(context).pop(),
              child: const Center(
                child: Text('Batal',
                    style: TextStyle(fontSize: 11, color: DColor.body)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
