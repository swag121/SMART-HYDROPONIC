import 'package:flutter/material.dart';

import '../../models/device.dart';
import '../../services/device_service.dart';
import '../../widgets/design_kit.dart';
import '../../widgets/device_form_scaffold.dart';

/// `hapus perangkat.png` (412x921).
///
/// Terukur dari PNG: kartu bahaya 364x236 di x24 y128 (#F9EAE5, sudut 18);
/// ikon peringatan tinta x54..81 y156..187; judul 25 px dua baris tinta
/// y217/y254; keterangan 14 px tinta y303/y324; kartu perangkat 364x74 di
/// y380; kartu penjelasan 364x160 di y470 (judul 16 px y495, butir 14 px
/// y531/552/573/594); catatan 364x62 di y646 (#F8EED8, ikon x37, teks x67);
/// tombol y817; tautan tinta y895.
///
/// Geometri dipertahankan lewat [DeviceFormScaffold] (Column, bukan kanvas
/// absolut) supaya ukuran huruf tidak mengecil di layar sempit.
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
    return DeviceFormScaffold(
      title: 'Hapus Perangkat',
      primaryLabel: _deleting ? 'Menghapus…' : 'Ya, Hapus Perangkat',
      primaryColor: DColor.danger,
      onPrimary: _deleting ? null : _delete,
      cancelLabel: 'Batal, pertahankan perangkat',
      onCancel: _deleting ? null : () => Navigator.of(context).pop(),
      footerGap: 88,
      children: [
        const SizedBox(height: 43),
        DFormCard(
          color: const Color(0xFFF9EAE5),
          padding: const EdgeInsets.fromLTRB(26, 28, 26, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Icon(Icons.warning_amber_rounded,
                  size: 34, color: DColor.danger),
              SizedBox(height: 18),
              Text(
                'Hapus perangkat dari kebun?',
                style: TextStyle(
                  fontSize: 25,
                  height: 1.45,
                  fontWeight: FontWeight.w700,
                  color: DColor.danger,
                ),
              ),
              SizedBox(height: 15),
              Text(
                'Perangkat ini tidak lagi terhubung dengan akun dan kebunmu.',
                style: TextStyle(fontSize: 15, height: 1.5, color: DColor.body),
              ),
            ],
          ),
        ),
        const SizedBox(height: 17),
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
        DFormCard(
          padding: const EdgeInsets.fromLTRB(22, 19, 22, 17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Apa yang akan terjadi?',
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: DColor.ink,
                  )),
              SizedBox(height: 16),
              Text(
                '•  Pemantauan dan kontrol perangkat berhenti.\n'
                '•  Jadwal otomatis perangkat dinonaktifkan.\n'
                '•  Perangkat dapat ditambahkan kembali melalui pengaturan '
                'awal.',
                style: TextStyle(fontSize: 14, height: 1.5, color: DColor.body),
              ),
            ],
          ),
        ),
        const SizedBox(height: 17),
        const DFormCard(
          minHeight: 62,
          color: Color(0xFFF8EED8),
          padding: EdgeInsets.fromLTRB(13, 13, 16, 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.info_outline,
                    size: 15, color: Color(0xFF8A6A28)),
              ),
              SizedBox(width: 15),
              Expanded(
                child: Text(
                  'Data historis kebun tetap tersimpan. Pastikan perangkat '
                  'tidak sedang menjalankan penyiraman.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.28,
                    color: Color(0xFF8A6A28),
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
