import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Desain resmi Fase 0: 55 PNG harus benar-benar terbundel dan bisa dibaca,
/// supaya registrasi aset di pubspec tidak diam-diam putus.
const designs = <String>[
  'Analisis AI · Kebun Mary.png',
  'Beranda · Kebun Mary-1.png',
  'Beranda · Kebun Mary-2.png',
  'Beranda · Kebun Mary.png',
  'Bottom navigation.png',
  'Buat Pw baru.png',
  'Ganti Wi-Fi · Berhasil.png',
  'Ganti Wi-Fi · Gagal.png',
  'Ganti Wi-Fi · Menghubungkan.png',
  'Lupa Password.png',
  'OTP Lup Pw.png',
  'OTP.png',
  'Pengaturan awal · Hubungkan perangkat.png',
  'Pengaturan awal · Kebun siap.png',
  'Pengaturan awal · Sambungkan Wi-Fi.png',
  'Pw berhasil diganti.png',
  'Update Firmware · Berhasil.png',
  'Update Firmware · Gagal.png',
  'Update Firmware · Memperbarui.png',
  'beranda 2.png',
  'beranda.png',
  'berhasil di ganti.png',
  'detail perangkat bibit.png',
  'detail perangkat.png',
  'detail peringatan.png',
  'detail sensor.png',
  'edit foto profile.png',
  'ganti nama perangkat.png',
  'ganti wifi.png',
  'hapus perangkat.png',
  'jadwal perangkat.png',
  'kebun marry.png',
  'kebun saya 1.png',
  'kebun saya 2.png',
  'kontrol perangkat.png',
  'laporan panen.png',
  'login 1.png',
  'login-1.png',
  'login-2.png',
  'login.png',
  'menejemen perangkat-1.png',
  'menejemen perangkat.png',
  'notifikasi peringatan.png',
  'notifikasi.png',
  'panduan & bantuan.png',
  'pengaturan sensor.png',
  'perangkat notifikasi.png',
  'peringatan mati pompa iar.png',
  'register.png',
  'riwayat aktifitas.png',
  'smarthydro_detail_tanaman 1.png',
  'smarthydro_tambah_tanaman 1.png',
  'tambah jadwal.png',
  'ubah pw keamanan akun.png',
  'update fimware.png',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('55 PNG desain terdaftar dan bisa didecode Flutter', () async {
    expect(designs.length, 55);

    for (final name in designs) {
      final data = await rootBundle.load('assets/images/$name');
      expect(data.lengthInBytes, greaterThan(1000), reason: name);

      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      expect(frame.image.width, greaterThan(0), reason: name);
      frame.image.dispose();
    }
  });
}
