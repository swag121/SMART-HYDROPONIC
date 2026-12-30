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
          DBack(
            x: 35.5,
            y: 92.5,
            onTap: () => Navigator.maybePop(context),
            bgColor: Colors.white,
            bgRadius: 10,
            bgSize: 40,
          ),
          const DText('Pengaturan Notifikasi',
              x: 111, y: 99, size: 19, weight: FontWeight.w700),
          // Banner hijau terukur x30..380 y143..219.
          const DBox(
            x: 30, y: 143, width: 350, height: 76, radius: 16,
            color: Color(0xFFDCEFE3),
          ),
          const DBox(
            x: 46, y: 160, width: 40, height: 40, radius: 20,
            color: Color(0xFF1E9E64),
          ),
          const Positioned(
            left: 55, top: 169,
            child: Icon(Icons.notifications_active_outlined,
                size: 22, color: Colors.white),
          ),
          const DText('Tetap terhubung dengan kebunmu',
              x: 101, y: 163, size: 14.5, weight: FontWeight.w700,
              color: Color(0xFF14532D)),
          const DText(
            'Atur notifikasi yang ingin kamu terima\ndari SmartHydro.',
            x: 101,
            y: 184,
            width: 250,
            size: 11.5,
            maxLines: 2,
            lineHeight: 1.35,
            color: Color(0xFF14532D),
          ),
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
      // Kartu putih x31..380 y253..591.
      DBox(x: 31, y: 253, width: 349, height: 338, radius: 18),
      _baris(
        y: 268,
        ikon: Icons.warning_amber_rounded,
        warna: const Color(0xFFDC4C4C),
        latar: const Color(0xFFFDECEC),
        judul: 'Peringatan Sensor',
        isi: 'pH, EC, suhu & level air di luar batas',
        nilai: p.sensorAlert,
        onChanged: (v) => _ubah((x) => x.copyWith(sensorAlert: v)),
      ),
      DBox(x: 47, y: 325, width: 318, height: 1, radius: 0,
          color: const Color(0xFFF1F2F2)),
      _baris(
        y: 344,
        ikon: Icons.wifi_off_rounded,
        warna: const Color(0xFFE39A1B),
        latar: const Color(0xFFFFF3DF),
        judul: 'Perangkat Offline',
        isi: 'Saat perangkat kebun terputus',
        nilai: p.deviceOffline,
        onChanged: (v) => _ubah((x) => x.copyWith(deviceOffline: v)),
      ),
      DBox(x: 47, y: 401, width: 318, height: 1, radius: 0,
          color: const Color(0xFFF1F2F2)),
      _baris(
        y: 420,
        ikon: Icons.calendar_month_outlined,
        warna: const Color(0xFF3B82C4),
        latar: const Color(0xFFE3F1FB),
        judul: 'Jadwal',
        isi: 'Pengingat penyiraman & nutrisi',
        nilai: p.scheduleReminder,
        onChanged: (v) => _ubah((x) => x.copyWith(scheduleReminder: v)),
      ),
      DBox(x: 47, y: 477, width: 318, height: 1, radius: 0,
          color: const Color(0xFFF1F2F2)),
      _baris(
        y: 496,
        ikon: Icons.lightbulb_outline,
        warna: const Color(0xFF1E9E64),
        latar: const Color(0xFFDCEFE3),
        judul: 'Tips & Edukasi',
        isi: 'Tips merawat tanaman hidroponik',
        nilai: p.tips,
        onChanged: (v) => _ubah((x) => x.copyWith(tips: v)),
      ),
      const DText('Peringatan sensor sangat disarankan tetap aktif.',
          x: 48, y: 562, width: 300, size: 9.5, color: DColor.muted),

      const DText('JAM TENANG',
          x: 31, y: 623, size: 9, color: DColor.muted, letterSpacing: 0.6),
      // Kartu jam tenang x31..380 y647..793.
      DBox(x: 31, y: 647, width: 349, height: 146, radius: 18),
      DBox(x: 47, y: 661, width: 44, height: 44, radius: 13,
          color: const Color(0xFFE9E4F7)),
      const Positioned(
        left: 60, top: 674,
        child: Icon(Icons.nightlight_round, size: 19, color: Color(0xFF6D54B8)),
      ),
      const DText('Jam Tenang',
          x: 104, y: 670, size: 12.5, weight: FontWeight.w600,
          color: DColor.inkDeep),
      const DText('Jangan ganggu (Do Not Disturb)',
          x: 104, y: 691, width: 220, size: 9.5, color: DColor.muted),
      DSwitch(
        x: 329,
        y: 672,
        value: p.quietHours,
        onChanged: (v) => _ubah((x) => x.copyWith(quietHours: v)),
      ),
      _jamBox(label: 'Mulai', nilai: p.quietStart, x: 46,
          onTap: () => _pilihJam(mulai: true)),
      _jamBox(label: 'Selesai', nilai: p.quietEnd, x: 214,
          onTap: () => _pilihJam(mulai: false)),
      const Positioned(
        left: 199, top: 742,
        child: Icon(Icons.arrow_forward, size: 16, color: Color(0xFFA9AEB9)),
      ),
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
    required IconData ikon,
    required Color warna,
    required Color latar,
    required String judul,
    required String isi,
    required bool nilai,
    required ValueChanged<bool> onChanged,
  }) =>
      Stack(
        children: [
          DBox(x: 47, y: y, width: 44, height: 40, radius: 12, color: latar),
          Positioned(
            left: 60, top: y + 10,
            child: Icon(ikon, size: 18, color: warna),
          ),
          DText(judul, x: 104, y: y + 4, size: 12.5, weight: FontWeight.w600,
              color: DColor.inkDeep),
          DText(isi, x: 104, y: y + 25, width: 220, size: 9.5,
              color: DColor.muted),
          DSwitch(x: 329, y: y + 9, value: nilai, onChanged: onChanged),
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
          Positioned(
            left: x,
            top: 721,
            width: 150,
            height: 56,
            child: Material(
              color: const Color(0xFFF3F1EA),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.only(left: 15, top: 11),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: const TextStyle(
                              fontSize: 9,
                              height: 1,
                              color: DColor.muted)),
                      const SizedBox(height: 8),
                      Text(nilai,
                          style: const TextStyle(
                              fontSize: 14,
                              height: 1,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF14532D))),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
}
