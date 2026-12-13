import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../../widgets/auth_design.dart';
import '../../widgets/design_canvas.dart';

/// Konfirmasi Registrasi — tata letak & teks mengikuti `berhasil di ganti.png`
/// (412x921). Teks dibaca langsung dari PNG resmi memakai Windows.Media.Ocr
/// (en-US), bukan disalin dari layar lain:
///   judul  "Akun berhasil di buat"              band y 461-481, lebar 248
///   sub    "selamat datang di aplikasi kami"    band y 500-515, lebar 209
///   tombol "Lanjut ke Beranda"                  (label PNG diganti atas
///                                                persetujuan Fase 1.3 B1)
/// Ilustrasi = crop apa adanya dari bbox 129,210 156x162.
///
/// Layar ini HANYA dibuka oleh RegisterScreen setelah POST /auth/register
/// benar-benar mengembalikan 2xx. Token sudah tersimpan oleh AuthService
/// sebelum layar tampil, jadi tidak ada login kedua.
///
/// Label tombol diganti dari teks PNG "Kembali ke Halaman Login" menjadi
/// "Lanjut ke Beranda" agar sesuai aksinya: layar hanya muncul setelah
/// registrasi nyata dan token sudah tersimpan, jadi pengguna tidak diminta
/// login ulang (Fase 1.3 B1).
class RegisterSuccessScreen extends StatelessWidget {
  const RegisterSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: DesignCanvas(
        height: 921,
        children: [
          DesignAt(
            x: 129,
            y: 210,
            width: 156,
            height: 162,
            child: Image.asset(
              'assets/images/auth/register_success_illustration_crop.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
          ),
          const DesignAt(
            x: 0,
            y: 454,
            width: 412,
            height: 26,
            child: Center(
              child: Text(
                'Akun berhasil di buat',
                textAlign: TextAlign.center,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 25.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.authTitle,
                ),
              ),
            ),
          ),
          const DesignAt(
            x: 0,
            y: 497,
            width: 412,
            height: 20,
            child: Center(
              child: Text(
                'selamat datang di aplikasi kami',
                textAlign: TextAlign.center,
                maxLines: 1,
                // 14,4 = 14 x (208/202): lebar band subjudul PNG 208 px.
                style: TextStyle(fontSize: 14.4, color: AppColors.fieldHintAlt),
              ),
            ),
          ),
          DesignAt(
            x: 32,
            y: 549,
            width: 349,
            height: 46,
            child: DesignButton(
              label: 'Lanjut ke Beranda',
              fontSize: 14.6,
              radius: 22,
              // Token hasil registrasi sudah tersimpan: langsung ke halaman
              // utama, tanpa login ulang dan tidak bisa kembali ke formulir.
              onPressed: () => Navigator.pushReplacementNamed(
                context,
                AppRoutes.mainNavigation,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
