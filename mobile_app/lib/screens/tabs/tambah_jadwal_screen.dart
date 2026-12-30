import 'package:flutter/material.dart';

import '../../models/device.dart';
import '../../models/schedule.dart';
import '../../services/schedule_service.dart';
import '../../utils/cron_schedule.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// `tambah jadwal.png` (412x921) — halaman penuh, tanpa bilah bawah.
class TambahJadwalScreen extends StatefulWidget {
  const TambahJadwalScreen({
    super.key,
    required this.devices,
    this.initial,
    this.scheduleService,
  });

  final List<Device> devices;
  final Schedule? initial;
  final ScheduleService? scheduleService;

  @override
  State<TambahJadwalScreen> createState() => _TambahJadwalScreenState();
}

class _TambahJadwalScreenState extends State<TambahJadwalScreen> {
  late final ScheduleService _service =
      widget.scheduleService ?? ScheduleService();

  late int _deviceId = widget.initial?.deviceId ??
      (widget.devices.isEmpty ? 0 : widget.devices.first.id);
  late int _hour;
  late int _minute;
  late Set<int> _days;
  late int _duration;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final cron = CronSchedule.parse(widget.initial?.cronExpression ?? '0 7 * * *');
    _hour = cron?.hour ?? 7;
    _minute = cron?.minute ?? 0;
    _days = {...?cron?.days};
    _duration = widget.initial?.durationMinutes ?? 10;
  }

  Device? get _device {
    for (final d in widget.devices) {
      if (d.id == _deviceId) return d;
    }
    return widget.devices.isEmpty ? null : widget.devices.first;
  }

  String get _timeLabel =>
      '${_hour.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')}';

  String get _daysSummary {
    if (_days.isEmpty || _days.length == 7) return 'setiap hari';
    final chips = <String>[];
    for (var i = 0; i < CronSchedule.dayNames.length; i++) {
      if (_days.contains(CronSchedule.cronOfChip[i])) {
        chips.add(CronSchedule.dayNames[i]);
      }
    }
    return chips.join(', ');
  }

  Future<void> _pickDevice() async {
    if (widget.devices.isEmpty) return;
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
            for (final d in widget.devices)
              ListTile(
                title: Text(d.name),
                subtitle: Text(d.status),
                trailing: d.id == _deviceId
                    ? const Icon(Icons.check, color: Color(0xFF168D68))
                    : null,
                onTap: () {
                  setState(() => _deviceId = d.id);
                  Navigator.pop(sheet);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _hour, minute: _minute),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _hour = picked.hour;
        _minute = picked.minute;
      });
    }
  }

  Future<void> _pickDuration() async {
    final options = [5, 10, 15, 20, 30, 45, 60];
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
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Lama perangkat aktif (menit)',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in options)
                  ChoiceChip(
                    label: Text('$m menit'),
                    selected: m == _duration,
                    onSelected: (_) {
                      setState(() => _duration = m);
                      Navigator.pop(sheet);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final device = _device;
    if (device == null) return;
    setState(() => _saving = true);
    final cron = CronSchedule(minute: _minute, hour: _hour, days: _days);
    try {
      if (widget.initial != null) {
        await _service.update(widget.initial!.id, {
          'name': device.name,
          'cron_expression': cron.toCron(),
          'duration_minutes': _duration,
          'is_active': widget.initial!.isActive,
        });
      } else {
        await _service.create(device.id, {
          'name': device.name,
          'cron_expression': cron.toCron(),
          'duration_minutes': _duration,
          'is_active': true,
        });
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menyimpan jadwal: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DColor.bg,
      body: DesignCanvas(
        height: 921,
        children: [
          DBack(x: 30.5, y: 52.5, bgColor: const Color(0xFFE7F1EB), bgSize: 34),
          DText(widget.initial == null ? 'Tambah Jadwal' : 'Ubah Jadwal',
              x: 72, y: 51, size: 18, weight: FontWeight.w700),
          const DText('Buat otomatisasi perangkat baru',
              x: 72, y: 72, size: 11, color: DColor.inkSoft),

          // Pita info terukur #E7F3EA y102..163 (bukan kartu putih)
          const DBox(
            x: 32,
            y: 102,
            width: 348,
            height: 62,
            radius: 14,
            color: DColor.banner,
          ),
          const DBox(
            x: 44,
            y: 117,
            width: 32,
            height: 32,
            radius: 16,
            color: Colors.white,
          ),
          const Positioned(
            left: 51,
            top: 124,
            child: Icon(Icons.event_note_outlined, size: 18, color: DColor.green),
          ),
          DText(widget.initial == null ? 'Jadwal baru' : 'Ubah jadwal',
              x: 88, y: 117, size: 12, weight: FontWeight.w600),
          const DText('Tentukan perangkat dan waktu operasional',
              x: 88, y: 134, size: 10, color: DColor.body),

          const DText('PILIH PERANGKAT',
              x: 31, y: 193, size: 9.5, letterSpacing: 0.6,
              weight: FontWeight.w600, color: DColor.label),
          const DBox(x: 32, y: 214, width: 348, height: 46, radius: 12),
          const DText('Perangkat',
              x: 45, y: 220, size: 9, color: DColor.greenPale),
          DText(_device?.name ?? 'Belum ada perangkat',
              x: 45, y: 234, width: 280, size: 12.5, weight: FontWeight.w600),
          const Positioned(
            left: 348,
            top: 226,
            child: Icon(Icons.expand_more, size: 20, color: DColor.body),
          ),
          Positioned(
            left: 32,
            top: 214,
            width: 348,
            height: 46,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _pickDevice,
            ),
          ),

          const DText('WAKTU MULAI',
              x: 31, y: 283, size: 9.5, letterSpacing: 0.6,
              weight: FontWeight.w600, color: DColor.label),
          const DText('DURASI',
              x: 213, y: 283, size: 9.5, letterSpacing: 0.6,
              weight: FontWeight.w600, color: DColor.label),
          const DBox(x: 32, y: 303, width: 164, height: 66, radius: 12),
          const DText('Jam mulai',
              x: 45, y: 310, size: 9, color: DColor.greenPale),
          DText(_timeLabel,
              x: 45, y: 325, size: 15, weight: FontWeight.w700,
              color: DColor.greenText),
          Positioned(
            left: 32,
            top: 303,
            width: 164,
            height: 66,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _pickTime,
            ),
          ),
          const DBox(x: 214, y: 303, width: 166, height: 66, radius: 12),
          const DText('Lama perangkat aktif',
              x: 227, y: 310, size: 9, color: DColor.greenPale),
          DText('$_duration',
              x: 227, y: 325, size: 15, weight: FontWeight.w700,
              color: DColor.greenText),
          const DText('menit',
              x: 262, y: 332, size: 9, color: DColor.body),
          Positioned(
            left: 214,
            top: 303,
            width: 166,
            height: 66,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _pickDuration,
            ),
          ),

          const DText('ULANGI PADA HARI',
              x: 31, y: 400, size: 9.5, letterSpacing: 0.6,
              weight: FontWeight.w600, color: DColor.label),
          DText(_days.length >= 7 ? 'Batalkan semua' : 'Pilih semua',
              x: 300,
              y: 400,
              width: 82,
              align: TextAlign.right,
              size: 10,
              color: DColor.greenLink),
          Positioned(
            left: 300,
            top: 396,
            width: 82,
            height: 22,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() {
                if (_days.length >= 7) {
                  _days = {};
                } else {
                  _days = {...CronSchedule.cronOfChip};
                }
              }),
            ),
          ),
          for (var i = 0; i < CronSchedule.dayNames.length; i++)
            _dayChip(i),

          const DText('Ringkasan jadwal',
              x: 47, y: 501, size: 11, weight: FontWeight.w600,
              color: DColor.greenMuted),
          DText(
            '${_device?.name ?? 'Perangkat'} aktif pukul $_timeLabel selama '
            '$_duration menit, $_daysSummary.',
            x: 47,
            y: 518,
            width: 320,
            size: 10.5,
            lineHeight: 1.35,
            maxLines: 3,
            color: DColor.body,
          ),

          DButton(
            x: 31,
            y: 583,
            width: 350,
            label: _saving
                ? 'Menyimpan…'
                : (widget.initial == null ? 'Simpan Jadwal' : 'Simpan Perubahan'),
            onPressed: _saving || _device == null ? null : _save,
          ),
          const DText('Jadwal dapat diubah kapan saja',
              x: 31,
              y: 648,
              width: 350,
              align: TextAlign.center,
              size: 9.5,
              color: DColor.inkSoft),
        ],
      ),
    );
  }

  Widget _dayChip(int i) {
    final cronDay = CronSchedule.cronOfChip[i];
    final selected = _days.contains(cronDay);
    return Positioned(
      left: 31 + i * 49,
      top: 420,
      width: 43,
      height: 42,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() {
          if (selected) {
            _days.remove(cronDay);
          } else {
            _days.add(cronDay);
          }
        }),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? DColor.green : Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              CronSchedule.dayNames[i],
              maxLines: 1,
              style: TextStyle(
                fontSize: 10,
                height: 1,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : DColor.body,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
