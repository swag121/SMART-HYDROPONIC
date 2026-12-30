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
          DBack(x: 29.5, y: 57.5, onTap: () => Navigator.maybePop(context),
              bgColor: const Color(0xFFE7F1EB), bgSize: 40),
          const DText('Ganti Wi-Fi',
              x: 76, y: 64, size: 20, weight: FontWeight.w700),
          // Kartu perangkat (PNG y128-201).
          DBox(x: 24, y: 128, width: 363, height: 73, radius: 16),
          Positioned(left: 44, top: 145, child: Icon(Icons.wifi, size: 22, color: DColor.green)),
          DText(device.name,
              x: 90, y: 145, width: 240, size: 13, weight: FontWeight.w600),
          DText('${device.id == 0 ? 'SH-—' : 'SH-${'${device.id}'.padLeft(6, '0')}'} · '
              '${online ? 'Online' : 'Offline'}',
              x: 90, y: 168, width: 240, size: 9.5, color: DColor.muted),
          const DText('Hubungkan ke jaringan baru',
              x: 24, y: 225, size: 12.5, weight: FontWeight.w700),
          const DText(
            'Pilih Wi-Fi 2,4 GHz. Perangkat akan terputus sementara saat '
            'jaringan diganti.',
            x: 24, y: 269, width: 340, size: 10.5,
            color: DColor.muted, maxLines: 2, lineHeight: 1.5,
          ),
          // Jaringan saat ini (PNG y320-381, latar hijau muda).
          DBox(x: 24, y: 320, width: 363, height: 61, radius: 14,
              color: const Color(0xFFE3EEE4)),
          const Positioned(left: 44, top: 334,
              child: Icon(Icons.wifi_find, size: 18, color: DColor.green)),
          const DText('Jaringan saat ini',
              x: 68, y: 330, size: 9.5, color: DColor.muted),
          const DText('SSID belum dilaporkan perangkat',
              x: 68, y: 348, width: 300, size: 11, weight: FontWeight.w600),

          DBox(x: 24, y: 398, width: 363, height: 170, radius: 16),
          const DText('Jaringan tersedia',
              x: 40, y: 417, size: 9.5, color: DColor.muted),
          const DText('Daftar jaringan belum tersedia',
              x: 40, y: 448, width: 330, size: 12,
              weight: FontWeight.w600, color: DColor.inkDeep),
          const DText(
            'Pemindaian jaringan dilakukan oleh perangkat. Server belum '
            'menyediakan endpoint provisioning Wi-Fi, jadi jaringan tidak '
            'ditampilkan dan tidak ada yang bisa dipilih.',
            x: 40, y: 474, width: 330, size: 9.5,
            color: DColor.muted, maxLines: 4, lineHeight: 1.45,
          ),

          // Kata sandi (PNG label y590, kolom y608-657, catatan y678).
          const DText('Kata sandi Wi-Fi',
              x: 24, y: 590, size: 9.5, color: DColor.muted),
          const DBox(x: 24, y: 608, width: 363, height: 49, radius: 14,
              borderColor: Color(0xFFE3E1DA)),
          const DText('Pilih jaringan dulu',
              x: 42, y: 622, width: 300, size: 11, color: DColor.muted),
          const DText('Untuk jaringan yang dipilih di daftar atas',
              x: 24, y: 678, width: 363, size: 9, color: DColor.muted),

          // Tombol nyata: hanya aktif bila perangkat online DAN endpoint ada.
          Positioned(
            left: 24,
            top: 817,
            width: 363,
            height: 47,
            child: Material(
              color: DColor.trackDisabled,
              borderRadius: BorderRadius.circular(14),
              child: const Center(
                child: Text('Sambungkan ke Wi-Fi',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: DColor.muted)),
              ),
            ),
          ),
          // Batal sesuai PNG; catatan provisioning dipadatkan satu baris.
          Positioned(
            left: 24,
            top: 871, // -16: ruang navigation bar
            width: 363,
            height: 24,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: const Center(
                child: Text('Batal',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: DColor.muted)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
