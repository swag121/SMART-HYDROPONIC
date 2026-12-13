import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/screens/auth/forgot_password_screen.dart';
import 'package:mobile_app/screens/auth/login_screen.dart';
import 'package:mobile_app/screens/auth/otp_verification_screen.dart';
import 'package:mobile_app/screens/auth/register_screen.dart';
import 'package:mobile_app/screens/auth/reset_password_screen.dart';
import 'package:mobile_app/screens/devices/device_connect_screen.dart';
import 'package:mobile_app/screens/devices/device_detail_screen.dart';
import 'package:mobile_app/screens/devices/wifi_setup_screen.dart';
import 'package:mobile_app/screens/main_screen.dart';
import 'package:mobile_app/services/auth_service.dart';
import 'package:mobile_app/widgets/bottom_nav_bar.dart';

class _FakeAuthService extends AuthService {
  _FakeAuthService({this.session, this.error});

  final AuthSession? session;
  final AuthException? error;

  @override
  Future<AuthSession> login({required String email, required String password}) async {
    if (error != null) throw error!;
    return session!;
  }
}

Future<void> _fillLoginForm(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'petani@contoh.id');
  await tester.enterText(find.byType(TextFormField).at(1), 'rahasia123');
}

void main() {
  group('login flow', () {
    testWidgets('menampilkan pesan server dan tetap di login saat autentikasi gagal', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: LoginScreen(
          authService: _FakeAuthService(
            error: const AuthException('Fitur autentikasi belum tersedia.'),
          ),
        ),
        routes: {'/main': (_) => const Scaffold(body: Text('MAIN_STUB'))},
      ));

      await _fillLoginForm(tester);
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('MAIN_STUB'), findsNothing);
      expect(find.text('Fitur autentikasi belum tersedia.'), findsOneWidget);
    });

    testWidgets('berpindah ke halaman utama hanya jika server memberi token', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: LoginScreen(
          authService: _FakeAuthService(
            session: const AuthSession(token: 'token-uji', name: 'Petani', email: 'petani@contoh.id'),
          ),
        ),
        routes: {'/main': (_) => const Scaffold(body: Text('MAIN_STUB'))},
      ));

      await _fillLoginForm(tester);
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('MAIN_STUB'), findsOneWidget);
    });

    testWidgets('validasi form tetap menahan input kosong', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: LoginScreen(
          authService: _FakeAuthService(
            session: const AuthSession(token: 'token-uji', name: 'Petani', email: 'petani@contoh.id'),
          ),
        ),
        routes: {'/main': (_) => const Scaffold(body: Text('MAIN_STUB'))},
      ));

      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('MAIN_STUB'), findsNothing);
      expect(find.text('Email tidak boleh kosong'), findsOneWidget);
    });
  });

  group('bottom navigation', () {
    testWidgets('setiap tab mengganti layar yang ditampilkan', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: MainScreen()));
      await tester.pump(const Duration(milliseconds: 300));

      IndexedStack stack() => tester.widget<IndexedStack>(find.byType(IndexedStack));

      // Label tab juga muncul sebagai judul layar di dalam IndexedStack
      // (semua anak dibangun), jadi tap harus dibatasi ke bilah navigasi.
      Finder tab(String label) => find.descendant(
            of: find.byType(BottomNavBar),
            matching: find.text(label),
          );

      expect(stack().index, 0);

      await tester.tap(tab('Kontrol'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(stack().index, 1);

      await tester.tap(tab('Jadwal'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(stack().index, 2);

      await tester.tap(tab('Statistik'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(stack().index, 3);

      await tester.tap(tab('Profil'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(stack().index, 4);

      await tester.tap(tab('Beranda'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(stack().index, 0);
    });

    testWidgets('bilah navigasi menempel di dasar layar', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: MainScreen()));
      await tester.pump(const Duration(milliseconds: 300));

      final bar = tester.getRect(find.byType(BottomNavBar));
      // Regresi: Center di dalam bottomNavigationBar memuai mengisi sisa layar
      // sehingga bilah setinggi layar dan label muncul di tengah.
      expect(bar.height, lessThanOrEqualTo(105.5)); // 84 px x skala maks 1,25
      expect(bar.bottom, closeTo(600, 1)); // viewport uji bawaan 800x600
    });
  });

  group('responsivitas', () {
    final screens = <String, Widget>{
      'LoginScreen': const LoginScreen(),
      'RegisterScreen': const RegisterScreen(),
      'ForgotPasswordScreen': const ForgotPasswordScreen(),
      'OtpVerificationScreen': const OtpVerificationScreen(),
      'ResetPasswordScreen': const ResetPasswordScreen(),
      'MainScreen': const MainScreen(),
      'WifiSetupScreen': WifiSetupScreen(),
      'DeviceConnectScreen': DeviceConnectScreen(),
      'DeviceDetailScreen': const DeviceDetailScreen(),
    };

    final sizes = <String, Size>{
      '320x568': const Size(320, 568),
      '360x800': const Size(360, 800),
      '375x812': const Size(375, 812),
      '390x844': const Size(390, 844),
      '412x915': const Size(412, 915),
      '480x960': const Size(480, 960),
      '600x960': const Size(600, 960),
    };

    for (final screen in screens.entries) {
      for (final size in sizes.entries) {
        testWidgets('${screen.key} tanpa overflow di ${size.key}', (tester) async {
          tester.view.physicalSize = size.value;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(MaterialApp(home: screen.value));
          await tester.pump(const Duration(milliseconds: 300));

          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
