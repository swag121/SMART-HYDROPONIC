import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/app_notification.dart';
import 'package:mobile_app/routes/app_routes.dart';
import 'package:mobile_app/screens/notifications/notification_detail_screen.dart';
import 'package:mobile_app/screens/notifications/notifications_screen.dart';
import 'package:mobile_app/services/api_client.dart';
import 'package:mobile_app/services/notification_service.dart';

class _FakeNotificationService extends NotificationService {
  _FakeNotificationService({this.items = const [], this.error, this.detail});

  final List<AppNotification> items;
  final Object? error;
  final AppNotification? detail;
  int markReadCalls = 0;

  @override
  Future<List<AppNotification>> list() async {
    if (error != null) throw error!;
    return items;
  }

  @override
  Future<AppNotification> show(int id) async {
    if (error != null) throw error!;
    return detail ?? items.firstWhere((row) => row.id == id);
  }

  @override
  Future<AppNotification> markRead(int id) async {
    markReadCalls++;
    final base = detail ?? items.firstWhere((row) => row.id == id);
    return AppNotification(
      id: base.id,
      title: base.title,
      message: base.message,
      type: base.type,
      isRead: true,
      createdAt: base.createdAt,
    );
  }
}

AppNotification _notification({
  int id = 1,
  String title = 'Pompa mati',
  String message = 'Aliran air berhenti terdeteksi.',
  String type = 'error',
  bool isRead = false,
}) {
  return AppNotification(
    id: id,
    title: title,
    message: message,
    type: type,
    isRead: isRead,
    createdAt: DateTime.now().subtract(const Duration(hours: 2)),
  );
}

void main() {
  group('daftar notifikasi', () {
    testWidgets('kosong menampilkan empty state', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: NotificationsScreen(notificationService: _FakeNotificationService()),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Belum ada notifikasi'), findsOneWidget);
    });

    testWidgets('galat server menampilkan pesan dan tombol coba lagi', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: NotificationsScreen(
          notificationService: _FakeNotificationService(error: ApiException('Tidak dapat terhubung ke server')),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Tidak dapat terhubung ke server'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
    });

    testWidgets('menampilkan judul, kategori, dan waktu relatif', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: NotificationsScreen(
          notificationService: _FakeNotificationService(items: [_notification()]),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Pompa mati'), findsOneWidget);
      expect(find.text('Peringatan'), findsOneWidget);
      expect(find.text('2 jam lalu'), findsOneWidget);
    });

    testWidgets('memilih notifikasi membuka detail dan kembali ke daftar', (tester) async {
      final fake = _FakeNotificationService(items: [_notification()]);

      await tester.pumpWidget(MaterialApp(
        home: NotificationsScreen(notificationService: fake),
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.notificationDetail) {
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => NotificationDetailScreen(notificationService: fake),
            );
          }
          return null;
        },
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pompa mati'));
      await tester.pumpAndSettle();

      expect(find.text('Detail Notifikasi'), findsOneWidget);
      expect(fake.markReadCalls, 1);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Belum ada notifikasi'), findsNothing);
      expect(find.text('Pompa mati'), findsOneWidget);
    });
  });

  group('detail notifikasi', () {
    testWidgets('memuat data, menandai dibaca, dan menampilkan status', (tester) async {
      final fake = _FakeNotificationService(detail: _notification());

      await tester.pumpWidget(MaterialApp(
        home: NotificationDetailScreen(notificationService: fake, notificationId: 1),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Pompa mati'), findsWidgets);
      expect(find.text('Sudah dibaca'), findsOneWidget);
      expect(find.text('Peringatan'), findsWidgets);
      expect(fake.markReadCalls, 1);
    });

    testWidgets('notifikasi error menampilkan kartu peringatan yang jujur', (tester) async {
      final fake = _FakeNotificationService(detail: _notification(type: 'error'));

      await tester.pumpWidget(MaterialApp(
        home: NotificationDetailScreen(notificationService: fake, notificationId: 1),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Peringatan perangkat'), findsOneWidget);
      expect(find.textContaining('pompa tidak dapat dinyalakan dari sini'), findsOneWidget);
    });

    testWidgets('notifikasi info tidak menampilkan kartu peringatan', (tester) async {
      final fake = _FakeNotificationService(
        detail: _notification(type: 'info', title: 'Pembaruan selesai', isRead: true),
      );

      await tester.pumpWidget(MaterialApp(
        home: NotificationDetailScreen(notificationService: fake, notificationId: 1),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Peringatan perangkat'), findsNothing);
      expect(find.text('Sudah dibaca'), findsOneWidget);
    });

    testWidgets('galat memuat detail menampilkan tombol coba lagi', (tester) async {
      final fake = _FakeNotificationService(error: ApiException('Tidak dapat terhubung ke server'));

      await tester.pumpWidget(MaterialApp(
        home: NotificationDetailScreen(notificationService: fake, notificationId: 1),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Tidak dapat memuat detail notifikasi'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
    });
  });

  group('responsivitas', () {
    final screens = <String, Widget Function(NotificationService)>{
      'NotificationsScreen': (service) => NotificationsScreen(notificationService: service),
      'NotificationDetailScreen': (service) =>
          NotificationDetailScreen(notificationService: service, notificationId: 1),
    };

    final sizes = <String, Size>{
      '320x568': const Size(320, 568),
      '360x800': const Size(360, 800),
      '375x812': const Size(375, 812),
      '390x844': const Size(390, 844),
      '412x915': const Size(412, 915),
      '480x960': const Size(480, 960),
      '600x960': const Size(600, 960),
    };

    for (final screen in screens.entries) {
      for (final size in sizes.entries) {
        testWidgets('${screen.key} tanpa overflow di ${size.key}', (tester) async {
          tester.view.physicalSize = size.value;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);

          final service = _FakeNotificationService(
            items: [_notification()],
            detail: _notification(),
          );

          await tester.pumpWidget(MaterialApp(home: screen.value(service)));
          await tester.pump(const Duration(milliseconds: 300));

          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
