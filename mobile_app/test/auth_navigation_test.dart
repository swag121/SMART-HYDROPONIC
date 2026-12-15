import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/routes/app_routes.dart';
import 'package:mobile_app/screens/auth/forgot_password_screen.dart';
import 'package:mobile_app/screens/auth/login_screen.dart';
import 'package:mobile_app/screens/auth/otp_verification_screen.dart';
import 'package:mobile_app/screens/auth/register_screen.dart';
import 'package:mobile_app/theme/app_theme.dart';
import 'package:mobile_app/widgets/auth_design.dart';

/// Navigasi kelompok Autentikasi: Login -> Registrasi, Login -> Lupa Password,
/// Registrasi -> kembali ke Login, OTP -> kembali.
void main() {
  Widget app(Widget home) => MaterialApp(
        home: home,
        routes: {
          AppRoutes.register: (_) => const RegisterScreen(),
          AppRoutes.forgotPassword: (_) => const ForgotPasswordScreen(),
        },
      );

  testWidgets('Login: tautan Daftar membuka Registrasi', (tester) async {
    tester.view.physicalSize = const Size(412, 917);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app(const LoginScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Daftar', findRichText: true));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsOneWidget);
  });

  testWidgets('Login: tautan Lupa password? membuka Lupa Password',
      (tester) async {
    tester.view.physicalSize = const Size(412, 917);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app(const LoginScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();

    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
  });

  testWidgets('Registrasi: tautan Masuk kembali ke layar sebelumnya',
      (tester) async {
    tester.view.physicalSize = const Size(412, 917);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.data, // tanpa tema Urbanist footer terdorong ke luar layar
      home: const Scaffold(body: Text('LOGIN_STUB')),
      routes: {AppRoutes.register: (_) => const RegisterScreen()},
    ));
    // Registrasi didorong di atas stub: pop() harus kembali ke stub.
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed(AppRoutes.register);
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Masuk', findRichText: true));
    await tester.pumpAndSettle();

    expect(find.text('LOGIN_STUB'), findsOneWidget);
  });

  testWidgets('OTP: tombol kembali menutup layar', (tester) async {
    tester.view.physicalSize = const Size(412, 917);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      home: const Scaffold(body: Text('LUPA_STUB')),
      routes: {'/otp': (_) => const OtpVerificationScreen()},
      initialRoute: '/otp',
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DesignBackButton));
    await tester.pumpAndSettle();

    expect(find.text('LUPA_STUB'), findsOneWidget);
  });
}
