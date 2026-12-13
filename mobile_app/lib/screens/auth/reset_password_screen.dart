import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/auth_design.dart';
import '../../widgets/design_canvas.dart';

/// Buat Password Baru — tata letak mengikuti `Buat Pw baru.png` (412x921).
/// Backend belum punya endpoint reset (K1 Fase 1): tidak ada penyimpanan palsu.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _passController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _passController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _handleReset() {
    final password = _passController.text;
    if (password.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kata sandi minimal 8 karakter'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (password != _confirmController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Konfirmasi kata sandi tidak sama'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Penyimpanan kata sandi baru belum tersedia di server.'),
        backgroundColor: AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: DesignCanvas(
        height: 921,
        children: [
          const DesignAt(x: 18, y: 42, width: 44, height: 44, child: DesignBackButton()),
          DesignAt(
            x: 118,
            y: 92,
            width: 186,
            height: 214,
            child: Image.asset(
              'assets/images/auth/new_password_illustration.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
          ),
          const DesignAt(
            x: 40,
            y: 390,
            width: 332,
            height: 32,
            child: Center(
              child: Text(
                'Buat Kata Sandi Baru',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          DesignAt(
            x: 34,
            y: 510,
            width: 344,
            height: 44,
            child: TextField(
              controller: _passController,
              obscureText: _obscure,
              textAlignVertical: TextAlignVertical.center,
              style: AppTextStyles.bodyLarge,
              decoration: designInputDecoration(
                hint: 'Kata Sandi Baru',
                fill: AppColors.fieldFillAlt,
                height: 44,
                radius: 4,
                hintColor: AppColors.fieldHintAlt,
                borderColor: AppColors.fieldBorderAlt,
              ).copyWith(
                suffixIcon: IconButton(
                  iconSize: 18,
                  icon: Icon(
                    _obscure ? Icons.visibility_off : Icons.visibility,
                    color: AppColors.textHint,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
          ),
          DesignAt(
            x: 32,
            y: 576,
            width: 346,
            height: 44,
            child: TextField(
              controller: _confirmController,
              obscureText: _obscure,
              textAlignVertical: TextAlignVertical.center,
              style: AppTextStyles.bodyLarge,
              decoration: designInputDecoration(
                hint: 'Konfirmasi Kata Sandi Baru',
                fill: AppColors.fieldFillAlt,
                height: 44,
                radius: 4,
                hintColor: AppColors.fieldHintAlt,
                borderColor: AppColors.fieldBorderAlt,
              ),
            ),
          ),
          DesignAt(
            x: 30,
            y: 648,
            width: 350,
            height: 46,
            child: DesignButton(
              label: 'Simpan Kata Sandi',
              fontSize: 15,
              radius: 17,
              onPressed: _handleReset,
            ),
          ),
          const DesignAt(
            x: 20,
            y: 712,
            width: 372,
            height: 44,
            child: BackendNotice(
              text: 'Belum tersedia di server: kata sandi baru tidak dapat disimpan.',
            ),
          ),
        ],
      ),
    );
  }
}
