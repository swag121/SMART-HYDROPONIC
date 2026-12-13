# TAHAP B11 — AUDIT FINAL 55 DESAIN DAN FUNGSIONALITAS

Proyek: `D:\SMART-HYDROPONIC` · Desain: `D:\SMARTHYDROPONIK\hydroponik_design\iot` (55 PNG)
Commit awal audit: `b0ef1a0` · Diperbarui: 14 Desember 2026, 07:20
Pengujian terakhir: Flutter 250 lulus · PHP 130 lulus (480 asersi) · analyze 0 error/0 warning (88 info) · APK debug sukses

## 1. Ringkasan

| Keadaan | Jumlah |
|---|---|
| Desain resmi diperiksa | 55 |
| UI selesai | 42 |
| UI sebagian | 13 |
| UI belum dibangun | 0 |
| Desain yang endpoint-nya sudah nyata di server | 32 |
| Desain yang masih menunggu backend | 17 |
| Desain yang memerlukan ESP32 untuk dinyatakan benar | 23 |
| Desain dengan hardware terverifikasi | **0** (belum ada pengujian fisik ESP32) |

Perubahan dari B10: tiga desain naik dari Sebagian ke Selesai
(`ganti nama perangkat.png`, `hapus perangkat.png`, `menejemen perangkat-1.png`)
karena dialog generik diganti layar penuh sesuai PNG dan umpan balik setelah
hapus diimplementasikan.

Catatan kejujuran: status **UI selesai** berarti layar sudah dibangun dari PNG
dan dirender tanpa error — **bukan** berarti fiturnya berfungsi penuh. Status
backend dan hardware dipisah di tabel di bawah. Tidak ada desain yang
dinyatakan selesai karena tampilannya saja.

## 2. Metode audit dan batasannya

Yang benar-benar dijalankan:
1. Ke-55 PNG dibaca dan dicocokkan namanya dengan 55 entri katalog UI Preview
   (0 selisih, 0 duplikat). Katalog memetakan tiap PNG ke kelas layar Flutter.
2. Setiap layar diperiksa di kode: keberadaan kelas, jalur navigasi (pemanggilan
   kelas itu di luar katalog), service/endpoint yang dipanggil, dan endpoint
   yang sama dicek satu per satu terhadap `backend/routes/api.php` (50 rute).
3. Teks dan posisi baris diukur dengan OCR (Windows.Media.Ocr) pada PNG resmi
   dan pada tangkapan emulator, lalu dibandingkan sebagai selisih Δy.
   Metrik warna memakai `tools/visual_compare.py` (indikator kasar).
4. Seluruh alur utama dijalankan di emulator `Medium_Phone_API_37`
   (1080x2400 @420) dengan akun uji sekali pakai.

Batasan yang harus Anda ketahui:
- Saya tidak dapat melihat gambar (layanan analisis gambar menolak koneksi),
  jadi kesesuaian visual dinilai dari teks OCR, koordinat, dan metrik warna —
  bukan perbandingan piksel oleh mata. Berkas perbandingan berdampingan
  disediakan di `design_audit/b11/` untuk Anda periksa.
- 55 PNG tidak seluruhnya dipotret ulang di emulator pada tahap ini. Yang
  dipotret ulang: layar yang berubah di B11 (rename, hapus, manajemen setelah
  hapus) + alur fungsional utama. Baris lain memakai bukti tahap sebelumnya
  yang dicatat di kolom Verifikasi.
- Belum ada satu pun pengujian dengan ESP32 fisik.

## 3. Tabel audit 55 desain

Kolom **Perangkat** = butuh ESP32 aktif untuk dinyatakan benar (data sensor,
relay, provisioning Wi-Fi, OTA). **Verifikasi** = bukti terakhir yang tersedia.

| PNG | Fungsi | UI | Backend | Perangkat | Navigasi | Verifikasi |
|---|---|---|---|---|---|---|
| Buat Pw baru.png | Buat Password Baru | Selesai | belum (tidak ada endpoint reset/OTP) | tidak | rute bernama | widget + emulator |
| login 1.png | Login (varian 1) | Selesai | ada (/auth/login, /auth/logout, …) | tidak | rute bernama | widget + emulator |
| login.png | Login | Selesai | ada (/auth/login, /auth/logout, …) | tidak | rute bernama | widget + emulator |
| login-1.png | Login (varian 2) | Selesai | ada (/auth/login, /auth/logout, …) | tidak | rute bernama | widget + emulator |
| login-2.png | Login (varian 3) | Selesai | ada (/auth/login, /auth/logout, …) | tidak | rute bernama | widget + emulator |
| Lupa Password.png | Lupa Password | Selesai | belum (tidak ada endpoint reset/OTP) | tidak | rute bernama | widget + emulator |
| OTP Lup Pw.png | OTP Lupa Password | Selesai | belum (tidak ada endpoint reset/OTP) | tidak | rute bernama | widget + emulator |
| OTP.png | Verifikasi OTP | Selesai | belum (tidak ada endpoint reset/OTP) | tidak | rute bernama | widget + emulator |
| Pw berhasil diganti.png | Password Berhasil Diganti | Selesai | belum (tidak ada endpoint reset/OTP) | tidak | rute bernama | widget + emulator |
| register.png | Registrasi | Selesai | ada (/auth/login, /auth/logout, …) | tidak | rute bernama | widget + emulator |
| Beranda · Kebun Mary.png | Beranda Kebun Mary | Selesai | ada (/devices, /sensor-readings) | perlu ESP32 | tab utama | widget + emulator |
| Beranda · Kebun Mary-1.png | Beranda Kebun Mary 1 | Selesai | ada (/devices, /sensor-readings) | perlu ESP32 | tab utama | widget + emulator |
| Beranda · Kebun Mary-2.png | Beranda Kebun Mary 2 | Selesai | ada (/devices, /sensor-readings) | perlu ESP32 | tab utama | widget + emulator |
| beranda 2.png | Beranda (varian 2) | Selesai | ada (/devices, /sensor-readings) | perlu ESP32 | tab utama | widget + emulator |
| beranda.png | Beranda | Selesai | ada (/devices, /sensor-readings) | perlu ESP32 | tab utama | widget + emulator |
| kebun marry.png | Beranda Kebun (terisi) | Selesai | ada (/devices, /sensor-readings) | perlu ESP32 | tab utama | widget + emulator |
| kontrol perangkat.png | Kontrol Perangkat | Selesai | ada (/devices) | perlu ESP32 | tab utama | widget + emulator |
| jadwal perangkat.png | Jadwal Perangkat | Selesai | ada (/devices, /schedules) | tidak | tab utama | widget + emulator |
| tambah jadwal.png | Tambah Jadwal | Selesai | ada (/schedules) | tidak | jadwal_tab | widget + emulator |
| Analisis AI · Kebun Mary.png | Analisis AI | Sebagian | kontrak saja (available:false) | perlu ESP32 | Profil | widget |
| laporan panen.png | Laporan Panen | Selesai | ada (/harvests, /plants) | tidak | tab utama | widget + emulator |
| riwayat aktifitas.png | Riwayat Aktivitas | Selesai | ada (/device-status-logs) | tidak | Profil | widget + emulator |
| detail perangkat bibit.png | Detail Perangkat Bibit | Sebagian | — | tidak | — | widget |
| detail perangkat.png | Detail Perangkat | Selesai | — | tidak | — | widget + emulator |
| ganti nama perangkat.png | Ganti Nama Perangkat | Selesai | ada (PUT/DELETE /devices/{id}) | tidak | Detail Perangkat | widget + emulator |
| hapus perangkat.png | Hapus Perangkat | Selesai | ada (PUT/DELETE /devices/{id}) | tidak | Detail Perangkat | widget + emulator |
| menejemen perangkat.png | Manajemen Perangkat | Selesai | ada (/devices) | tidak | Profil | widget + emulator |
| menejemen perangkat-1.png | Manajemen Perangkat (varian) | Selesai | ada (PUT/DELETE /devices/{id}) | tidak | Profil | widget + emulator |
| Pengaturan awal · Hubungkan perangkat.png | Onboarding: Hubungkan Perangkat | Sebagian | belum (provisioning/OTA) | perlu ESP32 | rute bernama | widget |
| Pengaturan awal · Kebun siap.png | Onboarding: Kebun Siap | Sebagian | belum (provisioning/OTA) | perlu ESP32 | rute bernama | widget |
| Pengaturan awal · Sambungkan Wi-Fi.png | Onboarding: Sambungkan Wi-Fi | Sebagian | belum (provisioning/OTA) | perlu ESP32 | rute bernama | widget |
| pengaturan sensor.png | Pengaturan Sensor | Selesai | ada (/sensor-readings) | perlu ESP32 | rute bernama | widget + emulator |
| detail sensor.png | Detail Sensor | Selesai | ada (/sensor-readings) | perlu ESP32 | rute bernama | widget + emulator |
| kebun saya 1.png | Kebun Saya (isi) | Selesai | ada (/harvests, /plants) | tidak | Profil | widget + emulator |
| kebun saya 2.png | Kebun Saya (kosong) | Selesai | ada (/harvests, /plants) | tidak | Profil | widget + emulator |
| smarthydro_detail_tanaman 1.png | Detail Tanaman | Selesai | ada (/harvests, /plants, …) | perlu ESP32 | Kebun Saya | widget + emulator |
| smarthydro_tambah_tanaman 1.png | Tambah Tanaman | Selesai | ada (/devices, /harvests, …) | tidak | Beranda | widget + emulator |
| detail peringatan.png | Detail Peringatan | Selesai | ada (/devices, /notifications, …) | perlu ESP32 | rute bernama | widget + emulator |
| notifikasi peringatan.png | Notifikasi Peringatan | Selesai | ada (/notifications) | tidak | Profil | widget + emulator |
| notifikasi.png | Notifikasi | Selesai | ada (/notifications) | tidak | Profil | widget + emulator |
| perangkat notifikasi.png | Perangkat Notifikasi | Selesai | ada (/notification-preferences) | tidak | settings | widget + emulator |
| peringatan mati pompa iar.png | Peringatan Pompa Mati | Selesai | statis (tanpa API) | tidak | — | widget + emulator |
| edit foto profile.png | Edit Profil | Selesai | ada (/profile, /profile/password) | tidak | Profil | widget + emulator |
| ubah pw keamanan akun.png | Ubah Password Keamanan Akun | Selesai | ada (/profile, /profile/password) | tidak | Profil | widget + emulator |
| berhasil di ganti.png | Berhasil Diganti | Selesai | statis (tanpa API) | tidak | rute bernama | widget + emulator |
| Ganti Wi-Fi · Berhasil.png | Ganti Wi-Fi: Berhasil | Sebagian | belum (provisioning/OTA) | perlu ESP32 | — | widget |
| Ganti Wi-Fi · Gagal.png | Ganti Wi-Fi: Gagal | Sebagian | belum (provisioning/OTA) | perlu ESP32 | — | widget |
| Ganti Wi-Fi · Menghubungkan.png | Ganti Wi-Fi: Menghubungkan | Sebagian | belum (provisioning/OTA) | perlu ESP32 | — | widget |
| ganti wifi.png | Ganti Wi-Fi | Sebagian | belum (provisioning/OTA) | perlu ESP32 | Detail Perangkat | widget |
| update fimware.png | Update Firmware | Sebagian | belum (provisioning/OTA) | perlu ESP32 | Detail Perangkat | widget |
| Update Firmware · Berhasil.png | Firmware: Berhasil | Sebagian | belum (provisioning/OTA) | perlu ESP32 | — | widget |
| Update Firmware · Gagal.png | Firmware: Gagal | Sebagian | belum (provisioning/OTA) | perlu ESP32 | — | widget |
| Update Firmware · Memperbarui.png | Firmware: Memperbarui | Sebagian | belum (provisioning/OTA) | perlu ESP32 | — | widget |
| panduan & bantuan.png | Panduan dan Bantuan | Selesai | statis (tanpa API) | tidak | Profil | widget + emulator |
| Bottom navigation.png | Navigasi 5 tab | Selesai | — | tidak | — | widget + emulator |

## 4. Tiga belas desain Sebagian dan penghambatnya

| Desain | Penghambat | Bisa diselesaikan tanpa hardware? |
|---|---|---|
| Analisis AI · Kebun Mary.png | Tidak ada model/layanan AI; endpoint hanya kontrak `available:false` | Tidak — butuh layanan AI (perlu persetujuan) |
| detail perangkat bibit.png | Varian layar induk; telemetri (SSID/RSSI/baterai/firmware) belum dilaporkan perangkat | Sebagian — butuh tabel telemetri + firmware ESP32 |
| Pengaturan awal · Hubungkan perangkat.png | Onboarding berhenti di langkah Wi-Fi | Tidak — butuh provisioning |
| Pengaturan awal · Sambungkan Wi-Fi.png | Daftar jaringan & tombol sambung menunggu endpoint provisioning | Tidak |
| Pengaturan awal · Kebun siap.png | Sukses hanya bila SSID nyata dilaporkan | Tidak |
| ganti wifi.png | Sama: form siap, endpoint `POST /devices/{id}/wifi` belum ada | Tidak |
| Ganti Wi-Fi · Menghubungkan/Berhasil/Gagal.png (3) | State UI siap; tidak pernah tercapai tanpa provisioning | Tidak |
| update fimware.png | Versi firmware belum dilaporkan; endpoint OTA belum ada | Tidak |
| Update Firmware · Memperbarui/Berhasil/Gagal.png (3) | State UI siap; butuh OTA nyata | Tidak |

Rincian kebutuhan teknis yang belum ada (tanpa mengarang keberhasilan):
1. **Provisioning Wi-Fi** — `POST /api/devices/{id}/wifi` (ssid, password,
   hasil), status perangkat melaporkan `connected_ssid`, `rssi`, `ip`. ESP32
   perlu mode SoftAP + endpoint `/connect` lokal, lalu melapor ke Laravel.
2. **OTA firmware** — `GET /api/devices/{id}/firmware` (versi tersedia),
   `POST` untuk memulai, status progres; ESP32 memakai `Update.h` + verifikasi
   hash. Tanpa itu, tombol update harus tetap nonaktif (sekarang begitu).
3. **Telemetri perangkat** — tabel `device_telemetry` atau kolom tambahan
   (`connected_ssid`, `rssi`, `battery`, `firmware_version`) yang diisi ESP32.
4. **Layanan analisis AI** — penyedia/model + kunci API, atau tetap
   `available:false` seperti sekarang.

## 5. Bug yang ditemukan dan diperbaiki di B11

1. **`PUT /api/devices/{id}` mengabaikan `name`** — aturan validasi hanya
   memuat status/ip/port, jadi "Simpan Nama" mengembalikan 200 tetapi nama
   tidak pernah tersimpan. Diperbaiki di
   `backend/app/Http/Controllers/DeviceController.php:60` (`name` →
   `sometimes|required|string|max:80`) + 3 tes baru
   (`DeviceAccessTest`: pemilik bisa ganti nama, nama kosong/terlalu panjang
   ditolak, orang lain 403).
2. **Crash widget di Manajemen Perangkat** — `DIconBox` (sendiri sudah
   `Positioned`) dibungkus `Positioned` lagi sehingga muncul
   `Incorrect use of ParentDataWidget` dan layar gagal dirender di build debug
   begitu ada satu perangkat. Diperbaiki di
   `manajemen_perangkat_screen.dart` (koordinat dipindah ke `DIconBox`).
3. **401 menjadi 500 untuk klien tanpa header `Accept`** — berlaku untuk
   semua rute `auth:sanctum` (`/api/plants`, `/api/harvests`, `/api/ai-analysis`).
   Diperbaiki dengan middleware `ForceJsonResponse` yang dipasang di grup `api`
   (`bootstrap/app.php`) + tes `ApiUnauthenticatedResponseTest` (2 tes).
   Terverifikasi live: `curl /api/devices` tanpa header → `401 {"message":"Unauthenticated."}`.
4. **Tidak ada umpan balik setelah perangkat dihapus** — desain
   `menejemen perangkat-1.png` menampilkan "Perangkat berhasil dihapus";
   implementasi lama diam saja. Sekarang manajemen menampilkan baris itu
   selama 4 detik setelah kembali dari layar hapus (terverifikasi di emulator).
5. **Dialog ganti nama & hapus tidak mengikuti PNG** — dua dialog generik
   diganti layar penuh: `ganti_nama_perangkat_screen.dart` (field 30 karakter,
   simpan nyata, pesan gagal di layar) dan `hapus_perangkat_screen.dart`
   (peringatan, "Apa yang akan terjadi?", tombol bahaya). `DButton` diberi
   parameter `color` untuk tombol bahaya.

Catatan tambahan yang **tidak** diubah karena butuh keputusan Anda:
- Alur Lupa Password → OTP → Password Baru hanya UI; tidak ada endpoint reset
  di server, dan layar sudah menyatakan itu dengan jujur. Tracker sebelumnya
  menulis backend "ada" untuk 5 desain ini — sudah dikoreksi menjadi "belum".
- `Manajemen Perangkat` tidak punya tombol kembali di desain maupun
  implementasi; keluar hanya lewat tombol sistem Android.
- `lib/screens/tabs/coming_soon_screen.dart` tidak dipakai di mana pun
  (kandidat dihapus, tidak dihapus tanpa persetujuan).
- 3 aktuator di Kontrol (selain pompa) belum punya perintah di server.

## 6. Fungsionalitas: nyata vs menunggu backend vs menunggu ESP32

Berfungsi nyata (diuji di emulator hari ini atau di tahap sebelumnya):
login, registrasi, sesi/token, logout, profil (nama), ubah password, beranda
dengan data perangkat, manajemen perangkat (daftar/ganti nama/hapus), detail
perangkat, notifikasi + filter + preferensi, jadwal (CRUD), kontrol pompa,
statistik/laporan panen + ekspor PDF, kebun & tanaman (CRUD, panen, catatan
perawatan), pengaturan sensor (GET/PUT), riwayat aktivitas, panduan & bantuan,
analisis AI (kondisi & tren sensor nyata, bagian AI jujur belum tersedia).

Menunggu backend: Wi-Fi provisioning (5 desain), firmware OTA (4 desain),
layanan AI (1 desain), telemetri perangkat (1 desain), reset password (5 desain).

Menunggu ESP32: pembacaan sensor nyata (pH/TDS/suhu/kelembapan), status
online/offline, relay pompa, eksekusi jadwal, notifikasi peringatan ambang.

## 7. Pengujian

| Perintah | Hasil |
|---|---|
| `php artisan test` | 130 lulus, 480 asersi |
| `flutter analyze` | 0 error, 0 warning, 88 info (deprecation `material.dart`) |
| `flutter test` | 250 lulus (termasuk 7 tes baru `device_rename_delete_test.dart`) |
| `flutter build apk --debug` | sukses; APK dipasang di emulator 1080x2400 @420 |
| Emulator: login akun uji | berhasil, beranda memuat perangkat nyata |
| Emulator: manajemen perangkat | kartu perangkat dirender (crash ParentData hilang) |
| Emulator: ganti nama | nama baru tersimpan & tampil di detail; server ikut berubah |
| Emulator: hapus perangkat | layar konfirmasi sesuai PNG, konfirmasi → daftar kosong + "Perangkat berhasil dihapus" |
| Emulator: validasi login | field kosong → "Kata sandi tidak boleh kosong" |
| Emulator: UI Preview | seluruh 55 entry tampil; layar yang punya builder dirender tanpa error |

Responsif: 320x568, 360x800, 412x915, 600x960 diuji lewat widget test
(`ui_preview_test`, `ui_foundation_test`) tanpa overflow.

## 8. Bukti visual

`design_audit/b11/` berisi tangkapan emulator dan berkas perbandingan
berdampingan:

| Berkas | Isi | Metrik |
|---|---|---|
| `banding_ganti_nama_final.png` | `ganti nama perangkat.png` vs layar | jarak histogram 0,064; median |Δy| teks 3,4 px |
| `banding_hapus_final.png` | `hapus perangkat.png` vs layar | jarak histogram 0,125; median |Δy| teks 4,1 px |
| `banding_manajemen_hapus.png` | `menejemen perangkat-1.png` vs layar | jarak histogram 0,108; median |Δy| 1,7 px |
| `e10_rename.png`, `e13_hapus.png`, `e16_notice.png`, `f1_hapus.png`, `f2_rename.png` | tangkapan emulator | — |

Metrik ini indikator kasar, bukan bukti kesesuaian. Pemeriksaan mata pada berkas
`banding_*` masih perlu Anda lakukan.

## 9. Status Git

- HEAD = `origin/master` = `b0ef1a0` (B10). B11 **belum di-commit**.
- 10 berkas diubah: `backend/bootstrap/app.php`,
  `backend/app/Http/Controllers/DeviceController.php`,
  `backend/tests/Feature/DeviceAccessTest.php`,
  `mobile_app/lib/widgets/design_kit.dart`,
  `mobile_app/lib/screens/devices/detail_perangkat_screen.dart`,
  `mobile_app/lib/screens/devices/manajemen_perangkat_screen.dart`,
  `mobile_app/lib/dev/ui_preview_catalog.dart`,
  `mobile_app/test/ui_preview_test.dart`,
  `SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md`,
  `SMART_HYDRO_EXECUTION_CHECKPOINT.md`.
- 6 berkas baru: `backend/app/Http/Middleware/ForceJsonResponse.php`,
  `backend/tests/Feature/ApiUnauthenticatedResponseTest.php`,
  `mobile_app/lib/screens/devices/ganti_nama_perangkat_screen.dart`,
  `mobile_app/lib/screens/devices/hapus_perangkat_screen.dart`,
  `mobile_app/test/device_rename_delete_test.dart`,
  `TAHAP_B11_FINAL_UI_FUNCTIONAL_AUDIT_REPORT.md`
  (+ folder bukti `design_audit/b11/`, tidak untuk di-commit).
- 78 berkas untracked total (72 lama + 6 baru).
- `git diff --cached` kosong; tidak ada `git add`, `git clean`, `reset --hard`,
  atau force push.

### Pengelompokan 72 berkas untracked dari tahap sebelumnya (tidak dihapus)

| Kelompok | Isi | Tindakan |
|---|---|---|
| Backup | `backup/`, `backup_fase1.6_20261213_132417/` (68 KB) | jangan di-commit; simpan lokal |
| Screenshot/audit | `design_audit/` (43 MB, termasuk `b11/`), `visual_check/` (78 PNG) | jangan di-commit |
| Laporan lama | `tahap3.9.7_*`, `tahap3.9.8_*` (19 berkas), `TAHAP_B1_*`, `TAHAP_B2_*`, `OFFICIAL_55_DESIGN_IMPLEMENTATION_AUDIT.txt`, `SMART_HYDRO_DESIGN_SYNC_MASTER_REPORT.txt`, `HASIL_FINAL_KONSOLIDASI_GIT.md`, `KONSOLIDASI_GIT_B1_B2_B3_LAPORAN.txt` | arsip; commit selektif bila Anda minta |
| Masih dibutuhkan | `TAHAP_B10_ANALISIS_AI_REPORT.md` (sudah di-commit), `TAHAP_B11...` (laporan ini) | laporan B11 ikut commit B11 |
| Perlu ditinjau | `consolidation/` (152 KB, patch lama B1/B2) | tinjau lalu hapus/arsipkan |

## 10. Rencana prioritas berikutnya

1. **Persetujuan backend reset password** (endpoint OTP + token reset) —
   menghapus 5 desain dari daftar "menunggu backend", tanpa hardware.
2. **Telemetri perangkat** (migrasi + endpoint) agar detail perangkat dan
   `detail perangkat bibit` menampilkan SSID/RSSI/baterai/firmware nyata.
3. **ESP32**: firmware pembaca sensor (pH/TDS/suhu/kelembapan) + relay pompa.
   Ini satu-satunya jalan menaikkan 23 desain dari "perlu ESP32".
4. **Provisioning Wi-Fi + OTA** setelah ESP32 punya endpoint lokal.
5. **Layanan AI** hanya bila Anda menyediakan penyedia/kunci; sampai itu
   endpoint tetap `available:false`.
6. Pemeriksaan mata atas `design_audit/b11/banding_*.png`; koreksi piksel
   kecil bila ditemukan.

## 11. Kendala

1. Tidak ada akses visual: verifikasi desain berbasis OCR/koordinat/metrik.
2. Tidak ada ESP32 fisik: semua klaim hardware tetap "belum terverifikasi".
3. Akun uji `b11.audit@example.com` (user 29) dibuat untuk pengujian emulator
   dan perangkat uji sudah dihapus lewat aplikasi; akun dihapus setelah audit.
