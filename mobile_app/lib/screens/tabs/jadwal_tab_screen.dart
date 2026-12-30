import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/device.dart';
import '../../models/schedule.dart';
import '../../services/device_service.dart';
import '../../services/schedule_service.dart';
import '../../utils/cron_schedule.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';
import 'tambah_jadwal_screen.dart';

/// Tab Jadwal sesuai `jadwal perangkat.png` (412x921, tanpa bilah bawah pada
/// PNG; tab memakai bilah 84 px sehingga kanvas 837 px).
class JadwalTabScreen extends StatefulWidget {
  const JadwalTabScreen({
    super.key,
    this.scheduleService,
    this.deviceService,
  });

  final ScheduleService? scheduleService;
  final DeviceService? deviceService;

  @override
  State<JadwalTabScreen> createState() => JadwalTabScreenState();
}

class JadwalTabScreenState extends State<JadwalTabScreen> {
  late final ScheduleService _schedules =
      widget.scheduleService ?? ScheduleService();
  late final DeviceService _devices = widget.deviceService ?? DeviceService();

  List<Schedule> _list = const [];
  List<Device> _deviceList = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final devices = await _devices.list();
      final schedules = await _schedules.list();
      if (!mounted) return;
      setState(() {
        _deviceList = devices;
        _list = schedules;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat jadwal. Periksa koneksi server.';
        _loading = false;
      });
    }
  }

  Future<void> _openForm({Schedule? initial}) async {
    if (_deviceList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Hubungkan perangkat dulu: jadwal selalu terikat ke satu perangkat.',
          ),
        ),
      );
      return;
    }
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TambahJadwalScreen(
          devices: _deviceList,
          initial: initial,
          scheduleService: _schedules,
        ),
      ),
    );
    if (saved == true) reload();
  }

  Future<void> _actions(Schedule s) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: Color(0xFF168D68)),
              title: const Text('Ubah jadwal'),
              onTap: () {
                Navigator.pop(sheet);
                _openForm(initial: s);
              },
            ),
            ListTile(
              leading: Icon(
                s.isActive
                    ? Icons.pause_circle_outline
                    : Icons.play_circle_outline,
                color: const Color(0xFF168D68),
              ),
              title: Text(s.isActive ? 'Nonaktifkan jadwal' : 'Aktifkan jadwal'),
              onTap: () async {
                Navigator.pop(sheet);
                try {
                  await _schedules.update(s.id, {'is_active': !s.isActive});
                  reload();
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal mengubah jadwal: $e')),
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Color(0xFFBA1A1A)),
              title: const Text('Hapus jadwal'),
              onTap: () async {
                Navigator.pop(sheet);
                try {
                  await _schedules.delete(s.id);
                  reload();
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menghapus jadwal: $e')),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = _list.where((s) => s.isActive).length;
    // Daftar jadwal bertambah 141 px per kartu, jadi tinggi kanvas tidak boleh
    // tetap 837 (PNG hanya menggambarkan 1 kartu) atau kartu terakhir terpotong.
    final height = math.max(848.0, 218.0 + _list.length * 141.0 + 12.0);

    return ColoredBox(
      color: DColor.bg,
      child: DesignCanvas(
        height: height,
        children: [
          const DText('Jadwal Perangkat',
              x: 33, y: 48, size: 18, weight: FontWeight.w700),
          const DText('Atur otomatisasi kebunmu',
              x: 33, y: 68, size: 11, color: DColor.inkSoft),

          // Pita info terukur: #E7F3EA y98..165, di dalamnya lingkaran putih 30 px
          const DBox(
            x: 33,
            y: 98,
            width: 346,
            height: 68,
            color: DColor.banner,
            radius: 14,
          ),
          const DBox(
            x: 36,
            y: 116,
            width: 30,
            height: 30,
            radius: 15,
            color: Colors.white,
          ),
          const Positioned(
            left: 41,
            top: 121,
            child: Icon(Icons.auto_mode_outlined,
                size: 20, color: DColor.green),
          ),
          const DText('Otomatisasi aktif',
              x: 79, y: 116, size: 12, weight: FontWeight.w600,
              color: Color(0xFF203D31)),
          DText(
            _loading
                ? 'Memuat jadwal…'
                : (_error ?? '$active jadwal aktif dari ${_list.length} jadwal'),
            x: 79,
            y: 135,
            width: 230,
            size: 10.5,
            color: DColor.body,
          ),

          const DText('Jadwal Saya',
              x: 26, y: 189, size: 12, weight: FontWeight.w600,
              color: Color(0xFF203D31)),
          DText('${_list.length} jadwal',
              x: 300,
              y: 189,
              width: 82,
              align: TextAlign.right,
              size: 10,
              color: DColor.body),

          if (!_loading && _error == null && _list.isEmpty)
            DEmptyRow(
              x: 33,
              y: 218,
              width: 350,
              height: 126,
              title: 'Belum ada jadwal',
              body: _deviceList.isEmpty
                  ? 'Jadwal terikat ke perangkat. Hubungkan perangkat SmartHydro '
                      'lebih dulu lewat Pengaturan awal.'
                  : 'Tekan tombol + untuk membuat jadwal pompa otomatis.',
            )
          else
            for (var i = 0; i < _list.length; i++) ...[
              DBox(x: 33, y: 218 + i * 141, width: 350, height: 125),
              DText(_list[i].name,
                  x: 93, y: 232 + i * 141, width: 200, size: 13,
                  weight: FontWeight.w600),
              DText(
                CronSchedule.parse(_list[i].cronExpression)?.timeLabel ??
                    _list[i].cronExpression,
                x: 93,
                y: 246 + i * 141,
                size: 15,
                weight: FontWeight.w700,
                color: DColor.greenText,
              ),
              DText(_descOf(_list[i]),
                  x: 93, y: 272 + i * 141, width: 200, size: 10.5,
                  color: DColor.body),
              DSwitch(
                x: 324,
                y: 236 + i * 141,
                width: 47,
                value: _list[i].isActive,
                onChanged: (v) async {
                  try {
                    await _schedules.update(_list[i].id, {'is_active': v});
                    reload();
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Gagal mengubah jadwal: $e')),
                    );
                  }
                },
              ),
              DText(_list[i].isActive ? 'Aktif' : 'Nonaktif',
                  x: 48,
                  y: 308 + i * 141,
                  size: 10.5,
                  weight: FontWeight.w600,
                  color: _list[i].isActive ? DColor.greenText : DColor.inkSoft),
              DText('Atur jadwal',
                  x: 300,
                  y: 308 + i * 141,
                  width: 72,
                  align: TextAlign.right,
                  size: 11,
                  color: DColor.greenLink),
              Positioned(
                left: 290,
                top: 298 + i * 141,
                width: 90,
                height: 32,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _actions(_list[i]),
                ),
              ),
            ],

          // Tombol tambah. Desain menaruhnya di y=790 pada kanvas 921 tanpa
          // bilah bawah; di tab ini bilah 84 px memakan ruang itu, jadi
          // dinaikkan 18 px supaya tetap utuh (bukan terpotong).
          Positioned(
            left: 320,
            top: 772,
            width: 55,
            height: 57,
            child: GestureDetector(
              onTap: () => _openForm(initial: null),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: DColor.green,
                  borderRadius: BorderRadius.all(Radius.circular(28)),
                ),
                child: Icon(Icons.add, color: Colors.white, size: 26),
              ),
            ),
          ),
          // Catatan kaki: di tengah layar dan naik dari tepi bawah agar tidak
          // menempel bilah navigasi.
          const DText('Jadwal berjalan sesuai waktu perangkat',
              x: 0,
              y: 792,
              width: 412,
              align: TextAlign.center,
              size: 9.5,
              color: DColor.inkSoft),
        ],
      ),
    );
  }

  String _descOf(Schedule s) {
    final cron = CronSchedule.parse(s.cronExpression);
    final parts = <String>[];
    if (cron != null) parts.add(cron.daysLabel);
    if (s.durationMinutes != null) parts.add('${s.durationMinutes} menit');
    return parts.isEmpty ? s.cronExpression : parts.join(' · ');
  }
}
