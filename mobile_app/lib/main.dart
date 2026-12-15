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
      theme: AppTheme.data,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.getRoutes(authService: authService),
    );
  }
}

