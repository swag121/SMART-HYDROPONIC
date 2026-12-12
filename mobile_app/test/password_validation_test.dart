import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/screens/auth/register_screen.dart';
import 'package:mobile_app/services/auth_service.dart';
import 'package:mobile_app/utils/password_validation.dart';

class _NeverCalledAuthService extends AuthService {
  _NeverCalledAuthService();

  @override
  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) async {
    throw StateError('register tidak boleh dipanggil saat validasi gagal');
  }

  @override
  Future<AuthSession> login({required String email, required String password}) async {
    throw StateError('login tidak boleh dipanggil pada halaman daftar');
  }
}

void main() {
  group('validateNewPassword', () {
    test('menolak kata sandi kurang dari 8 karakter', () {
      expect(validateNewPassword('1234567'), 'Kata sandi minimal 8 karakter');
      expect(validateNewPassword(''), 'Kata sandi minimal 8 karakter');
      expect(validateNewPassword(null), 'Kata sandi minimal 8 karakter');
    });

    test('menerima kata sandi 8 karakter atau lebih', () {
      expect(validateNewPassword('12345678'), isNull);
      expect(validateNewPassword('rahasia123'), isNull);
    });
  });

  group('validatePasswordConfirmation', () {
    test('menolak konfirmasi yang berbeda', () {
      expect(
        validatePasswordConfirmation('rahasia123', 'rahasia124'),
        'Konfirmasi kata sandi tidak sama',
      );
    });

    test('menerima konfirmasi yang sama', () {
      expect(validatePasswordConfirmation('rahasia123', 'rahasia123'), isNull);
    });
  });

  testWidgets('halaman daftar menampilkan pesan minimal 8 karakter', (tester) async {
    await tester.pumpWidget(MaterialApp(home: RegisterScreen(authService: _NeverCalledAuthService())));

    await tester.enterText(find.byType(TextFormField).at(0), 'Petani');
    await tester.enterText(find.byType(TextFormField).at(1), 'petani@contoh.id');
    await tester.enterText(find.byType(TextFormField).at(2), '1234567');
    await tester.enterText(find.byType(TextFormField).at(3), '1234567');

    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Kata sandi minimal 8 karakter'), findsOneWidget);
  });
}
