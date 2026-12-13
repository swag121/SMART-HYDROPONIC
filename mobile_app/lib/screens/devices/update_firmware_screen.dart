import 'package:flutter/material.dart';

import '../../models/device.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// `update fimware.png` (412x921) + state Memperbarui/Berhasil/Gagal.
///
/// Tanpa endpoint firmware dan tanpa perangkat, layar ini tidak pernah
/// menyatakan "versi terbaru" atau "berhasil". Semua nilai "--".
class UpdateFirmwareScreen extends StatelessWidget {
  const UpdateFirmwareScreen({super.key, required this.device});

  final Device device;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: DColor.bg,
        child: DesignCanvas(
          height: 921,
          children: [
            DBack(x: 18, y: 52, onTap: () => Navigator.maybePop(context)),
            const DText('Update Firmware',
                x: 76, y: 64, size: 16, weight: FontWeight.w700),
            DBox(x: 24, y: 130, width: 363, height: 69, radius: 16),
            Positioned(left: 44, top: 145, child: Icon(Icons.system_update, size: 22, color: DColor.green)),
            DText(device.name,
                x: 90, y: 145, width: 240, size: 13, weight: FontWeight.w600),
            DText('${device.id == 0 ? 'D. SH-—' : 'D. SH-${'${device.id}'.padLeft(6, '0')}'} · '
                '${device.isOnline ? 'Online' : 'Offline'}',
                x: 90, y: 170, width: 240, size: 9.5, color: DColor.muted),

            const DText('Perangkat lebih optimal',
                x: 24, y: 224, size: 12.5, weight: FontWeight.w700),
            const DText(
              'Perbarui firmware untuk mendapatkan peningkatan kestabilan dan '
              'keamanan.',
              x: 24, y: 252, width: 340, size: 10.5,
              color: DColor.muted, maxLines: 2, lineHeight: 1.5,
            ),

            DBox(x: 24, y: 322, width: 363, height: 198, radius: 16),
            const DText('Versi saat ini',
                x: 42, y: 344, size: 9.5, color: DColor.muted),
            const DText('--',
                x: 42, y: 358, size: 13, weight: FontWeight.w600),
            const DText('Versi terbaru',
                x: 42, y: 383, size: 9.5, color: DColor.muted),
            const DText('--',
                x: 42, y: 397, size: 13, weight: FontWeight.w600),
            const DText('APA YANG BARU',
                x: 42, y: 419, size: 8.5, color: DColor.muted,
                letterSpacing: 0.6),
            const DText('· Koneksi Wi-Fi lebih stabil',
                x: 42, y: 449, width: 330, size: 10),
            const DText('· Pembacaan sensor lebih akurat',
                x: 42, y: 469, width: 330, size: 10),
            const DText('· Peningkatan keamanan perangkat',
                x: 42, y: 489, width: 330, size: 10),

            Positioned(
              left: 24,
              top: 830,
              width: 363,
              height: 44,
              child: Material(
                color: DColor.trackDisabled,
                borderRadius: BorderRadius.circular(14),
                child: const Center(
                  child: Text('Perbarui sekarang',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: DColor.muted)),
                ),
              ),
            ),
            const DText(
              'Versi firmware belum dilaporkan perangkat dan server belum '
              'menyediakan endpoint update.',
              x: 24, y: 884, width: 363, size: 9, color: DColor.muted,
              maxLines: 2,
            ),
          ],
        ),
      );
}
