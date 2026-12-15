import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'routes/app_routes.dart';
import 'services/auth_service.dart';

void main() {
  runApp(const SmartHydroponicApp());
}

class SmartHydroponicApp extends StatelessWidget {
  const SmartHydroponicApp({super.key, this.authService});

  /// Diisi hanya oleh test supaya gerbang sesi tidak memakai penyimpanan asli.
  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Hydroponic System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Font Figma resmi (Urbanist) dipakai lewat textTheme; lihat pubspec.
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
      ),
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.getRoutes(authService: authService),
    );
  }
}

