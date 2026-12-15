import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/screens/auth/forgot_password_screen.dart';
import 'package:mobile_app/screens/auth/login_screen.dart';
import 'package:mobile_app/screens/auth/otp_verification_screen.dart';
import 'package:mobile_app/screens/auth/password_success_screen.dart';
import 'package:mobile_app/screens/auth/register_screen.dart';
import 'package:mobile_app/screens/auth/reset_password_screen.dart';

/// Ukuran teks Android 1,0x / 1,3x / 1,5x pada layar autentikasi.
/// Kanvas desain memakai Transform.scale tetap, jadi teks yang membesar harus
/// tetap muat (tidak overflow) di lebar 320-600 dp.
void main() {
  final screens = <String, Widget Function()>{
    'Login': () => const LoginScreen(),
    'Registrasi': () => const RegisterScreen(),
    'Lupa Password': () => const ForgotPasswordScreen(),
    'OTP': () => const OtpVerificationScreen(),
    'Buat Password Baru': () => const ResetPasswordScreen(),
    'Password Diubah': () => const PasswordSuccessScreen(),
  };

  for (final scale in [1.0, 1.3, 1.5]) {
    for (final width in [320.0, 360.0, 393.0, 412.0, 480.0, 600.0]) {
      for (final entry in screens.entries) {
        testWidgets('${entry.key} teks ${scale}x di $width dp',
            (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                size: Size(width, 900),
                textScaler: TextScaler.linear(scale),
              ),
              child: MaterialApp(home: entry.value()),
            ),
          );
          await tester.pumpAndSettle();

          // pumpAndSettle melempar bila ada RenderFlex overflow yang dilaporkan
          // sebagai exception; pastikan tidak ada yang tertinggal.
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
