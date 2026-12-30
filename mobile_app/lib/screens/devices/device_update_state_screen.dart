import 'package:flutter/material.dart';

import '../../models/device.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// Enam desain state layar perangkat: `Ganti Wi-Fi · Menghubungkan/Berhasil/Gagal`
/// dan `Update Firmware · Memperbarui/Berhasil/Gagal` (412x921).
///
/// Layar ini hanya boleh dibuka setelah proses provisioning/OTA yang nyata
/// memberi hasil. Tanpa [ssid]/[version] nilai ditampilkan "--" — tidak ada
/// SSID, versi, atau keberhasilan karangan.
enum DeviceUpdateKind { wifi, firmware }

enum DeviceUpdatePhase { working, success, failed }

class DeviceUpdateStateScreen extends StatelessWidget {
  const DeviceUpdateStateScreen({
    super.key,
    required this.device,
    required this.kind,
    required this.phase,
    this.ssid,
    this.version,
    this.frequency,
    this.lastSsid,
  });

  final Device device;
  final DeviceUpdateKind kind;
  final DeviceUpdatePhase phase;

  /// SSID tujuan, hanya diisi bila perangkat benar-benar melaporkannya.
  final String? ssid;
  final String? version;
  final String? frequency;
  final String? lastSsid;

  bool get _wifi => kind == DeviceUpdateKind.wifi;

  String get _idLine {
    final id = device.id == 0 ? 'D. SH-—' : 'D. SH-${'${device.id}'.padLeft(6, '0')}';
    final status = switch (phase) {
      DeviceUpdatePhase.working => _wifi ? 'Menghubungkan' : 'Memperbarui',
      DeviceUpdatePhase.success =>
        device.isOnline ? 'Online' : 'Belum dilaporkan',
      DeviceUpdatePhase.failed =>
        _wifi ? 'Koneksi belum terverifikasi' : 'Koneksi terputus',
    };
    return '$id · $status';
  }

  String get _title => switch ((kind, phase)) {
        (DeviceUpdateKind.wifi, DeviceUpdatePhase.working) =>
          'Menghubungkan perangkat',
        (DeviceUpdateKind.wifi, DeviceUpdatePhase.success) =>
          'Wi-Fi berhasil diganti',
        (DeviceUpdateKind.wifi, DeviceUpdatePhase.failed) =>
          'Belum bisa terhubung',
        (DeviceUpdateKind.firmware, DeviceUpdatePhase.working) =>
          'Memperbarui firmware',
        (DeviceUpdateKind.firmware, DeviceUpdatePhase.success) =>
          'Firmware sudah terbaru',
        (DeviceUpdateKind.firmware, DeviceUpdatePhase.failed) =>
          'Pembaruan belum selesai',
      };

  String get _body => switch ((kind, phase)) {
        (DeviceUpdateKind.wifi, DeviceUpdatePhase.working) =>
          'Sedang menyambungkan ${device.name} ke ${ssid ?? 'jaringan tujuan'}. '
              'Tunggu sebentar.',
        (DeviceUpdateKind.wifi, DeviceUpdatePhase.success) =>
          '${device.name} kini terhubung ke ${ssid ?? 'jaringan baru'} dan siap digunakan.',
        (DeviceUpdateKind.wifi, DeviceUpdatePhase.failed) =>
          '${device.name} belum terhubung ke ${ssid ?? 'jaringan tujuan'}. '
              'Periksa jaringan, lalu coba lagi.',
        (DeviceUpdateKind.firmware, DeviceUpdatePhase.working) =>
          'Firmware ${version ?? 'baru'} sedang dipasang. Perangkat akan memulai '
              'ulang secara otomatis.',
        (DeviceUpdateKind.firmware, DeviceUpdatePhase.success) =>
          'Pembaruan selesai. ${device.name} siap digunakan kembali.',
        (DeviceUpdateKind.firmware, DeviceUpdatePhase.failed) =>
          'Unduhan firmware terhenti karena koneksi terputus. Sambungkan kembali '
              'sebelum mencoba lagi.',
      };

  String get _note => switch ((kind, phase)) {
        (DeviceUpdateKind.wifi, DeviceUpdatePhase.working) =>
          'Tetap nyalakan perangkat dan dekatkan ke router selama proses berlangsung.',
        (DeviceUpdateKind.wifi, DeviceUpdatePhase.success) =>
          'Pengaturan dan jadwal perangkat tetap tersimpan. Kamu bisa kembali '
              'mengelola kebunmu.',
        (DeviceUpdateKind.wifi, DeviceUpdatePhase.failed) => lastSsid == null
            ? 'Status koneksi terakhir belum dilaporkan perangkat. Periksa kembali '
                'sebelum mencoba lagi.'
            : 'Status koneksi terakhir: $lastSsid. Periksa kembali perangkat '
                'sebelum mengirim perintah.',
        (DeviceUpdateKind.firmware, DeviceUpdatePhase.working) =>
          'Proses membutuhkan sekitar 3-5 menit. Jangan matikan perangkat atau '
              'putuskan Wi-Fi.',
        (DeviceUpdateKind.firmware, DeviceUpdatePhase.success) =>
          'Koneksi lebih stabil, pembacaan sensor lebih akurat, dan keamanan '
              'perangkat ditingkatkan.',
        (DeviceUpdateKind.firmware, DeviceUpdatePhase.failed) =>
          '${version ?? 'Firmware lama'} tetap terpasang. Pengaturan dan data '
              'perangkat tidak berubah.',
      };

  List<(String, String)> get _progressRows => _wifi
      ? const [
          ('Mengirim pengaturan', 'Selesai'),
          ('Menghubungkan ke Wi-Fi', 'Di proses'),
          ('Memeriksa koneksi', 'Menunggu'),
        ]
      : const [
          ('Mengunduh firmware', 'Selesai'),
          ('Memasang pembaruan', 'Di proses'),
          ('Memulai ulang perangkat', 'Menunggu'),
        ];

  List<(String, String)> get _summaryRows => _wifi
      ? [
          ('Jaringan baru', ssid ?? '--'),
          ('Frekuensi', frequency ?? '--'),
          ('Status perangkat',
              device.isOnline ? 'Online' : 'Belum dilaporkan'),
        ]
      : [
          ('Versi terpasang', version ?? '--'),
          ('Pembaruan', 'Berhasil'),
          ('Status perangkat',
              device.isOnline ? 'Online' : 'Belum dilaporkan'),
        ];

  List<String> get _tips => _wifi
      ? const [
          'Pastikan kata sandi Wi-Fi benar.',
          'Gunakan jaringan Wi-Fi 2,4 GHz.',
          'Dekatkan perangkat ke router.',
        ]
      : const [
          'Pastikan perangkat kembali online.',
          'Periksa kestabilan jaringan Wi-Fi.',
          'Pastikan baterai minimal 50%.',
        ];

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: DColor.bg,
        child: DesignCanvas(
          height: 921,
          children: [
            DBack(x: 29.5, y: 57.5, onTap: () => Navigator.maybePop(context),
                bgColor: const Color(0xFFE7F1EB), bgSize: 40),
            DText(_wifi ? 'Ganti Wi-Fi' : 'Update Firmware',
                x: 76, y: 64,
                size: 20, weight: FontWeight.w700),
            DBox(x: 24, y: 130, width: 363, height: 69, radius: 16),
            Positioned(
                left: 44,
                top: 145,
                child: Icon(_wifi ? Icons.wifi : Icons.system_update,
                    size: 22, color: DColor.green)),
            DText(device.name,
                x: 90, y: 145, width: 250, size: 13, weight: FontWeight.w600),
            DText(_idLine,
                x: 90, y: 170, width: 250, size: 9.5, color: DColor.muted),
            ..._statusCard(),
            if (phase == DeviceUpdatePhase.working) ..._progressList(),
            if (phase == DeviceUpdatePhase.success) ..._summaryList(),
            if (phase == DeviceUpdatePhase.failed) ..._tipsList(),
            ..._noteBox(),
            ..._bottom(context),
          ],
        ),
      );

  List<Widget> _statusCard() => [
        DBox(
          x: 24,
          y: 222,
          width: 363,
          height: phase == DeviceUpdatePhase.working ? 252 : 200,
          radius: 20,
        ),
        Positioned(
          left: 174,
          top: 244,
          width: 64,
          height: 64,
          child: Image.asset(_badgeAsset, fit: BoxFit.cover),
        ),
        DText(_title,
            x: 30,
            y: 327,
            width: 352,
            size: 16,
            weight: FontWeight.w700,
            align: TextAlign.center),
        DText(_body,
            x: 41,
            y: 370,
            width: 330,
            size: 10.5,
            color: DColor.body,
            maxLines: 3,
            lineHeight: 1.5,
            align: TextAlign.center),
        if (phase == DeviceUpdatePhase.working)
          DText(_wifi ? 'Langkah 2 dari 3' : 'Memasang pembaruan',
              x: 30,
              y: 440,
              width: 352,
              size: 10,
              color: DColor.muted,
              align: TextAlign.center),
      ];

  String get _badgeAsset => switch ((kind, phase)) {
        (DeviceUpdateKind.wifi, DeviceUpdatePhase.working) =>
          'assets/images/onboarding/badge_connecting.png',
        (DeviceUpdateKind.firmware, DeviceUpdatePhase.working) =>
          'assets/images/onboarding/badge_fw_progress.png',
        (_, DeviceUpdatePhase.success) =>
          'assets/images/onboarding/badge_success.png',
        (_, DeviceUpdatePhase.failed) =>
          'assets/images/onboarding/badge_failed.png',
      };

  List<Widget> _progressList() => [
        DBox(x: 24, y: 495, width: 363, height: 114, radius: 20),
        for (var i = 0; i < _progressRows.length; i++) ...[
          DText(_progressRows[i].$1,
              x: 43,
              y: 518 + i * 33,
              width: 240,
              size: 10.5,
              color: DColor.body),
          DText(_progressRows[i].$2,
              x: 270,
              y: 518 + i * 33,
              width: 100,
              size: 9.5,
              weight: FontWeight.w600,
              align: TextAlign.right),
        ],
      ];

  List<Widget> _summaryList() => [
        DBox(x: 24, y: 448, width: 363, height: 120, radius: 20),
        for (var i = 0; i < _summaryRows.length; i++) ...[
          DText(_summaryRows[i].$1,
              x: 42,
              y: 471 + i * 32.5,
              width: 210,
              size: 9.5,
              color: DColor.muted),
          DText(_summaryRows[i].$2,
              x: 200,
              y: 471 + i * 32.5,
              width: 170,
              size: 11,
              weight: FontWeight.w600,
              align: TextAlign.right),
        ],
      ];

  List<Widget> _tipsList() => [
        DBox(x: 24, y: 448, width: 363, height: 126, radius: 20),
        DText(_wifi ? 'Periksa sebelum mencoba lagi' : 'Siapkan pembaruan kembali',
            x: 42, y: 471, width: 330, size: 11, weight: FontWeight.w600),
        for (var i = 0; i < _tips.length; i++)
          DText('${i + 1}. ${_tips[i]}',
              x: 42,
              y: 507 + i * 20,
              width: 330,
              size: 9.5,
              color: DColor.body),
      ];

  List<Widget> _noteBox() {
    final failed = phase == DeviceUpdatePhase.failed;
    final top = switch (phase) {
      DeviceUpdatePhase.working => 638.0,
      DeviceUpdatePhase.success => 591.0,
      DeviceUpdatePhase.failed => 603.0,
    };
    return [
      DBox(
        x: 24,
        y: top,
        width: 363,
        height: 61,
        radius: 14,
        color: failed ? const Color(0xFFF8EFD8) : const Color(0xFFE3EEE4),
      ),
      DText(_note,
          x: 41,
          y: top + 17,
          width: 330,
          size: 9.5,
          maxLines: 2,
          lineHeight: 1.5,
          align: TextAlign.center),
    ];
  }

  List<Widget> _bottom(BuildContext context) {
    if (phase == DeviceUpdatePhase.working) {
      return [
        DText(_wifi ? 'Sedang menghubungkan' : 'Pembaruan sedang berlangsung',
            x: 0,
            y: 821,
            width: 412,
            size: 12.5,
            weight: FontWeight.w700,
            align: TextAlign.center),
        DText(
            _wifi
                ? 'Jangan tutup aplikasi terlebih dahulu'
                : 'Kontrol perangkat tidak tersedia sementara.',
            x: 0,
            y: 858,
            width: 412,
            size: 9.5,
            color: DColor.muted,
            align: TextAlign.center),
      ];
    }
    final success = phase == DeviceUpdatePhase.success;
    return [
      Positioned(
        left: 24,
        top: 817,
        width: 363,
        height: 47,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.maybePop(context),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF199E79),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                success ? 'Kembali ke Detail Perangkat' : 'Coba Lagi',
                style: const TextStyle(
                    fontSize: 12.5,
                    height: 1,
                    fontWeight: FontWeight.w600,
                    color: Colors.white),
              ),
            ),
          ),
        ),
      ),
      if (!success)
        DText(
            _wifi ? 'Pilih jaringan lain' : 'Kembali ke detail',
            x: 0,
            y: 869,
            width: 412,
            size: 10,
            weight: FontWeight.w600,
            color: DColor.body,
            align: TextAlign.center),
    ];
  }
}
