import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/screens/onboarding/onboarding_screen.dart';

void main() {
  testWidgets('langkah 1 memakai nama akun dan bisa lanjut ke langkah 2',
      (tester) async {
    tester.view.physicalSize = const Size(412, 921);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Hubungkan perangkat'), findsWidgets);
    expect(find.text('1 dari 3'), findsOneWidget);

    await tester.tap(find.text('Hubungkan perangkat').last);
    await tester.pumpAndSettle();

    expect(find.text('2 dari 3'), findsOneWidget);
    expect(find.text('Daftar jaringan belum tersedia'), findsOneWidget);
    // Tidak boleh ada jaringan karangan dari desain contoh.
    expect(find.text('Rumah Mary'), findsNothing);
    expect(find.text('SmartHome'), findsNothing);
  });

  testWidgets('langkah 3 tidak mengaku berhasil tanpa koneksi nyata',
      (tester) async {
    tester.view.physicalSize = const Size(412, 921);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(
      home: OnboardingScreen(initialStep: OnboardingStep.siap),
    ));
    await tester.pumpAndSettle();

    expect(find.text('3 dari 3'), findsOneWidget);
    expect(find.text('Menunggu perangkat terhubung'), findsOneWidget);
    expect(find.text('Berhasil terhubung'), findsNothing);
    expect(find.text('Belum terhubung ke jaringan'), findsOneWidget);
  });

  testWidgets('langkah 3 menampilkan SSID hanya bila terhubung nyata',
      (tester) async {
    tester.view.physicalSize = const Size(412, 921);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(
      home: OnboardingScreen(
        initialStep: OnboardingStep.siap,
        connectedSsid: 'Rumah',
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Berhasil terhubung'), findsOneWidget);
    expect(find.text('Terhubung ke Rumah'), findsOneWidget);
  });
}
