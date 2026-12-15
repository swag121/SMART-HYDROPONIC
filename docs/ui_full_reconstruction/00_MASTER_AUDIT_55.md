# TAHAP 0 — AUDIT INDUK 55 DESAIN (SMART HYDROPONIC)

Tanggal: 15 Desember 2026, 19:05
Commit awal / HEAD: `75a2a9aec7ae2b9f36fe15585a513d7173c061cb` (= `origin/master`)
Audit ini **tidak mengubah kode aplikasi, backend, database, atau PNG**. Hanya membaca dan mengukur.

## 1. Kondisi Git saat audit

| Item | Hasil |
|---|---|
| Branch | `master` |
| HEAD | `75a2a9a` |
| `origin/master` | `75a2a9a` (sama) |
| `git diff` (berkas terlacak) | **kosong** — tidak ada perubahan kode yang belum di-commit |
| `git status` | 300+ berkas **untracked**: `visual_check/` (seluruh screenshot + `figma_spec.json` + `catalog_rows.json`), `tools/compare_screen.py`, `backup/`, `backup_fase1.6_*/`, `consolidation/`, `design_audit/`, 30+ laporan `.txt`/`.md` lama |
| Riwayat 6 commit terakhir | `75a2a9a` auth tipografi · `a3c6fbe` login 1 · `9176f5d` fase2 font+firmware · `f948646` wifi · `f44f942` device · `ea9acf9` dashboard |

Konsekuensi: **seluruh bukti visual (screenshot pengukuran) belum masuk repository.** Kalau folder kerja hilang, bukti PASS saat ini hilang. Ini dicatat sebagai UI-GLOBAL-002, bukan diperbaiki pada TAHAP 0.

## 2. Ringkasan angka (55 PNG)

| Status | Visual | Responsif | Navigasi | Fungsi | API | Hardware |
|---|---|---|---|---|---|---|
| PASS | 3 (+2 frame kosong) | 9 | 0 | 0 | 2 | 0 |
| FAIL | 4 | 0 | 0 | 0 | 0 | 0 |
| BLOCKED | 0 | 0 | 0 | 35 | 40 | 35 |
| NOT TESTED | 46 | 46 | 55 | 20 | 13 | 20 (N/A) |

Arti `PASS*` pada Visual: PNG-nya **frame kosong** (satu warna, 377.804 px). Tidak ada UI untuk direkonstruksi; PASS di sini berarti "tidak ada yang perlu dicocokkan", bukan "layar sudah sesuai".

**Klaim katalog UI Preview saat ini: 52 selesai / 3 sebagian / 0 belum.** Klaim itu tidak dapat dipertahankan: yang punya bukti pengukuran piksel hanya 3 desain. Ini UI-GLOBAL-001.

## 3. Daftar induk 55 desain

Kolom status memakai PASS / FAIL / BLOCKED / NOT TESTED. `Bukti` = screenshot yang benar-benar dipakai mengukur. `Bug` = ID di bagian 5.

| ID | PNG | Tahap | File Dart | Route | Visual | Responsif | Navigasi | Fungsi | API | HW | Bukti | Bug |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| UI-AUTH-01 | Buat Pw baru.png | 1 | auth/reset_password_screen | /reset-password | FAIL | PASS | NOT TESTED | NOT TESTED | BLOCKED | N/A | g6_reset.png | UI-AUTH-001 |
| UI-AUTH-02 | login 1.png | 1 | auth/login_screen | /login | PASS | PASS | NOT TESTED | NOT TESTED | PASS | N/A | g5_login_final.png | — |
| UI-AUTH-03 | login.png | 1 | auth/login_screen | /login | PASS* | PASS | NOT TESTED | NOT TESTED | NOT TESTED | N/A | 1 warna #0C5A2E | UI-AUTH-005 |
| UI-AUTH-04 | login-1.png | 1 | auth/login_screen | /login | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | N/A | screenshot lama (tanpa ukur) | UI-AUTH-007 |
| UI-AUTH-05 | login-2.png | 1 | auth/login_screen | /login | PASS* | PASS | NOT TESTED | NOT TESTED | NOT TESTED | N/A | 1 warna #F1EFE8 | UI-AUTH-005 |
| UI-AUTH-06 | Lupa Password.png | 1 | auth/forgot_password_screen | /forgot-password | PASS | PASS | NOT TESTED | NOT TESTED | BLOCKED | N/A | g6_forgot.png | — |
| UI-AUTH-07 | OTP Lup Pw.png | 1 | auth/otp_verification_screen | /otp | NOT TESTED | PASS | NOT TESTED | NOT TESTED | BLOCKED | N/A | screenshot lama (tanpa ukur) | UI-AUTH-006 |
| UI-AUTH-08 | OTP.png | 1 | auth/otp_verification_screen | /otp | FAIL | PASS | NOT TESTED | NOT TESTED | BLOCKED | N/A | g6_otp.png | UI-AUTH-002 |
| UI-AUTH-09 | Pw berhasil diganti.png | 1 | auth/password_success_screen | /password-success | FAIL | PASS | NOT TESTED | NOT TESTED | BLOCKED | N/A | g6_pwok.png | UI-AUTH-003 |
| UI-AUTH-10 | register.png | 1 | auth/register_screen | /register | FAIL | PASS | NOT TESTED | NOT TESTED | PASS | N/A | g6_register.png | UI-AUTH-004 |
| UI-DASH-01 | Beranda · Kebun Mary.png | 2 | dashboard/dashboard_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-DASH-02 | Beranda · Kebun Mary-1.png | 2 | dashboard/dashboard_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-DASH-03 | Beranda · Kebun Mary-2.png | 2 | dashboard/dashboard_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-DASH-04 | beranda 2.png | 2 | dashboard/dashboard_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-DASH-05 | beranda.png | 2 | dashboard/dashboard_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-DASH-06 | kebun marry.png | 2 | dashboard/dashboard_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-CTRL-01 | kontrol perangkat.png | 5 | tabs/kontrol_tab_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-SCHED-01 | jadwal perangkat.png | 5 | tabs/jadwal_tab_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-SCHED-02 | tambah jadwal.png | 5 | tabs/tambah_jadwal_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-STAT-01 | Analisis AI · Kebun Mary.png | 4 | ai/analisis_ai_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-STAT-02 | laporan panen.png | 4 | tabs/statistik_tab_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-STAT-03 | riwayat aktifitas.png | 4 | sensors/riwayat_aktivitas_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | N/A | screenshot lama (tanpa ukur) | — |
| UI-DEV-01 | detail perangkat bibit.png | 3 | devices/detail_perangkat_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-DEV-02 | detail perangkat.png | 3 | devices/device_detail_screen | /device-detail | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | UI-DEV-001 |
| UI-DEV-03 | ganti nama perangkat.png | 3 | devices/ganti_nama_perangkat_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | N/A | screenshot lama (tanpa ukur) | — |
| UI-DEV-04 | hapus perangkat.png | 3 | devices/hapus_perangkat_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | N/A | screenshot lama (tanpa ukur) | — |
| UI-DEV-05 | menejemen perangkat.png | 3 | devices/manajemen_perangkat_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | N/A | screenshot lama (tanpa ukur) | UI-DEV-002 |
| UI-DEV-06 | menejemen perangkat-1.png | 3 | devices/manajemen_perangkat_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | N/A | screenshot lama (tanpa ukur) | — |
| UI-DEV-07 | Pengaturan awal · Hubungkan perangkat.png | 3 | onboarding/onboarding_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-DEV-08 | Pengaturan awal · Kebun siap.png | 3 | onboarding/onboarding_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-DEV-09 | Pengaturan awal · Sambungkan Wi-Fi.png | 3 | onboarding/onboarding_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | UI-DEV-003 |
| UI-DEV-10 | pengaturan sensor.png | 3 | sensors/sensor_settings_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-SENS-01 | detail sensor.png | 4 | sensors/sensor_detail_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-GARD-01 | kebun saya 1.png | 5 | garden/kebun_saya_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-GARD-02 | kebun saya 2.png | 5 | garden/kebun_saya_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-PLANT-01 | smarthydro_detail_tanaman 1.png | 5 | garden/detail_tanaman_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-PLANT-02 | smarthydro_tambah_tanaman 1.png | 5 | garden/tambah_tanaman_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-NOTIF-01 | detail peringatan.png | 7 | notifications/notification_detail_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-NOTIF-02 | notifikasi peringatan.png | 7 | notifications/notifikasi_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-NOTIF-03 | notifikasi.png | 7 | notifications/notifikasi_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-NOTIF-04 | perangkat notifikasi.png | 7 | settings/notification_preference_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-NOTIF-05 | peringatan mati pompa iar.png | 7 | lib/widgets/pump_off_dialog | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-PROF-01 | edit foto profile.png | 8 | settings/edit_profil_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | N/A | screenshot lama (tanpa ukur) | — |
| UI-PROF-02 | ubah pw keamanan akun.png | 8 | settings/ubah_password_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | N/A | screenshot lama (tanpa ukur) | — |
| UI-WIFI-01 | berhasil di ganti.png | 6 | auth/register_success_screen | /register-success | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | N/A | screenshot lama (tanpa ukur) | UI-WIFI-002 |
| UI-WIFI-02 | Ganti Wi-Fi · Berhasil.png | 6 | devices/device_update_state_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-WIFI-03 | Ganti Wi-Fi · Gagal.png | 6 | devices/device_update_state_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-WIFI-04 | Ganti Wi-Fi · Menghubungkan.png | 6 | devices/device_update_state_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-WIFI-05 | ganti wifi.png | 6 | devices/ganti_wifi_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | UI-WIFI-001 |
| UI-FW-01 | update fimware.png | 11 | devices/update_firmware_screen | - (push langsung) | PASS | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | f3_update_v3.png | UI-FW-001 |
| UI-FW-02 | Update Firmware · Berhasil.png | 11 | devices/device_update_state_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-FW-03 | Update Firmware · Gagal.png | 11 | devices/device_update_state_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-FW-04 | Update Firmware · Memperbarui.png | 11 | devices/device_update_state_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | BLOCKED | BLOCKED | BLOCKED | screenshot lama (tanpa ukur) | — |
| UI-HELP-01 | panduan & bantuan.png | 10 | settings/panduan_bantuan_screen | - (push langsung) | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | N/A | screenshot lama (tanpa ukur) | — |
| UI-NAV-01 | Bottom navigation.png | 2 | main_screen | /main | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | N/A | screenshot lama (tanpa ukur) | UI-NAV-001 |
## 4. Temuan utama

1. **Status di katalog UI Preview tidak sama dengan kenyataan.** 52 desain ditandai `ui: selesai`, padahal hanya 3 (`update fimware.png`, `login 1.png`, `Lupa Password.png`) yang pernah diukur piksel-per-piksel terhadap PNG.
2. **Dua frame kosong masih berstatus selesai.** `login.png` (1 warna `#0C5A2E`) dan `login-2.png` (1 warna `#F1EFE8`) tidak memuat UI apa pun.
3. **`detail perangkat.png` dan `Bottom navigation.png` tidak bisa dibuka dari galeri** (`builder: null`) tetapi berstatus selesai — padahal `DeviceDetailScreen` dan `MainScreen` ada di kode.
4. **Backend tidak punya endpoint untuk: lupa password, OTP, reset password, firmware/OTA, provisioning Wi-Fi.** Karena itu seluruh layar yang bergantung padanya berstatus BLOCKED, bukan "selesai".
5. **Kanvas PNG tidak seragam**: 47 file 412×917/921, tetapi `kebun saya 1/2`, `panduan & bantuan`, `smarthydro_*` = 390×898/844, `kebun marry` = 413×921, `kontrol perangkat` = 430×921, `peringatan mati pompa iar` = 328×211. Perbandingan harus menormalkan lebar, bukan asumsi 412.
6. **Responsivitas baru teruji pada 6 layar Auth.** 49 layar lain belum pernah diuji 320/360/393/412/480/600 dp maupun skala teks 1,3×/1,5×.
7. **Navigasi belum pernah diuji sebagai satu kesatuan** (0 dari 55) — hanya beberapa tes widget yang membuka layar secara terisolasi.
8. **`login-1.png` belum dipastikan layarnya.** Katalog memetakannya ke `LoginScreen`, tetapi OCR PNG menunjukkan kata "Smart"/"Hydro" (kandidat splash). Salah petakan = risiko rework.

## 5. Bug registry (terbuka)

| ID | Ringkas | File terdampak | Bukti | Status |
|---|---|---|---|---|
| UI-GLOBAL-001 | Katalog UI Preview menyatakan 52/55 selesai tanpa bukti ukur | `lib/dev/ui_preview_catalog.dart` | audit ini | OPEN |
| UI-GLOBAL-002 | Seluruh screenshot bukti + `figma_spec.json` masih untracked | `visual_check/` | `git status` | OPEN |
| UI-GLOBAL-003 | Kanvas PNG tidak seragam (390/413/430/328) → risiko banding salah skala | `tools/compare_screen.py` | pengukuran | OPEN |
| UI-GLOBAL-004 | 49 layar belum diuji responsivitas & skala teks | `test/` | audit ini | OPEN |
| UI-GLOBAL-005 | MCP Figma diblokir (Starter) → semua angka huruf dari PNG, bukan Figma | — | `figma_spec.json` | BLOCKED |
| UI-AUTH-001 | Judul "Buat Password Baru" 5 px terlalu bawah (y398 vs 393), lebar 252 vs 259 | `reset_password_screen.dart` | `g6_reset.png` | OPEN |
| UI-AUTH-002 | Judul OTP 6 px lebih sempit (178 vs 184) | `otp_verification_screen.dart` | `g6_otp.png` | OPEN |
| UI-AUTH-003 | Body "Password berhasil" 1 baris vs 2 baris di PNG | `password_success_screen.dart` | `g6_pwok.png` | OPEN |
| UI-AUTH-004 | Footer registrasi mulai x98 vs x87; subjudul memenggal 2 baris berbeda | `register_screen.dart` | `g6_register.png` | OPEN |
| UI-AUTH-005 | `login.png` & `login-2.png` frame kosong tapi berstatus selesai | `ui_preview_catalog.dart` | 1 warna | OPEN |
| UI-AUTH-006 | `OTP Lup Pw.png` identik dengan `OTP.png`; belum ada perlakuan khusus | `otp_verification_screen.dart` | ukur PNG | OPEN |
| UI-AUTH-007 | `login-1.png` diduga splash, masih dipetakan ke Login | `login_screen.dart` / `splash` | OCR y533/544 | OPEN |
| UI-AUTH-008 | Kotak OTP tidak terdeteksi pada bbox (kontras < ambang) → belum terverifikasi | `otp_verification_screen.dart` | `g6_otp.png` | OPEN |
| UI-DEV-001 | `detail perangkat.png` tidak dapat dibuka dari galeri (`builder: null`) | `ui_preview_catalog.dart` | kode | OPEN |
| UI-DEV-002 | `menejemen perangkat.png` masih `ui: sebagian` | `manajemen_perangkat_screen.dart` | katalog | OPEN |
| UI-DEV-003 | `Pengaturan awal · Sambungkan Wi-Fi.png` masih `ui: sebagian` | `onboarding_screen.dart` | katalog | OPEN |
| UI-NAV-001 | `Bottom navigation.png` tidak dapat dibuka (`builder: null`) | `ui_preview_catalog.dart` | kode | OPEN |
| UI-WIFI-001 | `ganti wifi.png` masih `ui: sebagian` | `ganti_wifi_screen.dart` | katalog | OPEN |
| UI-WIFI-002 | `berhasil di ganti.png` dipetakan ke `RegisterSuccessScreen` (induk salah) | `ui_preview_catalog.dart` | kode | OPEN |
| UI-FW-001 | 3 state firmware hanya pratinjau; backend tidak punya endpoint firmware | `device_update_state_screen.dart` | `routes/api.php` | BLOCKED |
| UI-FW-002 | Versi/OTA tidak boleh diisi data contoh — belum ada sumber data nyata | `update_firmware_screen.dart` | kode | BLOCKED |

## 6. Pekerjaan yang ada tetapi belum di-commit

- `visual_check/` — 190+ screenshot, `figma_spec.json` (2.623 node, 55 frame), `catalog_rows.json`, `_master_table.md`, `sheets/`, `crop/`.
- `tools/compare_screen.py`.
- 30+ laporan lama di root (`tahap3.9.8_*`, `TAHAP_B1_*`, `OFFICIAL_55_DESIGN_IMPLEMENTATION_AUDIT.txt`, dll.).
- `backup/`, `backup_fase1.6_20261213_132417/`, `consolidation/`, `design_audit/`, `startup_run*.log`.

Tidak ada satu pun berkas terlacak yang termodifikasi. Repo bersih terhadap HEAD.

## 7. Urutan pengerjaan yang diusulkan (berdasarkan temuan)

| Tahap | Isi | PNG | Kondisi awal | Beban |
|---|---|---|---|---|
| 1 | Autentikasi | 10 | 3 PASS, 4 FAIL, 2 frame kosong, 1 belum jelas | ringan — 4 bug + 1 mis-mapping |
| 11 | Firmware & state perangkat | 4 (dipakai juga tahap 6) | 1 PASS, 3 pratinjau BLOCKED | ringan, tetapi BLOCKED oleh backend |
| 2 | Beranda + bottom navigation | 7 | 0 PASS, semua NOT TESTED | berat — 6 varian state |
| 3 | Perangkat + onboarding | 7 | 0 PASS | berat |
| 4 | Sensor, statistik, AI | 4 | 0 PASS | sedang |
| 5 | Kebun, tanaman, jadwal, kontrol | 7 | 0 PASS | berat |
| 6 | Wi-Fi & onboarding Wi-Fi | 8 | 0 PASS, kebanyakan BLOCKED | sedang tetapi BLOCKED |
| 7 | Notifikasi | 5 | 0 PASS | sedang |
| 8 | Profil & pengaturan | 2 | 0 PASS | ringan |
| 9 | Riwayat Aktivitas | 1 | 0 PASS | ringan |
| 10 | Panduan & Bantuan | 1 | 0 PASS | ringan |
| 12 | Regresi 55 + fungsi | — | — | berat |

Catatan urutan: saya usulkan **Tahap 1 dulu** (paling banyak temuan sudah terukur, jadi bisa ditutup cepat), lalu **Tahap 8/9/10/11** yang ringan untuk mengunci pola kerja, baru Beranda/Perangkat yang berat. Urutan Anda tetap yang dipakai bila berbeda.

## 8. Yang tidak dilakukan pada TAHAP 0

- Tidak mengubah kode Flutter, backend, database, firmware, atau PNG.
- Tidak menjalankan ulang rekontruksi halaman mana pun.
- Tidak commit, tidak push.
- `flutter analyze` / `flutter test` tidak dijalankan ulang pada tahap ini; angka terakhir yang sah: 0 error / 0 warning, **369 tes lulus** pada commit `75a2a9a`.

## 9. Status Git akhir TAHAP 0

`HEAD = origin/master = 75a2a9a`; tidak ada commit baru; berkas baru hasil audit: dokumen ini, `visual_check/catalog_rows.json`, `visual_check/_master_table.md`.
