import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../services/profile_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format_tanggal.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';
import '../ai/analisis_ai_screen.dart';
import '../devices/manajemen_perangkat_screen.dart';
import '../garden/kebun_saya_screen.dart';
import '../notifications/notifikasi_screen.dart';
import '../preview/ui_preview_gallery_screen.dart';
import '../sensors/riwayat_aktivitas_screen.dart';
import '../settings/edit_profil_screen.dart';
import '../settings/panduan_bantuan_screen.dart';
import '../settings/profile_screen.dart';
import '../settings/settings_screen.dart';
import '../settings/ubah_password_screen.dart';

/// Tab Profil: kartu akun (nama & email nyata dari sesi / GET /profile) lalu
/// menu yang dikelompokkan — Akun, Kebun & Perangkat, Lainnya — dan tombol
/// Keluar. Semua tujuan navigasi sama dengan sebelumnya; keluar selalu minta
/// konfirmasi lebih dulu.
class ProfilHubScreen extends StatefulWidget {
  const ProfilHubScreen({
    super.key,
    required this.onLogout,
    this.userName,
    this.userEmail,
    this.profileService,
  });

  final Future<void> Function() onLogout;

  /// Nilai awal dari sesi login (`AuthSession`), dipakai sebelum `/profile`
  /// selesai dimuat atau saat server tidak dapat dihubungi.
  final String? userName;
  final String? userEmail;
  final ProfileService? profileService;

  @override
  State<ProfilHubScreen> createState() => _ProfilHubScreenState();
}

class _ProfilHubScreenState extends State<ProfilHubScreen> {
  late final ProfileService _profile = widget.profileService ?? ProfileService();

  String? _nama;
  String? _email;
  DateTime? _terdaftar;

  @override
  void initState() {
    super.initState();
    _muatProfil();
  }

  Future<void> _muatProfil() async {
    try {
      final p = await _profile.getProfile();
      if (!mounted) return;
      final nama = (p['name'] ?? '').toString().trim();
      final email = (p['email'] ?? '').toString().trim();
      final created = DateTime.tryParse((p['created_at'] ?? '').toString());
      setState(() {
        if (nama.isNotEmpty) _nama = nama;
        if (email.isNotEmpty) _email = email;
        _terdaftar = created;
      });
    } catch (_) {
      // Offline / sesi bermasalah: tetap tampilkan data sesi login, bukan nilai
      // karangan, dan tidak memblokir menu.
    }
  }

  Future<void> _buka(Widget layar) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => layar),
    );
    // Nama/email bisa berubah di Edit Profil: muat ulang setelah kembali.
    if (mounted) _muatProfil();
  }

  Future<void> _konfirmasiKeluar() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
            'Token sesi akan dicabut dan Anda kembali ke halaman masuk.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok == true) await widget.onLogout();
  }

  String get _namaTampil {
    final n = _nama ?? widget.userName ?? '';
    return n.trim().isEmpty ? 'Pengguna' : n.trim();
  }

  String get _emailTampil => (_email ?? widget.userEmail ?? '').trim();

  String get _inisial {
    final n = _namaTampil.trim();
    if (n.isEmpty) return '?';
    final bagian = n.split(RegExp(r'\s+'));
    if (bagian.length > 1 && bagian.last.isNotEmpty) {
      return '${bagian.first[0]}${bagian.last[0]}'.toUpperCase();
    }
    return n[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    var y = 0.0;

    // Kepala tab.
    children.add(const DText('Profil',
        x: 26, y: 46, size: 24, weight: FontWeight.w700,
        color: AppColors.headingGreen));
    children.add(const DText('Akun dan pengaturan SmartHydro',
        x: 26, y: 80, width: 340, size: 12, color: AppColors.inkMuted));

    // Kartu akun: avatar inisial + nama + email + tanggal bergabung.
    final cardY = 112.0;
    final email = _emailTampil;
    children.add(DBox(
      x: 24,
      y: cardY,
      width: 364,
      height: 96,
      radius: 22,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFFE4F2E9),
                shape: BoxShape.circle,
              ),
              child: Text(_inisial,
                  style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: DColor.greenText)),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_namaTampil,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkStrong)),
                  const SizedBox(height: 4),
                  Text(email.isEmpty ? '—' : email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11.5, height: 1.15, color: DColor.muted)),
                  if (_terdaftar != null) ...[
                    const SizedBox(height: 3),
                    Text('Terdaftar sejak ${TanggalId.panjang(_terdaftar!)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 10, height: 1.1, color: DColor.paleText)),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 20, color: DColor.inkSoft),
          ],
        ),
      ),
    ));
    children.add(Positioned(
      left: 24,
      top: cardY,
      width: 364,
      height: 96,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _buka(ProfileScreen(profileService: _profile)),
      ),
    ));

    y = cardY + 96 + 22;

    // Kelompok menu.
    final akun = <_MenuEntry>[
      _MenuEntry('Profil Saya', Icons.person_outline,
          () => _buka(ProfileScreen(profileService: _profile))),
      _MenuEntry('Edit Profil', Icons.edit_outlined,
          () => _buka(EditProfilScreen(profileService: _profile))),
      _MenuEntry('Ubah Password', Icons.lock_outline,
          () => _buka(UbahPasswordScreen(profileService: _profile))),
    ];

    final kebun = <_MenuEntry>[
      _MenuEntry('Manajemen Perangkat', Icons.devices_outlined,
          () => _buka(const ManajemenPerangkatScreen())),
      _MenuEntry('Kebun Saya', Icons.yard_outlined,
          () => _buka(const KebunSayaScreen())),
      _MenuEntry('Analisis AI', Icons.auto_awesome_outlined,
          () => _buka(const AnalisisAiScreen())),
      _MenuEntry('Notifikasi', Icons.notifications_outlined,
          () => _buka(const NotifikasiScreen())),
      _MenuEntry('Riwayat Aktivitas', Icons.history,
          () => _buka(const RiwayatAktivitasScreen())),
    ];

    final lainnya = <_MenuEntry>[
      _MenuEntry('Panduan & Bantuan', Icons.help_outline,
          () => _buka(const PanduanBantuanScreen())),
      _MenuEntry(
          'Pengaturan',
          Icons.settings_outlined,
          () => _buka(SettingsScreen(onLogout: widget.onLogout))),
      if (kDebugMode)
        _MenuEntry('UI Preview (debug)', Icons.grid_view_outlined,
            () => _buka(const UiPreviewGalleryScreen())),
    ];

    y = _kelompok(children, y, 'Akun', akun);
    y = _kelompok(children, y, 'Kebun & Perangkat', kebun);
    y = _kelompok(children, y, 'Lainnya', lainnya);

    // Tombol keluar dengan konfirmasi.
    y += 4;
    children.add(DBox(
      x: 24,
      y: y,
      width: 364,
      height: 48,
      radius: 16,
      color: Colors.white,
      borderColor: const Color(0xFFF0D9D5),
    ));
    children.add(Positioned(
      left: 24,
      top: y,
      width: 364,
      height: 48,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _konfirmasiKeluar,
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, size: 18, color: DColor.danger),
            SizedBox(width: 8),
            Text('Keluar',
                style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: DColor.danger)),
          ],
        ),
      ),
    ));
    y += 48 + 12;
    children.add(DText('Keluar akan mencabut token sesi di perangkat ini.',
        x: 24, y: y, width: 364, size: 10, color: DColor.paleText,
        align: TextAlign.center));

    final tinggi = y + 10 + 32;

    return ColoredBox(
      color: AppColors.background,
      child: DesignCanvas(height: tinggi, children: children),
    );
  }

  /// Satu label kelompok + kartu berisi [items]; mengembalikan y setelah kartu.
  double _kelompok(
      List<Widget> children, double y, String label, List<_MenuEntry> items) {
    const rowH = 58.0;
    children.add(DText(label,
        x: 27, y: y, size: 12, weight: FontWeight.w700, color: AppColors.inkStrong));
    final cardY = y + 20;
    final cardH = items.length * rowH;
    children.add(DBox(
      x: 24,
      y: cardY,
      width: 364,
      height: cardH,
      radius: 18,
    ));
    for (var i = 0; i < items.length; i++) {
      final rowY = cardY + i * rowH;
      if (i > 0) {
        children.add(Positioned(
          left: 88,
          top: rowY - 0.5,
          width: 284,
          height: 1,
          child: const ColoredBox(color: Color(0xFFEEF0EA)),
        ));
      }
      final e = items[i];
      children.add(Positioned(
        left: 24,
        top: rowY,
        width: 364,
        height: rowH,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: e.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3ED),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(e.icon, size: 18, color: DColor.greenText),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(e.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13,
                          height: 1,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkStrong)),
                ),
                const Icon(Icons.chevron_right,
                    size: 20, color: Color(0xFF9AA9A2)),
              ],
            ),
          ),
        ),
      ));
    }
    return cardY + cardH + 18;
  }
}

class _MenuEntry {
  const _MenuEntry(this.label, this.icon, this.onTap);

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}
