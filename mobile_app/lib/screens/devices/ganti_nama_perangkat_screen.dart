import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/device.dart';
import '../../services/device_service.dart';
import '../../widgets/design_kit.dart';
import '../../widgets/device_form_scaffold.dart';

/// `ganti nama perangkat.png` (412x921).
///
/// Terukur dari PNG: kartu perangkat 364x74 di x24 y128; judul bagian 24 px
/// tinta y225; keterangan 14 px tinta y268/y290; label 16 px tinta y328 (x58);
/// kotak isian 334x50 di x39 y345 (nilai 16 px x58); petunjuk 12 px tinta
/// y415; pita info 364x62 di y444 (#E3EEE4, ikon x37, teks x67); tombol
/// y817; tautan "Batal" tinta y895.
///
/// Geometri dipertahankan lewat [DeviceFormScaffold] (Column, bukan kanvas
/// absolut) supaya ukuran huruf tidak mengecil di layar sempit.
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
    return DeviceFormScaffold(
      title: 'Ganti Nama Perangkat',
      primaryLabel: _saving ? 'Menyimpan…' : 'Simpan Nama',
      onPrimary: _saving ? null : _save,
      cancelLabel: 'Batal',
      onCancel: _saving ? null : () => Navigator.of(context).pop(),
      footerGap: 288,
      children: [
        const SizedBox(height: 43),
        DFormCard(
          minHeight: 74,
          padding: const EdgeInsets.fromLTRB(18, 17, 18, 17),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset('assets/images/kontrol/act_pompa.png',
                    width: 40, height: 40, fit: BoxFit.cover),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(widget.device.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          color: DColor.cardTitle,
                        )),
                    const SizedBox(height: 3),
                    Text(
                      'ID. #${widget.device.id}  •  '
                      '${online ? 'Online' : 'Offline'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.3,
                        color: DColor.label,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Beri nama yang mudah dikenali',
          style: TextStyle(
            fontSize: 24,
            height: 1.3,
            fontWeight: FontWeight.w600,
            color: DColor.ink,
          ),
        ),
        const SizedBox(height: 11),
        const Text(
          'Gunakan nama lokasi atau fungsi agar perangkat mudah ditemukan '
          'di kebunmu.',
          style: TextStyle(fontSize: 15, height: 1.5, color: DColor.body),
        ),
        const SizedBox(height: 16),
        // Label & kotak isian menjorok 15 px ke dalam kartu (PNG x39), teks
        // isian 19 px lagi (PNG x58).
        const Padding(
          padding: EdgeInsets.only(left: 34),
          child: Text('Nama perangkat',
              style: TextStyle(fontSize: 16, height: 1.3, color: DColor.label)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Container(
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 8),
            alignment: Alignment.centerLeft,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            child: TextField(
              controller: _name,
              autofocus: true,
              inputFormatters: [LengthLimitingTextInputFormatter(30)],
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              style: const TextStyle(
                  fontSize: 16,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  color: DColor.ink),
              decoration: const InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: 'Nama perangkat',
                hintStyle: TextStyle(fontSize: 16, color: DColor.hintFaint),
              ),
            ),
          ),
        ),
        const SizedBox(height: 17),
        const Text('Maksimal 30 karakter. Nama dapat diubah kapan saja.',
            style: TextStyle(fontSize: 12, height: 1.3, color: DColor.inkSoft)),
        const SizedBox(height: 16),
        const DFormCard(
          minHeight: 62,
          color: Color(0xFFE3EEE4),
          padding: EdgeInsets.fromLTRB(13, 13, 16, 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.info_outline,
                    size: 15, color: DColor.greenMuted),
              ),
              SizedBox(width: 15),
              Expanded(
                child: Text(
                  'Perubahan nama tidak memengaruhi data sensor maupun jadwal '
                  'perangkat.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.28,
                    color: DColor.greenMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: DColor.danger)),
        ],
      ],
    );
  }
}
