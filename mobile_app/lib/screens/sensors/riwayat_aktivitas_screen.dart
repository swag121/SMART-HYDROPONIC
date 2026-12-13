import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/activity_log.dart';
import '../../services/activity_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// `riwayat aktifitas.png` (412x921). Datanya asli dari `GET /api/device-status-logs`
/// (tabel `device_status_logs` sudah ada); tidak ada aktivitas contoh.
class RiwayatAktivitasScreen extends StatefulWidget {
  const RiwayatAktivitasScreen({super.key, this.activityService});

  final ActivityService? activityService;

  @override
  State<RiwayatAktivitasScreen> createState() => _RiwayatAktivitasScreenState();
}

class _RiwayatAktivitasScreenState extends State<RiwayatAktivitasScreen> {
  late final ActivityService _service = widget.activityService ?? ActivityService();

  static const _filters = ['Semua', 'Manual', 'Otomatis', 'Sistem'];
  int _filter = 0;
  List<ActivityLog> _logs = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final logs = await _service.list();
      if (!mounted) return;
      setState(() {
        _logs = logs;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat riwayat aktivitas.';
        _loading = false;
      });
    }
  }

  List<ActivityLog> get _filtered => switch (_filter) {
        1 => _logs.where((l) => l.initiatedBy == 'user').toList(),
        2 => _logs.where((l) => l.initiatedBy == 'schedule').toList(),
        3 => _logs.where((l) => l.initiatedBy != 'user' && l.initiatedBy != 'schedule').toList(),
        _ => _logs,
      };

  static String _dayLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    if (day == today) return 'HARI INI';
    if (day == today.subtract(const Duration(days: 1))) return 'KEMARIN';
    return '';
  }

  static const _bulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  @override
  Widget build(BuildContext context) {
    final rows = _filtered;

    // Susun baris: judul kelompok + kartu, dengan jarak 104 px per kartu.
    final items = <Widget>[];
    double y = 318;
    DateTime? lastDay;
    var cardY = 339.0;
    var lastBottom = cardY;

    for (final log in rows) {
      final t = log.loggedAt?.toLocal();
      if (t != null) {
        final day = DateTime(t.year, t.month, t.day);
        if (lastDay == null || day != lastDay) {
          if (lastDay != null) y = math.max(y, cardY + 16);
          items.add(DText(
            '${_dayLabel(t)} ${t.day} ${_bulan[t.month - 1].toUpperCase()} ${t.year}'
                .trim(),
            x: 34,
            y: y,
            size: 9,
            letterSpacing: 0.5,
            weight: FontWeight.w600,
            color: DColor.label,
          ));
          cardY = y + 21;
          lastDay = day;
        }
      }
      items.addAll(_card(log, cardY));
      lastBottom = cardY + 92;
      cardY += 104;
      y = cardY;
    }

    final height = math.max(921.0, lastBottom + 24);

    return Scaffold(
      backgroundColor: DColor.bg,
      body: ColoredBox(
      color: DColor.bg,
      child: DesignCanvas(
        height: height,
        children: [
          DBack(x: 31, y: 40),
          const DText('Riwayat Aktivitas',
              x: 71, y: 48, size: 18, weight: FontWeight.w700),
          const DText('Pantau semua aktivitas kebunmu',
              x: 71, y: 66, size: 11, color: DColor.inkSoft),

          // Kartu filter terukur x31..380 y114..252.
          const DBox(x: 31, y: 114, width: 350, height: 138, radius: 16),
          const DText('Filter aktivitas',
              x: 48, y: 131, size: 11.5, weight: FontWeight.w600,
              color: DColor.cardTitle),
          const DBox(x: 48, y: 158, width: 128, height: 30, radius: 15,
              color: Color(0xFFEDF2ED)),
          const Positioned(
            left: 58, top: 164,
            child: Icon(Icons.calendar_today_outlined,
                size: 14, color: DColor.greenText),
          ),
          DText(_rowsRangeLabel(), x: 78, y: 166, width: 96, size: 9.5,
              color: DColor.body),
          const DBox(x: 216, y: 158, width: 150, height: 30, radius: 15,
              color: Color(0xFFEDF2ED)),
          const Positioned(
            left: 226, top: 166,
            child: Icon(Icons.tune, size: 13, color: DColor.greenText),
          ),
          DText(_filter == 0 ? 'Semua jenis' : _filters[_filter],
              x: 246, y: 166, width: 110, size: 9.5, color: DColor.body),

          for (var i = 0; i < _filters.length; i++)
            Positioned(
              left: 48 + i * 88,
              top: 202,
              width: 82,
              height: 28,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _filter = i),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _filter == i ? DColor.green : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      _filters[i],
                      style: TextStyle(
                        fontSize: 9.5,
                        height: 1,
                        fontWeight: FontWeight.w600,
                        color: _filter == i ? Colors.white : DColor.body,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          DText('${rows.length} aktivitas',
              x: 300, y: 202, width: 82, align: TextAlign.right, size: 9.5,
              color: DColor.body),

          const DText('Aktivitas terbaru',
              x: 33, y: 282, size: 12, weight: FontWeight.w600,
              color: DColor.cardTitle),

          if (_loading)
            const DText('Memuat riwayat…', x: 33, y: 339, size: 11,
                color: DColor.body)
          else if (_error != null)
            DText(_error!, x: 33, y: 339, width: 350, size: 11,
                color: DColor.danger)
          else if (rows.isEmpty)
            DEmptyRow(
              x: 31,
              y: 318,
              width: 350,
              height: 112,
              title: 'Belum ada aktivitas',
              body: 'Riwayat muncul setelah perangkat mengirim status atau '
                  'kamu mengubah jadwal/kontrol.',
            )
          else
            ...items,
        ],
      ),
      ),
    );
  }

  String _rowsRangeLabel() {
    final dated = _logs.where((l) => l.loggedAt != null).toList();
    if (dated.isEmpty) return 'Semua tanggal';
    final newest = dated.first.loggedAt!.toLocal();
    return '${newest.day} ${_bulan[newest.month - 1].substring(0, 3)} ${newest.year}';
  }

  List<Widget> _card(ActivityLog log, double y) {
    final badgeColor = switch (log.initiatedBy) {
      'user' => const Color(0xFFE7F3EA),
      'schedule' => const Color(0xFFE9F0FB),
      _ => const Color(0xFFF1EFE8),
    };
    final time = log.loggedAt?.toLocal();
    return [
      DBox(x: 31, y: y, width: 350, height: 92, radius: 16),
      DBox(
        x: 47, y: y + 18, width: 34, height: 34, radius: 12,
        color: DColor.greenSoft,
      ),
      Positioned(
        left: 55,
        top: y + 26,
        child: Icon(
          switch (log.status) {
            'online' => Icons.wifi_tethering,
            'offline' => Icons.wifi_off,
            _ => Icons.water_drop_outlined,
          },
          size: 18,
          color: DColor.green,
        ),
      ),
      DText(log.status.isEmpty ? 'Status perangkat' : log.status,
          x: 96, y: y + 17, width: 180, size: 12.5, weight: FontWeight.w600,
          color: DColor.cardTitle),
      DText(log.message ?? log.command ?? 'Tanpa keterangan',
          x: 96, y: y + 35, width: 230, size: 10.5, maxLines: 2,
          lineHeight: 1.35, color: DColor.body),
      DText('Pelaku: ${log.pelakuLabel}',
          x: 96, y: y + 61, width: 200, size: 9.5, color: DColor.inkSoft),
      if (time != null)
        DText('${time.hour.toString().padLeft(2, '0')}:'
            '${time.minute.toString().padLeft(2, '0')}',
            x: 96, y: y + 76, width: 80, size: 9, color: DColor.hintFaint),
      DBox(
        x: 296, y: y + 15, width: 68, height: 22, radius: 11,
        color: badgeColor,
      ),
      DText(log.kategoriLabel,
          x: 296, y: y + 21, width: 68, size: 9, align: TextAlign.center,
          weight: FontWeight.w600, color: DColor.greenText),
    ];
  }
}
