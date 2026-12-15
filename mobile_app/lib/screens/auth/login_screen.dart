import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/token_store.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../../widgets/auth_design.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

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
      final session = await _authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      // Nama sesi dipakai sapaan Beranda; tidak ada permintaan tambahan.
      Navigator.pushReplacementNamed(context, AppRoutes.mainNavigation,
          arguments: session);
    } on AuthException catch (error) {
      if (!mounted) return;
      // Pesan dari AuthService sudah ramah pengguna; tidak ada pesan mentah.
      showAuthNotice(context, error.message, error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _unavailable(String provider) => showAuthNotice(
        context,
        'Login dengan $provider belum tersedia: server belum mengaktifkan OAuth $provider.',
      );

  void _goTo(String route) {
    clearAuthNotices(context);
    Navigator.pushNamed(context, route);
  }

  /// "Ingat saya" hanya menyimpan email; tidak ada permintaan jaringan.
  Future<void> _toggleRemember(bool remember) async {
    setState(() => _remember = remember);
    if (remember) {
      await _emailStore.save(_emailController.text.trim());
      if (!mounted) return;
      showAuthNotice(context, 'Email akan diingat di perangkat ini.');
    } else {
      await _emailStore.clear();
      if (!mounted) return;
      showAuthNotice(context, 'Email yang diingat telah dihapus.');
    }
  }

  InputDecoration _fieldDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 16, color: AppColors.fieldHint),
        isDense: true,
        filled: true,
        fillColor: AppColors.fieldFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
        border: _border(),
        enabledBorder: _border(),
        focusedBorder: _border(color: AppColors.primary, width: 1.5),
        errorStyle: const TextStyle(fontSize: 11, color: AppColors.error),
        counterText: '',
      );

  /// Teks pada koordinat desain yang bisa disentuh. Tidak memakai DText
  /// karena DText sudah Positioned: membungkusnya dengan GestureDetector
  /// merusak parent data Stack.
  Widget _tapText(
    String text, {
    required double x,
    required double y,
    required double width,
    required double size,
    required FontWeight weight,
    required Color color,
    TextAlign align = TextAlign.left,
    required VoidCallback onTap,
  }) =>
      Positioned(
        left: x,
        top: y - size * 0.22,
        width: width,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Text(text,
              textAlign: align,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: size, height: 1.15, fontWeight: weight, color: color)),
        ),
      );

  OutlineInputBorder _border({Color? color, double width = 1}) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color ?? AppColors.fieldBorder, width: width),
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
            // Maskot = crop 1:1 dari `login 1.png` bbox (100,57) 215x246.
            const DesignAt(
              x: 100,
              y: 57,
              width: 215,
              height: 246,
              child: Image(
                image: AssetImage('assets/images/auth/login_mascot.png'),
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
            // Judul & subjudul: kotak teks Figma 50:1000 di x20 lebar 353
            // (pusat 196,5). Tinta PNG: judul y320 lebar 261 px -> Urbanist
            // 26 px; subjudul y345 lebar 183 px -> 16 px. Tanpa FittedBox:
            // FittedBox dulu mengecilkan sampai 0,79x karena tinggi kotak 33.
            const DText('Masuk ke SmartHydro',
                x: 20,
                y: 320,
                width: 353,
                size: 26,
                weight: FontWeight.w600,
                align: TextAlign.center,
                color: AppColors.authTitleLogin),
            const DText('selamat datang kembali',
                x: 20,
                y: 345,
                width: 353,
                size: 16,
                weight: FontWeight.w400,
                align: TextAlign.center,
                color: AppColors.authSubtitlePng),
            DesignAt(
              x: 40,
              y: 382,
              width: 332,
              height: 61,
              child: TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textAlignVertical: TextAlignVertical.center,
                style: AppTextStyles.bodyLarge,
                decoration: _fieldDecoration('Email atau nomor HP'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Email tidak boleh kosong';
                  }
                  return null;
                },
              ),
            ),
            DesignAt(
              x: 40,
              y: 465,
              width: 332,
              height: 61,
              child: TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textAlignVertical: TextAlignVertical.center,
                style: AppTextStyles.bodyLarge,
                decoration: _fieldDecoration('Password').copyWith(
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
            Positioned(
              left: 43,
              top: 545,
              width: 29,
              height: 28,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _toggleRemember(!_remember),
                child: Container(
                  // Kunci untuk widget test: kotak centang kini kustom (bukan
                  // Checkbox Material) supaya ukurannya 29x28 seperti PNG.
                  key: const ValueKey('login_remember_box'),
                  decoration: BoxDecoration(
                    color: _remember ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: _remember ? AppColors.primary : AppColors.fieldHint,
                      width: 1.5,
                    ),
                  ),
                  child: _remember
                      ? const Icon(Icons.check, size: 18, color: Colors.white)
                      : null,
                ),
              ),
            ),
            _tapText('Ingat saya',
                x: 76,
                y: 557, // tinta PNG y557 (551 menghasilkan 551,2)

                width: 110,
                size: 18,
                weight: FontWeight.w500,
                color: AppColors.authDividerText,
                onTap: () => _toggleRemember(!_remember)),
            _tapText('Lupa password?',
                x: 250,
                y: 557, // tinta PNG y557

                width: 122,
                size: 15,
                weight: FontWeight.w600,
                align: TextAlign.right,
                color: AppColors.authDividerText,
                onTap: () => _goTo(AppRoutes.forgotPassword)),
            DesignAt(
              x: 43,
              y: 601,
              width: 326,
              height: 57,
              child: DesignButton(
                label: 'Masuk',
                busy: _submitting,
                fontSize: 18,
                radius: 18,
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
            // "atau": tinta PNG x189-227 y686 lebar 39 px -> Urbanist 18 px.
            const DText('atau',
                x: 189, y: 686, width: 45, size: 18, color: AppColors.authDividerText),
            // K2: dua tombol putih 158x54 = Google & Apple, belum terhubung OAuth.
            DesignAt(
              x: 43,
              y: 720,
              width: 157,
              height: 55,
              child: SocialLoginButton(
                label: 'Google',
                logoAsset: 'assets/images/auth/google_logo.png',
                logoWidth: 24,
                logoGap: 9,
                labelSize: 20,
                onPressed: () => _unavailable('Google'),
              ),
            ),
            DesignAt(
              x: 213,
              y: 720,
              width: 157,
              height: 55,
              child: SocialLoginButton(
                label: 'Apple',
                logoAsset: 'assets/images/auth/apple_logo.png',
                logoWidth: 20,
                logoGap: 17,
                labelSize: 20,
                onPressed: () => _unavailable('Apple'),
              ),
            ),
            // Footer: "Belum punya akun?" tinta x75 y813 (lebar 173 -> 19 px),
            // "Daftar" tinta x250..321 (lebar 72 -> 19 px + tracking 2,8).
            DesignAt(
              x: 40,
              y: 806,
              width: 316,
              height: 30,
              child: Center(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _goTo(AppRoutes.register),
                  child: Text.rich(
                    TextSpan(
                      children: const [
                        TextSpan(
                          text: 'Belum punya akun? ',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B8E91),
                          ),
                        ),
                        TextSpan(
                          text: 'Daftar',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.8,
                            color: AppColors.authTitle,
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

