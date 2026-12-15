import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../../utils/password_validation.dart';
import '../../widgets/auth_design.dart';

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

  // Label di atas kotak: 17 x 1,2 = 20,4 px, sama seperti tinta PNG.
  Widget _label(String text) => Text(
        text,
        style: const TextStyle(fontSize: 17, height: 1.2, color: AppColors.textPrimary),
      );

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required String? Function(String?) validator,
    TextInputType? keyboard,
    InputDecoration? decoration,
  }) {
    return SizedBox(
      height: 50,
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        textAlignVertical: TextAlignVertical.center,
        style: AppTextStyles.bodyLarge,
        decoration: decoration ??
            designInputDecoration(
              hint: hint,
              fill: AppColors.surface,
              height: 50,
              radius: 16,
              hintColor: AppColors.fieldHintDark,
            ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // PNG register.png sudah memuat status bar; 32 px = jarak desain.
    final top = math.max(32.0, media.viewPadding.top + 8);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.only(
                bottom: 24 + media.viewInsets.bottom + media.viewPadding.bottom),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 412),
                // Kiri 28 / kanan 48 = kotak input 336 px seperti PNG.
                child: Padding(
                  padding: const EdgeInsets.only(left: 28, right: 48),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: top),
                        // Maskot = crop 1:1 dari `register.png` bbox (142,32) 118x172.
                        const Center(
                          child: SizedBox(
                            width: 118,
                            height: 172,
                            child: Image(
                              image: AssetImage('assets/images/auth/register_mascot.png'),
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Selamat Bergabung',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w700,
                            color: AppColors.authTitleRegister,
                          ),
                        ),
                        // 0: judul sudah 10 px lebih tinggi dari kotak desain,
                        // jadi subjudul langsung menyusul (tinta y259/283).
                        const SizedBox(height: 0),
                        const Text(
                          'Daftar sekarang untuk mulai memantau dan mengelola sistem hidroponik Anda.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 17, height: 1.4, color: AppColors.authSubtitle),
                        ),
                        // 43 = 34 + 9 yang dipindahkan dari jarak judul-subjudul.
                        const SizedBox(height: 43),
                        _label('Nama Lengkap'),
                        const SizedBox(height: 1),
                        _field(
                          controller: _nameController,
                          hint: 'Nama Lengkap',
                          validator: (value) =>
                              value == null || value.isEmpty ? 'Nama tidak boleh kosong' : null,
                        ),
                        const SizedBox(height: 13),
                        _label('Email'),
                        const SizedBox(height: 1),
                        _field(
                          controller: _emailController,
                          hint: 'Email',
                          keyboard: TextInputType.emailAddress,
                          validator: (value) =>
                              value == null || value.isEmpty ? 'Email tidak boleh kosong' : null,
                        ),
                        const SizedBox(height: 15),
                        _label('Kata Sandi'),
                        const SizedBox(height: 1),
                        _field(
                          controller: _passwordController,
                          hint: 'Kata Sandi',
                          validator: validateNewPassword,
                          decoration: _passwordDecoration(
                            hint: 'Kata Sandi',
                            obscure: _obscurePassword,
                            toggle: () =>
                                setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        const SizedBox(height: 7),
                        _label('Ulangi Kata Sandi'),
                        const SizedBox(height: 3),
                        _field(
                          controller: _confirmPasswordController,
                          hint: 'Ulangi Kata Sandi',
                          validator: (value) => validatePasswordConfirmation(
                              _passwordController.text, value ?? ''),
                          decoration: _passwordDecoration(
                            hint: 'Ulangi Kata Sandi',
                            obscure: _obscureConfirm,
                            toggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
                          ),
                        ),
                        const SizedBox(height: 48),
                        SizedBox(
                          height: 60,
                          child: DesignButton(
                            label: 'Daftar',
                            busy: _submitting,
                            radius: 24, // kurva PNG 25,0 dikurangi bias fitter 0,9
                            onPressed: _handleRegister,
                          ),
                        ),
                        const SizedBox(height: 34),
                        TextButton(
                          onPressed: () {
                            clearAuthNotices(context);
                            Navigator.pop(context);
                          },
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                const TextSpan(
                                    text: 'Sudah punya akun? ',
                                    style: TextStyle(fontSize: 16, color: Color(0xFF6B8E91))),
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
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 12,
            top: top + 6,
            child: DesignBackButton(),
          ),
        ],
      ),
    );
  }
}
