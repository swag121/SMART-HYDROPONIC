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
      showAuthNotice(context, 'Kata sandi minimal 8 karakter', error: true);
      return;
    }
    if (password != _confirmController.text) {
      showAuthNotice(context, 'Konfirmasi kata sandi tidak sama', error: true);
      return;
    }
    showAuthNotice(
      context,
      'Penyimpanan kata sandi baru belum tersedia: server belum punya endpoint reset.',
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
          // Maskot = crop 1:1 dari `Buat Pw baru.png` bbox (120,93) 182x265.
          const DesignAt(
            x: 120,
            y: 93,
            width: 182,
            height: 265,
            child: Image(
              image: AssetImage('assets/images/auth/reset_mascot.png'),
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
          const DesignAt(
            x: 40,
            y: 385,
            width: 332,
            height: 32,
            child: Center(
              child: Text(
                'Buat Password Baru',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w700,
                  color: AppColors.authTitle,
                ),
              ),
            ),
          ),
          // Catatan dari PNG (OCR 2x y873-920 -> desain 436-460).
          const DesignAt(
            x: 36,
            y: 431,
            width: 340,
            height: 46,
            child: Text(
              'Your new password must be unique from those previously used.',
              textAlign: TextAlign.center,
              // Bobot 600: lebar tinta PNG 330 px = Urbanist 600 @15 (332 px).
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.45, color: AppColors.textSecondary),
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
                hint: 'New Password',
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
                hint: 'Confirm Password',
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
              label: 'Reset Password',
              fontSize: 15,
              radius: 22,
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
