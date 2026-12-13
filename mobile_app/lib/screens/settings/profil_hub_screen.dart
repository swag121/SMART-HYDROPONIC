import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/design_canvas.dart';
import '../ai/analisis_ai_screen.dart';
import '../devices/manajemen_perangkat_screen.dart';
import '../garden/kebun_saya_screen.dart';
import '../notifications/notifikasi_screen.dart';
import '../preview/ui_preview_gallery_screen.dart';
import '../sensors/riwayat_aktivitas_screen.dart';
import '../settings/edit_profil_screen.dart';
import '../settings/panduan_bantuan_screen.dart';
import '../settings/settings_screen.dart';
import '../settings/ubah_password_screen.dart';

/// Tab Profil sementara: menjaga akses ke Perangkat, Notifikasi, dan
/// Pengaturan setelah navigasi menjadi 5 tab. Layar Profil sendiri baru
/// memakai desain resmi pada Tahap B3, jadi tata letaknya memakai token
/// terukur (bukan warna/tombol karangan).
class ProfilHubScreen extends StatelessWidget {
  const ProfilHubScreen({super.key, required this.onLogout});

  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    final rows = <_Entry>[
      _Entry('Profil Saya', Icons.person_outline,
          () => Navigator.pushNamed(context, '/profile')),
      _Entry('Edit Profil', Icons.edit_outlined, () {
        Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => const EditProfilScreen()));
      }),
      _Entry('Ubah Password', Icons.lock_outline, () {
        Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => const UbahPasswordScreen()));
      }),
      _Entry('Riwayat Aktivitas', Icons.history, () {
        Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => const RiwayatAktivitasScreen()));
      }),
      _Entry('Panduan & Bantuan', Icons.help_outline, () {
        Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => const PanduanBantuanScreen()));
      }),
      _Entry('Manajemen Perangkat', Icons.devices_outlined, () {
        Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => const ManajemenPerangkatScreen()));
      }),
      _Entry('Kebun Saya', Icons.yard_outlined, () {
        Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => const KebunSayaScreen()));
      }),
      _Entry('Analisis AI', Icons.auto_awesome_outlined, () {
        Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => const AnalisisAiScreen()));
      }),
      _Entry('Notifikasi', Icons.notifications_outlined, () {
        Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => const NotifikasiScreen()));
      }),
      _Entry(
        'Pengaturan',
        Icons.settings_outlined,
        () => Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => SettingsScreen(onLogout: onLogout))),
      ),
    ];

    // Pintu masuk galeri pratinjau desain, hanya ada di build debug.
    if (kDebugMode) {
      rows.add(_Entry('UI Preview (debug)', Icons.grid_view_outlined, () {
        Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => const UiPreviewGalleryScreen()));
      }));
    }

    return ColoredBox(
      color: AppColors.background,
      child: DesignCanvas(
        height: 921 - 84,
        children: [
          DesignAt(
            x: 36,
            y: 79 - 22 * 0.22,
            width: 300,
            height: 32,
            child: const Text('Profil',
                maxLines: 1,
                style: TextStyle(
                    fontSize: 22,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: AppColors.headingGreen)),
          ),
          DesignAt(
            x: 33,
            y: 120,
            width: 346,
            height: rows.length * 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < rows.length; i++)
                    SizedBox(
                      height: 56,
                      child: InkWell(
                        onTap: rows[i].onTap,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Row(
                            children: [
                              Icon(rows[i].icon,
                                  size: 22, color: AppColors.inkLink),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(rows[i].label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 14,
                                        height: 1,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.inkStrong)),
                              ),
                              const Icon(Icons.chevron_right,
                                  size: 20, color: AppColors.navInactiveIcon),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Entry {
  const _Entry(this.label, this.icon, this.onTap);

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}
