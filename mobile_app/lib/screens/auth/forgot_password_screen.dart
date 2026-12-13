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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur lupa kata sandi belum tersedia. Server belum punya endpoint pemulihan.'),
        backgroundColor: AppColors.error,
      ),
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
            DesignAt(
              x: 86,
              y: 94,
              width: 208,
              height: 196,
              child: Image.asset(
                'assets/images/auth/forgot_illustration.png',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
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
                  hint: 'Email',
                  fill: AppColors.fieldFillAlt,
                  height: 52,
                  radius: 4,
                  hintColor: AppColors.fieldHintAlt,
                  borderColor: AppColors.fieldBorderAlt,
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
