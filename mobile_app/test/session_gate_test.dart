import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/screens/splash/session_gate.dart';
import 'package:mobile_app/services/api_client.dart';
import 'package:mobile_app/services/auth_service.dart';

class _FakeAuthService extends AuthService {
  _FakeAuthService({this.session, this.error, this.errors});

  final AuthSession? session;
  final Object? error;

  /// Galat berurutan; dipakai untuk menguji "Coba lagi" yang pulih.
  final List<Object?>? errors;
  int calls = 0;

  @override
  Future<AuthSession?> restoreSession() async {
    final failure = errors == null
        ? error
        : (calls < errors!.length ? errors![calls] : null);
    calls++;
    if (failure != null) throw failure;
    return session;
  }
}

class _PendingAuthService extends AuthService {
  _PendingAuthService();

  Completer<AuthSession?> completer = Completer<AuthSession?>();

  @override
  Future<AuthSession?> restoreSession() => completer.future;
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

  testWidgets('splash menampilkan wordmark selama sesi diperiksa', (tester) async {
    final service = _PendingAuthService();
    await tester.pumpWidget(app(service));
    await tester.pump();

    expect(find.text('SmartHydro'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/images/auth/login1_splash_logo.png')),
      findsOneWidget,
    );

    service.completer.complete(session);
    await tester.pumpAndSettle();
    expect(find.text('MAIN_STUB'), findsOneWidget);
  });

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

  testWidgets('API tak terhubung: pesan jaringan, bukan galat sesi umum', (tester) async {
    await tester.pumpWidget(app(_FakeAuthService(error: ApiException('Tidak dapat terhubung ke server'))));
    await tester.pumpAndSettle();

    expect(find.text('Tidak dapat terhubung ke server. Periksa jaringan lalu coba lagi.'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('HTTP 500 dilaporkan sebagai galat server, bukan koneksi', (tester) async {
    await tester.pumpWidget(app(_FakeAuthService(error: ApiException('Server menolak', 500))));
    await tester.pumpAndSettle();

    expect(find.text('Server sedang bermasalah (HTTP-500). Coba lagi beberapa saat lagi.'), findsOneWidget);
    expect(find.textContaining('Periksa jaringan'), findsNothing);
  });

  testWidgets('Coba lagi memanggil ulang dan masuk setelah koneksi pulih', (tester) async {
    final service = _FakeAuthService(
      session: session,
      errors: [ApiException('Tidak dapat terhubung ke server'), null],
    );
    await tester.pumpWidget(app(service));
    await tester.pumpAndSettle();

    expect(find.textContaining('Periksa jaringan'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(service.calls, 2);
    expect(find.text('MAIN_STUB'), findsOneWidget);
  });

  testWidgets('Masuk membuka halaman login tanpa klaim sesi berhasil', (tester) async {
    await tester.pumpWidget(app(_FakeAuthService(error: ApiException('Tidak dapat terhubung ke server'))));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('LOGIN_STUB'), findsOneWidget);
  });
}
