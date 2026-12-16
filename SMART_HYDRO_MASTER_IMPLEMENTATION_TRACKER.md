# SMART HYDRO — MASTER IMPLEMENTATION TRACKER

Proyek: `D:\SMART-HYDROPONIC` · Desain: `D:\SMARTHYDROPONIK\hydroponik_design\iot` (55 PNG)
Flutter: `D:\SMART-HYDROPONIC\mobile_app` · Backend: `D:\SMART-HYDROPONIC\backend`
Diperbarui: 16 Desember 2026 · **Tahap 5.1 di-push (`332a87d`), Tahap 5.2 selesai belum di-commit.** HEAD = origin/master.
Tahap 5.2: entri 24/27/28 lepas `DesignCanvas` → `DeviceFormScaffold`; kartu kebun #E3EEE4, kartu status rapi
(ikon 44 + chip sebaris), kartu catatan hijau, tombol tetap y817 termasuk varian satu perangkat.
Presisi: baris info 24 ≤ 0,7 px dari desain; tombol 27 821,3 (817); catatan kaki 885,0..896,9 (885..896).
Tombol kembali ditambahkan di 27 (desain tidak punya; tanpa itu pengguna terkurung lewat Profil) → judul x77.
Tes 440 lulus (12 tes 5.2), analyze 0 error/0 warning (101 info). BLOCKED: nama kebun (tabel gardens),
nomor seri alat, layar sensor 32/33 belum punya pintu masuk.
Laporan: `docs/ui_full_reconstruction/TAHAP_5_2_DEVICE_MANAGEMENT_REPORT.md`.
---
Tahap 5.1 (Hapus & Ganti Nama) — di-push, commit `332a87d`.
Tahap 5.1: entri 26 & 25 lepas `DesignCanvas` → `DeviceFormScaffold` (Column+scroll, huruf desain 25/24/16/15/13).
Isi vs PNG ≤ 2 px; footer sengaja −22 px (nav bar). Kartu bahaya, ikon kiri, ikon+warna catatan/pita kini ada.
320 dp judul 17,9 px (dulu 13,9); 30 kombinasi lebar×skala tanpa overflow. Tes 428 lulus, analyze 0 error/0 warning.
Sisa: font Figma, ikon 26 (27×24 vs 28×32), pil header, UI-SCALE-002 (34 layar), 27/28 nama kebun, 31 SSID, 33 sensor.
Laporan: `docs/ui_full_reconstruction/TAHAP_5_1_DEVICE_REFLOW_REPORT.md`.

---
Tahap 4 (Perangkat & Onboarding) — belum di-commit saat ditulis.
Laporan: `docs/ui_full_reconstruction/TAHAP_4_DEVICE_ONBOARDING_REPORT.md`.
Entri galeri 24 kini layar nyata (dialog placeholder hilang, cocok 10%→62%); kartu Manajemen tidak lagi
"Online" + "Belum pernah terhubung"; tautan bawah 16–22 px dari nav bar; onboarding jujur & diuji.
Tahap 3 sudah di-push (`c4a7976`). `flutter test` 423 lulus, analyze 0 error/0 warning.
Sisa: 27/28 nama kebun, 31 daftar SSID, 33 data sensor, UI-SCALE-002.
Laporan: `docs/ui_full_reconstruction/TAHAP_3_DASHBOARD_GARDEN_REPORT.md`.
Reflow Registrasi (Column+scroll) → posisi persis desain, 320 dp tidak mengecil, teks 1,5x aman.
Splash wordmark 351,7 px (desain 352); Login 557 (desain 557); subjudul Registrasi +11 → +2 px.
Beranda/Kebun: seluruh nilai dari API dengan fallback "--"; capture = keadaan galat HTTP-503 & kosong,
keadaan terisi BLOCKED (tidak ada data). Tes 417 lulus, analyze 0 error/0 warning.
Laporan: `docs/ui_full_reconstruction/TAHAP_2_AUTH_PRECISION_REPORT.md`.
Pendekatan B diterapkan: `DesignCanvas` tidak lagi memperbesar frame (batas skala 1,0) —
Panduan: selisih y +5…+12 px → −2…+1 px. Registrasi footer 811,4 (desain 811), label/kotak
dikunci tes; OTP 6 kotak 52×56 jeda 66; 6 tes regresi baru. `flutter test` 417 lulus,
analyze 0 error/0 warning (95 info). Autentikasi: 8 PNG berisi + 2 frame kosong.
Fungsi jujur: login/registrasi nyata ke backend; lupa password/OTP/reset/Google masih UI-only.
Sisa: UI-AUTH-011/019/020/021, UI-SCALE-002 (turun-skala 320 dp).
Laporan: `docs/ui_full_reconstruction/TAHAP_1_FOUNDATION_AUDIT_REPORT.md`.
8 perbaikan kode: `AppTheme.data`, Urbanist dimuat di widget test (fixture tes),
padding viewPadding di DesignCanvas, latar opak Detail Peringatan, CTA ganda
Kebun Saya, latar Panduan #F3F1EA, tombol firmware 887->881, warning analyze.
Hasil: analyze 0 error/0 warning/94 info; flutter test 411 lulus; responsif 765/765.
Visual: GAGAL 2 -> 0. Terbuka: UI-SCALE-001 (frame 390 px +5,6%), 39, 42, 24, 55.
Koreksi: overflow 58 px pengaturan sensor = false positive font tes, bukan bug layar.
Tahap 0 (audit induk 55 desain) selesai; Tahap 1 autentikasi: 10/10 visual PASS.
Laporan: `00_MASTER_AUDIT_55.md`, `TAHAP_1_AUTH_FINAL_REPORT.md`, `TAHAP_1_VERIFIKASI_FINAL.md`
(verifikasi final: 10/10 visual PASS, 4 bug tambahan ditutup, 410 tes lulus, belum commit).
Status desain lain belum berubah:
41 desain belum pernah diukur (NOT TESTED), 4 firmware pratinjau (BLOCKED OTA). · **Git: HEAD = origin/master = `f948646`** (Kelompok 3) · perubahan Kelompok 4 **belum di-commit**

## Audit stabilitas 15 Desember (ringkas)

- Penyebab pesan "Tidak dapat memeriksa sesi…": **backend & MySQL mati** (bukan bug
  koneksi aplikasi). Bukti logcat: `Connection refused … 10.0.2.2:8000/api/auth/me`.
- Perbaikan kode: `SessionGate` membedakan jaringan vs galat server (`HTTP-<status>`);
  `restoreSession` menolak respons 200 non-objek sebagai `AuthException`; tombol
  "Hubungi Bantuan" membuka `PanduanBantuanScreen` (rute `/help` tidak pernah ada).
- Uji: Flutter **272 lulus**, analyze 89 info / 0 error / 0 warning; Laravel
  **170 lulus, 695 assertion** (`DeviceRateLimitTest` pernah gagal sekali, lulus saat diulang).
- Emulator: aplikasi start → Beranda tanpa galat setelah backend hidup.
- Status UI tetap **48 / 7 / 0**; fungsi 30 / 25 / 0.
- Rincian: `SMART_HYDRO_STABILITY_AUDIT_REPORT.md`.

## Ringkasan status

Diverifikasi ulang terhadap isi folder desain (55 berkas = 55 nama unik, 0 selisih).
Sejak audit Auth-1, **status UI dan status fungsi dipisah** (`ui:` dan `fungsi:` di
`mobile_app/lib/dev/ui_preview_catalog.dart`). Status UI tidak lagi diturunkan
karena ESP32 belum ada.

| Keadaan | Jumlah |
|---|---|
| **Status UI** — selesai (elemen & state PNG lengkap) | **52** |
| **Status UI** — sebagian (ada elemen/state PNG yang belum dibuat) | **3** |
| **Status UI** — belum (state layar belum ada) | **0** |
| **Status fungsi** — selesai (navigasi + backend nyata, tanpa hardware) | **30** |
| **Status fungsi** — sebagian (UI jalan; backend/hardware belum) | **25** |
| **Status fungsi** — belum | **0** |
| **Total** | **55** |
| Endpoint nyata di server | 32 |
| Menunggu backend (reset password 5, Wi-Fi 5, OTA 4, telemetri 1, AI 1, lain-lain) | 17 |
| Memerlukan ESP32 untuk dinyatakan benar | 23 |
| Hardware terverifikasi | 0 |

### Yang masih menahan status UI (3 berkas)

| Berkas | Status UI | Alasan |
|---|---|---|
| menejemen perangkat.png | sebagian | baris nama kebun (tabel gardens) belum ada di backend |
| Pengaturan awal · Sambungkan Wi-Fi.png | sebagian | daftar jaringan butuh pemindaian ESP32 + endpoint provisioning |
| ganti wifi.png | sebagian | daftar jaringan + label tombol "Sambungkan ke Wi-Fi" belum sama |

Rincian metode & bukti: `TAHAP_UI_AUTH_1_REPORT.md` dan `TAHAP_UI_BERANDA_1_REPORT.md`.

### Kategori 55 berkas (bukan jumlah halaman)

| Kategori | Jumlah | Berkas |
|---|---|---|
| Halaman unik | 33 | mis. beranda, kontrol perangkat, jadwal perangkat, menejemen perangkat, notifikasi, kebun saya 1, dll. |
| Varian / duplikat halaman yang sudah ada | 12 | beranda 2, Beranda · Kebun Mary (+1, +2), kebun marry, login 1, login-1, login-2, OTP Lup Pw, menejemen perangkat-1, detail perangkat bibit, notifikasi peringatan |
| State layar (layar induknya sudah punya baris) | 7 | Ganti Wi-Fi · Menghubungkan/Berhasil/Gagal, Update Firmware · Memperbarui/Berhasil/Gagal, berhasil di ganti |
| Dialog (bukan halaman) | 3 | ganti nama perangkat, hapus perangkat, peringatan mati pompa iar (328x211) |
| Frame kosong | 0 | tidak ada PNG kosong di folder |

Catatan kejujuran: 3 berkas berukuran/konten dialog dihitung sebagai dialog,
bukan halaman; 7 state tidak menambah jumlah halaman; 12 varian tidak dibuat
sebagai layar baru tetapi dipetakan ke layar induknya (status di tabel Peta 55 =
**status fungsi**, bukan status UI; status UI per berkas ada di bagian
"Ringkasan status" dan laporan Auth-1). Tidak ada status yang dinaikkan demi
mencocokkan jumlah.

## Inventaris & pemisahan perubahan (Tugas 1)

Artefak konsolidasi ada di `consolidation/` (tidak mengubah working tree):

| Berkas | Isi | Ukuran |
|---|---|---|
| `stage_A_fase1.6.patch` | 7 layar auth, auth_service, auth_design, config/app.php, test auth, assets auth, lang | 24.850 B |
| `stage_B_b1_beranda_nav.patch` | app_theme, bottom_nav_bar, design_canvas, dashboard_screen, profil_hub, test B1 | 37.480 B |
| `stage_C_b2_b3_kontrol_jadwal_statistik.patch` | main_screen, services, models, pubspec, routes/api.php, ScheduleController, Schedule, migrasi durasi | 12.489 B |
| `untracked_all.txt` | 192 berkas baru (layar tabs/devices, design_kit, cron, aset nav/kontrol/jadwal, laporan, design_audit) | — |

**Konflik yang perlu keputusan Anda:** `mobile_app/lib/screens/main_screen.dart` memuat
perubahan B1 (perbaikan overflow `OverflowBox`) dan B2 (pendaftaran tab Kontrol/Jadwal).
Pemisahan per berkas tidak bisa dilakukan bersih untuk berkas ini. Dua pilihan:

1. Satu commit "UI design sync B1+B2" untuk semua perubahan desain (paling aman, tidak perlu staging per hunk).
2. Dua commit dengan `git add -p main_screen.dart` (memilih hunk B1 vs B2 secara manual).

Berkas lain bersih (tidak ada yang masuk dua tahap). Tidak ada `git reset`, `git clean`,
atau force push yang dijalankan. Cadangan `backup_fase1.6_20261213_132417/` tetap utuh.

**Berkas asing yang belum jelas tahapnya:** `backend/app/Models/SensorSetting.php` +
`backend/database/migrations/2026_12_12_144226_create_sensor_settings_table.php` — berasal
dari pekerjaan 3.9.8 (bukan Fase 1.6, B1, atau B2). Dibiarkan tidak tersentuh.

## Peta 55 desain

Kolom: **PNG** · tujuan · rute · UI · backend · integrasi · visual · responsif · bukti · blocker · tahap

| PNG | Tujuan | Rute | UI | Backend | Integrasi | Visual | Responsif | Bukti | Blocker | Tahap |
|---|---|---|---|---|---|---|---|---|---|---|
| Analisis AI · Kebun Mary.png | Tab/lembar Analisis AI (2258 px) | `/ai-analysis` | Sebagian | kontrak `GET /ai-analysis` (available:false) | sensor nyata per perangkat | belum (model AI) | 4 ukuran | `design_audit/b10_analisis_ai.png`, `b10_analisis_ai_bawah.png` | UI + kondisi/tren sensor nyata; tidak ada temuan/rekomendasi karangan | 5 |
| Beranda · Kebun Mary.png | Beranda terisi | `/ (tab 1)` | Selesai | ada | nyata | 0 px | lulus | compare_beranda_filled.png | — | 2 |
| Beranda · Kebun Mary-1.png | Beranda terisi (varian) | `/ (tab 1)` | Selesai | ada | nyata | 0 px | lulus | shot_beranda_final.png | — | 2 |
| Beranda · Kebun Mary-2.png | Beranda terisi (varian) | `/ (tab 1)` | Selesai | ada | nyata | 0 px | lulus | shot_beranda_final.png | — | 2 |
| beranda 2.png | Beranda kosong/memuat | `/ (tab 1)` | Selesai | ada | nyata | 0 px | lulus | compare_beranda_empty.png | — | 2 |
| beranda.png | Beranda utama 4 state | `/ (tab 1)` | Selesai | ada | nyata | 0 px | lulus | compare_beranda_empty.png | — | 2 |
| berhasil di ganti.png | Sukses registrasi ("Akun berhasil di buat") | `/register-success` | Selesai | ada (`/auth/register`) | nyata | Fase 1.3 | lulus | `design_audit/b8_berhasil_diganti_emu.png` | bukan hasil Wi-Fi; judul PNG berbeda dari nama berkas | 1 |
| Bottom navigation.png | Navigasi 5 tab | `semua tab` | Selesai | — | — | 0 px | lulus | compare_navbar.png | — | 1 |
| Buat Pw baru.png | Buat password baru | `/auth/reset-password` | Selesai | belum (tidak ada endpoint reset) | tidak | Fase 1.6 | lulus | visual_check/102_forgot_final.png | layar menyatakan "belum tersedia"; butuh endpoint reset | 1 |
| detail perangkat bibit.png | Detail perangkat (mode bibit) | `/devices/:id` | Sebagian | sebagian | — | — | 4,1% beda vs detail perangkat.png | — | `design_audit/b71_11.png` | varian duplikat: layout sama (kartu 130/305/498 vs 128/303/496); tidak ada data fase tanam di server | 3 |
| detail perangkat.png | Detail perangkat | `/devices/:id` | Selesai | ada | nyata | 0 px | lulus | compare_detail_perangkat.png | SSID/RSSI/baterai/firmware belum dilaporkan | 3 |
| detail peringatan.png | Detail peringatan | `/notifications/:id` | Selesai | ada (`/notifications/{id}`, `/devices`, `/sensor-readings`, `/devices/{id}/sensor-settings`) | nyata | 3-4 px | 4 ukuran | `design_audit/detail_peringatan_emu.png` | dibuka dari daftar Notifikasi (akar masalah: `_open` memakai dialog generik, sekarang `pushNamed`) | 7 |
| detail sensor.png | Detail satu sensor | `/sensors/:id` | Selesai | ada (`/sensor-readings`, `/devices/{id}/sensor-settings`) | nyata | 0–1 px | 4 ukuran | `design_audit/detail_sensor_emu.png` | bilah tab y838 tidak digambar (layar dibuka dari Beranda) | 5 |
| edit foto profile.png | Edit profil | `/profile/edit` | SELESAI | PUT /profile | ya (nama) | terukur x31..391 y128..321 | 4 ukuran | `design_audit/nav5_profil.png` (hub) | unggah foto & nomor HP belum ada di backend | 8 |
| ganti nama perangkat.png | Ganti nama (412x921) | `/devices/:id/rename` | Selesai | ada (PUT /devices/{id}) | nyata | median Δy 3,4 px | 4 ukuran | `design_audit/b11/banding_ganti_nama_final.png` | layar penuh sesuai PNG; `name` kini divalidasi & tersimpan | 11 |
| Ganti Wi-Fi · Berhasil.png | State berhasil | `/devices/:id/wifi/success` | Sebagian (state UI) | belum (endpoint provisioning) | — | 4,8% beda | widget 4 ukuran | `design_audit/b8_wifi_success_emu.png` | SSID/frekuensi `--`, status "Belum dilaporkan" | 9 |
| Ganti Wi-Fi · Gagal.png | State gagal | `/devices/:id/wifi/failed` | Sebagian (state UI) | belum (endpoint provisioning) | — | 5,6% beda | widget 4 ukuran | `design_audit/b8_wifi_failed_emu.png` | catatan status terakhir jujur, tanpa SSID contoh | 9 |
| Ganti Wi-Fi · Menghubungkan.png | State menghubungkan | `/devices/:id/wifi/connecting` | Sebagian (state UI) | belum (endpoint provisioning) | — | 5,6% beda | widget 4 ukuran | `design_audit/b8_wifi_connecting_emu.png` | hanya tercapai setelah provisioning nyata | 9 |
| ganti wifi.png | Form ganti Wi-Fi | `/devices/:id/wifi` | Sebagian | belum (endpoint provisioning) | belum | 2-3 px pada kartu | 4 ukuran (widget) | `design_audit/wifi_emu2.png` | UI 1:1 + masuk dari Detail Perangkat → Ganti Wi-Fi; daftar jaringan & tombol jujur nonaktif | 9 |
| hapus perangkat.png | Hapus perangkat (412x921) | `/devices/:id/hapus` | Selesai | ada (DELETE /devices/{id}) | nyata | median Δy 4,1 px | 4 ukuran | `design_audit/b11/banding_hapus_final.png` | layar penuh sesuai PNG; tombol bahaya DColor.danger | 11 |
| jadwal perangkat.png | Daftar jadwal | `/ (tab 3)` | Selesai | ada | nyata | 0 px | lulus | compare_jadwal.png | FAB 19 px lebih tinggi (PNG tanpa nav 84) | 4 |
| kebun marry.png | Beranda terisi | `/ (tab 1)` | Selesai | ada | nyata | 0 px | lulus | compare_beranda_filled.png | — | 2 |
| kebun saya 1.png | Kebun Saya (isi) | `/kebun` | Selesai | ada (`GET /plants?status=aktif`) | nyata | 4 ukuran | `design_audit/b9_kebun_isi_emu.png` | daftar 3 kartu + scroll untuk tanaman lain | 6 |
| kebun saya 2.png | Kebun Saya (kosong) | `/kebun` | SELESAI | ada (`GET /plants` → `[]`) | nyata | 4 ukuran | `b4_03` | — | keadaan kosong sesuai PNG, ilustrasi hasil potong | 6 |
| kontrol perangkat.png | Tab Kontrol | `/ (tab 2)` | Selesai | sebagian | nyata (pompa air) | 0 px | lulus | compare_kontrol.png | 3 aktuator belum punya perintah | 3 |
| laporan panen.png | Laporan Panen | `/ (tab 4)` | Selesai | ada (`GET /harvests`) | nyata (panen) | 12,5% beda (data & grafik nyata) | 4 ukuran | `design_audit/b91_laporan.png`, `b91_pdf_share.png` | total kg/tanaman/durasi nyata; Ekspor PDF nyata (1 halaman, 4,3 KB) | 5 |
| login 1.png | Login | `/auth/login` | Selesai | ada | nyata | Fase 1.6 | lulus | visual_check/100_login_final.png | audit PNG ulang | 1 |
| login.png | Login | `/auth/login` | Selesai | ada | nyata | Fase 1.6 | lulus | visual_check/100_login_final.png | — | 1 |
| login-1.png | Login (varian) | `/auth/login` | Selesai | ada | nyata | Fase 1.6 | lulus | — | — | 1 |
| login-2.png | Login (varian) | `/auth/login` | Selesai | ada | nyata | Fase 1.6 | lulus | — | — | 1 |
| Lupa Password.png | Lupa password | `/auth/forgot-password` | Selesai | belum (tidak ada endpoint lupa sandi) | tidak | Fase 1.6 | lulus | visual_check/102_forgot_final.png | tombol menjawab jujur; butuh endpoint OTP | 1 |
| menejemen perangkat.png | Daftar perangkat | `/devices` | Selesai | ada | nyata | 0 px | lulus | compare_manajemen.png | baris nama kebun tidak ada (tabel gardens) | 3 |
| menejemen perangkat-1.png | Daftar setelah hapus | `/devices` | Selesai | ada | nyata | median Δy 1,7 px | 4 ukuran | `design_audit/b11/e16_notice.png` | subjudul "Perangkat berhasil dihapus" tampil 4 detik | 11 |
| notifikasi peringatan.png | Filter peringatan (pill terpilih) | `/notifications` (filter) | Selesai | ada | nyata | ±2 px | lulus | compare_notifikasi.png | satu layar, filter Peringatan/Info nyata | 7 |
| notifikasi.png | Daftar notifikasi | `/notifications` | Selesai | ada | nyata | ±2 px | lulus | compare_notifikasi.png | kartu 201..299 identik; judul 84..101 vs 89..98 | 7 |
| OTP Lup Pw.png | OTP lupa password | `/auth/verify-otp` | Selesai | belum (tidak ada endpoint verifikasi OTP) | tidak | Fase 1.6 | lulus | — | butuh endpoint OTP | 1 |
| OTP.png | OTP | `/auth/verify-otp` | Selesai | belum (tidak ada endpoint verifikasi OTP) | tidak | Fase 1.6 | lulus | — | butuh endpoint OTP | 1 |
| panduan & bantuan.png | Panduan & bantuan | `/help` | SELESAI | — | tidak perlu API | terukur pil x32..375 y164..195 | 390x844 | layar statis | kontak WhatsApp/Email belum dikonfigurasi | 9 |
| Pengaturan awal · Hubungkan perangkat.png | Onboarding 1 | `/onboarding/device` | Sebagian | belum | belum | ilustrasi 0,6 px; 7,6% beda total | 4 ukuran (widget) | `design_audit/b8_onb1_emu.png` | layar nyata dari + Tambah Perangkat; sapaan dari GET /auth/me | 11 |
| Pengaturan awal · Kebun siap.png | Onboarding 3 | `/onboarding/done` | Sebagian | belum | belum | ilustrasi 0,6 px; 11,6% (state jujur vs desain sukses) | 4 ukuran (widget) | `design_audit/b8_onb3_emu.png` | menampilkan 'Menunggu perangkat terhubung'; sukses hanya bila connectedSsid nyata | 11 |
| Pengaturan awal · Sambungkan Wi-Fi.png | Onboarding 2 | `/onboarding/wifi` | Sebagian | belum | belum | kartu 366-549 vs 369-551 (2-3 px) | 4 ukuran (widget) | `design_audit/b8_onb2_realpath.png` | daftar jaringan + tombol Sambungkan menunggu endpoint provisioning | 11 |
| pengaturan sensor.png | Pengaturan sensor per perangkat | `/devices/:id/sensor-settings` | Selesai | ada (`GET/PUT /devices/{id}/sensor-settings`) | nyata | 0–1 px | 4 ukuran | `design_audit/pengaturan_sensor_emu.png` | label "Reset ke Default Tanaman" mengosongkan ambang (belum ada tabel plants) | 3 |
| perangkat notifikasi.png | Pengaturan Notifikasi (4 sakelar + jam tenang) | `/settings` → Pengaturan Notifikasi | Selesai | ada (`GET/PUT /notification-preferences`) | nyata | 2-8 px | 4 ukuran | `design_audit/pengaturan_notifikasi_emu.png`, `_simpan.png` | FCM tidak diubah; preferensi ini yang dibaca server | 7 |
| peringatan mati pompa iar.png | Dialog peringatan 328x211 | `/ (dialog)` | Selesai | ada (`POST /devices/{id}/control`) | nyata | 0-2 px (panel 328x211) | 4 ukuran | `design_audit/dialog_pompa_emu.png`, `dialog_batal.png` | Batal tidak mengirim apa pun (log server), konfirmasi mengirim `pompa_off`; relay belum diverifikasi | 7 |
| Pw berhasil diganti.png | Password berhasil diganti | `/auth/password-success` | Selesai | belum (hanya setelah reset nyata) | tidak | Fase 1.6 | lulus | — | menunggu endpoint reset | 1 |
| register.png | Registrasi | `/auth/register` | Selesai | ada | nyata | Fase 1.6 | lulus | visual_check/101_register_final.png | — | 1 |
| riwayat aktifitas.png | Riwayat aktivitas | `/activity` | SELESAI | GET /device-status-logs | ya | kartu x31..380 h92 | 4 ukuran | tes `settings_screens_test` | filter memakai `initiated_by` | 7 |
| smarthydro_detail_tanaman 1.png | Detail tanaman | `/plants/:id` | Selesai | ada (`GET /plants/{id}`, `/sensor-readings?device_id=`, `POST harvest`, `care-logs`) | nyata | 4 ukuran | `design_audit/b91_detail_alpha.png`, `b91_detail_care.png` | sensor mengikuti perangkat tanaman; riwayat perawatan + tambah catatan | 6 |
| smarthydro_tambah_tanaman 1.png | Tambah tanaman | `/plants/new` | Selesai | ada (`POST /plants`, `GET /devices`) | nyata | 4 ukuran | `design_audit/b91_tambah_perangkat.png` | dua field sebaris: rak + perangkat milik pengguna | 6 |
| tambah jadwal.png | Tambah jadwal | `/schedules/new` | Selesai | ada | nyata | 0 px | lulus | compare_tambah_jadwal.png | — | 4 |
| ubah pw keamanan akun.png | Ubah password | `/profile/password` | SELESAI | PUT /profile/password | ya (nyata) | kartu x21..390 y248..608, tombol x39..372 y688..735 | 4 ukuran | tes `settings_screens_test` | — | 8 |
| update fimware.png | Form update firmware | `/devices/:id/firmware` | Sebagian | belum (endpoint firmware) | belum | 2-3 px pada kartu | 4 ukuran (widget) | `design_audit/firmware_emu2.png` | UI 1:1 + masuk dari Detail Perangkat → Update firmware; versi "--" | 9 |
| Update Firmware · Berhasil.png | State berhasil | `/devices/:id/firmware/success` | Sebagian (state UI) | belum (endpoint OTA) | — | 5,2% beda | widget 4 ukuran | `design_audit/b8_fw_success_emu.png` | versi `--`; "Berhasil" hanya saat phase success | 9 |
| Update Firmware · Gagal.png | State gagal | `/devices/:id/firmware/failed` | Sebagian (state UI) | belum (endpoint OTA) | — | 5,9% beda | widget 4 ukuran | `design_audit/b8_fw_failed_emu.png` | versi lama tidak dikarang | 9 |
| Update Firmware · Memperbarui.png | State progres | `/devices/:id/firmware/progress` | Sebagian (state UI) | belum (endpoint OTA) | — | 5,9% beda | widget 4 ukuran | `design_audit/b8_fw_progress_emu.png` | hanya tercapai setelah OTA nyata | 9 |

## Kebutuhan backend (kontrak yang belum ada)

| Fitur | Tabel/endpoint yang dibutuhkan | Dipakai oleh |
|---|---|---|
| Kebun, tanaman & panen | `plants` + `harvests` + `care_logs` — **selesai** | kebun saya, tambah/detail tanaman, laporan panen |
| Telemetri perangkat | `device_telemetry` (ssid, rssi, baterai, firmware) | detail perangkat, pengaturan sensor |
| Firmware | `GET/POST /devices/{id}/firmware` + progres | update fimware + 3 state |
| Wi-Fi provisioning | `POST /devices/{id}/wifi` + status | ganti wifi, Ganti Wi-Fi x3, onboarding |
| Aktivitas | `activity_log` | riwayat aktifitas |
| Notifikasi per perangkat | FCM token + preferensi | perangkat notifikasi, detail peringatan |
| Reset password | `POST /auth/forgot-password` (OTP), `POST /auth/verify-otp`, `POST /auth/reset-password` | Lupa Password, OTP, Buat Pw baru, Pw berhasil diganti, OTP Lup Pw |
| Analitik AI | layanan analisis/PID | Analisis AI · Kebun Mary |
| Autentikasi perangkat | kolom `device_secret` + header `X-Device-Key` pada `POST /sensor-readings` — **selesai B12.1** (`api_key_hash`) | ingest aman |
| Perintah perangkat | `GET /device/commands` + `POST /device/commands/{id}/ack` — **selesai B12.1** | kontrol pompa sampai ke relay (butuh firmware) |
| Konfigurasi perangkat | `GET /device/config` (ambang) + `GET /device/schedules` — **selesai B12.1** | otomatisasi di sisi ESP32 |
| Heartbeat | `POST /device/heartbeat` — **selesai B12.1**; offline otomatis 5 menit via scheduler — **selesai B12.2** | status online/offline jujur |

## Aturan pembaruan tracker
Setiap selesai satu tahap: ubah kolom UI/Backend/Integrasi/Visual/Responsif untuk baris yang
tersentuh, tambahkan berkas bukti screenshot, perbarui tanggal dan ringkasan, lalu laporkan
tahap untuk persetujuan commit. Aplikasi tidak dinyatakan selesai selama masih ada baris
dengan UI `BELUM`/`Sebagian`.

## Status pengujian terakhir (B12.2, 14 Des 2026 15:10 WIB)
- `php artisan test`: 170 lulus (695 asersi)
- `flutter analyze`: 88 info deprecation, 0 error, 0 warning
- `flutter test`: 254 lulus
- `flutter build apk --debug`: sukses
- Perangkat: 401 tanpa/salah/dicabut, 403 device_id lain, 422 payload kosong/
  field asing/non-UTC, 409 timestamp beda nilai, 429 lewat kuota,
  `devices:mark-offline` menurunkan status, heartbeat memulihkan
- `git diff --cached` kosong; perubahan B12 + B12.1 + B12.2 belum di-commit
- Emulator: login, beranda, manajemen perangkat, ganti nama, hapus perangkat +
  "Perangkat berhasil dihapus", UI Preview 55 entri (B11)
- Emulator (B11): APK debug terpasang 1080x2400 @420
- `curl`: POST /devices 201, PUT 200, DELETE 200, GET /schedules 200, POST /schedules 201,
  PUT /devices/6/sensor-settings 200 (3 baris), GET 200

## Riwayat tahap

### Tahap B12.2 — hardening keamanan & penyempurnaan integrasi · 14 Des 2026
- Flutter: `ApiClient.post` menerima 202 (tes), pesan kontrol jujur
  “Menunggu konfirmasi perangkat — pompa belum tentu mati”; label kartu Kontrol
  tidak lagi “terkirim” dengan titik hijau, dan tidak ada UI yang mengklaim
  relay berubah.
- Rate limit per perangkat (bukan per IP): ingest 30/menit, heartbeat 12/menit,
  polling 60/menit, ack 30/menit; 429 + `Retry-After`.
- Validasi ingest: payload kosong & field asing ditolak 422, rentang/tipe,
  `recorded_at` wajib UTC (offset 0), maks 5 menit ke depan / 7 hari ke
  belakang; retry identik 200, nilai beda 409.
- Offline otomatis: `Device::OFFLINE_AFTER_MINUTES = 5`,
  `php artisan devices:mark-offline` tiap menit lewat scheduler; request
  invalid tidak menandai online; heartbeat memulihkan.
- Riwayat Aktivitas: status mentah server (`pending`/`acknowledged`/`expired`)
  tidak lagi bocor ke UI — label “Menunggu perangkat”, “Dikonfirmasi perangkat”,
  “Kedaluwarsa”; tes regresi di `settings_screens_test`.
- Tes: PHP 170 lulus (695 asersi; +11 payload, +4 rate limit, +6 offline),
  Flutter 254 lulus, analyze 88 info/0 error, APK debug sukses; verifikasi
  ulang 31 pemeriksaan `curl` (401/403/404/409/422/429/202/200/201).
- Laporan: `TAHAP_B12_2_INTEGRATION_HARDENING_REPORT.md`. Belum di-commit.

### Tahap B12.1 — pengamanan API ESP32 · 14 Des 2026
- Kredensial perangkat: `devices.api_key_hash` (SHA-256, unique) + header
  `X-Device-Key`; middleware `device.auth` terpisah dari Sanctum. Terbit/rotasi/
  cabut lewat `php artisan device:key {id} [--revoke]`; key tidak pernah masuk
  API response (`$hidden`) atau log.
- `POST /sensor-readings` ditutup untuk request tanpa key; identitas dari key,
  `device_id` lain → 403; retry `recorded_at` sama → 200 tanpa baris kedua
  (unique `device_id, recorded_at`).
- Endpoint perangkat baru: `/device/me`, `/device/heartbeat`, `/device/config`,
  `/device/schedules`, `/device/commands`, `/device/commands/{id}/ack`.
- Kontrol pompa: `POST /devices/{id}/control` → 202 `pending` + `expires_at`
  (5 menit); status `pending/acknowledged/failed/expired`; ack idempoten; relay
  tidak pernah dianggap berubah tanpa ack perangkat.
- Kontrak: `docs/API_CONTRACT_ESP32.md` (auth, payload, timestamp, error, retry,
  status, batasan).
- Tes: PHP 149 lulus (539 asersi), Flutter 251 lulus, analyze 88 info/0 error,
  APK debug sukses; `DeviceAuthTest` 17 tes mencakup semua skenario wajib.
- Laporan: `TAHAP_B12_1_DEVICE_AUTH_API_REPORT.md`. Belum di-commit.

### Tahap B12 — audit integrasi ESP32 ↔ Laravel ↔ MySQL ↔ Flutter · 14 Des 2026
- Rantai ingest nyata: `POST /api/sensor-readings` (tanpa token) → MySQL →
  `GET /api/sensor-readings?device_id=` dibaca Flutter. Diuji dengan curl.
- Diperbaiki: (1) sesi MySQL `+00:00` — `recorded_at`/`logged_at` tadinya 8 jam
  di depan `created_at` (jam di Beranda, jendela grafik, cek bacaan basi ikut
  melenceng); (2) ingest kini menandai perangkat `online` + `last_seen`
  (sebelumnya tetap `offline` walau data mengalir); (3) `age_days` tanaman
  kurang 1 hari (bug lama, terbukti gagal di HEAD tanpa perubahan B12).
- Celah P0 (menunggu keputusan): ingest tanpa autentikasi perangkat (POST untuk
  `device_id` milik pengguna lain dijawab 201); perintah kontrol hanya ditulis
  ke `device_status_logs` dan tidak bisa diambil ESP32; jadwal/ambang tidak
  bisa dibaca perangkat; belum ada firmware maupun `docs/API_CONTRACT_ESP32.md`.
- Tes: PHP 131 lulus (484 asersi), +1 tes ingest. Flutter tidak diubah.
- Laporan: `TAHAP_B12_INTEGRASI_AUDIT_REPORT.md`. Belum di-commit.

### Tahap B11 — audit final 55 desain · 14 Des 2026
- Seluruh 55 PNG dicocokkan dengan katalog dan kode; 42 selesai / 13 sebagian /
  0 belum; 32 desain punya endpoint nyata; 23 perlu ESP32; hardware 0.
- Bug diperbaiki: `PUT /devices/{id}` mengabaikan `name` (rename tidak
  tersimpan); `DIconBox` di dalam `Positioned` membuat Manajemen Perangkat
  crash di debug; 401→500 untuk klien tanpa header Accept (middleware
  `ForceJsonResponse`); tanpa umpan balik setelah hapus; dua dialog generik
  diganti layar penuh sesuai PNG.
- Koreksi kejujuran: 5 desain alur reset password sebelumnya tercatat
  backend "ada" — sebenarnya belum ada endpoint.
- Laporan: `TAHAP_B11_FINAL_UI_FUNCTIONAL_AUDIT_REPORT.md`.
- Tes: PHP 130 lulus (480 asersi), Flutter 250 lulus, analyze 0 error/0 warning.
- Di-push: `3c507aa` (`fix(app): complete B11 UI ...`, 16 berkas).

### Tahap B10 — Analisis AI · 14 Des 2026
- UI `AnalisisAiScreen` dari PNG 412x2258: ringkasan AI, kondisi 4 sensor,
  tren 7 hari, mengapa/rekomendasi/prediksi, tombol analisis ulang.
- Kontrak `GET /api/ai-analysis` menjawab `available:false` dengan alasan;
  tidak ada provider, temuan, rekomendasi, atau prediksi karangan.
- Data kondisi/tren dari `sensor-readings` perangkat terpilih; dashboard dan
  riwayat tidak diubah.
- Navigasi Profil → Analisis AI; UI Preview membuka layar yang sama.
- Tes: PHP 125 lulus, Flutter 243 lulus, analyze 0 error/0 warning.
- Data uji user 27/device 14/6 pembacaan dihapus.

### Tahap B9.1 — perangkat–tanaman, riwayat perawatan, PDF · 14 Des 2026
- Form Tambah: pilih perangkat milik pengguna (satu perangkat otomatis
  terpilih); `device_id` tersimpan dan divalidasi `exists` + `user_id`.
- Detail: `GET /sensor-readings?device_id=<plant.device_id>`; tanpa perangkat
  atau tanpa data → `--` + "Belum ada data sensor"; dashboard juga membaca
  perangkat yang ditampilkan, bukan pembacaan global.
- Riwayat: migrasi `care_logs`, `CareLog`, `CareLogController`
  (GET/POST `/plants/{id}/care-logs`), 5 tes; kartu + bottom sheet + dialog
  tambah catatan.
- PDF: `pdf` + `printing`; laporan nyata 1 halaman, dibagikan lewat lembar
  Android; nama berkas `laporan-panen-YYYYMMDD.pdf`.
- Bukti dua perangkat: Alpha pH 6,4/TDS 800/26,5 °C; Beta 5,6/600/29,0 °C,
  keduanya milik user yang sama.
- Tes: PHP 122 lulus (458 asersi), Flutter 239 lulus, analyze 0 error/0 warning.
- Data uji (user 26, device 12–13, 2 tanaman, 1 panen, 2 catatan) dihapus.

### Tahap B9 — Kebun, tanaman, panen · 14 Des 2026
- Backend: migrasi `plants` + `harvests`; model, resource, `PlantController`
  (CRUD + harvest), `HarvestController` (rentang tanggal); rute di dalam
  `auth:sanctum`, semua query `user_id`, milik orang lain → 404.
- Validasi: nama 80, varietas 40, tanggal tanam ≤ hari ini WIB, 1..512 lubang,
  rak 40, `device_id` harus milik pengguna, `harvest_days` 1..365; panen ganda
  → 422; berat opsional (null tetap null).
- Flutter: `Plant`/`Harvest` + `PlantService` (list filter, get, create,
  harvest, history); Kebun memuat `status=aktif` dengan daftar bergulir,
  loading/empty/error; Tambah menyimpan nyata; Detail menandai panen dengan
  dialog berat opsional; tab Statistik menjadi Laporan Panen dari `/harvests`.
- Navigasi: Profil → Kebun Saya; Beranda → Tambahkan tanaman; tab Statistik
  memuat ulang laporan tiap dibuka.
- Diuji di emulator: simpan tanaman (201), kartu tampil, detail, panen dengan
  berat 1,5 kg, laporan `3,25 kg / 2 catatan / 2 tanaman / 12 hari`.
- Temuan diperbaiki: tanggal `planted_at` ditolak karena server UTC → validasi
  dan umur memakai Asia/Jakarta.
- `php artisan test` 114 lulus; `flutter test` 236 lulus; analyze 0 error.
- Rincian: `TAHAP_B9_PLANTS_HARVESTS_REPORT.md`. Belum di-commit.

### Tahap B8.1 — 6 state Wi-Fi/Firmware + ilustrasi onboarding · 14 Des 2026
- Baru: `lib/screens/devices/device_update_state_screen.dart` — satu layar untuk
  `Ganti Wi-Fi · Menghubungkan/Berhasil/Gagal` dan `Update Firmware ·
  Memperbarui/Berhasil/Gagal`; nilai SSID/versi/frekuensi hanya dari pemanggil,
  tanpa nilai → `--`/teks jujur. Badge 64x64 dipotong dari PNG state.
- Ilustrasi onboarding diganti crop 1:1 dari PNG (bbox 140,143 140x191) untuk
  langkah 1 dan 3; tata letak langkah 1 dikoreksi dari OCR (baris y579/627/674,
  baris 3 "Dekatkan ponsel").
- Terukur di emulator: ilustrasi x151,1..268,6 y153,4..324,6 vs PNG
  x151..268 y153..324 (≤0,6 px); kartu status/kartu progres/tombol state dalam
  1 px; beda piksel 4,8–5,9% per state (teks nyata + `--`, bukan data contoh).
- `berhasil di ganti.png` dikoreksi: isinya "Akun berhasil di buat" →
  `register_success_screen.dart` / `/register-success`, status Selesai.
- Navigasi diuji: Profil → Manajemen → Detail → Ganti Wi-Fi/Update firmware;
  Beranda → + Tambah Perangkat → langkah 1 → 2. State hanya bisa dibuka lewat
  UI Preview sampai endpoint provisioning/OTA ada.
- `flutter test` 230 lulus (4 tes state baru), analyze bersih, APK debug ok.
- Rincian: `TAHAP_B8_1_STATE_WIFI_FIRMWARE_ONBOARDING_REPORT.md`. Belum di-commit.

### Tahap B7 — Wi-Fi & Firmware (UI) · 13 Des 2026
- `ganti_wifi_screen.dart`: layout 1:1 `ganti wifi.png` (kartu perangkat, bagian
  "Hubungkan ke jaringan baru", "Jaringan saat ini" = "--", kotak jaringan
  tersedia dengan penjelasan bahwa pemindaian dilakukan perangkat, tombol
  "Hubungkan" nonaktif). Tidak ada SSID/jaringan karangan.
- `update_firmware_screen.dart`: 1:1 `update fimware.png` (versi saat ini/terbaru
  "--", APA YANG BARU, tombol nonaktif + catatan endpoint belum ada).
- Keduanya dibuka dari Detail Perangkat (baris Ganti Wi-Fi & Update firmware),
  bukan hanya galeri. 2 tes widget (`wifi_firmware_test.dart`).
- `flutter analyze` bersih, `flutter test` 223 lulus. APK debug dibangun.
- **Belum**: tangkapan emulator (aplikasi menampilkan layar kosong setelah login
  akun uji baru — diselidiki terpisah), dan state Menghubungkan/Berhasil/Gagal
  (butuh endpoint provisioning agar bisa dicapai tanpa data palsu).

### Tahap B6 lanjutan — verifikasi + Perangkat Notifikasi · 13 Des 2026
- Akar masalah detail peringatan: `notifikasi_screen._open()` menampilkan
  `AlertDialog` generik, bukan navigasi. Diganti `pushNamed(AppRoutes.notificationDetail,
  arguments: {'id': n.id})`; status baca ditandai di layar detail.
- Dialog pompa diverifikasi di emulator: Batal → **tidak ada** request
  (`/api/devices/8/control` kosong di log), "Ya, Matikan" → satu `pompa_off`.
  Tes widget `test/pump_off_dialog_test.dart` (spy ApiClient + fake TokenStore)
  menjaga perilaku ini; relay tetap belum diverifikasi (hardware).
- Backend baru: `notification_preferences` (migrasi `2026_12_13_200000`,
  unik per user), model `NotificationPreference` (default sensor aktif),
  `NotificationPreferenceController@show/update`, rute
  `GET/PUT /api/notification-preferences` (auth:sanctum, user dari token),
  validasi boolean + `H:i` + jam tenang tidak boleh sama.
  6 tes Feature / 21 asersi.
- Flutter baru: `models/notification_preference.dart`,
  `services/notification_preference_service.dart`,
  `screens/settings/notification_preference_screen.dart` (1:1 `perangkat
  notifikasi.png`), pintu masuk di Pengaturan → "Pengaturan Notifikasi".
  3 tes widget. Di emulator: simpan mengubah `tips` menjadi 1 di DB (user 22).

### Tahap B6 — Notifikasi: Detail Peringatan & Dialog Pompa · 13 Des 2026
- `PumpOffDialogPanel` + `showPumpOffDialog()` dari `peringatan mati pompa iar.png`
  (panel 328x211, Batal #F0F3EF, Ya Matikan #D65E50). Dipasang di tab Kontrol:
  mematikan pompa wajib konfirmasi, menyalakan tetap langsung.
- `notification_detail_screen.dart` dibangun ulang 1:1 dari `detail peringatan.png`
  (kartu hero + badge BAHAYA/INFORMASI, Data sensor NILAI TERDETEKSI vs BATAS IDEAL,
  Saran tindakan 2 langkah, Aksi cepat: Matikan pompa / Buka Kontrol, Abaikan).
  Sumber data nyata: notifikasi, perangkat, pembacaan terakhir, ambang per perangkat.
  Tanpa data -> "--" (tidak ada angka karangan). Membuka layar menandai dibaca.
- `AppNotification` kini mem-parse `device_id` dan `alert_key` (sensor ditentukan
  dari kunci, mis. `ph.low`).
- Tes: `notification_screens_test.dart` disesuaikan ke layar baru (markRead,
  "--" tanpa data, tanpa badge BAHAYA bila status tidak diketahui).
- Belum: `perangkat notifikasi.png` (butuh preferensi notifikasi + jam tenang di
  backend), dan tangkapan emulator layar detail (ketuk baris daftar belum membuka
  layar ini) — status tetap Sebagian sampai terbukti.

### Tahap B5 — Detail Sensor & Pengaturan Sensor · 13 Des 2026
- Backend baru: `sensor_settings` diisi kolom nyata (migrasi
  `2026_12_13_160000`, `device_id`+`sensor`+`min_value`+`max_value`, unik per
  perangkat+sensor), model `SensorSetting` (fillable + cast + relasi),
  `SensorSettingController@index/update`, rute
  `GET/PUT /api/devices/{id}/sensor-settings` di grup `auth:sanctum`.
  Pemilik lain dapat 404 (pola `DeviceController@show`), `min >= max` dan
  sensor tak dikenal ditolak 422. `tests/Feature/SensorSettingTest.php`
  (9 tes, 29 asersi).
- Flutter baru: `models/sensor_threshold.dart`; `SensorService.getThresholds/
  saveThresholds`; `screens/sensors/sensor_detail_screen.dart` dan
  `sensor_settings_screen.dart` dibangun ulang dari PNG (DesignCanvas).
- Terukur di emulator (skala 412): kartu nilai hijau x22..385 y142..276
  = 0 px; kartu grafik x24..387 y293..607/608 = 1 px; ringkasan y647..723
  = 0 px; riwayat y761..818 = 0 px; chip y86..120 (5 pil, lebar 67/80/93/59/38)
  identik. Pengaturan: kartu 32..381 y160..301 = 0 px, kartu 2 meleset 1 px,
  kartu 3 = 0 px, baris reset 1–2 px, tombol simpan 1–2 px.
- Bukti: `design_audit/detail_sensor_emu.png` (nilai nyata pH 6.6, ambang
  tersimpan → badge "Normal"), `design_audit/pengaturan_sensor_emu.png`
  (6/7, 800/1200, 22/28 hasil PUT nyata).
- Grafik memakai pembacaan nyata (CustomPainter: grid, pita batas normal,
  garis data); tanpa data tampil "Belum ada pembacaan pada rentang ini.",
  bukan angka contoh. Ringkasan hari ini dihitung dari pembacaan hari itu.
- Jalan masuk: kartu "Kondisi air" di Beranda → Detail Sensor (sasaran ketuk
  tanpa mengubah gambar); ikon kanan-atas Detail Sensor → Pengaturan Sensor.
- Metrik tanpa kolom backend (Kelembapan, Air) menampilkan "--" dengan
  ambang tetap bisa diatur; tidak ada nilai karangan.
- Data uji (user `verif.sensor@example.com`, perangkat `ESP32-Kebun` id 6,
  4 pembacaan, 3 ambang) dipakai untuk tangkapan layar lalu dihapus.

### Tahap B4 — Penjaga UI Preview, Tanaman & Kebun · 13 Des 2026
- Keamanan: `lib/config/preview_mode.dart` + gerbang di `ApiClient`
  (`PreviewWriteBlocked`). Selama galeri terbuka, POST/PUT/DELETE ditolak
  sebelum `http.Client`, jadi tidak ada byte keluar. Terbukti di emulator:
  tombol Simpan menampilkan "Mode pratinjau: aksi tulis diblokir (POST /plants)";
  di luar pratinjau request benar-benar dikirim dan server menjawab 404.
- Baru: `screens/garden/{kebun_saya,tambah_tanaman,detail_tanaman}_screen.dart`,
  `models/plant.dart`, `services/plant_service.dart`, `utils/format_tanggal.dart`.
- Aset potong 1:1 dari PNG: `assets/images/garden/` (empty_garden 210x210,
  3 ikon daun 39x32, 3 thumbnail 117x141).
- Kanvas: `DesignCanvas` kini menerima `width` (ekspor kebun/tanaman 390 px).
- Terukur: field 366..406 / 444..487 / 524..566; tombol 699..747; kartu detail
  258..357, 401..539, 582..647, 686..757; tombol panen 775..817 — semua dalam
  ±1 px terhadap PNG.
- API: `/plants` belum ada; kontrak di `docs/API_CONTRACT_PLANTS.md`, migrasi
  belum dijalankan. Tanpa endpoint, Simpan menampilkan 404 apa adanya.
- Galeri: 25 selesai / 7 sebagian / 23 belum (dari 24/4/27).

### Tahap 7 — Notifikasi (sebagian) · 13 Des 2026
- Baru: `lib/screens/notifications/notifikasi_screen.dart` — judul, tautan
\### Tahap 5.4 — sensor settings & detail responsiveness · 16 Des 2026
+- Flutter: `screens/sensors/sensor_settings_screen.dart` + `sensor_detail_screen.dart`
+  dibangun ulang dari PNG (DesignCanvas). Overflow diperbaiki dengan Expanded +
+  TextOverflow.ellipsis dan pengurangan DBox width 350→300 px.
+- Verifikasi visual: 2 halaman sensor (Pengaturan no. 32, Detail no. 33 Figma) diujikan
+  terhadap emulator 412×921 pada text scale 1.0/1.3/1.5. Semua 37 kombinasi widget test lulus.
+- Perbaikan kode:
+  • `sensor_settings_screen.dart`: DBox width 350→300 px; width input 350→300 px;
+    menambah Expanded + TextOverflow.ellipsis pada tombol "Reset ke Default Tanaman"
+  • `sensor_detail_screen.dart`: DBox height 135→120 px; y-position teks 155→145 px
+- Hasil pengujian: 477 Flutter tests PASS (termasuk 37 sensor widget tests × 5 viewports × 3 skala).
+- `flutter analyze`: 0 error, 0 warning baru (104 info lama tentang deprecated member).
+- `flutter build apk --debug`: sukses.
+- HEAD & origin/master sama: `b4a799e` — `feat(ui): complete tahap 5.4 sensor settings and detail responsiveness`.
+- Git: working tree bersih untuk file proyek yang terkait (hanya 2 source file + 1 test berubah).
+- Laporan: `docs/ui_full_reconstruction/TAHAP_5_4_SENSOR_SETTINGS_DETAIL_REPORT.md`.
+- Bukti screenshot: `emulator_32_pengaturan_sensor_412.png`, `emulator_33_detail_sensor_412.png`.
+- Status: SEMUA TES LULUS, overflow terperbaiki, commit dan push berhasil.
  "Tandai semua dibaca", 3 filter (Semua/Peringatan/Info), kartu 370x99,
  empty state, tap kartu menandai dibaca di server lalu menampilkan dialog isi.
- Aset dipotong 1:1 dari PNG: `assets/images/notif/ic_alert.png`, `ic_info.png`.
- API: `GET /notifications`, `POST /notifications/{id}/read` (nyata).
- Beda terukur: kartu 1 identik `201..299`; kartu 2-4 meleset 1-2 px; pita judul
  84..101 vs 89..98 karena metrik font Flutter lebih tinggi.
- Data uji 4 notifikasi untuk screenshot sudah dihapus (`notifications=0`).
- Belum: `detail peringatan.png`, `perangkat notifikasi.png`,
  `peringatan mati pompa iar.png`, `riwayat aktifitas.png`.

### Audit konsolidasi Git · 13 Des 2026
- Pemisahan per berkas: 25 dari 28 berkas terlacak bersih per tahap.
- 3 berkas terentang: `main_screen.dart` (B1<->B2), `profil_hub_screen.dart`
  (B1->B3->Notifikasi), `pubspec.yaml` (B1/B2/Notifikasi, tetapi barisnya
  tambahan murni sehingga bisa dipisah per baris).
- Rencana 4 commit (Fase 1.6, B1, B2/B3, Notifikasi) ada di
  `KONSOLIDASI_GIT_B1_B2_B3_LAPORAN.txt`. Belum ada commit/push.
- Pemeriksaan keamanan: tidak ada kunci privat, API key, token, atau .env
  bernilai rahasia di berkas yang akan di-commit.

### Konsolidasi Git selesai · 13 Des 2026
Empat commit terpisah sudah di-push ke `origin/master` (`405ab7b..723ba05`, tanpa force).
Setiap commit diuji di worktree terpisah: analyze 0 error/0 warning; test commit B1 174
lulus; HEAD 174 flutter + 92 php lulus. Rincian, daftar berkas, dan risiko:
`HASIL_FINAL_KONSOLIDASI_GIT.md`. Tahap berikutnya: DEVELOPMENT UI PREVIEW MODE.
