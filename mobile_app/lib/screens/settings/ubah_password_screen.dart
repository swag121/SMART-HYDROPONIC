import 'package:flutter/material.dart';

import '../../services/profile_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// `ubah pw keamanan akun.png` (412x921). Password baru benar-benar dikirim ke
/// `PUT /api/profile/password`; tidak ada password contoh yang diisi otomatis.
class UbahPasswordScreen extends StatefulWidget {
  const UbahPasswordScreen({super.key, this.profileService});

  final ProfileService? profileService;

  @override
  State<UbahPasswordScreen> createState() => _UbahPasswordScreenState();
}

class _UbahPasswordScreenState extends State<UbahPasswordScreen> {
  late final ProfileService _profile = widget.profileService ?? ProfileService();
  final _lama = TextEditingController();
  final _baru = TextEditingController();
  final _konfirmasi = TextEditingController();

  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _lama.dispose();
    _baru.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  bool get _valid =>
      _lama.text.isNotEmpty &&
      _baru.text.length >= 8 &&
      _baru.text == _konfirmasi.text &&
      _baru.text != _lama.text;

  Future<void> _simpan() async {
    if (!_valid || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _profile.updatePassword(_lama.text, _baru.text, _konfirmasi.text);
      if (!mounted) return;
      Navigator.pushNamed(context, '/password-success');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('ApiException: ', '');
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DColor.bg,
      body: ColoredBox(
      color: DColor.bg,
      child: DesignCanvas(
        height: 921,
        children: [
          DBack(x: 20, y: 54, bgColor: const Color(0xFFE7F1EB), bgSize: 39),
          const DText('Ubah Password',
              x: 67, y: 54, size: 12.5, weight: FontWeight.w700),
          const DText('Buat password baru untuk akunmu',
              x: 67, y: 74, size: 12.5, color: DColor.inkSoft),

          // Pita keamanan terukur y113..229 (x20..391, radius 16).
          const DBox(
            x: 20,
            y: 113,
            width: 372,
            height: 117,
            radius: 16,
            color: Color(0xFFE9F5ED),
          ),
          const DBox(
            x: 34,
            y: 138,
            width: 44,
            height: 44,
            radius: 22,
            color: Colors.white,
          ),
          const Positioned(
            left: 44,
            top: 148,
            child: Icon(Icons.lock_outline, size: 24, color: DColor.green),
          ),
          const DText('Jaga Keamanan Akun',
              x: 101, y: 145, size: 13, weight: FontWeight.w600,
              color: DColor.inkDeep),
          const DText(
            'Gunakan password yang kuat dan\njangan bagikan kepada orang lain.',
            x: 101,
            y: 168,
            width: 270,
            size: 10.5,
            maxLines: 2,
            lineHeight: 1.45,
            color: DColor.body,
          ),

          // Kartu form terukur x21..390 y248..608.
          const DBox(x: 21, y: 248, width: 370, height: 361, radius: 16),
          const DText('Ganti Password',
              x: 39, y: 271, size: 13, weight: FontWeight.w600,
              color: DColor.cardTitle),
          const DText('Password Lama',
              x: 39, y: 309, size: 10.5, color: DColor.muted),
          DField(
            x: 39,
            y: 330,
            width: 334,
            height: 47,
            controller: _lama,
            hint: '••••••••',
            obscureText: true,
            onChanged: (_) => setState(() {}),
          ),
          const DBox(
            x: 39, y: 378, width: 334, height: 1,
            radius: 0, color: Color(0xFFEDF0EC),
          ),
          const DText('Password Baru',
              x: 39, y: 400, size: 10.5, color: DColor.muted),
          DField(
            x: 39,
            y: 421,
            width: 334,
            height: 47,
            controller: _baru,
            hint: 'Minimal 8 karakter',
            obscureText: true,
            onChanged: (_) => setState(() {}),
          ),
          const DBox(
            x: 39, y: 469, width: 334, height: 1,
            radius: 0, color: Color(0xFFEDF0EC),
          ),
          const DText('Konfirmasi Password Baru',
              x: 39, y: 517, size: 10.5, color: DColor.muted),
          DField(
            x: 39,
            y: 538,
            width: 334,
            height: 47,
            controller: _konfirmasi,
            hint: 'Ulangi password baru',
            obscureText: true,
            onChanged: (_) => setState(() {}),
          ),

          const DText('Minimal 8 karakter, gunakan kombinasi huruf dan angka.',
              x: 39, y: 592, width: 334, size: 9, color: DColor.hintFaint),

          if (_error != null)
            DText(_error!,
                x: 39, y: 640, width: 334, size: 9.5,
                maxLines: 2, lineHeight: 1.35, color: DColor.danger),

          DButton(
            x: 39,
            y: 688,
            width: 334,
            height: 47,
            label: _busy ? 'Menyimpan…' : 'Simpan Password',
            onPressed: _valid && !_busy ? _simpan : null,
          ),

          const DText(
            'Password disimpan di server SmartHydro dan tidak pernah ditampilkan '
            'kembali di aplikasi.',
            x: 39,
            y: 760,
            width: 334,
            size: 9,
            maxLines: 3,
            lineHeight: 1.4,
            color: DColor.hintFaint,
          ),
        ],
      ),
    ),
    );
  }
}
