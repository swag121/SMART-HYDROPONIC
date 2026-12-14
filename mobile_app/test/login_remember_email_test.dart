import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/screens/auth/login_screen.dart';
import 'package:mobile_app/services/token_store.dart';

class _MemoryEmailStore extends RememberedEmailStore {
  _MemoryEmailStore([this.value]);

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> save(String email) async => value = email;

  @override
  Future<void> clear() async => value = null;
}

void main() {
  testWidgets('label kolom mengikuti PNG: Email dan Password', (tester) async {
    await tester.pumpWidget(
        MaterialApp(home: LoginScreen(rememberedEmailStore: _MemoryEmailStore())));
    await tester.pumpAndSettle();

    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    // Backend hanya menerima email; label "Email atau nomor HP" tidak dipakai.
    expect(find.text('Email atau nomor HP'), findsNothing);
  });

  testWidgets('email yang diingat mengisi kolom dan mencentang "Ingat saya"', (tester) async {
    final store = _MemoryEmailStore('petani@contoh.id');

    await tester.pumpWidget(MaterialApp(home: LoginScreen(rememberedEmailStore: store)));
    await tester.pumpAndSettle();

    final emailField = tester.widget<TextFormField>(find.byType(TextFormField).first);
    expect(emailField.controller?.text, 'petani@contoh.id');
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
  });

  testWidgets('mematikan "Ingat saya" menghapus email tersimpan', (tester) async {
    final store = _MemoryEmailStore('petani@contoh.id');

    await tester.pumpWidget(MaterialApp(home: LoginScreen(rememberedEmailStore: store)));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    expect(store.value, isNull);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
  });
}
