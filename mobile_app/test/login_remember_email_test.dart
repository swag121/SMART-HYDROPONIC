import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/screens/auth/login_screen.dart';
import 'package:mobile_app/services/token_store.dart';
import 'package:mobile_app/theme/app_theme.dart';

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

/// Warna kotak centang "Ingat saya" (kustom 29x28 sesuai PNG).
Color? _rememberBoxColor(WidgetTester tester) {
  final box = tester.widget<Container>(find.byKey(const ValueKey('login_remember_box')));
  return (box.decoration as BoxDecoration?)?.color;
}

void main() {
  // Diubah mengikuti `login 1.png`: placeholder kolom pertama tertulis
  // "Email atau nomor HP" (tinta PNG x70-224 lebar 156). Server tetap hanya
  // menerima email; teks ini hanya placeholder, validasinya tidak berubah.
  testWidgets('label kolom mengikuti PNG: Email atau nomor HP dan Password', (tester) async {
    await tester.pumpWidget(
        MaterialApp(home: LoginScreen(rememberedEmailStore: _MemoryEmailStore())));
    await tester.pumpAndSettle();

    expect(find.text('Email atau nomor HP'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('email yang diingat mengisi kolom dan mencentang "Ingat saya"', (tester) async {
    final store = _MemoryEmailStore('petani@contoh.id');

    await tester.pumpWidget(MaterialApp(home: LoginScreen(rememberedEmailStore: store)));
    await tester.pumpAndSettle();

    final emailField = tester.widget<TextFormField>(find.byType(TextFormField).first);
    expect(emailField.controller?.text, 'petani@contoh.id');
    expect(_rememberBoxColor(tester), AppColors.primary);
  });

  testWidgets('mematikan "Ingat saya" menghapus email tersimpan', (tester) async {
    final store = _MemoryEmailStore('petani@contoh.id');

    await tester.pumpWidget(MaterialApp(home: LoginScreen(rememberedEmailStore: store)));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('login_remember_box')));
    await tester.tap(find.byKey(const ValueKey('login_remember_box')));
    await tester.pumpAndSettle();

    expect(store.value, isNull);
    expect(_rememberBoxColor(tester), isNot(AppColors.primary));
  });
}
