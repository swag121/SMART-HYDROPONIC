import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/device.dart';
import '../../services/device_service.dart';
import '../../widgets/design_kit.dart';
import '../../widgets/device_form_scaffold.dart';
import '../onboarding/onboarding_screen.dart';
import 'detail_perangkat_screen.dart';

/// `menejemen perangkat.png` (412x921) dan varian `menejemen perangkat-1.png`.
/// Geometri terukur: judul tinta y58..77; kartu kebun #E3EEE4 364x114
/// y128..242 (baris kecil y150, "Perangkat kebunmu" y174, statistik y209);
/// "Perangkat Saya" y264..281; kartu perangkat 364x160 di y299 & y475 (ikon
/// 43 px x40, nama y321, seri y345, status y380, kaki y426); kartu catatan
/// #E3EEE4 364x57 y651..708; tombol 362x48 y817; catatan kaki y885.
///
/// Nama kebun berasal dari tabel `gardens` yang belum ada di backend, jadi
/// baris kecil menampilkan pemberitahuan atau "Nama kebun belum tersedia" —
/// bukan nama karangan.
class ManajemenPerangkatScreen extends StatefulWidget {
  const ManajemenPerangkatScreen({
    super.key,
    this.deviceService,
    this.initialNotice,
  });

  final DeviceService? deviceService;

  /// Pratinjau `menejemen perangkat-1.png`: subjudul "Perangkat berhasil
  /// dihapus" tanpa harus menghapus perangkat sungguhan.
  final String? initialNotice;

  @override
  State<ManajemenPerangkatScreen> createState() =>
      _ManajemenPerangkatScreenState();
}

class _ManajemenPerangkatScreenState extends State<ManajemenPerangkatScreen> {
  late final DeviceService _devices = widget.deviceService ?? DeviceService();

  List<Device> _rows = const [];
  bool _loading = true;
  bool _failed = false;

  /// `menejemen perangkat-1.png`: setelah perangkat dihapus, baris subjudul
  /// menampilkan "Perangkat berhasil dihapus" sebelum kembali normal.
  String? _notice;
  Timer? _noticeTimer;

  @override
  void initState() {
    super.initState();
    _notice = widget.initialNotice;
    _load();
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final rows = await _devices.list();
      if (!mounted) return;
      setState(() {
        _rows = rows;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<void> _openDetail(Device device) async {
    final removed = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => DetailPerangkatScreen(
          device: device,
          deviceService: _devices,
        ),
      ),
    );
    if (!mounted) return;
    if (removed == true) {
      _noticeTimer?.cancel();
      setState(() => _notice = 'Perangkat berhasil dihapus');
      _noticeTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _notice = null);
      });
    }
    _load();
  }

  Future<void> _add() async {
    final id = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
    );
    if (id != null) _load();
  }

  @override
  Widget build(BuildContext context) {
    final online = _rows.where((d) => d.isOnline).length;
    final offline = _rows.length - online;

    return DeviceFormScaffold(
      title: 'Manajemen Perangkat',
      primaryLabel: '+ Tambah Perangkat',
      onPrimary: _add,
      footerGap: 109,
      footerNote: 'Hubungkan SmartHydro baru ke kebunmu',
      children: [
        const SizedBox(height: 43),
        DFormCard(
          minHeight: 114,
          color: DColor.greenSoft,
          padding: const EdgeInsets.fromLTRB(19, 16, 19, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nama kebun belum tersedia',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: DColor.inkSoft,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _notice ?? 'Perangkat kebunmu',
                style: const TextStyle(
                  fontSize: 20,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  color: DColor.cardTitle,
                ),
              ),
              const SizedBox(height: 8),
              if (_loading)
                const Text('Memuat perangkat…',
                    style: TextStyle(fontSize: 13, color: DColor.body))
              else if (_failed)
                const Text(
                  'Tidak dapat memuat perangkat. Periksa koneksi server.',
                  style: TextStyle(fontSize: 13, color: DColor.danger),
                )
              else
                Text(
                  '${_rows.length} perangkat  •  $online online  •  '
                  '$offline offline',
                  style: const TextStyle(fontSize: 13, color: DColor.body),
                ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1),
          child: Row(
            children: [
              const Text(
                'Perangkat Saya',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: DColor.ink,
                ),
              ),
              const Spacer(),
              if (!_loading && !_failed)
                Text(
                  '${_rows.length} perangkat',
                  style: const TextStyle(
                      fontSize: 11, height: 1.2, color: DColor.inkSoft),
                ),
            ],
          ),
        ),
        const SizedBox(height: 17),
        if (!_loading && !_failed && _rows.isEmpty)
          const DFormCard(
            minHeight: 120,
            padding: EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Belum ada perangkat',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: DColor.cardTitle)),
                SizedBox(height: 8),
                Text(
                  'Hubungkan SmartHydro pertamamu lewat tombol di bawah.',
                  style: TextStyle(
                      fontSize: 12, height: 1.5, color: DColor.body),
                ),
              ],
            ),
          )
        else
          for (final row in _rows) ...[
            _DeviceCard(device: row, onTap: () => _openDetail(row)),
            const SizedBox(height: 17),
          ],
        if (!_loading && !_failed && _rows.isNotEmpty) ...[
          DFormCard(
            minHeight: 57,
            color: DColor.greenSoft,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: const Text(
              'Perangkat offline menampilkan data terakhir. Dekatkan '
              'perangkat ke router untuk terhubung kembali.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, height: 1.4, color: DColor.body),
            ),
          ),
          // `menejemen perangkat-1.png`: tombol tetap di y817 walau tinggal satu
          // kartu, jadi ruang kosong diisi sesuai desain.
          if (!_loading && !_failed && _rows.length == 1)
            const SizedBox(height: 180),
        ],
      ],
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({required this.device, required this.onTap});

  final Device device;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final online = device.isOnline;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: DFormCard(
        minHeight: 160,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 43,
                  height: 43,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: online ? DColor.greenSoft : const Color(0xFFF8EED8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Image.asset('assets/images/kontrol/act_pompa.png'),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        device.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          color: DColor.cardTitle,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'ID. #${device.id}'
                        '${device.type == null ? '' : '  •  ${device.type}'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 11, height: 1.2, color: DColor.label),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    // RSSI belum dilaporkan perangkat: jangan karang angka.
                    online ? 'Terhubung ke server' : 'Tidak terhubung',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12.5, height: 1.2, color: DColor.body),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Expanded(
                  child: Text(
                    // Jangan bertentangan dengan chip "Online": perangkat yang
                    // online tidak pernah "belum pernah terhubung".
                    online
                        ? 'Terhubung sekarang'
                        : device.lastSeen == null
                            ? 'Belum pernah terhubung'
                            : 'Terakhir: ${_relative(device.lastSeen!)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12, height: 1.2, color: DColor.body),
                  ),
                ),
                if (device.ipAddress != null)
                  Text(
                    device.ipAddress!,
                    style: const TextStyle(
                        fontSize: 11, height: 1.2, color: DColor.inkSoft),
                  ),
                const Icon(Icons.chevron_right,
                    size: 20, color: DColor.inkSoft),
              ],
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
