import 'package:flutter/material.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav_bar.dart';
import 'dashboard/dashboard_screen.dart';
import 'settings/profil_hub_screen.dart';
import 'tabs/coming_soon_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  late final AuthService _authService = widget.authService ?? AuthService();

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    // Navigasi resmi 5 tab (Bottom navigation.png). Perangkat, Notifikasi dan
    // Pengaturan tetap dapat diakses lewat tab Profil.
    final screens = [
      const DashboardScreen(),
      const ComingSoonScreen(
        title: 'Kontrol',
        note: 'Kontrol perangkat belum tersedia.\nDesain resminya dipetakan pada tahap berikutnya.',
      ),
      const ComingSoonScreen(
        title: 'Jadwal',
        note: 'Jadwal perangkat belum tersedia.\nDesain resminya dipetakan pada tahap berikutnya.',
      ),
      const ComingSoonScreen(
        title: 'Statistik',
        note: 'Statistik kebun belum tersedia.\nDesain resminya dipetakan pada tahap berikutnya.',
      ),
      ProfilHubScreen(onLogout: _logout),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
