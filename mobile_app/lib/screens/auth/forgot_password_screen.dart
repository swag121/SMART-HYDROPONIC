import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/auth_design.dart';
import '../../widgets/design_canvas.dart';

/// Lupa Password — tata letak mengikuti `Lupa Password.png` (412x921).
/// Backend belum punya endpoint pemulihan (K1 Fase 1): tidak ada email/kode
/// yang dikirim, dan UI menyatakan itu.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) return;
    // Tidak ada email yang dikirim: endpoint pemulihan belum ada di server.
    showAuthNotice(
      context,
      'Lupa kata sandi belum tersedia: server belum punya endpoint pemulihan.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Form(
        key: _formKey,
        child: DesignCanvas(
          height: 921,
          children: [
            const DesignAt(x: 18, y: 42, width: 44, height: 44, child: DesignBackButton()),
            // Maskot = crop 1:1 dari `Lupa Password.png` bbox (90,92) 202x244.
            const DesignAt(
              x: 90,
              y: 92,
              width: 202,
              height: 244,
              child: Image(
                image: AssetImage('assets/images/auth/forgot_mascot.png'),
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
            const DesignAt(
              x: 40,
              y: 377,
              width: 332,
              height: 34,
              child: Center(
                child: Text(
                  'Lupa Password?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.authTitle,
                  ),
                ),
              ),
            ),
            // Teks badan dari PNG (OCR 2x: y855-945 -> desain 427-472).
            const DesignAt(
              x: 27,
              y: 424,
              width: 358,
              height: 56,
              child: Text(
                'Jangan khawatir! Hal ini memang terjadi. Silakan masukkan alamat email yang terhubung dengan akun Anda.',
                textAlign: TextAlign.center,
                // Bobot 500: baris 1 PNG 320 px = Urbanist 500 @14 (318 px).
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.45, color: AppColors.textSecondary),
              ),
            ),
            DesignAt(
              x: 20,
              y: 498,
              width: 372,
              height: 52,
              child: TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textAlignVertical: TextAlignVertical.center,
                style: AppTextStyles.bodyLarge,
                decoration: designInputDecoration(
                  hint: 'Masukan Email anda',
                  fill: AppColors.fieldFillAlt,
                  height: 52,
                  radius: 4,
                  hintColor: AppColors.fieldHintAlt,
                  borderColor: AppColors.fieldBorderAlt,
                  hintSize: 18, // tinta PNG 'Masukan Email anda' lebar 165 px
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Email tidak boleh kosong' : null,
              ),
            ),
            DesignAt(
              x: 30,
              y: 582,
              width: 350,
              height: 46,
              child: DesignButton(
                label: 'selanjutnya',
                fontSize: 15,
                radius: 22, // pil 349x46 (PNG fit 23,0; h/2 = 23)
                onPressed: _handleSubmit,
              ),
            ),
            const DesignAt(
              x: 20,
              y: 648,
              width: 372,
              height: 44,
              child: BackendNotice(
                text: 'Belum tersedia di server: tidak ada email atau kode OTP yang dikirim.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
