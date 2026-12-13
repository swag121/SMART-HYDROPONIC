import 'package:flutter/material.dart';

import '../../services/profile_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';
import 'ubah_password_screen.dart';

/// `edit foto profile.png` (412x921) — layar Edit Profil.
///
/// Nama benar-benar disimpan ke `PUT /api/profile`. Email dan nomor HP hanya
/// ditampilkan: backend tidak punya kolom/endpoint untuk mengubahnya, dan foto
/// profil belum punya endpoint unggah, jadi tombol Ganti Foto menjelaskan itu
/// (tidak ada foto contoh yang dipasang).
class EditProfilScreen extends StatefulWidget {
  const EditProfilScreen({super.key, this.profileService});

  final ProfileService? profileService;

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  late final ProfileService _profile = widget.profileService ?? ProfileService();
  final _nama = TextEditingController();

  bool _loading = true;
  bool _busy = false;
  String _email = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final p = await _profile.getProfile();
      if (!mounted) return;
      setState(() {
        _nama.text = (p['name'] ?? '') as String;
        _email = (p['email'] ?? '') as String;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat profil.';
        _loading = false;
      });
    }
  }

  Future<void> _simpan() async {
    if (_busy || _nama.text.trim().isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _profile.updateProfile(_nama.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama profil tersimpan di server.')),
      );
      setState(() => _busy = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal menyimpan nama: ${e.toString().replaceFirst('ApiException: ', '')}';
        _busy = false;
      });
    }
  }

  void _gantiFoto() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Unggah foto profil belum ada di backend: belum ada '
            'endpoint/kolom foto. Foto tidak diganti.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inisial = _nama.text.trim().isEmpty
        ? '?'
        : _nama.text.trim()[0].toUpperCase();

    return Scaffold(
      backgroundColor: DColor.bg,
      body: ColoredBox(
      color: DColor.bg,
      child: DesignCanvas(
        height: 921,
        children: [
          DBack(x: 36, y: 64),
          const DText('Edit Profil',
              x: 76, y: 72, size: 18, weight: FontWeight.w700),
          const DText('Perbarui informasi akun SmartHydro',
              x: 76, y: 91, size: 11, color: DColor.inkSoft),

          // Kartu foto terukur x31..391 y128..321.
          const DBox(x: 31, y: 128, width: 361, height: 194, radius: 18),
          Positioned(
            left: 151,
            top: 152,
            child: Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: DColor.greenSoft,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(inisial,
                        style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: DColor.greenText)),
              ),
            ),
          ),
          const DText('Foto Profil',
              x: 31, y: 243, width: 361, align: TextAlign.center,
              size: 12.5, weight: FontWeight.w600, color: DColor.cardTitle),
          const DText('JPG atau PNG Maks. 2 MB',
              x: 31, y: 261, width: 361, align: TextAlign.center,
              size: 10, color: DColor.muted),
          Positioned(
            left: 31,
            top: 288,
            width: 361,
            height: 28,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _gantiFoto,
              child: const Center(
                child: Text('Ganti Foto',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: DColor.greenLink)),
              ),
            ),
          ),

          // Kartu informasi pribadi x31..391 y338..664.
          const DBox(x: 31, y: 338, width: 361, height: 327, radius: 18),
          const DText('Informasi Pribadi',
              x: 50, y: 357, size: 12.5, weight: FontWeight.w600,
              color: DColor.cardTitle),
          const DText('Nama Lengkap',
              x: 50, y: 387, size: 10, color: DColor.muted),
          DField(
            x: 50,
            y: 406,
            width: 323,
            height: 42,
            controller: _nama,
            hint: 'Nama lengkap',
          ),
          const DBox(x: 50, y: 450, width: 323, height: 1,
              radius: 0, color: Color(0xFFEDF0EC)),
          const DText('Email',
              x: 50, y: 471, size: 10, color: DColor.muted),
          DText(_loading ? 'Memuat…' : (_email.isEmpty ? '--' : _email),
              x: 50, y: 492, width: 323, size: 12.5,
              color: DColor.ink),
          const DBox(x: 50, y: 534, width: 323, height: 1,
              radius: 0, color: Color(0xFFEDF0EC)),
          const DText('Nomor HP',
              x: 50, y: 554, size: 10, color: DColor.muted),
          const DText('Belum ada di backend — tidak dapat diubah dari aplikasi.',
              x: 50, y: 576, width: 323, size: 11, color: DColor.hintFaint),
          const DText('Pastikan data yang dimasukkan sudah benar.',
              x: 50, y: 638, width: 323, size: 9, color: DColor.hintFaint),

          if (_error != null)
            DText(_error!,
                x: 50, y: 630, width: 323, size: 9,
                color: DColor.danger),

          DButton(
            x: 49,
            y: 665,
            width: 325,
            height: 40,
            label: _busy ? 'Menyimpan…' : 'Simpan Perubahan',
            fontSize: 13,
            onPressed: _loading || _busy ? null : _simpan,
          ),

          // Kartu keamanan akun x31..391 y735..817.
          const DBox(x: 31, y: 735, width: 361, height: 83, radius: 18),
          const DText('Keamanan Akun',
              x: 50, y: 757, size: 12.5, weight: FontWeight.w600,
              color: DColor.cardTitle),
          const DText('Ubah password untuk menjaga akunmu',
              x: 50, y: 776, width: 260, size: 10.5, color: DColor.muted),
          const Positioned(
            left: 352,
            top: 770,
            child: Icon(Icons.chevron_right, size: 18, color: DColor.greenLink),
          ),
          Positioned(
            left: 31,
            top: 735,
            width: 361,
            height: 83,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => const UbahPasswordScreen()),
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }
}
