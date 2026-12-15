import 'package:flutter/material.dart';

class AppColors {
  // Palet dari pengukuran PNG Figma (lihat laporan Tahap 3.7)
  static const Color primary = Color(0xFF1D9E75); // Hijau utama desain
  static const Color primaryLight = Color(0xFF4CC39A);
  static const Color primaryDark = Color(0xFF0C5A2E); // Hijau gelap desain
  static const Color accent = Color(0xFF19A7CE); // Aksen biru desain

  // Background Colors
  static const Color background = Color(0xFFF1EFE8); // Latar hangat desain
  static const Color topBar = Color(0xFFEEECE5); // Bilah atas desain
  static const Color surface = Colors.white;
  static const Color cardBg = Colors.white;

  // Text Colors
  static const Color textPrimary = Color(0xFF1A1C1E); // Dark Charcoal Text
  static const Color textSecondary = Color(0xFF73777F); // Muted Subtitle Text
  static const Color textHint = Color(0xFFA8ADBD); // Placeholder Text

  // State & Status Colors
  static const Color error = Color(0xFFBA1A1A); // Red Error / Alert
  static const Color warning = Color(0xFFED6C02); // Orange Warning
  static const Color success = Color(0xFF1D9E75); // Success Green
  static const Color info = Color(0xFF19A7CE); // Info Blue

  // Component UI Colors
  static const Color border = Color(0xFFC3C7D0);
  static const Color divider = Color(0xFFE1E2EC);
  static const Color inputFill = Color(0xFFF0F4F1);

  // Warna diukur dari PNG autentikasi resmi (Fase 1)
  static const Color fieldFill = Color(0xFFF9F9F5); // kartu input login
  static const Color fieldFillAlt = Color(0xFFF7F8F9); // kartu input lupa/reset sandi
  static const Color fieldBorder = Color(0xFFE2E4E1); // garis kartu input login (2 px)
  static const Color fieldBorderAlt = Color(0xFFE8ECF4); // garis kartu input lupa/reset (1 px)
  static const Color fieldHint = Color(0xFF999A9C); // placeholder login
  static const Color fieldHintDark = Color(0xFF7F7F7F); // placeholder registrasi
  static const Color fieldHintAlt = Color(0xFF8391A1); // placeholder lupa/reset sandi

  // Warna judul/subjudul auth, diukur dari piksel solid PNG resmi (Fase 1.3)
  static const Color authTitle = Color(0xFF398580); // lupa/OTP/reset/sukses
  static const Color authTitleLogin = Color(0xFF239A7D); // login
  // Registrasi: PNG memakai 0xFF38A388, kontras hanya 2,70:1 (gagal 3:1 untuk
  // teks besar). 0xFF2F8872 = hue & saturasi sama, digelapkan sampai 3,74:1.
  static const Color authTitleRegister = Color(0xFF2F8872);
  static const Color authTitleRegisterPng = Color(0xFF38A388); // warna PNG asli
  // Subjudul login: PNG memakai 0xFF61B49D (kontras 2,14:1 = gagal WCAG AA
  // 4,5:1). 0xFF387765 = hue 163,4 deg & saturasi 0,356 sama dengan warna PNG,
  // lightness diturunkan sampai 4,57:1. Warna PNG asli disimpan di bawah.
  static const Color authSubtitle = Color(0xFF387765);
  static const Color authSubtitlePng = Color(0xFF61B49D);
  static const Color authDividerText = Color(0xFF23876C); // teks "atau" login

  // Bilah navigasi 5 tab - diukur dari Bottom navigation.png (412x84).
  static const Color navPill = Color(0xFFE2EBDF); // pill tab aktif (50x30, r=10)
  static const Color navActiveIcon = Color(0xFF6CA49D); // ikon tab aktif
  static const Color navActiveLabel = Color(0xFF398580); // label tab aktif
  static const Color navInactiveIcon = Color(0xFF92A09B);
  static const Color navInactiveLabel = Color(0xFF768781);

  // Beranda - diukur dari beranda.png (empty) dan kebun marry.png (terisi).
  static const Color headingGreen = Color(0xFF14532D); // judul "Beranda"
  static const Color inkStrong = Color(0xFF173F35); // judul kartu & nilai sensor
  static const Color inkMuted = Color(0xFF63766F); // label/subjudul di dalam kartu
  static const Color inkLink = Color(0xFF398580); // "Lihat semua", nama kebun
  static const Color emptyBody = Color(0xFF7B828D); // isi empty state beranda.png
  static const Color buttonPrimary = Color(0xFF1E9E64); // isi tombol utama beranda.png
  static const Color buttonPrimaryInk = Color(0xFF166B3F); // teks tombol sekunder
  static const Color buttonOutline = Color(0xFF52B285); // garis tombol sekunder
  static const Color softCard = Color(0xFFE2EBDF); // kartu tanaman (kebun marry.png)

  // Beranda offline & status (diukur dari Beranda · Kebun Mary-1/-2.png)
  static const Color bannerFill = Color(0xFFFFF3DF); // pita "Perangkat offline"
  static const Color bannerBorder = Color(0xFFF1D4A4);
  static const Color bannerInk = Color(0xFFE39A1B); // ikon & tombol pita
  static const Color staleCard = Color(0xFFF9F8F5); // kartu air saat offline
  static const Color darkBar = Color(0xFF1F2937); // bilah "Menunggu koneksi..."
  static const Color darkBarMuted = Color(0xFF9CA3AF);
  static const Color skeleton = Color(0xFFE7E5DD); // blok skeleton beranda 2.png
  static const Color codeChip = Color(0xFFF3F1EA); // chip "Kode: …" beranda gagal
  static const Color noteInk = Color(0xFF7A4B05); // teks kotak catatan krem
}

class AppTextStyles {
  static const TextStyle headingLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle headingMedium = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
  );
}

/// Satu-satunya sumber ThemeData aplikasi.
///
/// Sebelumnya ThemeData dibangun di `main.dart` saja, sehingga widget test
/// (dan galeri pratinjau di tes) memakai tema bawaan tanpa Urbanist: lebar
/// teks di tes tidak sama dengan perangkat dan tes overflow memberi hasil palsu.
class AppTheme {
  AppTheme._();

  static ThemeData get data => ThemeData(
        fontFamily: 'Urbanist',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          surface: AppColors.background,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.topBar,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
        ),
        useMaterial3: true,
      );
}
