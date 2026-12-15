import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../../utils/password_validation.dart';
import '../../widgets/auth_design.dart';
import '../../widgets/design_canvas.dart';

/// Registrasi — tata letak mengikuti `register.png` (412x917).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  late final AuthService _authService = widget.authService ?? AuthService();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    try {
      await _authService.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      // Token sudah tersimpan oleh AuthService.register(); layar konfirmasi
      // hanya dibuka setelah respons API benar-benar berhasil.
      clearAuthNotices(context);
      Navigator.pushReplacementNamed(context, AppRoutes.registerSuccess);
    } on AuthException catch (error) {
      if (!mounted) return;
      showAuthNotice(context, error.message, error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  InputDecoration _passwordDecoration({
    required String hint,
    required bool obscure,
    required VoidCallback toggle,
  }) {
    return designInputDecoration(
      hint: hint,
      fill: AppColors.surface,
      height: 50,
      radius: 16,
      hintColor: AppColors.fieldHintDark,
    ).copyWith(
      suffixIcon: IconButton(
        iconSize: 18,
        icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, color: AppColors.textHint),
        onPressed: toggle,
      ),
    );
  }

  Widget _label(String text, double y) => DesignAt(
        x: 48,
        y: y,
        width: 300,
        height: 14,
        child: Text(text, style: const TextStyle(fontSize: 17, height: 1.2, color: AppColors.textPrimary)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Form(
        key: _formKey,
        child: DesignCanvas(
          height: 917,
          children: [
            const DesignAt(x: 12, y: 38, width: 44, height: 44, child: DesignBackButton()),
            // Maskot = crop 1:1 dari `register.png` bbox (142,32) 118x172.
            const DesignAt(
              x: 142,
              y: 32,
              width: 118,
              height: 172,
              child: Image(
                image: AssetImage('assets/images/auth/register_mascot.png'),
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
            const DesignAt(
              x: 20,
              y: 220,
              width: 353,
              height: 26,
              child: Center(
                child: Text(
                  'Selamat Bergabung',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    color: AppColors.authTitleRegister,
                  ),
                ),
              ),
            ),
            // Subjudul: dua baris glif desain y259-283, x40-352.
            const DesignAt(
              x: 20,
              y: 255,
              width: 353,
              // 2 baris x 17 px x 1,4 = 47,6 px; kotak 44 px memotong baris kedua.
              height: 50,
              child: Text(
                'Daftar sekarang untuk mulai memantau dan mengelola sistem hidroponik Anda.',
                textAlign: TextAlign.center,
                maxLines: 3,
                style: TextStyle(fontSize: 17, height: 1.4, color: AppColors.authSubtitle),
              ),
            ),
            _label('Nama Lengkap', 347),
            DesignAt(
              x: 28,
              y: 368,
              width: 336,
              height: 50,
              child: TextFormField(
                controller: _nameController,
                textAlignVertical: TextAlignVertical.center,
                style: AppTextStyles.bodyLarge,
                decoration: designInputDecoration(
                  hint: 'Nama Lengkap',
                  fill: AppColors.surface,
                  height: 50,
                  radius: 16,
                  hintColor: AppColors.fieldHintDark,
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
            ),
            _label('Email', 431),
            DesignAt(
              x: 28,
              y: 452,
              width: 336,
              height: 50,
              child: TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textAlignVertical: TextAlignVertical.center,
                style: AppTextStyles.bodyLarge,
                decoration: designInputDecoration(
                  hint: 'Email',
                  fill: AppColors.surface,
                  height: 50,
                  radius: 16,
                  hintColor: AppColors.fieldHintDark,
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Email tidak boleh kosong' : null,
              ),
            ),
            _label('Kata Sandi', 517),
            DesignAt(
              x: 28,
              y: 538,
              width: 336,
              height: 50,
              child: TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textAlignVertical: TextAlignVertical.center,
                style: AppTextStyles.bodyLarge,
                decoration: _passwordDecoration(
                  hint: 'Kata Sandi',
                  obscure: _obscurePassword,
                  toggle: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
                validator: validateNewPassword,
              ),
            ),
            _label('Ulangi Kata Sandi', 595),
            DesignAt(
              x: 28,
              y: 618,
              width: 336,
              height: 50,
              child: TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirm,
                textAlignVertical: TextAlignVertical.center,
                style: AppTextStyles.bodyLarge,
                decoration: _passwordDecoration(
                  hint: 'Ulangi Kata Sandi',
                  obscure: _obscureConfirm,
                  toggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
                ),
                validator: (value) =>
                    validatePasswordConfirmation(_passwordController.text, value ?? ''),
              ),
            ),
            DesignAt(
              x: 28,
              y: 716,
              width: 336,
              height: 60,
              child: DesignButton(
                label: 'Daftar',
                busy: _submitting,
                radius: 24, // fit kurva PNG: 25,0 dikurangi bias fitter 0,9
                onPressed: _handleRegister,
              ),
            ),
            DesignAt(
              x: 16,
              y: 805,
              width: 336,
              height: 26,
              child: Center(
                child: GestureDetector(
                  onTap: () {
                    clearAuthNotices(context);
                    Navigator.pop(context);
                  },
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'Sudah punya akun? ', style: TextStyle(fontSize: 16, color: Color(0xFF6B8E91))),
                        TextSpan(
                          text: 'Masuk',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
