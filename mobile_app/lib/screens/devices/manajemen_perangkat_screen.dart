import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/device.dart';
import '../../services/device_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';
import '../onboarding/onboarding_screen.dart';
import 'detail_perangkat_screen.dart';

/// `menejemen perangkat.png` (412x921).
/// Geometri terukur: judul y59..77 x26; nama kebun y150 x43; "Perangkat
/// kebunmu" y174..196 x43; baris statistik y209..222; "Perangkat Saya"
/// y265..280; kartu 364x160 di x24 y299 & 475; catatan y667..695; tombol
/// "+ Tambah Perangkat" 362x48 di x25 y817; catatan kaki y885..894.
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
    // Kartu 160 px + jarak 17 px, mulai y299 -> maksimal 3 kartu sebelum
    // menabrak tombol y817.
    final visible = _rows.take(3).toList();

    return ColoredBox(
      color: DColor.bg,
      child: DesignCanvas(
        height: 921,
        children: [
          const DText('Manajemen Perangkat',
              x: 26, y: 59, size: 19, weight: FontWeight.w700),
          DText(_notice ?? 'Perangkat kebunmu',
              x: 43,
              y: _notice == null ? 172 : 174,
              size: _notice == null ? 19 : 11.5,
              weight: _notice == null ? FontWeight.w700 : FontWeight.w500,
              color: _notice == null ? DColor.ink : DColor.greenText),
          if (_loading)
            const DText('Memuat perangkat…',
                x: 43, y: 213, size: 10.5, color: DColor.body)
          else if (_failed)
            const DText('Tidak dapat memuat perangkat. Periksa koneksi server.',
                x: 43, y: 210, width: 330, size: 10.5, color: DColor.danger)
          else
            DText(
              '${_rows.length} perangkat   •   $online online   •   '
              '${_rows.length - online} offline',
              x: 43,
              y: 210,
              width: 330,
              size: 10.5,
              color: DColor.body,
            ),

          const DText('Perangkat Saya',
              x: 26, y: 264, size: 12, weight: FontWeight.w600),
          DText('${_rows.length} perangkat',
              x: 250,
              y: 266,
              width: 136,
              align: TextAlign.right,
              size: 10,
              color: DColor.inkSoft),

          if (!_loading && !_failed && _rows.isEmpty)
            const DEmptyRow(
              x: 24,
              y: 299,
              width: 364,
              title: 'Belum ada perangkat',
              body: 'Hubungkan SmartHydro pertamamu lewat tombol di bawah.',
            )
          else
            for (var i = 0; i < visible.length; i++)
              _DeviceCard(
                device: visible[i],
                x: 24,
                y: 299 + i * 177,
                onTap: () => _openDetail(visible[i]),
              ),

          if (_rows.length > 3)
            DText('+${_rows.length - 3} perangkat lain belum ditampilkan.',
                x: 24, y: 640, width: 364, size: 9.5, color: DColor.inkSoft),

          DText(
            'Perangkat offline menampilkan data terakhir. Dekatkan perangkat '
            'ke router untuk terhubung kembali.',
            x: 24,
            // `menejemen perangkat-1.png`: satu kartu saja -> catatan naik.
            y: _rows.length <= 1 ? 483 : 665,
            width: 364,
            align: TextAlign.center,
            size: 10,
            maxLines: 2,
            lineHeight: 1.5,
            color: DColor.body,
          ),

          DButton(
            x: 25,
            y: 817,
            width: 362,
            height: 48,
            label: '+ Tambah Perangkat',
            filled: true,
            onPressed: _add,
          ),
          const DText('Hubungkan SmartHydro baru ke kebunmu',
              x: 25,
              y: 884, // catatan informatif: posisi desain dipertahankan
              width: 362,
              align: TextAlign.center,
              size: 9.5,
              color: DColor.inkSoft),
        ],
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({
    required this.device,
    required this.x,
    required this.y,
    required this.onTap,
  });

  final Device device;
  final double x;
  final double y;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final online = device.isOnline;
    return Positioned(
      left: x,
      top: y,
      width: 364,
      height: 160,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Stack(
            children: [
              DIconBox(
                x: 16,
                y: 24,
                size: 56,
                asset: 'assets/images/kontrol/act_pompa.png',
              ),
              Positioned(
                left: 88,
                top: 22,
                width: 260,
                child: Text(
                  device.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: DColor.cardTitle,
                  ),
                ),
              ),
              Positioned(
                left: 88,
                top: 46,
                child: Text(
                  'ID. #${device.id}'
                  '${device.type == null ? '' : '  •  ${device.type}'}',
                  style: const TextStyle(
                      fontSize: 10, height: 1.2, color: DColor.label),
                ),
              ),
              Positioned(
                left: 88,
                top: 74,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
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
              // Sesuai PNG: keterangan status sebaris dengan chip. RSSI dan
              // versi firmware belum dilaporkan perangkat -> tidak dikarang.
              Positioned(
                left: 211,
                top: 78,
                width: 140,
                child: Text(
                  online ? 'Terhubung ke server' : 'Tidak terhubung',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 9.5, height: 1.2, color: DColor.body),
                ),
              ),
              Positioned(
                right: 16,
                bottom: 16,
                child: Text(
                  device.ipAddress ?? '—',
                  style: const TextStyle(
                      fontSize: 9.5, height: 1.2, color: DColor.inkSoft),
                ),
              ),
              Positioned(
                left: 16,
                bottom: 16,
                child: Text(
                  // Jangan bertentangan dengan chip "Online": perangkat yang
                  // online tidak pernah "belum pernah terhubung".
                  online
                      ? 'Terhubung sekarang'
                      : device.lastSeen == null
                          ? 'Belum pernah terhubung'
                          : 'Terakhir: ${_relative(device.lastSeen!)}',
                  style: const TextStyle(
                      fontSize: 9.5, height: 1.2, color: DColor.body),
                ),
              ),
              const Positioned(
                right: 16,
                bottom: 16,
                child: Icon(Icons.chevron_right,
                    size: 18, color: DColor.inkSoft),
              ),
            ],
          ),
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
