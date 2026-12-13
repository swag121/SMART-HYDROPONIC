import 'package:flutter/material.dart';

import '../../models/device.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// `ganti wifi.png` (412x921) + state Menghubungkan/Berhasil/Gagal.
///
/// Server belum punya endpoint provisioning (`POST /devices/{id}/wifi`), jadi
/// layar ini **tidak** memindai jaringan dan **tidak** mengaku berhasil
/// berganti. Daftar jaringan dan tombol hubungkan nonaktif sampai endpoint ada.
class GantiWifiScreen extends StatelessWidget {
  const GantiWifiScreen({super.key, required this.device});

  final Device device;

  @override
  Widget build(BuildContext context) {
    final online = device.isOnline;
    return ColoredBox(
      color: DColor.bg,
      child: DesignCanvas(
        height: 921,
        children: [
          DBack(x: 18, y: 52, onTap: () => Navigator.maybePop(context)),
          const DText('Ganti Wi-Fi',
              x: 76, y: 64, size: 16, weight: FontWeight.w700),
          DBox(x: 24, y: 130, width: 363, height: 69, radius: 16),
          Positioned(left: 44, top: 145, child: Icon(Icons.wifi, size: 22, color: DColor.green)),
          DText(device.name,
              x: 90, y: 145, width: 240, size: 13, weight: FontWeight.w600),
          DText('${device.id == 0 ? 'D. SH-—' : 'D. SH-${'${device.id}'.padLeft(6, '0')}'} · '
              '${online ? 'Online' : 'Offline'}',
              x: 90, y: 170, width: 240, size: 9.5, color: DColor.muted),
          const DText('Hubungkan ke jaringan baru',
              x: 24, y: 224, size: 12.5, weight: FontWeight.w700),
          const DText(
            'Pilih Wi-Fi 2,4 GHz. Perangkat akan terputus sementara saat '
            'jaringan diganti.',
            x: 24, y: 252, width: 340, size: 10.5,
            color: DColor.muted, maxLines: 2, lineHeight: 1.5,
          ),
          const DText('Jaringan saat ini',
              x: 24, y: 336, size: 9.5, color: DColor.muted),
          const DText('--',
              x: 24, y: 352, size: 13, weight: FontWeight.w600),
          const DText('SSID belum dilaporkan perangkat',
              x: 24, y: 374, size: 9, color: DColor.muted),

          DBox(x: 24, y: 400, width: 363, height: 166, radius: 16),
          const DText('Jaringan tersedia',
              x: 40, y: 417, size: 9.5, color: DColor.muted),
          const DText('Daftar jaringan belum tersedia',
              x: 40, y: 452, width: 330, size: 12,
              weight: FontWeight.w600, color: DColor.inkDeep),
          const DText(
            'Pemindaian jaringan dilakukan oleh perangkat. Server belum '
            'menyediakan endpoint provisioning Wi-Fi, jadi jaringan tidak '
            'ditampilkan dan tidak ada yang bisa dipilih.',
            x: 40, y: 476, width: 330, size: 9.5,
            color: DColor.muted, maxLines: 4, lineHeight: 1.45,
          ),

          // Tombol nyata: hanya aktif bila perangkat online DAN endpoint ada.
          Positioned(
            left: 24,
            top: 830,
            width: 363,
            height: 44,
            child: Material(
              color: DColor.trackDisabled,
              borderRadius: BorderRadius.circular(14),
              child: const Center(
                child: Text('Hubungkan',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: DColor.muted)),
              ),
            ),
          ),
          const DText(
            'Menunggu endpoint provisioning Wi-Fi di server (POST /devices/{id}/wifi).',
            x: 24, y: 884, width: 363, size: 9, color: DColor.muted,
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}
