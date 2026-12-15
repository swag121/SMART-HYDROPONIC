import 'package:flutter/material.dart';

import '../../routes/app_routes.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';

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
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: _checking
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off, size: 44, color: AppColors.textSecondary),
                      const SizedBox(height: 12),
                      Text(
                        _error ?? 'Tidak dapat memeriksa sesi.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(onPressed: _check, child: const Text('Coba lagi')),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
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
