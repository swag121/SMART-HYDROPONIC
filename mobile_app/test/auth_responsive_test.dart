import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_app/screens/auth/forgot_password_screen.dart';
import 'package:mobile_app/screens/auth/login_screen.dart';
import 'package:mobile_app/screens/auth/register_screen.dart';
import 'package:mobile_app/screens/auth/reset_password_screen.dart';
import 'package:mobile_app/widgets/design_canvas.dart';

/// Fase 1.6: halaman autentikasi harus muat di berbagai viewport Android,
/// saat teks sistem diperbesar, dan saat keyboard terbuka.
void main() {
  final screens = <String, Widget>{
    'Login': const LoginScreen(),
    'Register': const RegisterScreen(),
    'LupaPassword': const ForgotPasswordScreen(),
    'BuatPassword': const ResetPasswordScreen(),
  };

  const sizes = <String, Size>{
    '320x640': Size(320, 640),
    '360x800': Size(360, 800),
    '393x873': Size(393, 873),
    '412x915': Size(412, 915),
    '480x960': Size(480, 960),
  };

  Widget wrap(Widget child, {double textScale = 1.0, double keyboard = 0}) {
    return MediaQuery(
      data: MediaQueryData(
        size: const Size(412, 915),
        textScaler: TextScaler.linear(textScale),
        viewInsets: EdgeInsets.only(bottom: keyboard),
      ),
      child: MaterialApp(home: child),
    );
  }

  for (final screen in screens.entries) {
    for (final size in sizes.entries) {
      testWidgets('${screen.key} muat tanpa overflow di ${size.key}', (tester) async {
        tester.view.physicalSize = size.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(MaterialApp(home: screen.value));
        await tester.pump(const Duration(milliseconds: 200));

        expect(tester.takeException(), isNull);
        // Kanvas tetap selebar layar (tidak melebihi viewport).
        // Login/Lupa/BuatPassword memakai kanvas absolut; Registrasi sudah
        // memakai reflow (Column) sehingga lebarnya dibatasi ConstrainedBox.
        final canvasFinder = find.byType(DesignCanvas);
        final lebar = canvasFinder.evaluate().isEmpty
            ? tester.getSize(find.byType(Form).first).width
            : tester.getSize(canvasFinder.first).width;
        expect(lebar, lessThanOrEqualTo(size.value.width + 0.5));
      });
    }
  }

  for (final screen in screens.entries) {
    testWidgets('${screen.key} tetap muat saat teks sistem 1.3x', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(wrap(screen.value, textScale: 1.3));
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Login tetap bisa digulir saat keyboard terbuka', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(wrap(const LoginScreen(), keyboard: 300));
    await tester.pump(const Duration(milliseconds: 200));

    expect(tester.takeException(), isNull);
    final scrollable = find.byType(Scrollable).first;
    await tester.drag(scrollable, const Offset(0, -240));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Maskot login memakai aset crop desain penuh (215x246)', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.pump(const Duration(milliseconds: 200));

    final image = tester.widget<Image>(
      find.image(const AssetImage('assets/images/auth/login_mascot.png')),
    );
    expect(image.fit, BoxFit.contain);
  });

  testWidgets('Pemberitahuan Google bersih saat pindah ke Registrasi', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: const LoginScreen(),
      routes: {'/register': (_) => const RegisterScreen()},
    ));
    await tester.pump(const Duration(milliseconds: 200));

    final google = find.text('Google');
    await tester.ensureVisible(google);
    await tester.tap(google);
    await tester.pump();

    // Banner informasi tampil sebagai overlay (bukan SnackBar merah).
    expect(find.textContaining('belum tersedia'), findsOneWidget);

    final daftar = find.textContaining('Daftar', findRichText: true);
    await tester.ensureVisible(daftar);
    await tester.tap(daftar);
    await tester.pumpAndSettle();

    expect(find.textContaining('belum tersedia'), findsNothing);
    expect(find.text('Selamat Bergabung'), findsOneWidget);
  });

  testWidgets('Registrasi memakai subjudul SmartHydro, bukan copy fitness', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.text('Daftar sekarang untuk mulai memantau dan mengelola sistem hidroponik Anda.'),
      findsOneWidget,
    );
    expect(find.textContaining('target olahraga'), findsNothing);
    expect(find.textContaining('& diet'), findsNothing);
  });
}
