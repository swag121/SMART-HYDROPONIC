import 'package:flutter/material.dart';

import '../../models/notification_preference.dart';
import '../../services/notification_preference_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// `perangkat notifikasi.png` (412x921) — "Pengaturan Notifikasi".
///
/// Terukur: judul y99; kartu jenis notifikasi x31 y250..585; empat baris
/// berjarak 76 px (sakelar 42x24 di x329 y277/353/429/505); catatan y560;
/// label JAM TENANG y623; kartu jam tenang y651..788; tombol simpan
/// x30..379 y829..868.
///
/// Data dari `GET/PUT /api/notification-preferences`; tanpa server tampil
/// pesan galat, bukan sakelar palsu.
class NotificationPreferenceScreen extends StatefulWidget {
  const NotificationPreferenceScreen({super.key, this.service});

  final NotificationPreferenceService? service;

  @override
  State<NotificationPreferenceScreen> createState() =>
      _NotificationPreferenceScreenState();
}

class _NotificationPreferenceScreenState
    extends State<NotificationPreferenceScreen> {
  late final NotificationPreferenceService _service =
      widget.service ?? NotificationPreferenceService();

  NotificationPreference? _pref;
  bool _memuat = true;
  bool _menyimpan = false;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _galat = null;
    });
    try {
      final pref = await _service.get();
      if (!mounted) return;
      setState(() {
        _pref = pref;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _galat = '$e';
        _memuat = false;
      });
    }
  }

  Future<void> _simpan() async {
    final pref = _pref;
    if (pref == null) return;
    setState(() => _menyimpan = true);
    try {
      final hasil = await _service.save(pref);
      if (!mounted) return;
      setState(() {
        _pref = hasil;
        _menyimpan = false;
      });
      _pesan('Preferensi notifikasi tersimpan di server.');
    } catch (e) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      _pesan('Gagal menyimpan: $e');
    }
  }

  void _pesan(String teks) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(teks)));

  void _ubah(NotificationPreference Function(NotificationPreference) f) {
    final pref = _pref;
    if (pref == null) return;
    setState(() => _pref = f(pref));
  }

  Future<void> _pilihJam({required bool mulai}) async {
    final pref = _pref;
    if (pref == null) return;
    final bagian = (mulai ? pref.quietStart : pref.quietEnd).split(':');
    final awal = TimeOfDay(
      hour: int.tryParse(bagian.first) ?? 0,
      minute: int.tryParse(bagian.last) ?? 0,
    );
    final pilih = await showTimePicker(context: context, initialTime: awal);
    if (pilih == null || !mounted) return;
    final teks = '${pilih.hour.toString().padLeft(2, '0')}:'
        '${pilih.minute.toString().padLeft(2, '0')}';
    _ubah((p) => mulai ? p.copyWith(quietStart: teks) : p.copyWith(quietEnd: teks));
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: DColor.bg,
      child: DesignCanvas(
        height: 921,
        children: [
          DBack(x: 18, y: 88, onTap: () => Navigator.maybePop(context)),
          const DText('Pengaturan Notifikasi',
              x: 56, y: 99, size: 16, weight: FontWeight.w700),
          const DText('Tetap terhubung dengan kebunmu',
              x: 30, y: 164, width: 352, size: 13,
              align: TextAlign.center, color: DColor.inkDeep),
          const DText('Atur notifikasi yang ingin kamu terima dari SmartHydro.',
              x: 30, y: 186, width: 352, size: 10.5,
              align: TextAlign.center, color: DColor.muted, maxLines: 2),
          ..._isi(),
        ],
      ),
    );
  }

  List<Widget> _isi() {
    if (_memuat) {
      return const [
        DText('Memuat preferensi…', x: 31, y: 250, size: 11, color: DColor.body),
      ];
    }
    if (_galat != null || _pref == null) {
      return [
        DBox(x: 31, y: 250, width: 349, height: 120),
        const DText('Preferensi notifikasi tidak dapat dimuat',
            x: 47, y: 280, size: 13, weight: FontWeight.w600),
        DText(_galat ?? '-', x: 47, y: 302,
            width: 317, size: 10, color: DColor.muted, maxLines: 3),
        Positioned(
          left: 47,
          top: 340,
          width: 120,
          height: 30,
          child: TextButton(onPressed: _muat, child: const Text('Coba lagi')),
        ),
      ];
    }

    final p = _pref!;
    return [
      const DText('JENIS NOTIFIKASI',
          x: 31, y: 237, size: 9, color: DColor.muted, letterSpacing: 0.6),
      DBox(x: 31, y: 250, width: 349, height: 335, radius: 18),
      _baris(
        y: 271,
        judul: 'Peringatan Sensor',
        isi: 'PH, EC, suhu & level air di luar batas',
        nilai: p.sensorAlert,
        onChanged: (v) => _ubah((x) => x.copyWith(sensorAlert: v)),
      ),
      _baris(
        y: 347,
        judul: 'Perangkat Offline',
        isi: 'Saat perangkat kebun terputus',
        nilai: p.deviceOffline,
        onChanged: (v) => _ubah((x) => x.copyWith(deviceOffline: v)),
      ),
      _baris(
        y: 423,
        judul: 'Jadwal',
        isi: 'Pengingat penyiraman & nutrisi',
        nilai: p.scheduleReminder,
        onChanged: (v) => _ubah((x) => x.copyWith(scheduleReminder: v)),
      ),
      _baris(
        y: 499,
        judul: 'Tips & Edukasi',
        isi: 'Tips merawat tanaman hidroponik',
        nilai: p.tips,
        onChanged: (v) => _ubah((x) => x.copyWith(tips: v)),
      ),
      const DText('Peringatan sensor sangat disarankan tetap aktif.',
          x: 48, y: 560, width: 300, size: 9.5, color: DColor.muted),

      const DText('JAM TENANG',
          x: 31, y: 623, size: 9, color: DColor.muted, letterSpacing: 0.6),
      DBox(x: 31, y: 651, width: 349, height: 137, radius: 18),
      const DText('Jam Tenang',
          x: 47, y: 667, size: 12.5, weight: FontWeight.w600,
          color: DColor.inkDeep),
      const DText('Jangan ganggu (Do Not Disturb)',
          x: 47, y: 688, width: 250, size: 9.5, color: DColor.muted),
      DSwitch(
        x: 329,
        y: 669,
        value: p.quietHours,
        onChanged: (v) => _ubah((x) => x.copyWith(quietHours: v)),
      ),
      _jamBox(label: 'Mulai', nilai: p.quietStart, x: 47, onTap: () => _pilihJam(mulai: true)),
      _jamBox(label: 'Selesai', nilai: p.quietEnd, x: 214, onTap: () => _pilihJam(mulai: false)),
      const DText('Peringatan kritis tetap dikirim saat jam tenang.',
          x: 47, y: 809, width: 300, size: 9.5, color: DColor.muted),

      Positioned(
        left: 30,
        top: 829,
        width: 349,
        height: 40,
        child: Material(
          color: _menyimpan ? DColor.trackOff : DColor.green,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _menyimpan ? null : _simpan,
            child: Center(
              child: Text(
                _menyimpan ? 'Menyimpan…' : 'Simpan Pengaturan',
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
      const DText(
        'Notifikasi push butuh aplikasi terpasang; preferensi ini mengatur '
        'jenis notifikasi yang dikirim server.',
        x: 31, y: 880, width: 349, size: 9, color: DColor.muted, maxLines: 2,
      ),
    ];
  }

  Widget _baris({
    required double y,
    required String judul,
    required String isi,
    required bool nilai,
    required ValueChanged<bool> onChanged,
  }) =>
      Stack(
        children: [
          DText(judul, x: 47, y: y, size: 12.5, weight: FontWeight.w600,
              color: DColor.inkDeep),
          DText(isi, x: 47, y: y + 21, width: 260, size: 9.5,
              color: DColor.muted),
          DSwitch(x: 329, y: y + 6, value: nilai, onChanged: onChanged),
        ],
      );

  Widget _jamBox({
    required String label,
    required String nilai,
    required double x,
    required VoidCallback onTap,
  }) =>
      Stack(
        children: [
          DText(label, x: x, y: 731, size: 9, color: DColor.muted),
          Positioned(
            left: x - 8,
            top: 744,
            width: 152,
            height: 30,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: onTap,
                child: Center(
                  child: Text(nilai,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: DColor.inkDeep)),
                ),
              ),
            ),
          ),
        ],
      );
}
