// Verifikasi login NYATA ke Laravel di jaringan lokal (bukan simulasi).
//
// Butuh backend hidup (scripts/start_backend.bat) dan akun terdaftar:
//   flutter test integration_test/live_login_test.dart -d emulator-5554 \
//     --dart-define=LIVE_EMAIL=<email> --dart-define=LIVE_PASS=<password>
//
// Tidak dijalankan oleh `flutter test` biasa (folder integration_test/), jadi
// tidak ikut CI. Dipakai ulang setiap kali IP LAN / jaringan laptop berubah.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:mobile_app/main.dart' as app;
import 'package:mobile_app/screens/main_screen.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const email = String.fromEnvironment('LIVE_EMAIL');
  const password = String.fromEnvironment('LIVE_PASS');

  testWidgets('login nyata lalu masuk Beranda', (tester) async {
    expect(email.isNotEmpty && password.isNotEmpty, isTrue);

    app.main();
    await tester.pump();
    // Splash -> gerbang sesi -> halaman login.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      if (find.text('Masuk').evaluate().isNotEmpty) break;
    }
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsWidgets, reason: 'halaman login harus tampil');

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), email);
    await tester.enterText(fields.at(1), password);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Masuk').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // Tunggu respons jaringan sungguhan.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      if (find.byType(MainScreen).evaluate().isNotEmpty) break;
    }

    expect(find.byType(MainScreen), findsOneWidget,
        reason: 'login sukses harus membuka Beranda (MainScreen)');
    // ignore: avoid_print
    print('LIVE_LOGIN_OK email=$email');
  });
}
