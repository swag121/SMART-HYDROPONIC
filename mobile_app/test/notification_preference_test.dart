import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/notification_preference.dart';
import 'package:mobile_app/screens/settings/notification_preference_screen.dart';
import 'package:mobile_app/services/notification_preference_service.dart';
import 'package:mobile_app/widgets/design_kit.dart';

class _FakeService extends NotificationPreferenceService {
  _FakeService({this.initial = const NotificationPreference(), this.error});

  final NotificationPreference initial;
  final Object? error;
  NotificationPreference? saved;

  @override
  Future<NotificationPreference> get() async {
    if (error != null) throw error!;
    return initial;
  }

  @override
  Future<NotificationPreference> save(NotificationPreference pref) async {
    if (error != null) throw error!;
    saved = pref;
    return pref;
  }
}

void main() {
  testWidgets('memuat preferensi tersimpan dari server', (tester) async {
    final fake = _FakeService(
      initial: const NotificationPreference(
        sensorAlert: true,
        deviceOffline: false,
        tips: true,
        quietHours: true,
        quietStart: '21:30',
        quietEnd: '05:15',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: NotificationPreferenceScreen(service: fake)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Peringatan Sensor'), findsOneWidget);
    expect(find.text('21:30'), findsOneWidget);
    expect(find.text('05:15'), findsOneWidget);
  });

  testWidgets('sakelar mengubah nilai dan simpan mengirim semuanya',
      (tester) async {
    final fake = _FakeService();
    // Layar desain 412x921: tanpa ini kanvas diskalakan 1.25 dan sakelar
    // baris ke-4 berada di luar viewport uji.
    tester.view.physicalSize = const Size(412, 921);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: NotificationPreferenceScreen(service: fake)),
      ),
    );
    await tester.pumpAndSettle();

    // Tips bawaannya nonaktif; satu ketukan mengaktifkannya.
    await tester.tap(find.byType(DSwitch).at(3));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Simpan Pengaturan'));
    await tester.pumpAndSettle();

    expect(fake.saved, isNotNull);
    expect(fake.saved!.tips, isTrue);
    expect(fake.saved!.sensorAlert, isTrue);
  });

  testWidgets('galat server menampilkan pesan dan coba lagi', (tester) async {
    final fake = _FakeService(error: Exception('Tidak dapat terhubung ke server'));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: NotificationPreferenceScreen(service: fake)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Preferensi notifikasi tidak dapat dimuat'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}
