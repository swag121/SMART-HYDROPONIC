// Regresi presisi layar Autentikasi (Tahap 2).
//
// Yang dijaga:
// - label Registrasi tidak bertabrakan dengan kotak input (jarak >= 1 px);
// - deskripsi multi-baris (Buat Password Baru & subjudul Registrasi) tidak
//   dipotong (tidak memakai maxLines 1, tinggi render cukup untuk 2 baris);
// - enam kotak OTP berukuran & berjarak sesuai PNG (52 px, jeda 14 px);
// - DText tetap membatasi 1 baris secara bawaan, tetapi menghormati maxLines;
// - semua layar auth aman pada 5 lebar x 3 skala teks.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_app/screens/auth/login_screen.dart';
import 'package:mobile_app/screens/auth/otp_verification_screen.dart';
import 'package:mobile_app/screens/auth/register_screen.dart';
import 'package:mobile_app/screens/auth/reset_password_screen.dart';
import 'package:mobile_app/theme/app_theme.dart';
import 'package:mobile_app/widgets/auth_design.dart';
import 'package:mobile_app/widgets/design_canvas.dart';
import 'package:mobile_app/widgets/design_kit.dart';

Widget _app(Widget home, {Size size = const Size(412, 915), double skala = 1.0}) {
  return MediaQuery(
    data: MediaQueryData(size: size, textScaler: TextScaler.linear(skala)),
    child: MaterialApp(theme: AppTheme.data, home: home),
  );
}

void main() {
  testWidgets('Registrasi: label tidak bertabrakan dengan input', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const RegisterScreen()));
    await tester.pump(const Duration(milliseconds: 200));

    // (label, kotak input) sesuai PNG register.png.
    const pasangan = [
      ('Nama Lengkap', 347.0, 368.0),
      ('Email', 431.0, 452.0),
      ('Kata Sandi', 517.0, 538.0),
      ('Ulangi Kata Sandi', 595.0, 618.0),
    ];
    for (final (label, yLabel, yField) in pasangan) {
      final teks = find.text(label);
      expect(teks, findsWidgets, reason: 'label $label tidak ditemukan');
      final kotak = tester.getRect(teks.first);
      final bidang = tester.getRect(find.byType(TextFormField).at(
        pasangan.indexWhere((p) => p.$1 == label),
      ));
      // Teks label boleh melebar ke bawah, tetapi tidak boleh menembus kotak.
      expect(kotak.top, closeTo(yLabel + 3, 6), reason: 'y label $label');
      expect(kotak.bottom, lessThanOrEqualTo(bidang.top + 1),
          reason: 'label $label menembus kotak input');
      expect(bidang.top, closeTo(yField, 2), reason: 'y kotak $label');
      expect(bidang.height, closeTo(50, 1), reason: 'tinggi kotak $label');
    }

    // Footer "Masuk" di y811 seperti PNG.
    final footer = tester.getRect(find.textContaining('Sudah punya akun?').first);
    expect(footer.top, closeTo(805, 8));
  });

  testWidgets('Registrasi: subjudul dua baris tidak terpotong', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const RegisterScreen()));
    await tester.pump(const Duration(milliseconds: 200));

    final sub = tester.widget<Text>(find.textContaining('Daftar sekarang').first);
    // Reflow: tanpa maxLines (lebih longgar dari maxLines 3 sebelumnya).
    expect(sub.maxLines, anyOf(isNull, greaterThanOrEqualTo(2)));
    expect(sub.overflow, isNot(TextOverflow.ellipsis));
    expect(tester.getSize(find.textContaining('Daftar sekarang').first).height,
        greaterThan(35), reason: 'subjudul hanya satu baris');
  });

  testWidgets('Buat Password Baru: deskripsi dua baris utuh', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const ResetPasswordScreen()));
    await tester.pump(const Duration(milliseconds: 200));

    final desk = find.textContaining('Your new password');
    final w = tester.widget<Text>(desk.first);
    expect(w.maxLines, isNull, reason: 'deskripsi tidak boleh dibatasi maxLines');
    expect(w.overflow, isNot(TextOverflow.ellipsis));
    expect(tester.getSize(desk.first).height, greaterThan(30),
        reason: 'deskripsi terpotong jadi satu baris');
  });

  testWidgets('OTP: enam kotak 52 px, jeda 14 px, sesuai PNG', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const OtpVerificationScreen()));
    await tester.pump(const Duration(milliseconds: 200));

    final kotak = find.descendant(
      of: find.byType(OtpBoxes),
      matching: find.byType(Container),
    );
    expect(kotak, findsNWidgets(6));

    final pertama = tester.getRect(kotak.at(0));
    final kedua = tester.getRect(kotak.at(1));
    // getRect memuat margin: kotak 52 px + margin kanan 14 px.
    expect(pertama.width, closeTo(66, 1));
    expect(pertama.height, closeTo(56, 1));
    expect(kedua.left - pertama.left, closeTo(66, 1), reason: 'jeda antar kotak');
    expect(pertama.top, closeTo(474, 3), reason: 'y kotak OTP');

    // Countdown ada, tombol kirim ulang & verifikasi dapat ditekan.
    expect(find.text('kirim ulang (00.30)'), findsOneWidget);
    expect(find.text('Verifikasi'), findsOneWidget);
    final field = tester.widget<TextField>(
        find.descendant(of: find.byType(OtpBoxes), matching: find.byType(TextField)));
    expect(field.maxLength, 6);
  });

  testWidgets('DText: bawaan 1 baris, maxLines dihormati', (tester) async {
    await tester.pumpWidget(_app(
      const DesignCanvas(height: 200, children: [
        DText('Teks panjang sekali yang pasti melebihi lebar kotak desain',
            x: 10, y: 20, width: 120),
        DText('Teks panjang sekali yang pasti melebihi lebar kotak desain',
            x: 10, y: 60, width: 120, maxLines: 2),
      ]),
    ));
    await tester.pump();

    final semua = tester.widgetList<Text>(find.byType(Text)).toList();
    expect(semua[0].maxLines, 1);
    expect(semua[0].overflow, TextOverflow.ellipsis);
    expect(semua[1].maxLines, 2);
  });

  testWidgets('Autentikasi: 5 lebar x 3 skala teks tanpa overflow',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final gagal = <String>[];
    const ukuran = [
      Size(320, 568),
      Size(360, 800),
      Size(393, 851),
      Size(412, 915),
      Size(600, 960),
    ];
    const layar = <String, Widget>{
      'Login': LoginScreen(),
      'Registrasi': RegisterScreen(),
      'BuatPassword': ResetPasswordScreen(),
      'OTP': OtpVerificationScreen(),
    };

    for (final entry in layar.entries) {
      for (final uk in ukuran) {
        for (final skala in const [1.0, 1.3, 1.5]) {
          tester.view.physicalSize = uk;
          await tester.pumpWidget(_app(entry.value, size: uk, skala: skala));
          await tester.pump(const Duration(milliseconds: 120));
          final err = tester.takeException();
          if (err != null) {
            gagal.add('${entry.key} @${uk.width.toInt()}dp x$skala: $err');
          }
        }
      }
    }
    expect(gagal, isEmpty, reason: gagal.join('\n'));
  });
}
