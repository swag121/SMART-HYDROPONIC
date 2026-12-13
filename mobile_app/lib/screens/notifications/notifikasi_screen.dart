import 'package:flutter/material.dart';

import '../../models/app_notification.dart';
import '../../services/notification_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// `notifikasi.png` (412x921).
/// Terukur: judul y89 x26; tautan "Tandai semua dibaca" y89 x274..385;
/// subjudul y112..121; pill filter terpilih 111x33 di x25 y148; kartu 370x99
/// di x21 y201, 311, 420, 529 (jarak 12, tinggi 99); ikon kartu 48 px di x33.
class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key, this.notificationService});

  final NotificationService? notificationService;

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  late final NotificationService _service =
      widget.notificationService ?? NotificationService();

  static const _filters = ['Semua', 'Peringatan', 'Info'];

  List<AppNotification> _rows = const [];
  int _filter = 0;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final rows = await _service.list();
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

  List<AppNotification> get _visible {
    if (_filter == 1) return _rows.where((n) => n.isAlert).toList();
    if (_filter == 2) return _rows.where((n) => !n.isAlert).toList();
    return _rows;
  }

  Future<void> _markAll() async {
    final unread = _rows.where((n) => !n.isRead).toList();
    if (unread.isEmpty) {
      _toast('Semua notifikasi sudah ditandai dibaca.');
      return;
    }
    var ok = 0;
    for (final n in unread) {
      try {
        await _service.markRead(n.id);
        ok++;
      } catch (_) {
        break;
      }
    }
    if (!mounted) return;
    _toast(ok == 0
        ? 'Gagal menandai dibaca. Periksa koneksi server.'
        : '$ok dari ${unread.length} notifikasi ditandai dibaca.');
    _load();
  }

  Future<void> _open(AppNotification n) async {
    if (!n.isRead) {
      try {
        await _service.markRead(n.id);
      } catch (_) {
        if (!mounted) return;
        _toast('Gagal menandai dibaca di server.');
        return;
      }
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(n.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(n.message),
            const SizedBox(height: 12),
            Text('${n.typeLabel} • ${_when(n.createdAt)}',
                style: const TextStyle(fontSize: 11, color: DColor.body)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
    _load();
  }

  void _toast(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final rows = _visible;
    return ColoredBox(
      color: DColor.bg,
      child: DesignCanvas(
        height: 921,
        children: [
          const DText('Notifikasi',
              x: 26, y: 86, size: 15, weight: FontWeight.w700),
          Positioned(
            left: 260,
            top: 82,
            width: 126,
            height: 24,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _loading ? null : _markAll,
              child: const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Tandai semua dibaca',
                  maxLines: 1,
                  style: TextStyle(
                      fontSize: 10.5,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF478564)),
                ),
              ),
            ),
          ),
          const DText('Pantau kondisi kebun hidroponikmu',
              x: 26, y: 112, width: 340, size: 10, color: DColor.body),

          // Filter: hanya pilihan aktif yang berbentuk pill putih (sesuai PNG).
          if (_filter == 0) const DBox(x: 25, y: 148, width: 111, height: 33,
              radius: 16),
          if (_filter == 1) const DBox(x: 136, y: 148, width: 111, height: 33,
              radius: 16),
          if (_filter == 2) const DBox(x: 247, y: 148, width: 111, height: 33,
              radius: 16),
          for (var i = 0; i < _filters.length; i++)
            Positioned(
              left: 25 + i * 111,
              top: 148,
              width: 111,
              height: 33,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _filter = i),
                child: Center(
                  child: Text(
                    _filters[i],
                    style: TextStyle(
                      fontSize: 11,
                      height: 1,
                      fontWeight:
                          _filter == i ? FontWeight.w700 : FontWeight.w500,
                      color: _filter == i ? DColor.ink : DColor.body,
                    ),
                  ),
                ),
              ),
            ),

          if (_loading)
            const DText('Memuat notifikasi…',
                x: 26, y: 200, width: 360, size: 11, color: DColor.body)
          else if (_failed)
            const DText(
                'Tidak dapat memuat notifikasi. Periksa koneksi server.',
                x: 21, y: 201, width: 370, size: 11, color: DColor.danger)
          else if (rows.isEmpty)
            DEmptyRow(
              x: 21,
              y: 201,
              width: 370,
              title: _filter == 0 ? 'Belum ada notifikasi' : 'Tidak ada di filter ini',
              body: 'Peringatan dan info muncul di sini saat perangkat '
                  'melaporkan kondisi kebun.',
            )
          else
            for (var i = 0; i < rows.length && i < 6; i++)
              _NotifCard(
                item: rows[i],
                x: 21,
                y: 201 + i * 109.4,
                onTap: () => _open(rows[i]),
              ),

          if (!_loading && !_failed && rows.length > 6)
            DText('+${rows.length - 6} notifikasi lain belum ditampilkan.',
                x: 21, y: 880, width: 370, size: 9.5, color: DColor.inkSoft),
        ],
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  const _NotifCard({
    required this.item,
    required this.x,
    required this.y,
    required this.onTap,
  });

  final AppNotification item;
  final double x;
  final double y;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: x,
      top: y,
      width: 370,
      height: 99,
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
                x: 12,
                y: 22,
                size: 48,
                asset: item.isAlert
                    ? 'assets/images/notif/ic_alert.png'
                    : 'assets/images/notif/ic_info.png',
              ),
              if (!item.isRead)
                Positioned(
                  right: 14,
                  top: 14,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                        color: DColor.green, shape: BoxShape.circle),
                  ),
                ),
              Positioned(
                left: 60,
                top: 22,
                width: 290,
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: DColor.cardTitle),
                ),
              ),
              Positioned(
                left: 60,
                top: 44,
                width: 292,
                child: Text(
                  item.message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 10,
                      height: 1.45,
                      color: DColor.body),
                ),
              ),
              Positioned(
                left: 60,
                bottom: 10,
                child: Text(
                  _when(item.createdAt),
                  style: const TextStyle(
                      fontSize: 9.5, height: 1, color: DColor.inkSoft),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _when(DateTime? time) {
  if (time == null) return 'Waktu tidak dilaporkan';
  final now = DateTime.now();
  final diff = now.difference(time);
  if (diff.inMinutes < 1) return 'Baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(time.year, time.month, time.day);
  final hm =
      '${time.hour.toString().padLeft(2, '0')}.${time.minute.toString().padLeft(2, '0')}';
  if (day == today) return 'Hari ini, $hm';
  if (today.difference(day).inDays == 1) return 'Kemarin, $hm';
  return '${time.day}/${time.month}/${time.year}, $hm';
}
