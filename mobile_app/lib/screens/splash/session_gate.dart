import 'package:flutter/material.dart';

import '../../routes/app_routes.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/design_canvas.dart';

/// Gerbang sesi: token lokal divalidasi ke server sebelum masuk ke aplikasi.
class SessionGate extends StatefulWidget {
  const SessionGate({super.key, this.authService});

  final AuthService? authService;

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  late final AuthService _auth = widget.authService ?? AuthService();
  bool _checking = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    setState(() {
      _checking = true;
      _error = null;
    });

    try {
      final session = await _auth.restoreSession();
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        session == null ? AppRoutes.login : AppRoutes.mainNavigation,
        arguments: session,
      );
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _checking = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _messageFor(error);
        _checking = false;
      });
    } catch (_) {
      if (!mounted) return;
      // Galat tak dikenal (mis. penyimpanan token) bukan alasan menyalahkan
      // jaringan, jadi pesannya tidak menyebut koneksi.
      setState(() {
        _error = 'Terjadi kesalahan saat memeriksa sesi. Coba lagi atau masuk manual.';
        _checking = false;
      });
    }
  }

  /// Galat tanpa respons HTTP = koneksi; ada respons 4xx/5xx = server.
  /// Tanpa pemisahan ini, server 500 dilaporkan sebagai "periksa koneksi".
  String _messageFor(ApiException error) {
    final code = error.statusCode;
    if (code == null) {
      return 'Tidak dapat terhubung ke server. Periksa jaringan lalu coba lagi.';
    }
    return 'Server sedang bermasalah (HTTP-$code). Coba lagi beberapa saat lagi.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C5A2E),
      // Layar splash resmi (login-1.png): latar hijau, logo 254x197 di y319,
      // wordmark "SmartHydro" y541 lebar 353 (Urbanist 700 @62 px).
      body: _checking
          ? const SplashBrandView()
          : SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off,
                        size: 44,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _error ?? 'Tidak dapat memeriksa sesi.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: _check,
                            child: const Text('Coba lagi'),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () => Navigator.pushReplacementNamed(
                              context,
                              AppRoutes.login,
                            ),
                            child: const Text('Masuk'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

/// Tampilan splash resmi (login-1.png) tanpa pemeriksaan sesi.
///
/// Dipakai [SessionGate] saat memeriksa token dan dipakai galeri UI Preview
/// untuk membandingkan langsung dengan PNG desain.
class SplashBrandView extends StatelessWidget {
  const SplashBrandView({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      // Warna latar desain; dibutuhkan saat SplashBrandView dibuka sendiri
      // (galeri UI Preview), di luar Scaffold hijau SessionGate.
      color: Color(0xFF0C5A2E),
      child: DesignCanvas(
        height: 917,
        children: [
          DesignAt(
            x: 69,
            y: 319,
            width: 254,
            height: 197,
            child: Image(
              image: AssetImage('assets/images/auth/login1_splash_logo.png'),
              filterQuality: FilterQuality.high,
            ),
          ),
          DesignAt(
            x: 0,
            y: 523,
            width: 412,
            height: 82,
            child: Center(
              child: Text(
                'SmartHydro',
                style: TextStyle(
                  // 65,1: tinta PNG 352 px (62 -> 339 px, 64,5 -> 348,7 px).
                  fontSize: 65.1,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFF5F5F0),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
