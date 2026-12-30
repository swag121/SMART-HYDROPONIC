import 'package:flutter/material.dart';

import '../../models/device.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// `update fimware.png` (412x921) + state Memperbarui/Berhasil/Gagal.
///
/// Tanpa endpoint firmware dan tanpa perangkat, layar ini tidak pernah
/// menyatakan "versi terbaru" atau "berhasil". Semua nilai "--".
/// Baris centang syarat pembaruan: lingkaran hijau + label.
class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.y, required this.label});

  final double y;
  final String label;

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Positioned(
            left: 25,
            top: y - 1,
            child: const Icon(Icons.check_circle_rounded,
                size: 14, color: DColor.green),
          ),
          DText(label, x: 43, y: y, width: 340, size: 13,
              color: DColor.body),
        ],
      );
}

class UpdateFirmwareScreen extends StatelessWidget {
  const UpdateFirmwareScreen({super.key, required this.device});

  final Device device;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: DColor.bg,
        child: DesignCanvas(
          height: 921,
          children: [
            DBack(x: 29.5, y: 57.5, onTap: () => Navigator.maybePop(context),
                bgColor: const Color(0xFFE7F1EB), bgSize: 40),
            const DText('Update Firmware',
                x: 76, y: 64, width: 312, size: 20, weight: FontWeight.w700),
            DBox(x: 24, y: 128, width: 364, height: 74, radius: 16),
            Positioned(
                left: 40,
                top: 144,
                child: Icon(Icons.system_update,
                    size: 26, color: DColor.green)),
            DText(device.name,
                x: 80, y: 149, width: 292, size: 16, weight: FontWeight.w600),
            DText('ID: ${device.id == 0 ? 'SH-—' : 'SH-${'${device.id}'.padLeft(6, '0')}'} · '
                '${device.isOnline ? 'Online' : 'Offline'}',
                x: 80, y: 173, width: 292, size: 12, color: DColor.muted),

            const DText('Perangkat lebih optimal',
                x: 24, y: 225, width: 364, size: 24,
                weight: FontWeight.w700, lineHeight: 1.42),
            const DText(
              'Perbarui firmware untuk mendapatkan peningkatan kestabilan dan '
              'keamanan.',
              x: 24, y: 268, width: 364, size: 14,
              color: DColor.body, maxLines: 2, lineHeight: 1.43,
            ),

            DBox(x: 24, y: 320, width: 364, height: 203, radius: 16),
            const DText('Versi saat ini',
                x: 42, y: 345, width: 158, size: 13, color: DColor.muted),
            const DText('--',
                x: 212, y: 341, width: 158, align: TextAlign.right,
                size: 16, weight: FontWeight.w600, color: DColor.inkDeep),
            const DText('Versi terbaru',
                x: 42, y: 383, width: 158, size: 13, color: DColor.muted),
            const DText('--',
                x: 212, y: 379, width: 158, align: TextAlign.right,
                size: 16, weight: FontWeight.w600, color: DColor.inkDeep),
            const DText('APA YANG BARU',
                x: 42, y: 419, width: 328, size: 12,
                weight: FontWeight.w600, color: DColor.muted,
                letterSpacing: 0.6),
            const DText('· Koneksi Wi-Fi lebih stabil',
                x: 42, y: 449, width: 330, size: 13, color: DColor.body),
            const DText('· Pembacaan sensor lebih akurat',
                x: 42, y: 469, width: 330, size: 13, color: DColor.body),
            const DText('· Peningkatan keamanan perangkat',
                x: 42, y: 489, width: 330, size: 13, color: DColor.body),

            // Syarat sebelum memperbarui (Figma 24,539 364x91). Baterai bukan
            // data karangan: ditulis apa adanya sampai perangkat melaporkannya.
            const DText('Sebelum memperbarui',
                x: 24, y: 544, width: 364, size: 16, weight: FontWeight.w700),
            const _CheckRow(y: 575, label: 'Perangkat online dan Wi-Fi stabil'),
            const _CheckRow(y: 596, label: 'Baterai belum dilaporkan perangkat'),
            const _CheckRow(y: 616, label: 'Tetap nyalakan perangkat selama proses'),

            // Kotak catatan krem: warna diukur dari PNG (248,238,216).
            DBox(x: 24, y: 646, width: 364, height: 62, radius: 14,
                color: Color(0xFFF8EED8)),
            const DText(
              'Pembaruan membutuhkan sekitar 3-5 menit. Kontrol perangkat '
              'tidak tersedia sementara.',
              x: 66, y: 662, width: 310, size: 13,
              color: Color(0xFFA6844B), maxLines: 2, lineHeight: 1.46),

            Positioned(
              left: 24,
              top: 817,
              width: 364,
              height: 48,
              child: Material(
                color: DColor.trackDisabled,
                borderRadius: BorderRadius.circular(12),
                child: const Center(
                  child: Text('Update firmware',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: DColor.muted)),
                ),
              ),
            ),
            // Endpoint OTA belum ada -> tombol tetap nonaktif (abu-abu).
            Positioned(
              left: 24,
              top: 865, // -16: ruang navigation bar
              width: 364,
              height: 40,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: const Center(
                  child: Text('Kembali ke detail',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: DColor.muted)),
                ),
              ),
            ),
          ],
        ),
      );
}
