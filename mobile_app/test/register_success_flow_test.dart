import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/routes/app_routes.dart';
import 'package:mobile_app/screens/auth/register_screen.dart';
import 'package:mobile_app/screens/auth/register_success_screen.dart';
import 'package:mobile_app/services/auth_service.dart';

/// AuthService palsu: tidak menyentuh jaringan maupun penyimpanan token.
class _RegisterAuth extends AuthService {
  _RegisterAuth({this.error});

  final String? error;
  int calls = 0;

  @override
  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) async {
    calls++;
    if (error != null) throw AuthException(error!);
    return AuthSession(token: 'token-uji', name: name, email: email);
  }
}

Widget _app(AuthService service) => MaterialApp(
      initialRoute: '/',
      routes: {
        '/': (context) => RegisterScreen(authService: service),
        AppRoutes.registerSuccess: (context) => const RegisterSuccessScreen(),
        AppRoutes.mainNavigation: (context) =>
            const Scaffold(body: Center(child: Text('HALAMAN UTAMA'))),
      },
    );

Future<void> _isiFormulir(WidgetTester tester) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), 'Petani Uji');
  await tester.enterText(fields.at(1), 'petani.uji@contoh.id');
  await tester.enterText(fields.at(2), 'Rahasia123');
  await tester.enterText(fields.at(3), 'Rahasia123');
  await tester.pump();
}

void main() {
  testWidgets('registrasi berhasil membuka layar konfirmasi, bukan halaman utama',
      (tester) async {
    final service = _RegisterAuth();
    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();

    await _isiFormulir(tester);
    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(service.calls, 1);
    expect(find.byType(RegisterSuccessScreen), findsOneWidget);
    expect(find.text('HALAMAN UTAMA'), findsNothing);
  });

  testWidgets('registrasi gagal TIDAK membuka layar konfirmasi', (tester) async {
    final service = _RegisterAuth(error: 'Email sudah terdaftar.');
    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();

    await _isiFormulir(tester);
    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(service.calls, 1);
    expect(find.byType(RegisterSuccessScreen), findsNothing);
    expect(find.text('Email terdaftar.'), findsNothing);
    expect(find.text('Email sudah terdaftar.'), findsOneWidget); // SnackBar
    expect(find.text('Daftar'), findsOneWidget); // masih di formulir
  });

  testWidgets('layar konfirmasi memakai teks & elemen dari PNG resmi', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/': (context) => const RegisterSuccessScreen(),
          AppRoutes.mainNavigation: (context) =>
              const Scaffold(body: Center(child: Text('HALAMAN UTAMA'))),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Akun berhasil di buat'), findsOneWidget);
    expect(find.text('selamat datang di aplikasi kami'), findsOneWidget);
    expect(find.text('Kembali ke Halaman Login'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    // Teks layar penggantian password tidak boleh muncul di sini.
    expect(find.text('Password Diubah'), findsNothing);
  });

  testWidgets('tombol layar konfirmasi membuka halaman utama tanpa login ulang',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/': (context) => const RegisterSuccessScreen(),
          AppRoutes.mainNavigation: (context) =>
              const Scaffold(body: Center(child: Text('HALAMAN UTAMA'))),
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Kembali ke Halaman Login'));
    await tester.tap(find.text('Kembali ke Halaman Login'));
    await tester.pumpAndSettle();

    expect(find.text('HALAMAN UTAMA'), findsOneWidget);
    expect(find.byType(RegisterSuccessScreen), findsNothing);
  });
}
