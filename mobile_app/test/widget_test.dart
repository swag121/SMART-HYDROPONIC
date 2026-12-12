import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/main.dart';
import 'package:mobile_app/services/auth_service.dart';

class _NoSessionAuth extends AuthService {
  @override
  Future<AuthSession?> restoreSession() async => null;
}

void main() {
  testWidgets('Login screen validation test', (WidgetTester tester) async {
    // Aplikasi dibuka lewat gerbang sesi, tanpa token diarahkan ke login.
    await tester.pumpWidget(SmartHydroponicApp(authService: _NoSessionAuth()));
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang di\nSmart Hydroponic'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Email atau username tidak boleh kosong'), findsOneWidget);
    expect(find.text('Kata sandi tidak boleh kosong'), findsOneWidget);
  });
}
