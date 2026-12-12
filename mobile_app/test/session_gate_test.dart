import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/screens/splash/session_gate.dart';
import 'package:mobile_app/services/auth_service.dart';

class _FakeAuthService extends AuthService {
  _FakeAuthService({this.session, this.error});

  final AuthSession? session;
  final AuthException? error;

  @override
  Future<AuthSession?> restoreSession() async {
    if (error != null) throw error!;
    return session;
  }
}

void main() {
  const session = AuthSession(token: 'token-uji', name: 'Petani', email: 'petani@contoh.id');

  Widget app(AuthService service) {
    return MaterialApp(
      home: SessionGate(authService: service),
      routes: {
        '/main': (_) => const Scaffold(body: Text('MAIN_STUB')),
        '/login': (_) => const Scaffold(body: Text('LOGIN_STUB')),
      },
    );
  }

  testWidgets('token sah langsung masuk ke halaman utama', (tester) async {
    await tester.pumpWidget(app(_FakeAuthService(session: session)));
    await tester.pumpAndSettle();

    expect(find.text('MAIN_STUB'), findsOneWidget);
  });

  testWidgets('tanpa token diarahkan ke halaman login', (tester) async {
    await tester.pumpWidget(app(_FakeAuthService()));
    await tester.pumpAndSettle();

    expect(find.text('LOGIN_STUB'), findsOneWidget);
  });

  testWidgets('server tidak tersedia menampilkan pesan dan tombol masuk', (tester) async {
    await tester.pumpWidget(app(_FakeAuthService(error: const AuthException('Tidak dapat terhubung ke server.'))));
    await tester.pumpAndSettle();

    expect(find.text('Tidak dapat terhubung ke server.'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
