# TAHAP 1 — PERBAIKAN FONDASI UI & AUDIT PRESISI 55 DESAIN

Tanggal: 16 Desember 2026, 05:40
Commit: `75a2a9a` (HEAD tetap; **belum commit/push**)
Emulator: `emulator-5554` · Android 17 (API 37) · 1080×2400 @420 dpi (411×915 dp)
Laporan audit sebelumnya: `TAHAP_1_AUDIT_55_UI.md`, `TAHAP_1_VERIFIKASI_FINAL.md`

Hasil singkat: **8 perbaikan kode** diterapkan dan diukur sebelum/sesudah.
Dua layar GAGAL (Detail Peringatan, Kebun Saya kosong) kini tidak GAGAL lagi.
Tes: **411 lulus** (sebelumnya 410 lulus + 1 gagal). Analyze: **0 error,
0 warning**, 94 info (sebelumnya 1 warning).
Tidak ada klaim "seluruh 55 UI selesai" — 26 layar masih SEBAGIAN dan 8 BUTUH DATA.

## 1. Temuan fondasi (dengan penyebab teknis)

| ID | Temuan | Penyebab teknis | Dampak | Status |
|---|---|---|---|---|
| F-01 | Tema aplikasi hanya dibangun di `main.dart` | `ThemeData(...)` inline di `main.dart`; widget test & galeri memakai `MaterialApp()` tanpa tema | Teks di tes memakai font bawaan (bukan Urbanist) → lebar teks ≠ perangkat → hasil tes overflow **palsu** | **Diperbaiki** (`AppTheme.data`) |
| F-02 | Font Urbanist tidak dimuat di widget test | Tidak ada `flutter_test_config.dart`; `FontLoader` tidak pernah dipakai | Glyph uji selebar font-size → semua pengukuran teks di tes menyesatkan | **Diperbaiki** (`test/flutter_test_config.dart`) |
| F-03 | Kanvas desain tidak menyisakan ruang area sistem | `DesignCanvas` hanya memakai `viewInsets` (keyboard), bukan `viewPadding` (gestur/nav bar) | Tombol di y>890 tertutup navigation bar dan tidak bisa digulir ke atas | **Diperbaiki** |
| F-04 | `Transform.scale` = lebarPerangkat / lebarFrame | Skala 0,777 di 320 dp; 1,056 untuk frame 390 px di perangkat 412 dp | Di 320 dp semua teks 22% lebih kecil; frame 390 px tampil 5,6% lebih besar dan semua y bergeser +16…+33 px | **Belum diubah** (perubahan visual besar → butuh persetujuan) |
| F-05 | `DText` memotong teks secara bawaan | `maxLines: 1` + `TextOverflow.ellipsis` default; posisi `top: y - size*0.22` (koreksi baseline) | Label panjang terpotong tanpa peringatan; baseline bergeser sedikit di semua layar | **Belum diubah** (default dipakai 300+ kali → berisiko) |
| F-06 | Layar bisa dirender transparan | `Material(type: transparency)` di `DesignCanvas`; layar tanpa latar sendiri jadi transparan → hitam | `detail peringatan.png` tampil hitam (alpha 1,6/255) | **Diperbaiki** |
| F-07 | Warna latar tidak konsisten dengan PNG | `panduan_bantuan_screen.dart` memakai `Colors.white` | Desain `#F3F1EA`, app `#FFFFFF` | **Diperbaiki** |
| F-08 | Tombol duplikat pada state kosong | Tombol bawah `y710` dirender tanpa syarat, CTA state kosong `y601` juga | Dua "Tambah Tanaman" sekaligus | **Diperbaiki** |
| F-09 | Elemen melewati tinggi kanvas | `update_firmware`: `top 887 + height 40 = 927` pada kanvas 921 | Teks "Kembali ke detail" 12 px di bawah desain dan terpotong | **Diperbaiki** (`881`) |
| F-10 | `flutter analyze` 1 warning | `unused_import` di `session_gate.dart` | Bising di CI | **Diperbaiki** |

Catatan penting mengenai F-01/F-02: klaim "pengaturan sensor overflow 58 px
@320 dp/1,3×" pada laporan audit sebelumnya adalah **false positive** dari
lingkungan tes. Setelah tema + font Urbanist dimuat di tes, tes yang sama lulus
tanpa perubahan kode layar tersebut. Ini contoh kenapa "widget test lulus"
tidak boleh dijadikan bukti presisi.

## 2. Perbaikan kode yang dilakukan

| # | Berkas | Perubahan |
|---|---|---|
| 1 | `test/flutter_test_config.dart` (baru) | Memuat Urbanist 400/500/600/700 untuk semua widget test |
| 2 | `lib/theme/app_theme.dart` | Tambah `AppTheme.data` — satu-satunya sumber `ThemeData` |
| 3 | `lib/main.dart` | `theme: AppTheme.data` (tidak lagi membangun ThemeData inline) |
| 4 | `lib/widgets/design_canvas.dart` | Padding bawah = `viewInsets.bottom + viewPadding.bottom` |
| 5 | `lib/screens/garden/kebun_saya_screen.dart` | Tombol "Tambah Tanaman" bawah hanya tampil bila daftar tidak kosong |
| 6 | `lib/screens/notifications/notification_detail_screen.dart` | Bungkus `DesignCanvas` dengan `ColoredBox(DColor.bg)` |
| 7 | `lib/screens/settings/panduan_bantuan_screen.dart` | Latar `#FFFFFF` → `#F3F1EA` (sesuai PNG 54) |
| 8 | `lib/screens/devices/update_firmware_screen.dart` | `top 887` → `881` untuk tombol "Kembali ke detail" |
| 9 | `lib/screens/splash/session_gate.dart` | Hapus import tak terpakai |
| 10 | `test/ui_preview_test.dart` | MaterialApp tes memakai `AppTheme.data` |

Tidak ada perubahan pada backend, MySQL, firmware, PNG desain, atau APK release.

## 3. Bukti sebelum/sesudah (diukur, bukan diklaim)

Screenshot: `docs/ui_full_reconstruction/evidence/tahap1_2/`
(`sebelum_*.png`, `sesudah_*.png`, `banding_*.png` = kiri sebelum, kanan sesudah).

| Layar | Metrik | Sebelum | Sesudah | Desain |
|---|---|---|---|---|
| 38 `detail peringatan.png` | alpha rata permukaan | **1,6/255** (transparan) | **255** (opak) | opak |
| 38 | warna latar dominan | `#000000` | `#F1EFE8` | `#F1EFE8` |
| 35 `kebun saya 2.png` | jumlah tombol "Tambah Tanaman" | **2** | **1** | 1 |
| 35 | tinta terbawah | y801 | y684 | y? (CTA desain y621) |
| 50 `update fimware.png` | teks "Kembali ke detail" (OCR) | y901 | **y895** | **y895** |
| 50 | tinta terbawah | y913 | y907 | y901 |
| 54 `panduan & bantuan.png` | warna latar | `#FFFFFF` | **`#F3F1EA`** | `#F3F1EA` |
| 02 `login 1.png` (kontrol) | alpha / latar / tinta bawah | 255 / `#F1EFE8` / 832 | 255 / `#F1EFE8` / 832 | — (tidak berubah) |
| 32 `pengaturan sensor.png` (kontrol) | alpha / latar / tinta bawah | 255 / `#F1EFE8` / 789 | 255 / `#F1EFE8` / 789 | — (tidak berubah) |

Kontrol 02 dan 32 membuktikan perbaikan tidak menggeser layar lain.

## 4. Hasil pengukuran tes

| Perintah | Sebelum (audit) | Sekarang |
|---|---|---|
| `flutter analyze lib test` | 0 error, **1 warning**, 94 info | **0 error, 0 warning**, 94 info |
| `flutter test` | 410 lulus, **1 gagal** | **411 lulus, 0 gagal** |
| Matriks responsif 51 layar × 5 lebar × 3 skala (765) | 764 lulus, 1 "overflow" | **765 lulus** (yang gagal ternyata artefak font tes) |
| `flutter drive` (emulator) | 55 layar, 55 pop=1 | 6 layar diperiksa ulang (02, 32, 35, 38, 50, 54), 6 pop=1 |
| Aplikasi terpasang & jalan | — | `pm path` ada, `MainActivity` fokus, 0 FATAL/`E/flutter` |

94 info tersisa: hampir seluruhnya `deprecated_member_use` — `package:flutter/material.dart`
diganti `package:material_ui/material_ui.dart` pada Flutter 3.50 (60+ berkas).
Itu pekerjaan mekanis terpisah; tidak saya lakukan sekarang karena menyentuh
seluruh layar sekaligus.

## 5. Daftar bug 55 UI (status terbaru)

Ringkasan status visual setelah perbaikan:

| Status | Sebelum | Sesudah | Keterangan |
|---|---|---|---|
| SESUAI | 12 | 12 | tidak ada perubahan tak perlu |
| SEBAGIAN | 29 | **31** | 35 dan 38 naik dari GAGAL |
| BUTUH DATA | 8 | 8 | menunggu data uji nyata |
| GAGAL | 2 | **0** | — |
| TIDAK BISA DIBUKA | 2 | 2 | `detail perangkat`, `Bottom navigation` |
| FRAME KOSONG | 2 | 2 | `login.png`, `login-2.png` |

Bug yang **masih terbuka** (prioritas menurun sesuai dampak):

| ID | Layar | Masalah tersisa | Bukti |
|---|---|---|---|
| UI-SCALE-001 | 7 layar ber-frame 390 px: `34`, `35`, `36`, `37`, `54`, (`16` 413 px), (`17` 430 px) | Kanvas diskalakan ke lebar perangkat: di 412 dp semua isi +5,6% (teks ikut membesar) dan semua y bergeser +16…+33 px; di 320 dp justru −22% | `banding_54_*`, `banding_35_*` |
| UI-NOTIF-006a | 38 | Latar sudah opak, tetapi isi tetap state kosong (2 baris) vs desain 25 baris — butuh data notifikasi nyata | `sesudah_38_*` |
| UI-DEV-004 | 24 | `builder: null` → dialog "Belum diimplementasikan" di galeri | katalog entri 24 |
| UI-NAV-002 | 55 | Tidak ada layar preview bilah tab | — |
| UI-NOTIF-007 | 39 | Daftar notifikasi +34 px | audit Tahap 1 |
| UI-NOTIF-008 | 42 | Dialog pompa mati +344 px dari desain | audit Tahap 1 |
| UI-DASH-001 | 15, 16 | State berisi belum terverifikasi (butuh data) | audit Tahap 1 |
| UI-PLANT-001 | 36, 37 | Bergeser karena skala frame 390 (UI-SCALE-001) | `36_*`, `37_*` |
| API-001 | 3 layar auth + Wi-Fi + firmware | Endpoint OTP/reset, provisioning Wi-Fi, OTA belum ada | `backend/routes/api.php` |
| UI-GLOBAL-003 | seluruh proyek | 94 info `deprecated_member_use` | `flutter analyze` |

## 6. Peta navigasi 55 layar

| Kelompok | Layar | Cara dibuka |
|---|---|---|
| Autentikasi (10) | login 1, login, login-2, splash, register, forgot, OTP ×2, reset, password-success | rute bernama `/login`, `/register`, `/forgot-password`, `/otp-verification`, `/reset-password`, `/password-success`, `/splash` |
| Beranda (6) | `DashboardScreen` + 5 state | tab 1 `MainScreen` (`/main`) |
| Kontrol/Jadwal/Statistik (5) | `KontrolTabScreen`, `JadwalTabScreen`, `StatistikTabScreen`, `TambahJadwalScreen`, `AnalisisAiScreen` | tab 2–4, tambah jadwal & AI `push` |
| Perangkat (10) | daftar/detail/manajemen/rename/hapus/onboarding ×3/sensor-settings | `push`; `/device-detail` untuk detail |
| Sensor (2) | `SensorDetailScreen`, `SensorSettingsScreen` | `/sensor-detail`, `/sensor-settings` + `push` |
| Kebun/Tanaman (4) | `KebunSayaScreen`, `DetailTanamanScreen`, `TambahTanamanScreen`, panen | `push` |
| Notifikasi (4) | `NotificationsScreen`, `NotifikasiScreen`, `NotificationDetailScreen`, `PumpOffDialog` | `push`; `/notification-detail` |
| Profil (2) | `EditProfilScreen`, `UbahPasswordScreen` | `push` dari Profil |
| Wi-Fi/Firmware (6) | `GantiWifiScreen`, `WifiSetupScreen`, `DeviceUpdateStateScreen` ×3, `UpdateFirmwareScreen` | `push` |
| Bantuan (1) | `PanduanBantuanScreen` | `push` |
| Navigasi (1) | `BottomNavBar` | bagian dari `MainScreen` |

Verifikasi hari ini: 6 layar dibuka lewat galeri, semuanya kembali dengan 1 pop.
Pada audit sebelumnya: **55/55 pop=1**. Alur end-to-end yang harus diuji
Tahap 7: login → beranda → kontrol pompa → jadwal → detail perangkat → ganti
Wi-Fi → update firmware → kebun → tambah tanaman → panen → notifikasi → profil.

## 7. Status fungsi

| Tingkat | Jumlah | Catatan |
|---|---|---|
| UI tersedia | 55 | 2 frame kosong, 1 tanpa layar |
| Navigasi berfungsi | 51 | 4 entri tanpa layar |
| Fungsi lokal berfungsi | 47 | validasi, filter, FAQ, pilih jadwal, PDF panen |
| Menunggu backend | 8 | OTP/reset (3), provisioning Wi-Fi (3), OTA (2) |
| Menunggu ESP32 | 0 terintegrasi | perintah kontrol hanya masuk antrean `POST /devices/{id}/control` |

Tidak ada operasi tulis ke data pengguna/perangkat yang dijalankan selama audit.

## 8. Risiko dan kendala

1. **UI-SCALE-001** adalah keputusan desain, bukan bug kode. Tiga opsi:
   (A) pertahankan skala penuh (sekarang), (B) batasi skala maksimum 1,0 untuk
   frame 390/413/430 px sehingga ukuran huruf persis desain dengan margin
   11–18 px, (C) minta frame 412 px. Saya tidak memilih sendiri karena
   mengubah tampilan 7 layar sekaligus.
2. `DText` memotong teks secara default (`maxLines: 1`). Mengubah default
   menyentuh semua layar; usulan: audit label > 1 baris di Tahap 2.
3. Preview galeri tanpa data: 8 layar hanya bisa dinilai pada state kosong.
4. `flutter drive`/integration_test **melepas aplikasi** setelah selesai
   (insiden Tahap 1.1). Sudah dipulihkan; urutan kerja benar: drive → `flutter run`.
5. Model vision masih offline; semua kesesuaian diukur lewat OCR + piksel +
   palet. Tidak ada klaim "mata manusia" pada laporan ini.

## 9. Status Git

- Branch `master`, HEAD `75a2a9a`, **tanpa commit/push**.
- Dimodifikasi (20): 3 dokumen pelacak, 6 berkas auth, `ui_preview_catalog.dart`,
  3 tes, `pubspec.yaml/.lock`, `main.dart`, `app_theme.dart`, `design_canvas.dart`,
  `kebun_saya_screen.dart`, `notification_detail_screen.dart`,
  `panduan_bantuan_screen.dart`, `update_firmware_screen.dart`,
  `session_gate.dart`.
- Baru: `test/flutter_test_config.dart`, `test_driver/audit_driver.dart`,
  `integration_test/audit_capture_test.dart`, 5 skrip `scripts/tahap1_*.py`,
  data & bukti di `visual_check/`, laporan & evidence di `docs/`.
- Tidak ada `reset --hard`, `git clean`, atau penghapusan berkas pengguna.

## 10. Rencana Tahap 2 (usulan)

1. Keputusan UI-SCALE-001 (A/B/C) — setelah itu 7 layar bisa presisi.
2. Perbaiki posisi yang masih bergeser: notifikasi +34 px (39), dialog pompa
   (42), daftar notifikasi, tab detail sensor.
3. Beri builder preview untuk Detail Perangkat (24) dan bilah tab (55).
4. Isi data uji nyata (1 akun, 3 tanaman, 5 jadwal, 1 notifikasi) agar 8 layar
   BUTUH DATA bisa dibandingkan pada state berisi — tanpa mengarang nilai sensor.
5. Audit label panjang vs `DText maxLines` dan perbaiki yang terpotong.
6. Migrasi `package:flutter/material.dart` → `material_ui` (94 info → 0).

STOP — Tahap 1 selesai. Menunggu persetujuan sebelum Tahap 2.
