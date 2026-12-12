import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../../widgets/auth_design.dart';
import '../../widgets/design_canvas.dart';

/// Login — tata letak mengikuti `login 1.png` (412x917).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AuthService _authService = widget.authService ?? AuthService();
  bool _obscurePassword = true;
  bool _submitting = false;
  bool _remember = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    try {
      await _authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.mainNavigation);
    } on AuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _unavailable(String provider) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Login dengan $provider belum tersedia di server.'),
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
          height: 917,
          children: [
            DesignAt(
              x: 166,
              y: 60,
              width: 96,
              height: 172,
              child: Image.asset(
                'assets/images/auth/login_illustration.png',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
              ),
            ),
            const DesignAt(
              x: 40,
              y: 302,
              width: 332,
              height: 62,
              child: Center(
                child: Text(
                  'Selamat Datang di\nSmart Hydroponic',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            DesignAt(
              x: 40,
              y: 382,
              width: 332,
              height: 60,
              child: TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textAlignVertical: TextAlignVertical.center,
                style: AppTextStyles.bodyLarge,
                decoration: designInputDecoration(hint: 'Email atau Username', height: 60),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Email atau username tidak boleh kosong';
                  }
                  return null;
                },
              ),
            ),
            DesignAt(
              x: 40,
              y: 464,
              width: 332,
              height: 62,
              child: TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textAlignVertical: TextAlignVertical.center,
                style: AppTextStyles.bodyLarge,
                decoration: designInputDecoration(hint: 'Kata Sandi', height: 62).copyWith(
                  suffixIcon: IconButton(
                    iconSize: 18,
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.textHint,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Kata sandi tidak boleh kosong';
                  }
                  if (value.length < 6) {
                    return 'Kata sandi minimal 6 karakter';
                  }
                  return null;
                },
              ),
            ),
            // K3: checkbox "Ingat saya" (30x28 @ 42,548) + tautan "Lupa password?".
            DesignAt(
              x: 42,
              y: 544,
              width: 30,
              height: 28,
              child: Transform.scale(
                scale: 0.8,
                child: Checkbox(
                  value: _remember,
                  activeColor: AppColors.primary,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: const BorderSide(color: AppColors.textHint, width: 1.5),
                  onChanged: (value) {
                    setState(() => _remember = value ?? false);
                    // Sesi memang sudah disimpan otomatis oleh penyimpanan token aman.
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sesi sudah disimpan otomatis oleh aplikasi.')),
                    );
                  },
                ),
              ),
            ),
            const DesignAt(
              x: 76,
              y: 550,
              width: 110,
              height: 20,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Ingat saya', style: AppTextStyles.caption),
              ),
            ),
            DesignAt(
              x: 200,
              y: 550,
              width: 172,
              height: 20,
              child: Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, AppRoutes.forgotPassword),
                  child: Text(
                    'Lupa password?',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            DesignAt(
              x: 42,
              y: 600,
              width: 326,
              height: 58,
              child: DesignButton(
                label: 'Masuk',
                busy: _submitting,
                onPressed: _handleLogin,
              ),
            ),
            // K2: dua tombol putih 158x54 = Google & Apple, belum terhubung OAuth.
            DesignAt(
              x: 42,
              y: 720,
              width: 158,
              height: 54,
              child: _SocialButton(label: 'Google', onPressed: () => _unavailable('Google')),
            ),
            DesignAt(
              x: 212,
              y: 720,
              width: 158,
              height: 54,
              child: _SocialButton(label: 'Apple', onPressed: () => _unavailable('Apple')),
            ),
            DesignAt(
              x: 40,
              y: 802,
              width: 332,
              height: 26,
              child: Center(
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, AppRoutes.register),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: 'Belum punya akun? ', style: AppTextStyles.caption),
                        TextSpan(
                          text: 'Daftar',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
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

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(label, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
    );
  }
}
