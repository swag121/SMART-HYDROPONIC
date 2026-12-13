import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../../widgets/auth_design.dart';
import '../../widgets/design_canvas.dart';

/// Konfirmasi Password Berhasil Diubah — mengikuti `Pw berhasil diganti.png`
/// (412x921). Hanya tampil setelah backend benar-benar menyimpan kata sandi;
/// endpoint itu belum ada, jadi layar ini belum dicapai dari alur mana pun.
class PasswordSuccessScreen extends StatelessWidget {
  const PasswordSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: DesignCanvas(
        height: 921,
        children: [
          DesignAt(
            x: 122,
            y: 258,
            width: 168,
            height: 174,
            child: Image.asset(
              'assets/images/auth/password_success_illustration.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
          ),
          const DesignAt(
            x: 32,
            y: 454,
            width: 348,
            height: 28,
            child: Center(
              child: Text(
                'Password Diubah',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: AppColors.authTitle,
                ),
              ),
            ),
          ),
          // Teks isi desain (band y 501-512, lebar 184).
          const DesignAt(
            x: 0,
            y: 499,
            width: 412,
            height: 18,
            child: Center(
              child: Text(
                'Password anda telah sukses diubah.',
                maxLines: 1,
                style: TextStyle(fontSize: 12, color: AppColors.fieldHintAlt),
              ),
            ),
          ),
          DesignAt(
            x: 32,
            y: 558,
            width: 348,
            height: 46,
            child: DesignButton(
              label: 'Kembali ke Halaman Login',
              fontSize: 15,
              radius: 22,
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                (route) => false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
