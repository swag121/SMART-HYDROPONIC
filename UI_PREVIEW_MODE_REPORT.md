# UI PREVIEW MODE — LAPORAN

Proyek: `D:\SMART-HYDROPONIC` · Flutter: `D:\SMART-HYDROPONIC\mobile_app`
Commit dasar: `723ba05` · Tanggal: 13 Desember 2026
Status: selesai diuji, **belum di-commit** (menunggu persetujuan).

## 1. Cara membuka galeri

Galeri hanya ada di build debug (`assert(kDebugMode)` di konstruktornya, dan
baris pintu masuk dibungkus `if (kDebugMode)`).

1. Jalankan APK debug (`flutter run` atau `flutter build apk --debug` lalu pasang).
2. Masuk dengan akun yang sudah ada (tidak dibuat akun baru).
3. Tab **Profil**.
4. Baris terakhir: **UI Preview (debug)**.
5. Galeri terbuka: 55 desain, dikelompokkan per fitur, dengan status.

Tidak perlu ESP32, sensor, pompa, atau data sensor. Layar yang butuh perangkat
nyata menampilkan keadaan kosong atau galat dari server, bukan nilai contoh.

## 2. Berkas baru dan yang diubah

Baru:
- `mobile_app/lib/dev/ui_preview_catalog.dart` (katalog 55 desain)
- `mobile_app/lib/screens/preview/ui_preview_gallery_screen.dart` (galeri)
- `mobile_app/test/ui_preview_test.dart` (10 tes)

Diubah:
- `mobile_app/lib/screens/settings/profil_hub_screen.dart`
  (impor `kDebugMode` + galeri, satu baris pintu masuk debug, 8 baris)

Tidak ada perubahan backend. Tidak ada migrasi. Tidak ada data demo di database.

## 3. Layar yang dapat dibuka dari galeri (24)

| Kelompok | Layar | Widget |
|---|---|---|
| Autentikasi | Login (4 varian) | `LoginScreen` |
| Autentikasi | Registrasi | `RegisterScreen` |
| Autentikasi | Lupa Password | `ForgotPasswordScreen` |
| Autentikasi | OTP, OTP Lupa Password | `OtpVerificationScreen` |
| Autentikasi | Buat Password Baru | `ResetPasswordScreen` |
| Autentikasi | Password Berhasil Diganti | `PasswordSuccessScreen` |
| Beranda | Beranda, Beranda varian 2, Kebun Mary x3, kebun marry | `DashboardScreen` |
| Kontrol | Kontrol Perangkat | `KontrolTabScreen` |
| Jadwal | Jadwal Perangkat | `JadwalTabScreen` |
| Jadwal | Tambah Jadwal | `TambahJadwalScreen(devices: const [])` |
| Statistik | Statistik dan Laporan | `StatistikTabScreen` |
| Perangkat | Manajemen Perangkat, varian | `ManajemenPerangkatScreen` |
| Notifikasi | Notifikasi, Notifikasi Peringatan | `NotifikasiScreen` |

Semua memakai widget Flutter asli. Tidak ada PNG desain yang dipakai sebagai
pengganti layar.

Catatan: `detail perangkat.png` berstatus Selesai dan layarnya ada, tetapi butuh
objek perangkat nyata, jadi tidak dapat dibuka dari galeri. Statusnya
ditampilkan, ikonnya kunci, dan layarnya dibuka lewat Manajemen Perangkat.

## 4. Yang belum diimplementasikan (31)

Sebagian (4): `laporan panen.png` (kerangka Statistik, angka panen belum ada),
`menejemen perangkat-1.png` (varian), `ganti nama perangkat.png` dan
`hapus perangkat.png` (fungsinya ada, dialog belum mengikuti PNG).

Belum (27): Analisis AI, detail sensor, riwayat aktivitas, detail perangkat
bibit, pengaturan sensor, 3 layar Pengaturan awal, 5 layar Wi-Fi, 4 layar
Firmware, kebun saya 1/2, tambah tanaman, detail tanaman, perangkat notifikasi,
detail peringatan, peringatan mati pompa, edit foto profil, ubah password
keamanan akun, panduan dan bantuan.

Klik baris berstatus Belum atau Sebagian menampilkan dialog: nama desain, nama
berkas PNG, dan alasan teknisnya (mis. "tabel plants belum ada").

## 5. Keamanan

- Galeri sendiri tidak melakukan POST/PUT/DELETE. Tidak ada pemanggilan API di
  katalog maupun galeri.
- Layar yang memuat aksi tulis (Kontrol, Jadwal, Tambah Jadwal, Manajemen
  Perangkat, Registrasi, Lupa Password, OTP, Buat Password Baru, Notifikasi)
  diberi dialog peringatan sebelum dibuka: "Layar ini punya tombol yang bisa
  mengubah data atau mengirim perintah ke perangkat."
- Tidak ada perubahan sistem autentikasi produksi.
- Tidak ada akun atau data demo yang dibuat. Pengujian memakai akun yang sudah
  ada, dan tidak ada perangkat/sensor/jadwal/notifikasi di database
  (devices 0, schedules 0, notifications 0).
- Tidak ada nilai sensor palsu: layar sensor menampilkan keadaan kosong.

## 6. Pengujian

| Uji | Hasil |
|---|---|
| `flutter analyze lib` | 0 error, 0 warning (42 info deprecation lama) |
| `flutter test` | **184 lulus, 0 gagal** (10 di antaranya tes UI Preview) |
| `flutter build apk --debug` | sukses |
| Emulator 1080x2400 @420 | galeri dibuka, 3 kelompok digulir, layar Login asli terbuka |
| `adb logcat -s flutter:E` | tidak ada error Flutter |
| Responsif (tes) | 320x568, 360x800, 412x915, 600x960 tanpa overflow |

Tes UI Preview mencakup:
1. katalog memuat 55 desain unik;
2. status 24/4/27 sesuai tracker;
3. tidak ada layar yang bisa dibuka tetapi berstatus Belum;
4. setiap desain Selesai punya layar (kecuali navigasi dan detail perangkat);
5. galeri tampil dengan ringkasan status;
6. baris Belum menjelaskan statusnya;
7. semua 24 layar dapat dibangun;
8. **semua 24 layar dirender tanpa exception**;
9. responsif di 4 ukuran;
10. setiap entri menunjuk berkas PNG resmi.

## 7. Bukti screenshot emulator

Semua di `D:\SMART-HYDROPONIC\design_audit\`:
- `shot_profil_debug.png` — tab Profil dengan baris "UI Preview (debug)"
- `shot_preview_top.png` — galeri bagian atas: judul, lencana DEBUG, ringkasan
  "24 selesai, 4 sebagian, 27 belum", kelompok Autentikasi (10)
- `shot_preview_groups.png` — digulir: kelompok Beranda (6) dan Kontrol (1)
- `shot_preview_belum.png` — digulir: kelompok Wi-Fi (5) dan Firmware (4),
  semuanya berlabel "Belum"
- `shot_preview_login.png` — layar Login asli terbuka dari galeri
  (OCR: "Masuk ke SmartHydro")

## 8. Status Git

- HEAD: `723ba05` (sama dengan `origin/master`). Tidak ada commit baru.
- Perubahan terlacak: `mobile_app/lib/screens/settings/profil_hub_screen.dart`.
- Belum terlacak: `mobile_app/lib/dev/`, `mobile_app/lib/screens/preview/`,
  `mobile_app/test/ui_preview_test.dart`.
- Tidak ada reset, clean, atau force push. `SensorSetting.php` dan migrasinya
  tidak disentuh.

### Daftar berkas yang akan di-commit (menunggu persetujuan)

1. `mobile_app/lib/dev/ui_preview_catalog.dart` (baru, 12.543 B)
2. `mobile_app/lib/screens/preview/ui_preview_gallery_screen.dart` (baru, 10.095 B)
3. `mobile_app/test/ui_preview_test.dart` (baru, ~4.700 B)
4. `mobile_app/lib/screens/settings/profil_hub_screen.dart` (diubah, +8/-1)

Usulan pesan commit:
`feat(dev): UI preview gallery untuk seluruh 55 desain (debug only)`

## 9. Risiko yang tersisa

1. Galeri ada di build debug, tetapi `kDebugMode` tidak mencegah siapa pun
   membaca kode. Build release tidak memuat baris pintu masuk maupun
   `assert`, jadi galeri tidak dapat dibuka dari APK rilis.
2. Layar Kontrol/Jadwal yang dibuka dari galeri tetap memakai service asli.
   Kalau pengguna menekan sakelar atau Simpan, perintah benar-benar dikirim ke
   server. Peringatan sudah ditampilkan, tetapi galeri tidak memblokir aksi
   tersebut secara teknis.
3. `detail perangkat.png` belum dapat dipratinjau tanpa perangkat nyata.
4. 27 desain masih berstatus Belum, jadi galeri belum lengkap sesuai target
   akhir proyek.
5. Angka status di galeri berasal dari katalog statis, bukan dari tracker
   otomatis. Kalau tracker diperbarui, katalog harus ikut diperbarui.
