import 'package:flutter/material.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav_bar.dart';
import 'dashboard/dashboard_screen.dart';
import 'settings/profil_hub_screen.dart';
import 'tabs/jadwal_tab_screen.dart';
import 'tabs/kontrol_tab_screen.dart';
import 'tabs/statistik_tab_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  int _statsTick = 0;
  late final AuthService _authService = widget.authService ?? AuthService();

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    // Nama pengguna untuk sapaan Beranda; datang dari sesi yang lolos gerbang.
    final args = ModalRoute.of(context)?.settings.arguments;
    final session = args is AuthSession ? args : null;
    final userName = session?.name;

    // Navigasi resmi 5 tab (Bottom navigation.png). Perangkat, Notifikasi dan
    // Pengaturan tetap dapat diakses lewat tab Profil.
    final screens = [
      DashboardScreen(
        userName: userName,
        onOpenKontrol: () => setState(() => _currentIndex = 1),
      ),
      KontrolTabScreen(
        onOpenJadwal: () => setState(() => _currentIndex = 2),
      ),
      JadwalTabScreen(),
      StatistikTabScreen(
        key: ValueKey(_statsTick),
      ),
      ProfilHubScreen(
        onLogout: _logout,
        userName: session?.name,
        userEmail: session?.email,
      ),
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
            // Laporan panen dimuat ulang tiap dibuka agar catatan baru muncul.
            if (index == 3) _statsTick++;
          });
        },
      ),
    );
  }
}
