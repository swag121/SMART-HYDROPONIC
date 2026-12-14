import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/activity_log.dart';
import 'package:mobile_app/screens/sensors/riwayat_aktivitas_screen.dart';
import 'package:mobile_app/screens/settings/edit_profil_screen.dart';
import 'package:mobile_app/screens/settings/panduan_bantuan_screen.dart';
import 'package:mobile_app/screens/settings/ubah_password_screen.dart';
import 'package:mobile_app/services/activity_service.dart';
import 'package:mobile_app/services/profile_service.dart';

class _ProfilFake extends ProfileService {
  final String nama = 'Akbar';
  final String email = 'akbar@example.com';
  int passwordCalls = 0;
  int updateCalls = 0;
  bool gagal = false;

  @override
  Future<Map<String, dynamic>> getProfile() async =>
      {'name': nama, 'email': email};

  @override
  Future<Map<String, dynamic>> updateProfile(String name) async {
    updateCalls++;
    if (gagal) throw Exception('Gagal menyimpan');
    return {'name': name, 'email': email};
  }

  @override
  Future<Map<String, dynamic>> updatePassword(String lama, String baru,
      String konfirmasi) async {
    passwordCalls++;
    if (gagal) throw Exception('Password lama salah');
    return {'message': 'ok'};
  }
}

class _AktivitasFake extends ActivityService {
  _AktivitasFake(this.rows);
  final List<ActivityLog> rows;

  @override
  Future<List<ActivityLog>> list({int? deviceId}) async => rows;
}

void main() {
  Future<void> pump(WidgetTester tester, Widget screen,
      {Size size = const Size(412, 921)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pump(const Duration(milliseconds: 200));
  }

  group('Ubah Password', () {
    testWidgets('tombol nonaktif sampai isian valid', (tester) async {
      final svc = _ProfilFake();
      await pump(tester, UbahPasswordScreen(profileService: svc));

      expect(find.text('Buat password baru untuk akunmu'), findsOneWidget);
      expect(find.text('Jaga Keamanan Akun'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'lamapassword');
      await tester.enterText(find.byType(TextField).at(1), 'pendek');
      await tester.enterText(find.byType(TextField).at(2), 'pendek');
      await tester.pump();
      await tester.tap(find.text('Simpan Password'));
      await tester.pump();
      expect(svc.passwordCalls, 0, reason: 'password < 8 karakter');

      await tester.enterText(find.byType(TextField).at(1), 'passwordbaru1');
      await tester.enterText(find.byType(TextField).at(2), 'passwordbaru1');
      await tester.pump();
      await tester.tap(find.text('Simpan Password'));
      await tester.pump();
      expect(svc.passwordCalls, 1);
    });

    testWidgets('konfirmasi berbeda tidak dikirim', (tester) async {
      final svc = _ProfilFake();
      await pump(tester, UbahPasswordScreen(profileService: svc));

      await tester.enterText(find.byType(TextField).at(0), 'lamapassword');
      await tester.enterText(find.byType(TextField).at(1), 'passwordbaru1');
      await tester.enterText(find.byType(TextField).at(2), 'passwordbaru2');
      await tester.pump();
      await tester.tap(find.text('Simpan Password'));
      await tester.pump();

      expect(svc.passwordCalls, 0);
    });
  });

  group('Edit Profil', () {
    testWidgets('menampilkan nama & email dari /profile', (tester) async {
      await pump(tester, EditProfilScreen(profileService: _ProfilFake()));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Informasi Pribadi'), findsOneWidget);
      expect(find.text('akbar@example.com'), findsOneWidget);
      expect(find.text('A'), findsOneWidget, reason: 'inisial avatar');
    });

    testWidgets('Simpan Perubahan mengirim nama ke server', (tester) async {
      final svc = _ProfilFake();
      await pump(tester, EditProfilScreen(profileService: svc));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.enterText(find.byType(TextField).first, 'Akbar Baru');
      await tester.pump();
      await tester.tap(find.text('Simpan Perubahan'));
      await tester.pump();

      expect(svc.updateCalls, 1);
    });

    testWidgets('Ganti Foto menyatakan endpoint belum ada', (tester) async {
      await pump(tester, EditProfilScreen(profileService: _ProfilFake()));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.text('Ganti Foto'));
      await tester.pump();

      expect(find.textContaining('belum ada endpoint/kolom foto'),
          findsOneWidget);
    });
  });

  group('Panduan dan Bantuan', () {
    testWidgets('FAQ bisa dibuka dan ditutup', (tester) async {
      await pump(tester, const PanduanBantuanScreen(),
          size: const Size(390, 844));

      expect(find.text('Panduan & Bantuan'), findsOneWidget);
      expect(find.text('ARTIKEL PILIHAN'), findsOneWidget);
      expect(find.textContaining('Buka Manajemen Perangkat'), findsOneWidget);

      await tester.tap(find.text('Kenapa sensor tidak akurat?'));
      await tester.pump();
      expect(find.textContaining('Sensor perlu dikalibrasi'), findsOneWidget);
    });

    testWidgets('tombol kontak tidak mengklaim nomor tersedia', (tester) async {
      await pump(tester, const PanduanBantuanScreen(),
          size: const Size(390, 844));

      await tester.tap(find.text('WhatsApp'));
      await tester.pump();
      expect(find.textContaining('belum dikonfigurasi'), findsOneWidget);
    });
  });

  group('Riwayat Aktivitas', () {
    testWidgets('keadaan kosong jujur', (tester) async {
      await pump(
          tester, RiwayatAktivitasScreen(activityService: _AktivitasFake([])));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Belum ada aktivitas'), findsOneWidget);
      expect(find.text('0 aktivitas'), findsOneWidget);
    });

    testWidgets('menampilkan log nyata dan menyaring Manual', (tester) async {
      final now = DateTime.now();
      final rows = [
        ActivityLog(
          id: 1,
          deviceId: 1,
          status: 'online',
          message: 'Perangkat terhubung',
          initiatedBy: 'schedule',
          loggedAt: now,
        ),
        ActivityLog(
          id: 2,
          deviceId: 1,
          status: 'pompa_on',
          message: 'Pompa dinyalakan',
          initiatedBy: 'user',
          loggedAt: now,
        ),
      ];
      await pump(
          tester, RiwayatAktivitasScreen(activityService: _AktivitasFake(rows)));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('2 aktivitas'), findsOneWidget);
      expect(find.text('Perangkat terhubung'), findsOneWidget);
      expect(find.text('Pelaku: Admin Kebun'), findsOneWidget);

      await tester.tap(find.text('Manual').first);
      await tester.pump();

      expect(find.text('1 aktivitas'), findsOneWidget);
      expect(find.text('Perangkat terhubung'), findsNothing);
      expect(find.text('Pompa dinyalakan'), findsOneWidget);
    });

    testWidgets('perintah antrean tidak tampil seolah sudah berhasil',
        (tester) async {
      final rows = [
        ActivityLog(
          id: 3,
          deviceId: 1,
          status: 'pending',
          command: 'pompa_off',
          initiatedBy: 'user',
          loggedAt: DateTime.now(),
        ),
      ];
      await pump(
          tester, RiwayatAktivitasScreen(activityService: _AktivitasFake(rows)));
      await tester.pump(const Duration(milliseconds: 100));

      // Enum mentah server tidak boleh bocor ke UI, dan "pending" bukan sukses.
      expect(find.text('Menunggu perangkat'), findsOneWidget);
      expect(find.text('pending'), findsNothing);
      expect(find.text('Dikonfirmasi perangkat'), findsNothing);

      expect(const ActivityLog(id: 4, deviceId: 1, status: 'expired').statusLabel,
          'Kedaluwarsa');
      expect(const ActivityLog(id: 5, deviceId: 1, status: 'online').statusLabel,
          'online');
    });
  });
}
