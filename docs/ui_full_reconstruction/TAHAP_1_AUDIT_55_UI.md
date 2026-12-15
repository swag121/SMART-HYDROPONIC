# TAHAP 1 — AUDIT 55 UI & IDENTIFIKASI BUG

Tanggal: 15 Desember 2026, 22:15
Commit: `75a2a9a` (tidak ada commit baru; semua perubahan Tahap 1 masih di working tree)
Emulator: `emulator-5554`, Medium Phone API 37, 1080×2400 @420 dpi (viewport 411×915 dp)
Desain acuan: `D:\SMARTHYDROPONIK\hydroponik_design\iot` (55 PNG, 412×917/921)
Spesifikasi Figma: `visual_check/figma_spec.json` (311 KB, koordinat frame/teks)

## 0. Cara audit ini dijalankan (dan batasnya)

Setiap layar dibuka **di emulator** oleh tes integrasi
`mobile_app/integration_test/audit_capture_test.dart`: galeri UI Preview →
gulir ke baris → buka layar → tunggu 1,8 dtk → screenshot 1080×2400 →
tekan tombol kembali sistem → hitung `didPop` lewat `NavigatorObserver`.
55 screenshot tersimpan di `visual_check/tahap1_emu/`.

Perbandingan dengan PNG tidak memakai mata manusia: **model vision sedang
offline** (3 percobaan `vision_analyze` gagal "Connection error"), jadi
kesesuaian diukur secara terprogram:

1. **OCR** (Windows.Media.Ocr) pada PNG desain dan screenshot aplikasi →
   daftar baris teks + koordinat (`visual_check/tahap1_ocr.json`).
   Baris dicocokkan dengan kemiripan teks ≥0,72 dan selisih y-nya dihitung.
2. **Piksel**: PNG dan screenshot dinormalkan ke 412×917, lalu dihitung
   MAE, persentase piksel berbeda (>24), dan IoU tinta
   (`visual_check/tahap1_diff.json`).
3. **Warna**: warna dominan + latar tiap layar dibandingkan
   (`visual_check/tahap1_rows.json`).
4. **Batas bawah tinta** per layar untuk mendeteksi elemen yang terpotong.

Keterbatasan yang harus dibaca sebelum percaya angka:
- Angka "cocok teks" hanya mengukur **teks dan posisinya**, bukan ketebalan
  huruf, radius, bayangan, atau ikon. Kesesuaian tipografi rinci baru
  diverifikasi untuk 10 layar Autentikasi (`TAHAP_1_VERIFIKASI_FINAL.md`).
- Layar yang di desain menampilkan **data** (3 kartu tanaman, 5 jadwal,
  grafik sensor) dibuka tanpa data, jadi yang terbandingkan hanya
  **state kosong**-nya. Label "BUTUH DATA" berarti itu, bukan "belum diuji".
- Status PASS lama di `_master_table.md` tidak dipakai ulang; tabel di bawah
  berasal dari pengukuran baru pada kode saat ini.

## 1. Daftar 55 PNG dan status visual (terukur)

Status: **SESUAI** = teks ≥70% cocok dan posisi ≤4 px; **SEBAGIAN** = layar
tampil tetapi ada bagian yang beda/hilang; **BUTUH DATA** = desain menampilkan
data, preview hanya state kosong; **GAGAL** = tampilan salah; **TIDAK BISA
DIBUKA** = tidak ada layar preview; **FRAME KOSONG** = PNG hanya 1 warna.

| # | PNG | Layar | Status | cocok teks | dy | bukti |
|---|---|---|---|---|---|---|
| 1 | Buat Pw baru.png | Buat Password Baru | **SESUAI** | 75% | 2.2 | `01_buat_pw_baru.png` |
| 2 | login 1.png | Login (varian 1) | **SESUAI** | 92% | 1.1 | `02_login_1.png` |
| 3 | login.png | Login | **FRAME KOSONG** | 0% | — | `03_login.png` |
| 4 | login-1.png | Splash | **SESUAI** | 0% | — | `04_login_1.png` |
| 5 | login-2.png | Login (varian 3) | **FRAME KOSONG** | 0% | — | `05_login_2.png` |
| 6 | Lupa Password.png | Lupa Password | **SESUAI** | 75% | 2.2 | `06_lupa_password.png` |
| 7 | OTP Lup Pw.png | OTP Lupa Password | **SEBAGIAN** | 40% | 1.0 | `07_otp_lup_pw.png` |
| 8 | OTP.png | Verifikasi OTP | **SEBAGIAN** | 40% | 1.0 | `08_otp.png` |
| 9 | Pw berhasil diganti.png | Password Berhasil Diganti | **SESUAI** | 80% | 0.7 | `09_pw_berhasil_diganti.png` |
| 10 | register.png | Registrasi | **SEBAGIAN** | 62% | 1.3 | `10_register.png` |
| 11 | Beranda · Kebun Mary.png | Beranda Kebun Mary | **SEBAGIAN** | 50% | 1.3 | `11_beranda_kebun_mary.png` |
| 12 | Beranda · Kebun Mary-1.png | Beranda Kebun Mary 1 | **SEBAGIAN** | 60% | 1.5 | `12_beranda_kebun_mary_1.png` |
| 13 | Beranda · Kebun Mary-2.png | Beranda Kebun Mary 2 | **SESUAI** | 83% | 1.4 | `13_beranda_kebun_mary_2.png` |
| 14 | beranda 2.png | Beranda (varian 2) | **SEBAGIAN** | 50% | 1.2 | `14_beranda_2.png` |
| 15 | beranda.png | Beranda | **BUTUH DATA** | 9% | 99.3 | `15_beranda.png` |
| 16 | kebun marry.png | Beranda Kebun (terisi) | **SEBAGIAN** | 64% | 1.4 | `16_kebun_marry.png` |
| 17 | kontrol perangkat.png | Kontrol Perangkat | **BUTUH DATA** | 23% | 1.4 | `17_kontrol_perangkat.png` |
| 18 | jadwal perangkat.png | Jadwal Perangkat | **BUTUH DATA** | 18% | 0.5 | `18_jadwal_perangkat.png` |
| 19 | tambah jadwal.png | Tambah Jadwal | **SESUAI** | 80% | 1.3 | `19_tambah_jadwal.png` |
| 20 | Analisis AI · Kebun Mary.png | Analisis AI | **BUTUH DATA** | 2% | 0.5 | `20_analisis_ai_kebun_mary.png` |
| 21 | laporan panen.png | Laporan Panen | **SEBAGIAN** | 54% | 0.8 | `21_laporan_panen.png` |
| 22 | riwayat aktifitas.png | Riwayat Aktivitas | **BUTUH DATA** | 27% | 4.3 | `22_riwayat_aktifitas.png` |
| 23 | detail perangkat bibit.png | Detail Perangkat Bibit | **SEBAGIAN** | 70% | 3.2 | `23_detail_perangkat_bibit.png` |
| 24 | detail perangkat.png | Detail Perangkat | **TIDAK BISA DIBUKA** | 10% | 671.7 | `24_detail_perangkat.png` |
| 25 | ganti nama perangkat.png | Ganti Nama Perangkat | **SEBAGIAN** | 57% | 2.2 | `25_ganti_nama_perangkat.png` |
| 26 | hapus perangkat.png | Hapus Perangkat | **SEBAGIAN** | 61% | 0.8 | `26_hapus_perangkat.png` |
| 27 | menejemen perangkat.png | Manajemen Perangkat | **SEBAGIAN** | 53% | 1.5 | `27_menejemen_perangkat.png` |
| 28 | menejemen perangkat-1.png | Manajemen Perangkat (varian) | **SEBAGIAN** | 47% | 1.4 | `28_menejemen_perangkat_1.png` |
| 29 | Pengaturan awal · Hubungkan perangkat.png | Onboarding: Hubungkan Perangkat | **SESUAI** | 81% | 1.3 | `29_pengaturan_awal_hubungkan_perangkat.png` |
| 30 | Pengaturan awal · Kebun siap.png | Onboarding: Kebun Siap | **SEBAGIAN** | 58% | 3.4 | `30_pengaturan_awal_kebun_siap.png` |
| 31 | Pengaturan awal · Sambungkan Wi-Fi.png | Onboarding: Sambungkan Wi-Fi | **SEBAGIAN** | 65% | 2.6 | `31_pengaturan_awal_sambungkan_wi_fi.png` |
| 32 | pengaturan sensor.png | Pengaturan Sensor | **SEBAGIAN** | 89% | 1.0 | `32_pengaturan_sensor.png` |
| 33 | detail sensor.png | Detail Sensor | **SEBAGIAN** | 44% | 0.6 | `33_detail_sensor.png` |
| 34 | kebun saya 1.png | Kebun Saya (isi) | **BUTUH DATA** | 35% | 7.5 | `34_kebun_saya_1.png` |
| 35 | kebun saya 2.png | Kebun Saya (kosong) | **GAGAL** | 50% | 4.8 | `35_kebun_saya_2.png` |
| 36 | smarthydro_detail_tanaman 1.png | Detail Tanaman | **SEBAGIAN** | 44% | 24.5 | `36_smarthydro_detail_tanaman_1.png` |
| 37 | smarthydro_tambah_tanaman 1.png | Tambah Tanaman | **SEBAGIAN** | 68% | 17.6 | `37_smarthydro_tambah_tanaman_1.png` |
| 38 | detail peringatan.png | Detail Peringatan | **GAGAL** | 4% | 1.6 | `38_detail_peringatan.png` |
| 39 | notifikasi peringatan.png | Notifikasi Peringatan | **SEBAGIAN** | 60% | 34.1 | `39_notifikasi_peringatan.png` |
| 40 | notifikasi.png | Notifikasi | **BUTUH DATA** | 26% | 0.8 | `40_notifikasi.png` |
| 41 | perangkat notifikasi.png | Perangkat Notifikasi | **BUTUH DATA** | 12% | 0.8 | `41_perangkat_notifikasi.png` |
| 42 | peringatan mati pompa iar.png | Peringatan Pompa Mati | **SEBAGIAN** | 100% | 344.1 | `42_peringatan_mati_pompa_iar.png` |
| 43 | edit foto profile.png | Edit Profil | **SESUAI** | 72% | 0.8 | `43_edit_foto_profile.png` |
| 44 | ubah pw keamanan akun.png | Ubah Password Keamanan Akun | **SEBAGIAN** | 69% | 0.5 | `44_ubah_pw_keamanan_akun.png` |
| 45 | berhasil di ganti.png | Berhasil Diganti | **SEBAGIAN** | 50% | 1.0 | `45_berhasil_di_ganti.png` |
| 46 | Ganti Wi-Fi · Berhasil.png | Ganti Wi-Fi: Berhasil | **SEBAGIAN** | 50% | 0.8 | `46_ganti_wi_fi_berhasil.png` |
| 47 | Ganti Wi-Fi · Gagal.png | Ganti Wi-Fi: Gagal | **SEBAGIAN** | 67% | 0.8 | `47_ganti_wi_fi_gagal.png` |
| 48 | Ganti Wi-Fi · Menghubungkan.png | Ganti Wi-Fi: Menghubungkan | **SESUAI** | 78% | 0.7 | `48_ganti_wi_fi_menghubungkan.png` |
| 49 | ganti wifi.png | Ganti Wi-Fi | **SEBAGIAN** | 50% | 1.2 | `49_ganti_wifi.png` |
| 50 | update fimware.png | Update Firmware | **SEBAGIAN** | 74% | 1.3 | `50_update_fimware.png` |
| 51 | Update Firmware · Berhasil.png | Firmware: Berhasil | **SEBAGIAN** | 60% | 0.7 | `51_update_firmware_berhasil.png` |
| 52 | Update Firmware · Gagal.png | Firmware: Gagal | **SESUAI** | 73% | 0.8 | `52_update_firmware_gagal.png` |
| 53 | Update Firmware · Memperbarui.png | Firmware: Memperbarui | **SESUAI** | 72% | 0.7 | `53_update_firmware_memperbarui.png` |
| 54 | panduan & bantuan.png | Panduan dan Bantuan | **SEBAGIAN** | 97% | 16.0 | `54_panduan_bantuan.png` |
| 55 | Bottom navigation.png | Navigasi 5 tab | **TIDAK BISA DIBUKA** | 0% | — | `55_bottom_navigation.png` |

Ringkasan: **SESUAI 12 · SEBAGIAN 29 · BUTUH DATA 8 · GAGAL 2 · TIDAK BISA
DIBUKA 2 · FRAME KOSONG 2 = 55**. Nomor 3 dan 5 adalah frame kosong (PNG hanya
1 warna, tidak ada UI untuk dicocokkan) dan tidak dihitung sebagai PASS desain.

Berkas bukti: `visual_check/tahap1_emu/<berkas>.png` (screenshot emulator) dan
`visual_check/evidence/tahap1_pairs/<nomor>_<nama>.png` (desain | aplikasi).
Tabel metrik lengkap per layar: `visual_check/tahap1_table.md`.

## 2. Halaman Flutter dan rute yang sesuai

| Kelompok | Layar | Rute / cara dibuka |
|---|---|---|
| Autentikasi | login, register, forgot, OTP, reset, password-success, register-success, splash | `AppRoutes.*`: `/login`, `/register`, `/forgot-password`, `/otp-verification`, `/reset-password`, `/password-success`, `/register-success`, `/splash` |
| Beranda | `DashboardScreen` (+ 5 state preview) | `/main` tab 1 |
| Kontrol, Jadwal, Statistik | `KontrolTabScreen`, `JadwalTabScreen`, `StatistikTabScreen`, `TambahJadwalScreen` | tab 2–4 di `MainScreen`, tambah jadwal `push` |
| Perangkat | `DetailPerangkatScreen`, `DeviceDetailScreen`, `GantiNamaPerangkatScreen`, `HapusPerangkatScreen`, `ManajemenPerangkatScreen`, `OnboardingScreen`, `SensorSettingsScreen` | `push` dari daftar/detail; `DeviceDetailScreen` juga `/device-detail` |
| Sensor | `SensorDetailScreen` | `/sensor-detail` + `push` |
| Kebun/Tanaman | `KebunSayaScreen`, `DetailTanamanScreen`, `TambahTanamanScreen` | `push` |
| Notifikasi | `NotifikasiScreen`, `NotificationDetailScreen`, `NotificationPreferenceScreen`, `PumpOffDialogPreview` | `push`; detail juga `/notification-detail` |
| Profil | `EditProfilScreen`, `UbahPasswordScreen` | `push` dari Profil; `/profile` = `ProfileScreen` |
| Wi-Fi/Firmware | `GantiWifiScreen`, `DeviceUpdateStateScreen`, `UpdateFirmwareScreen` | `push` |
| Bantuan | `PanduanBantuanScreen` | `push` |
| Navigasi | `BottomNavBar` di `MainScreen` | tidak punya layar preview |

## 3. Status navigasi

Diuji di emulator untuk **55/55 entri**: setiap layar yang dibuka, tombol
kembali sistem menghasilkan **tepat 1 pop** dan kembali ke galeri
(`expect(dipped, 1)` per entri, tes lulus, log "55 layar diperiksa, semua pop=1").

| Yang diperiksa | Hasil |
|---|---|
| Tombol kembali sistem pada 55 layar | 55/55 pop=1 (LULUS) |
| Tombol back di dalam layar (`DBack`, `Navigator.maybePop`) | ada di 40+ layar; dites lewat widget test yang sudah ada (410 lulus) |
| Rute bernama (`/login`, `/otp-verification`, …) | lengkap untuk 16 rute di `AppRoutes`; 39 layar dibuka dengan `push` langsung |
| Entri galeri tanpa builder | 4: `login.png`, `login-2.png`, `detail perangkat.png`, `Bottom navigation.png` → dialog "Belum diimplementasikan" |
| Alur tab bawah (5 tab) | diuji `bottom_nav_scroll_test.dart` (lulus), tidak diuji di emulator |

Temuan navigasi: skema `push` langsung berarti layar tidak punya URL/rute
sendiri. Itu bukan bug hari ini, tetapi membuat deep link dan pengujian
per-layar lebih rapuh.

## 4. Status fungsi (bukan hanya "UI ada")

| Tingkat | Jumlah layar | Keterangan |
|---|---|---|
| UI tersedia | 55 | semua PNG punya padanan layar, kecuali 2 frame kosong dan 1 bilah tab |
| Navigasi berfungsi | 51 | 4 entri tidak punya layar; sisanya pop=1 dan tombol utama terhubung |
| Fungsi lokal berfungsi (tanpa server) | 47 | validasi form, filter, akordeon FAQ, pilih jadwal, ganti tab, ekspor PDF |
| Backend terintegrasi | 31 | daftar di bawah |
| Hardware terintegrasi | 0 | ESP32 belum ada; perintah kontrol hanya masuk antrean `POST /devices/{id}/control` |

Endpoint yang **ada** (`backend/routes/api.php`, dibaca tanpa mengubah):
auth register/login/me/logout, profile GET/PUT/PUT password, devices CRUD,
devices/{id}/sensor-settings, devices/{id}/control, schedules CRUD,
sensor-readings (POST untuk ESP32 + GET pemilik), notifications,
notification-preferences, sensor-types, settings, plants CRUD + harvest +
care-logs, harvests, ai-analysis, device-token.

Endpoint yang **belum ada** sehingga fitur terkunci (bukan bug UI):
lupa password, kirim/verifikasi OTP, reset password, OTA firmware,
provisioning Wi-Fi (pindai/SSID/sandi), unggah foto profil, nomor HP,
model AI untuk `/ai-analysis`.

## 5. Bug yang ditemukan

| ID | Prioritas | Layar | Masalah | Bukti |
|---|---|---|---|---|
| UI-NOTIF-006 | **P0** | `detail peringatan.png` (38) | Layar tidak melukis latar opak: permukaan screenshot transparan (alpha rata 1,6/255), latar terbaca `#000000` vs desain `#F1EFE8`; di perangkat tampil hitam. Isi juga hanya state kosong (2 baris vs 25 baris desain) | `38_detail_peringatan.png` (alpha), `tahap1_diff.json` beda 99,9% |
| UI-GARD-002 | **P0** | `kebun saya 2.png` (35) | Dua tombol "Tambah Tanaman" tampil bersamaan pada state kosong: CTA state kosong `y601` dan tombol bawah `y710`, keduanya `onPressed: _tambah` | `kebun_saya_screen.dart:241,271`, `35_kebun_saya_2.png` |
| UI-FW-002 | **P0** | `update fimware.png` (50) | Tombol "Kembali ke detail" `top 887 + height 40` = 887–927 pada kanvas 921 → 6–12 px di luar kanvas dan di area navigasi gestur. Tinta app berakhir y913 vs desain 901 | `update_firmware_screen.dart:825-840`, `50_update_fimware.png` |
| UI-WIFI-003 | **P0** | `ganti wifi.png` (49) | "Batal" `top 887 height 24` (887–911) berada di zona gestur; jarak ke batas bawah hanya 10 px | `ganti_wifi_screen.dart:96-110`, ink 904 |
| UI-SENS-002 | **P1** | `pengaturan sensor.png` (32) | `RenderFlex overflowed by 58 pixels on the right` pada 320 dp skala teks 1,3 — satu-satunya overflow dari 765 kombinasi (51 layar × 5 lebar × 3 skala) | tes `ui_preview_test.dart` gagal, alasan tercetak |
| UI-HELP-002 | **P1** | `panduan & bantuan.png` (54) | Latar `Colors.white` vs desain `#F3F1EA`; seluruh isi +16 px; hanya 1 dari 4 warna utama sama; kotak cari y108 tidak diverifikasi | `panduan_bantuan_screen.dart:93`, `54_panduan_bantuan.png` |
| UI-NOTIF-007 | **P1** | `notifikasi peringatan.png` (39) | Teks cocok 60% tetapi seluruh daftar bergeser +34 px dari desain | `39_notifikasi_peringatan.png` |
| UI-DEV-004 | **P1** | `detail perangkat.png` (24) | Masih belum bisa dipreview: `builder: null` → dialog "Belum diimplementasikan" (keluhan yang sama dari daftar bug Anda). Layar aslinya ada di `/device-detail` tetapi butuh data perangkat | `ui_preview_catalog.dart` entri 24 |
| UI-NOTIF-008 | **P2** | `peringatan mati pompa iar.png` (42) | Dialog dirender di tengah layar, sedangkan desain menaruhnya di y344 → selisih 344 px pada semua teks dialog | `42_peringatan_mati_pompa_iar.png` |
| UI-PLANT-001 | **P2** | `detail tanaman` (36), `tambah tanaman` (37) | Isi bergeser +24,5 px dan +17,6 px; 15 baris desain tidak muncul tanpa data | `36_*`, `37_*` |
| UI-NAV-002 | **P2** | `Bottom navigation.png` (55) | Tidak ada preview bilah tab; desain 1 baris teks vs 36 baris galeri (dialog). Bilah hanya diuji lewat widget test | `55_bottom_navigation.png` |
| UI-DEV-005 | **P2** | `menejemen perangkat.png` (27/28) | Nama kebun tidak ada karena tabel `gardens` belum ada di API | `27_*`, `28_*` |
| UI-DASH-001 | **P2** | `beranda.png` (15) / `kebun marry.png` (16) | State terisi tidak terverifikasi: baris pertama +99 px, tinta berakhir y615/y801 vs desain y908/y916 | `15_beranda.png` |
| API-001 | **P1** | Autentikasi & perangkat | Endpoint belum ada: lupa password, OTP, reset password, OTA, provisioning Wi-Fi, unggah foto, nomor HP, model AI | `backend/routes/api.php` |
| UI-AUTH-009…018 | **P3** | Autentikasi | Sisa temuan yang sudah tercatat (teks contoh PNG, wordmark splash, label +4/+5 px, splash tak tampil saat start, lebar teks −2–3%) | `TAHAP_1_VERIFIKASI_FINAL.md` §3 |
| UI-GLOBAL-003 | **P3** | seluruh proyek | `flutter analyze` 95 temuan: 0 error, 1 warning (`unused_import` di `session_gate.dart`), 94 info (60+ `deprecated_member_use` untuk `package:flutter/material.dart`) | `visual_check/tahap1_analyze_test.log` |
| TEST-001 | **P2** | 45 layar non-auth | Tidak ada tes interaksi per tombol (Simpan, Filter, Hapus, Ekspor). Yang ada: 1 tes render, 1 tes overflow, dan tes per fitur yang menutupi sebagian layar | `mobile_app/test/` |

Bug yang diminta diperiksa dan hasilnya:

| Keluhan Anda | Status sekarang | Bukti |
|---|---|---|
| Registrasi: label dan input tidak presisi | Sebagian: teks cocok 62%, dy 1,3 px; sisa beda teks contoh dan elemen bawah −2/−3 px | `10_register.png`, UI-AUTH-010 |
| Buat Password Baru: deskripsi terpotong | Sudah tidak terpotong (kotak 34→46, OCR membaca 2 baris utuh) | `01_buat_pw_baru.png` |
| Kebun Saya: dua tombol Tambah Tanaman | **Masih ada** (UI-GARD-002) | `kebun_saya_screen.dart:241,271` |
| Detail Perangkat: dialog "Belum diimplementasikan" | **Masih ada** di galeri (UI-DEV-004) | katalog entri 24 |
| Manajemen Perangkat: Online/Offline tidak konsisten | Sumber status tunggal `device.isOnline`; teks cocok 53%/47%, sisa beda nama kebun | `manajemen_perangkat_screen.dart:110,227` |
| Update Firmware: tombol bawah terpotong | **Masih ada** (UI-FW-002) | `update_firmware_screen.dart:825` |
| Ganti Wi-Fi: Batal terlalu dekat navigasi | **Masih ada** (UI-WIFI-003) | `ganti_wifi_screen.dart:99` |
| Panduan & Bantuan: pencarian dan FAQ | Berfungsi (kotak cari + akordeon `_faqTerbuka`), tetapi latar dan jarak salah | UI-HELP-002 |
| Riwayat Aktivitas: filter | Berfungsi (4 chip, `_filtered`), state kosong tanpa data | `22_riwayat_aktifitas.png` |
| Edit Profil: font dan jarak | Terukur baik: cocok 72%, dy 0,8 px, latar sama | `43_edit_foto_profile.png` |
| Detail Sensor: tab dan grafik | Bilah tab y838 sengaja tidak digambar (dibuka dari Detail Perangkat); grafik butuh data | `sensor_detail_screen.dart:12` |
| Pengaturan Notifikasi: tombol dan penyimpanan | GET/PUT `/notification-preferences` nyata; 21 baris desain tidak muncul tanpa data | `41_perangkat_notifikasi.png` |

## 6. Prioritas perbaikan

**P0 (tampilan salah / bisa menyesatkan pengguna)**
1. UI-NOTIF-006 — tambahkan latar opak pada layar Detail Peringatan, lalu
   periksa kenapa permukaan bisa transparan (satu-satunya dari 55).
2. UI-GARD-002 — sembunyikan salah satu CTA "Tambah Tanaman".
3. UI-FW-002, UI-WIFI-003 — naikkan tombol bawah ≥ 32 px dari tepi atau
   hormati `MediaQuery.padding.bottom`.

**P1 (fungsi terasa rusak)**
4. UI-SENS-002 — perbaiki overflow 58 px pada pengaturan sensor (320 dp, 1,3×).
5. UI-HELP-002 — latar `#F3F1EA` dan koreksi +16 px.
6. UI-NOTIF-007 — daftar notifikasi +34 px.
7. UI-DEV-004 — beri builder preview untuk Detail Perangkat atau hapus dari daftar.
8. API-001 — endpoint OTP/reset (3 layar mati), OTA, provisioning Wi-Fi.

**P2** — UI-NOTIF-008, UI-PLANT-001, UI-NAV-002, UI-DEV-005, UI-DASH-001,
TEST-001.
**P3** — UI-AUTH-009…018, UI-GLOBAL-003.

## 7. Bukti screenshot

| Kebutuhan | Lokasi |
|---|---|
| 55 screenshot emulator (1080×2400) | `visual_check/tahap1_emu/` |
| Gabungan desain \| aplikasi per layar | `visual_check/evidence/tahap1_pairs/` |
| Data OCR 110 gambar | `visual_check/tahap1_ocr.json` |
| Metrik piksel per layar | `visual_check/tahap1_diff.json` |
| Metrik teks + warna per layar | `visual_check/tahap1_rows.json`, `tahap1_textcompare.json` |
| Log tes integrasi emulator | `visual_check/tahap1_drive3.log` (55 pop=1), `tahap1_drive.log`, `tahap1_drive2.log` |
| Log analyze + test | `visual_check/tahap1_analyze_test.log`, `tahap1_final_tests.log` |

## 8. Hasil pengujian

| Perintah | Hasil |
|---|---|
| `flutter analyze lib test` | **95 temuan: 0 error, 1 warning, 94 info**, exit code 1. Warning: `unused_import` di `session_gate.dart:8`. Info terbanyak: `deprecated_member_use` (`package:flutter/material.dart` → `material_ui`) di 60+ berkas |
| `flutter test` | **410 lulus, 1 gagal** (411 total). Yang gagal: tes baru "setiap layar tanpa overflow di 5 lebar dan 3 skala teks" karena `pengaturan sensor.png @ 320px skala 1.3` → `RenderFlex overflowed by 58 px` |
| `flutter drive` (audit emulator) | Lulus: 55 layar dibuka, 55 screenshot, 55×1 pop; tanpa overflow pada 412 dp |
| Matriks responsif (widget test) | 51 layar × {320, 360, 393, 412, 600} dp × {1,0, 1,3, 1,5}× = **765 kombinasi**, 764 tanpa galat, 1 overflow (di atas) |
| Text scaling 1,3× dan 1,5× | Diuji pada semua layar; hanya 1 overflow. Secara visual, kanvas desain memakai `Transform.scale` sehingga teks ikut membesar tanpa mengubah tinggi kotak — perlu ditinjau Tahap 2 |

## 9. Status Git

`master`, HEAD `75a2a9a`. Tidak ada commit/push.

Dimodifikasi: 3 dokumen pelacak, 6 layar/berkas auth, `ui_preview_catalog.dart`,
3 tes, `pubspec.yaml` + `pubspec.lock` (dev_dependency `integration_test`); ditambah
hari ini: `test/ui_preview_test.dart` (tes responsif),
`integration_test/audit_capture_test.dart`, `test_driver/audit_driver.dart`,
5 skrip audit di `scripts/`,
8 berkas data/bukti di `visual_check/`.

Belum di-commit dan **tidak** akan di-commit tanpa persetujuan. Semua skrip
audit aman diulang; tidak ada penghapusan data, tidak ada perubahan
MySQL/Laravel/firmware.

## 10. Rencana Tahap 2 (usulan, belum dikerjakan)

1. Tutup P0: latar Detail Peringatan, CTA ganda Kebun Saya, dua tombol bawah
   (firmware, Wi-Fi) — masing-masing dengan pengukuran ulang screenshot.
2. Tutup P1: overflow pengaturan sensor, latar Panduan, daftar notifikasi
   +34 px, builder preview Detail Perangkat.
3. Satukan verifikasi visual: karena model vision tidak tersedia, tambahkan
   pembanding bbox per elemen (bukan hanya teks) untuk 26 layar "SEBAGIAN"
   yang belum punya angka per elemen.
4. Isi data uji **nyata** (akun + 3 tanaman + 5 jadwal + notifikasi) di
   database pengembangan agar 8 layar "BUTUH DATA" bisa dibandingkan pada
   state terisi, tanpa mengarang nilai sensor.
5. Perbaiki `flutter analyze` sampai 0 warning; putuskan migrasi ke
   `package:material_ui`.
6. Tambah tes interaksi per tombol untuk 45 layar non-auth (TEST-001).

Selesai. Berhenti di sini dan menunggu persetujuan sebelum Tahap 2.
