import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../services/profile_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format_tanggal.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';
import 'edit_profil_screen.dart';
import 'ubah_password_screen.dart';

/// Layar Profil Saya: kartu identitas (nama, email, tanggal bergabung) dari
/// `GET /api/profile`, lalu pintasan Edit Profil dan Ubah Password.
///
/// Semua data berasal dari server; saat gagal dimuat, layar menyatakan galat
/// dengan jujur dan memberi tombol coba lagi.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.profileService});

  final ProfileService? profileService;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileService _profile = widget.profileService ?? ProfileService();

  bool _loading = true;
  String? _error;
  String _nama = '';
  String _email = '';
  DateTime? _createdAt;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await _profile.getProfile();
      if (!mounted) return;
      setState(() {
        _nama = (p['name'] ?? '').toString().trim();
        _email = (p['email'] ?? '').toString().trim();
        _createdAt = DateTime.tryParse((p['created_at'] ?? '').toString());
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.statusCode == 401
            ? 'Sesi berakhir. Masuk ulang untuk melihat profilmu.'
            : 'Tidak dapat memuat profil. ${e.message}';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Tidak dapat memuat profil.';
        _loading = false;
      });
    }
  }

  Future<void> _buka(Widget layar) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => layar),
    );
    if (mounted) _muat();
  }

  String get _inisial {
    final n = _nama.trim();
    if (n.isEmpty) return '?';
    final bagian = n.split(RegExp(r'\s+'));
    if (bagian.length > 1 && bagian.last.isNotEmpty) {
      return '${bagian.first[0]}${bagian.last[0]}'.toUpperCase();
    }
    return n[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      DBack(x: 20, y: 40, bgColor: const Color(0xFFE7F1EB), bgSize: 38),
      const DText('Profil Saya',
          x: 68, y: 40, size: 18, weight: FontWeight.w700),
      const DText('Informasi akun SmartHydro',
          x: 68, y: 62, size: 11, color: DColor.inkSoft),
    ];

    if (_loading) {
      children.add(const Positioned(
        left: 0,
        right: 0,
        top: 200,
        child: Center(
          child: SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          ),
        ),
      ));
      return _scaffold(children, 420);
    }

    if (_error != null) {
      children.add(const DBox(x: 24, y: 112, width: 364, height: 196, radius: 18));
      children.add(const Positioned(
        left: 0,
        right: 0,
        top: 146,
        child: Icon(Icons.cloud_off_rounded, size: 44, color: DColor.danger),
      ));
      children.add(DText(_error!,
          x: 44, y: 204, width: 324, size: 12, color: AppColors.inkStrong,
          align: TextAlign.center, maxLines: 3, lineHeight: 1.4));
      children.add(DButton(
        x: 92,
        y: 258,
        width: 228,
        height: 40,
        radius: 14,
        fontSize: 12.5,
        label: 'Coba lagi',
        onPressed: _muat,
      ));
      return _scaffold(children, 360);
    }

    // Kartu identitas.
    children.add(const DBox(x: 24, y: 104, width: 364, height: 186, radius: 20));
    children.add(Positioned(
      left: 178,
      top: 124,
      child: Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Color(0xFFE4F2E9),
          shape: BoxShape.circle,
        ),
        child: Text(_inisial,
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: DColor.greenText)),
      ),
    ));
    children.add(DText(_nama.isEmpty ? '—' : _nama,
        x: 24, y: 196, width: 364, size: 16, weight: FontWeight.w700,
        align: TextAlign.center));
    children.add(DText(_email.isEmpty ? '—' : _email,
        x: 24, y: 220, width: 364, size: 12, color: DColor.muted,
        align: TextAlign.center));
    if (_createdAt != null) {
      children.add(DText('Terdaftar sejak ${TanggalId.panjang(_createdAt!)}',
          x: 24, y: 244, width: 364, size: 10.5, color: DColor.paleText,
          align: TextAlign.center));
    }

    // Baris aksi.
    final rows = <(String, IconData, VoidCallback)>[
      (
        'Edit Profil',
        Icons.edit_outlined,
        () => _buka(EditProfilScreen(profileService: _profile))
      ),
      (
        'Ubah Password',
        Icons.lock_outline,
        () => _buka(UbahPasswordScreen(profileService: _profile))
      ),
    ];
    var y = 312.0;
    for (final r in rows) {
      children.add(DBox(x: 24, y: y, width: 364, height: 56, radius: 16));
      children.add(Positioned(
        left: 24,
        top: y,
        width: 364,
        height: 56,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: r.$3,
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
                  child: Icon(r.$2, size: 18, color: DColor.greenText),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(r.$1,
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
      y += 56 + 12;
    }

    return _scaffold(children, y + 24);
  }

  Widget _scaffold(List<Widget> children, double height) => Scaffold(
        backgroundColor: AppColors.background,
        body: ColoredBox(
          color: AppColors.background,
          child: DesignCanvas(height: height, children: children),
        ),
      );
}
