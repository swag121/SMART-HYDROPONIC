import 'package:flutter/widgets.dart';

import '../screens/auth/forgot_password_screen.dart';
import '../screens/ai/analisis_ai_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/splash/session_gate.dart';
import '../screens/auth/otp_verification_screen.dart';
import '../screens/auth/password_success_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import 'dashboard_preview_states.dart';
import '../screens/garden/detail_tanaman_screen.dart';
import '../screens/garden/kebun_saya_screen.dart';
import '../screens/garden/tambah_tanaman_screen.dart';
import '../dev/device_preview_states.dart';
import '../screens/devices/detail_perangkat_screen.dart';
import '../screens/devices/manajemen_perangkat_screen.dart';
import '../screens/sensors/riwayat_aktivitas_screen.dart';
import '../screens/notifications/notification_detail_screen.dart';
import '../screens/devices/ganti_nama_perangkat_screen.dart';
import '../screens/devices/ganti_wifi_screen.dart';
import '../screens/devices/hapus_perangkat_screen.dart';
import '../screens/devices/device_update_state_screen.dart';
import '../screens/auth/register_success_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/devices/update_firmware_screen.dart';
import '../models/device.dart';
import '../screens/sensors/sensor_detail_screen.dart';
import '../widgets/pump_off_dialog.dart';
import '../screens/sensors/sensor_settings_screen.dart';
import '../screens/settings/edit_profil_screen.dart';
import '../screens/settings/notification_preference_screen.dart';
import '../screens/settings/panduan_bantuan_screen.dart';
import '../screens/settings/ubah_password_screen.dart';
import '../screens/notifications/notifikasi_screen.dart';
import '../screens/tabs/jadwal_tab_screen.dart';
import '../screens/tabs/kontrol_tab_screen.dart';
import '../screens/tabs/statistik_tab_screen.dart';
import '../screens/tabs/tambah_jadwal_screen.dart';

/// Status tiap desain dipisah dua sumbu:
/// [ui]     = kesesuaian PNG, responsivitas, kelengkapan elemen tampilan.
/// [fungsi] = navigasi + backend + hardware.
/// Status UI tidak boleh diturunkan hanya karena ESP32 belum ada.
enum PreviewStatus { selesai, sebagian, belum }

/// Satu berkas desain resmi beserta padanan layarnya.
///
/// [builder] hanya diisi kalau layarnya ada dan bisa dibuka tanpa data
/// perangkat. Kalau null, galeri hanya menampilkan status.
class PreviewEntry {
  const PreviewEntry({
    required this.png,
    required this.title,
    required this.ui,
    required this.fungsi,
    this.builder,
    this.writeAction = false,
    this.note = '',
  });

  final String png;
  final String title;
  final PreviewStatus ui;
  final PreviewStatus fungsi;
  final Widget Function()? builder;

  /// Layar memuat aksi yang menulis ke server (kontrol, jadwal, akun).
  final bool writeAction;
  final String note;
}

class PreviewGroup {
  const PreviewGroup(this.name, this.entries);

  final String name;
  final List<PreviewEntry> entries;
}

/// Perangkat netral untuk pratinjau: id 0 tampil "D. SH-—" agar tidak ada
/// nomor perangkat karangan.
const _previewDevice = Device(id: 0, name: 'Perangkat', status: 'offline');

/// `detail perangkat.png`: perangkat kebun yang online sekarang.
final _previewDeviceOnline = Device(
  id: 0,
  name: 'SmartHydro Kebun',
  type: 'kebun',
  status: 'online',
  lastSeen: DateTime.now(),
);

/// `detail perangkat bibit.png`: perangkat bibit yang sedang offline.
final _previewDeviceOffline = Device(
  id: 2948,
  name: 'SmartHydro Bibit',
  type: 'bibit',
  status: 'offline',
  lastSeen: DateTime.now().subtract(const Duration(hours: 5)),
);

/// Seluruh 55 desain resmi, dikelompokkan per fitur.
final List<PreviewGroup> previewCatalog = [
  PreviewGroup('Autentikasi', [
    PreviewEntry(png: 'Buat Pw baru.png', title: "Buat Password Baru", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const ResetPasswordScreen(), writeAction: true, note: 'audit PNG ulang'),
    PreviewEntry(png: 'login 1.png', title: "Login (varian 1)", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const LoginScreen(), writeAction: false, note: 'audit PNG ulang'),
    PreviewEntry(png: 'login.png', title: "Login", ui: PreviewStatus.belum, fungsi: PreviewStatus.belum, builder: null, writeAction: false, note: 'Frame kosong: PNG 412x917 hanya 1 warna #0C5A2E, tidak ada UI untuk dicocokkan.'),
    PreviewEntry(png: 'login-1.png', title: "Splash", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const SplashBrandView(), writeAction: false, note: 'Splash resmi: latar #0C5A2E, logo 254x197 di y319, wordmark SmartHydro y541. Rute /splash memeriksa token; pemeriksaan sesi butuh server.'),
    PreviewEntry(png: 'login-2.png', title: "Login (varian 3)", ui: PreviewStatus.belum, fungsi: PreviewStatus.belum, builder: null, writeAction: false, note: 'Frame kosong: PNG 412x917 hanya 1 warna #F1EFE8, tidak ada UI untuk dicocokkan.'),
    PreviewEntry(png: 'Lupa Password.png', title: "Lupa Password", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const ForgotPasswordScreen(), writeAction: true, note: ''),
    PreviewEntry(png: 'OTP Lup Pw.png', title: "OTP Lupa Password", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const OtpVerificationScreen(), writeAction: true, note: 'PNG identik dengan OTP.png (beda hanya di nama frame), jadi layar OTP yang sama dipakai untuk keduanya. Pengiriman/verifikasi OTP: endpoint belum ada.'),
    PreviewEntry(png: 'OTP.png', title: "Verifikasi OTP", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const OtpVerificationScreen(), writeAction: true, note: ''),
    PreviewEntry(png: 'Pw berhasil diganti.png', title: "Password Berhasil Diganti", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const PasswordSuccessScreen(), writeAction: false, note: ''),
    PreviewEntry(png: 'register.png', title: "Registrasi", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const RegisterScreen(), writeAction: true, note: ''),
  ]),
  PreviewGroup('Beranda', [
    PreviewEntry(png: 'Beranda · Kebun Mary.png', title: "Beranda Kebun Mary", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: syncFailedDashboardPreview, writeAction: false, note: ''),
    PreviewEntry(png: 'Beranda · Kebun Mary-1.png', title: "Beranda Kebun Mary 1", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: offlineDashboardPreview, writeAction: false, note: ''),
    PreviewEntry(png: 'Beranda · Kebun Mary-2.png', title: "Beranda Kebun Mary 2", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: noInternetDashboardPreview, writeAction: false, note: ''),
    PreviewEntry(png: 'beranda 2.png', title: "Beranda (varian 2)", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: loadingDashboardPreview, writeAction: false, note: ''),
    PreviewEntry(png: 'beranda.png', title: "Beranda", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const DashboardScreen(), writeAction: false, note: ''),
    PreviewEntry(png: 'kebun marry.png', title: "Beranda Kebun (terisi)", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: onlineDashboardPreview, writeAction: false, note: 'nilai mengikuti sensor nyata (TDS ppm, level air belum ada sensor)'),
  ]),
  PreviewGroup('Kontrol', [
    PreviewEntry(png: 'kontrol perangkat.png', title: "Kontrol Perangkat", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const KontrolTabScreen(), writeAction: true, note: '3 aktuator belum punya perintah'),
  ]),
  PreviewGroup('Jadwal', [
    PreviewEntry(png: 'jadwal perangkat.png', title: "Jadwal Perangkat", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const JadwalTabScreen(), writeAction: true, note: 'FAB 19 px lebih tinggi (PNG tanpa nav 84)'),
    PreviewEntry(png: 'tambah jadwal.png', title: "Tambah Jadwal", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => TambahJadwalScreen(devices: const []), writeAction: true, note: ''),
  ]),
  PreviewGroup('Statistik', [
    PreviewEntry(png: 'Analisis AI · Kebun Mary.png', title: "Analisis AI", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const AnalisisAiScreen(), writeAction: false, note: 'UI + kontrak GET /ai-analysis; model AI belum tersedia, tanpa hasil karangan'),
    PreviewEntry(png: 'laporan panen.png', title: "Laporan Panen", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const StatistikTabScreen(), writeAction: false, note: 'Angka nyata dari GET /harvests; Ekspor PDF nyata'),
    PreviewEntry(png: 'riwayat aktifitas.png', title: "Riwayat Aktivitas", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const RiwayatAktivitasScreen(), writeAction: false, note: 'Data nyata dari GET /device-status-logs; filter memakai initiated_by'),
  ]),
  PreviewGroup('Perangkat', [
    PreviewEntry(png: 'detail perangkat bibit.png', title: "Detail Perangkat Bibit", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => DetailPerangkatScreen(device: _previewDeviceOffline), writeAction: false, note: 'varian offline: catatan \"Perangkat harus online\"; SSID/RSSI/baterai/firmware belum dilaporkan'),
    PreviewEntry(png: 'detail perangkat.png', title: "Detail Perangkat", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => DetailPerangkatScreen(device: _previewDeviceOnline), writeAction: false, note: 'SSID/RSSI/baterai/firmware belum dilaporkan'),
    PreviewEntry(png: 'ganti nama perangkat.png', title: "Ganti Nama Perangkat", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const GantiNamaPerangkatScreen(device: _previewDevice), writeAction: true, note: 'Layar penuh sesuai PNG; PUT /devices/{id} nyata'),
    PreviewEntry(png: 'hapus perangkat.png', title: "Hapus Perangkat", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const HapusPerangkatScreen(device: _previewDevice), writeAction: true, note: 'Layar penuh sesuai PNG; DELETE /devices/{id} nyata'),
    PreviewEntry(png: 'menejemen perangkat.png', title: "Manajemen Perangkat", ui: PreviewStatus.sebagian, fungsi: PreviewStatus.selesai, builder: () => ManajemenPerangkatScreen(deviceService: PreviewDevices()), writeAction: true, note: 'baris nama kebun tidak ada (tabel gardens)'),
    PreviewEntry(png: 'menejemen perangkat-1.png', title: "Manajemen Perangkat (varian)", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => ManajemenPerangkatScreen(deviceService: PreviewDevices(onlyFirst: true), initialNotice: 'Perangkat berhasil dihapus'), writeAction: true, note: 'state setelah hapus: subjudul "Perangkat berhasil dihapus"; nama kebun belum ada (tabel gardens)'),
    PreviewEntry(png: 'Pengaturan awal · Hubungkan perangkat.png', title: "Onboarding: Hubungkan Perangkat", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const OnboardingScreen(), writeAction: false, note: 'sapaan dari akun nyata; tombol ke langkah 2 jalan'),
    PreviewEntry(png: 'Pengaturan awal · Kebun siap.png', title: "Onboarding: Kebun Siap", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const OnboardingScreen(initialStep: OnboardingStep.siap), writeAction: false, note: 'tanpa SSID nyata: langkah menunggu perangkat, CTA nonaktif'),
    PreviewEntry(png: 'Pengaturan awal · Sambungkan Wi-Fi.png', title: "Onboarding: Sambungkan Wi-Fi", ui: PreviewStatus.sebagian, fungsi: PreviewStatus.sebagian, builder: () => const OnboardingScreen(initialStep: OnboardingStep.wifi), writeAction: false, note: 'daftar jaringan + provisioning belum ada'),
    PreviewEntry(png: 'pengaturan sensor.png', title: "Pengaturan Sensor", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const SensorSettingsScreen(), writeAction: true, note: 'PUT /devices/{id}/sensor-settings (nyata); galeri memblokir tulis'),
  ]),
  PreviewGroup('Sensor', [
    PreviewEntry(png: 'detail sensor.png', title: "Detail Sensor", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const SensorDetailScreen(), writeAction: false, note: 'Nilai & grafik dari GET /sensor-readings; ambang dari sensor-settings'),
  ]),
  PreviewGroup('Kebun', [
    PreviewEntry(png: 'kebun saya 1.png', title: "Kebun Saya (isi)", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const KebunSayaScreen(), writeAction: false, note: 'GET /plants?status=aktif nyata; daftar bisa digulir'),
    PreviewEntry(png: 'kebun saya 2.png', title: "Kebun Saya (kosong)", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const KebunSayaScreen(), writeAction: false, note: ''),
  ]),
  PreviewGroup('Tanaman', [
    PreviewEntry(png: 'smarthydro_detail_tanaman 1.png', title: "Detail Tanaman", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const DetailTanamanScreen(), writeAction: true, note: 'Sensor per device_id, panen, dan riwayat perawatan nyata'),
    PreviewEntry(png: 'smarthydro_tambah_tanaman 1.png', title: "Tambah Tanaman", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const TambahTanamanScreen(), writeAction: true, note: 'POST /plants nyata; pilih rak + perangkat milik pengguna'),
  ]),
  PreviewGroup('Notifikasi', [
    PreviewEntry(png: 'detail peringatan.png', title: "Detail Peringatan", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const NotificationDetailScreen(), writeAction: false, note: 'dibuka dari daftar Notifikasi; data nyata (uji emulator 13 Des)'),
    PreviewEntry(png: 'notifikasi peringatan.png', title: "Notifikasi Peringatan", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const NotifikasiScreen(), writeAction: true, note: 'belum diukur'),
    PreviewEntry(png: 'notifikasi.png', title: "Notifikasi", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const NotifikasiScreen(), writeAction: true, note: 'belum diukur'),
    PreviewEntry(png: 'perangkat notifikasi.png', title: "Perangkat Notifikasi", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const NotificationPreferenceScreen(), writeAction: true, note: 'GET/PUT /notification-preferences; tersimpan di emulator'),
    PreviewEntry(png: 'peringatan mati pompa iar.png', title: "Peringatan Pompa Mati", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const PumpOffDialogPreview(), writeAction: false, note: 'dialog + Batal/konfirmasi diuji emulator; relay belum diverifikasi'),
  ]),
  PreviewGroup('Profil', [
    PreviewEntry(png: 'edit foto profile.png', title: "Edit Profil", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const EditProfilScreen(), writeAction: true, note: 'Nama tersimpan (PUT /profile); unggah foto & nomor HP belum ada di backend'),
    PreviewEntry(png: 'ubah pw keamanan akun.png', title: "Ubah Password Keamanan Akun", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const UbahPasswordScreen(), writeAction: true, note: 'PUT /profile/password (nyata)'),
  ]),
  PreviewGroup('Wi-Fi', [
    PreviewEntry(png: 'berhasil di ganti.png', title: "Berhasil Diganti", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const RegisterSuccessScreen(), writeAction: false, note: 'Layar sukses registrasi (judul PNG: Akun berhasil di buat); rute /register-success'),
    PreviewEntry(png: 'Ganti Wi-Fi · Berhasil.png', title: "Ganti Wi-Fi: Berhasil", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const DeviceUpdateStateScreen(device: _previewDevice, kind: DeviceUpdateKind.wifi, phase: DeviceUpdatePhase.success), writeAction: false, note: 'UI state; provisioning belum ada jadi SSID/versi "--" (fixture, bukan koneksi nyata)'),
    PreviewEntry(png: 'Ganti Wi-Fi · Gagal.png', title: "Ganti Wi-Fi: Gagal", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const DeviceUpdateStateScreen(device: _previewDevice, kind: DeviceUpdateKind.wifi, phase: DeviceUpdatePhase.failed), writeAction: false, note: 'UI state; provisioning belum ada, tip & catatan jujur'),
    PreviewEntry(png: 'Ganti Wi-Fi · Menghubungkan.png', title: "Ganti Wi-Fi: Menghubungkan", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const DeviceUpdateStateScreen(device: _previewDevice, kind: DeviceUpdateKind.wifi, phase: DeviceUpdatePhase.working), writeAction: false, note: 'UI state; hanya dibuka setelah provisioning nyata berjalan'),
    PreviewEntry(png: 'ganti wifi.png', title: "Ganti Wi-Fi", ui: PreviewStatus.sebagian, fungsi: PreviewStatus.sebagian, builder: () => const GantiWifiScreen(device: _previewDevice), writeAction: false, note: 'Elemen PNG lengkap (kartu perangkat, jaringan saat ini, sandi, Batal); daftar jaringan kosong + tombol abu karena provisioning belum ada'),
  ]),
  PreviewGroup('Firmware', [
    PreviewEntry(png: 'update fimware.png', title: "Update Firmware", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const UpdateFirmwareScreen(device: _previewDevice), writeAction: false, note: 'Struktur PNG lengkap (versi, apa yang baru, syarat, catatan krem); nilai versi/baterai "--" dan tombol abu sampai endpoint OTA ada'),
    PreviewEntry(png: 'Update Firmware · Berhasil.png', title: "Firmware: Berhasil", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const DeviceUpdateStateScreen(device: _previewDevice, kind: DeviceUpdateKind.firmware, phase: DeviceUpdatePhase.success), writeAction: false, note: 'UI state; versi "--" sampai perangkat melaporkan'),
    PreviewEntry(png: 'Update Firmware · Gagal.png', title: "Firmware: Gagal", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const DeviceUpdateStateScreen(device: _previewDevice, kind: DeviceUpdateKind.firmware, phase: DeviceUpdatePhase.failed), writeAction: false, note: 'UI state; versi "--" sampai perangkat melaporkan'),
    PreviewEntry(png: 'Update Firmware · Memperbarui.png', title: "Firmware: Memperbarui", ui: PreviewStatus.selesai, fungsi: PreviewStatus.sebagian, builder: () => const DeviceUpdateStateScreen(device: _previewDevice, kind: DeviceUpdateKind.firmware, phase: DeviceUpdatePhase.working), writeAction: false, note: 'UI state; hanya dibuka setelah OTA nyata berjalan'),
  ]),
  PreviewGroup('Bantuan', [
    PreviewEntry(png: 'panduan & bantuan.png', title: "Panduan dan Bantuan", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: () => const PanduanBantuanScreen(), writeAction: false, note: 'Konten statis dari PNG; kontak WhatsApp/Email belum dikonfigurasi'),
  ]),
  PreviewGroup('Navigasi', [
    PreviewEntry(png: 'Bottom navigation.png', title: "Navigasi 5 tab", ui: PreviewStatus.selesai, fungsi: PreviewStatus.selesai, builder: null, writeAction: false, note: ''),
  ]),];

int previewCountUi(PreviewStatus status) => previewCatalog
    .expand((g) => g.entries)
    .where((e) => e.ui == status)
    .length;

int previewCountFungsi(PreviewStatus status) => previewCatalog
    .expand((g) => g.entries)
    .where((e) => e.fungsi == status)
    .length;

int get previewTotal => previewCatalog.fold(0, (n, g) => n + g.entries.length);
