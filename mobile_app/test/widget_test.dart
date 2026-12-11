import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/main.dart';

void main() {
  testWidgets('Login screen validation test', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartHydroponicApp());

    // Verify initial state renders Login screen
    expect(find.text('Selamat Datang di\nSmart Hydroponic'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    // Tap login button without inputting fields
    await tester.tap(find.text('Masuk'));
    await tester.pump();

    // Verify validation error messages
    expect(find.text('Email atau username tidak boleh kosong'), findsOneWidget);
    expect(find.text('Kata sandi tidak boleh kosong'), findsOneWidget);
  });
}
