import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/token_store.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../../widgets/auth_design.dart';
import '../../widgets/design_canvas.dart';

/// Login — tata letak mengikuti `login 1.png` (412x917).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.authService, this.rememberedEmailStore});

  final AuthService? authService;
  final RememberedEmailStore? rememberedEmailStore;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AuthService _authService = widget.authService ?? AuthService();
  late final RememberedEmailStore _emailStore =
      widget.rememberedEmailStore ?? RememberedEmailStore();
  bool _obscurePassword = true;
  bool _submitting = false;
  bool _remember = false;

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
  }

  /// "Ingat saya" hanya mengingat EMAIL di perangkat ini (bukan sesi).
  Future<void> _loadRememberedEmail() async {
    final email = await _emailStore.read();
    if (!mounted || email == null || email.isEmpty) return;
    setState(() {
      _remember = true;
      _emailController.text = email;
    });
  }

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
              y: 314,
              width: 312,
              height: 34,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Masuk ke SmartHydro',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                      color: AppColors.authTitleLogin,
                    ),
                  ),
                ),
              ),
            ),
            // Desain punya subjudul (band y 342-360, lebar 181) yang belum ada.
            const DesignAt(
              x: 40,
              y: 335,
              width: 332,
              height: 24,
              child: Center(
                child: Text(
                  'selamat datang kembali',
                  maxLines: 1,
                  style: TextStyle(fontSize: 16.5, color: AppColors.authSubtitle),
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
                decoration: designInputDecoration(
                  hint: 'Email atau Username',
                  height: 60,
                  radius: 9,
                  hintColor: AppColors.fieldHint,
                  borderColor: AppColors.fieldBorder,
                  borderWidth: 2,
                ),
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
                decoration: designInputDecoration(
                  hint: 'Kata Sandi',
                  height: 62,
                  radius: 9,
                  hintColor: AppColors.fieldHint,
                  borderColor: AppColors.fieldBorder,
                  borderWidth: 2,
                ).copyWith(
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
                  onChanged: (value) async {
                    final remember = value ?? false;
                    setState(() => _remember = remember);
                    if (remember) {
                      await _emailStore.save(_emailController.text.trim());
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Email akan diingat di perangkat ini.')),
                      );
                    } else {
                      await _emailStore.clear();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Email yang diingat telah dihapus.')),
                      );
                    }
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
                radius: 14, // fit kurva PNG: 15,0 dikurangi bias fitter 0,9
                onPressed: _handleLogin,
              ),
            ),
            // Pemisah "atau" (PNG: teks #23876C 38x13 di x189-226; garis
            // #999A9C 1 px, kiri x46-157 y694, kanan x254-365 y692 apa adanya).
            const DesignAt(
              x: 46,
              y: 694,
              width: 112,
              height: 1,
              child: ColoredBox(color: AppColors.fieldHint),
            ),
            const DesignAt(
              x: 254,
              y: 692,
              width: 112,
              height: 1,
              child: ColoredBox(color: AppColors.fieldHint),
            ),
            const DesignAt(
              x: 157,
              y: 679,
              width: 101,
              height: 26,
              child: Center(
                child: Text(
                  'atau',
                  maxLines: 1,
                  style: TextStyle(fontSize: 20.5, color: AppColors.authDividerText),
                ),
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
              y: 810,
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)), // PNG 11,3
      ),
      child: Text(label, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
    );
  }
}
