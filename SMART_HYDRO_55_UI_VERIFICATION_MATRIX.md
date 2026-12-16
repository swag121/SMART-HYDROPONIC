# SMART HYDRO — MATRIKS VERIFIKASI 55 DESAIN UI

Diperbarui: 16 Desember 2026 · HEAD `332a87d` (Tahap 5.1 di-push, Tahap 5.2 selesai belum di-commit) · TAHAP 0 audit induk selesai.

**Mulai TAHAP 0, sumber kebenaran status = `docs/ui_full_reconstruction/00_MASTER_AUDIT_55.md`.**
Matriks ini tetap dipertahankan untuk catatan per-desain, tetapi ID desain (`UI-AUTH-01` … `UI-NAV-01`), kolom Tahap,
dan status PASS/FAIL/BLOCKED/NOT TESTED yang berlaku ada di dokumen audit induk. Baris di bawah yang masih memakai
status lama ("selesai") tanpa bukti ukur piksel **tidak sah** sampai diverifikasi ulang di tahapnya masing-masing.

Kolom: PNG → halaman Flutter → cara membuka → status UI → status fungsi → status uji emulator → bukti screenshot → hasil banding visual → bug → kendala.
Status uji: PASS / FAIL / BLOCKED / NOT TESTED. Kelompok 1 (Beranda) dan Kelompok 2 (10 desain Perangkat & Onboarding) sudah diuji di emulator; 43 desain lain belum.

## TAHAP 5.2 — DETAIL & MANAJEMEN PERANGKAT (16 Des 2026)

Laporan: `docs/ui_full_reconstruction/TAHAP_5_2_DEVICE_MANAGEMENT_REPORT.md` · bukti: `evidence/tahap5_2/`.
**Belum di-commit (menunggu persetujuan).** Tahap 5.1 sudah di-push: commit `332a87d` (= origin/master).
- Entri 24 "Detail Perangkat", 27/28 "Manajemen Perangkat" lepas dari `DesignCanvas` → `DeviceFormScaffold`.
  Kartu status dirapikan (ikon 44 px + chip sebaris, nama/seri/status di bawah), kartu kebun `#E3EEE4`
  364×114 dengan statistik `N perangkat • X online • Y offline`, kartu catatan hijau, tombol tetap di y817
  termasuk varian satu perangkat (`menejemen perangkat-1.png`).
- Presisi: baris info 24 = 323,1/351,7/381,1/410,1 (desain 323/352/381/408); tombol 27 = 821,3 (817);
  catatan kaki 885,0..896,9 (885..896); kartu 27 pitch 177,4 (176). Tombol kembali ditambahkan pada 27
  (desain tidak punya; tanpa itu pengguna terkurung saat dibuka dari Profil) → judul bergeser ke x77.
- Jujur: nama kebun "belum tersedia" (tabel `gardens`), SSID/sinyal/baterai/firmware "Belum dilaporkan",
  `ID. #id` (desain memakai nomor seri alat yang tidak ada di backend).
- Tes 440 lulus (12 tes 5.2 baru), analyze 0 error/0 warning (101 info deprecated).
- Emulator + backend nyata: Beranda → Profil → Manajemen Perangkat → + Tambah Perangkat → kembali = PASS;
  akun uji belum punya perangkat → empty state jujur. Detail dengan data nyata BLOCKED (0 perangkat).
- BLOCKED: nama kebun; seri alat; sensor 32/33 belum punya pintu masuk di alur produksi.

## TAHAP 5.1 — REFLOW HAPUS & GANTI NAMA PERANGKAT (16 Des 2026)

Laporan: `docs/ui_full_reconstruction/TAHAP_5_1_DEVICE_REFLOW_REPORT.md` · bukti: `evidence/tahap5_1/`.
- Entri 26 "Hapus Perangkat" dan 25 "Ganti Nama Perangkat" lepas dari `DesignCanvas` → `DeviceFormScaffold`
  (Column + SingleChildScrollView + maxWidth 412). Huruf ukuran desain (25/24/16/15/13), tidak ada `Transform.scale`.
- Posisi isi vs PNG selisih ≤ 2 px (butir 26: 531,0/552,0/573,0/594,3 vs 531/552/573/594).
  Footer (tombol + tautan) sengaja −22 px agar tautan tidak masuk navigation bar Android.
- Elemen desain yang sebelumnya hilang kini ada: kartu bahaya #F9EAE5, ikon kiri (x53), ikon + warna
  catatan #F8EED8, pita info #E3EEE4 + ikon, kotak isian x38,9..372,7.
- 320 dp: judul tetap 17,9 px (dulu 13,9); 5 lebar × 3 skala teks tanpa overflow; keyboard 280 px aman.
- `flutter test` 428 lulus (5 tes 5.1 baru), `flutter analyze` 0 error/0 warning (100 info deprecated).
- UI-SCALE-002 tinggal 34 layar. Sisa: font Figma (BLOCKED), ikon peringatan 27×24 vs 28×32, pil header 55 layar.

## TAHAP 4 — PERANGKAT & ONBOARDING (16 Des 2026, 08:05)

Laporan: `docs/ui_full_reconstruction/TAHAP_4_DEVICE_ONBOARDING_REPORT.md`. **Belum di-commit (sesuai §J).**
- Tahap 3 sudah di-push: commit `c4a7976`, lokal = origin.
- Entri 24 "Detail Perangkat" kini membuka layar nyata (sebelumnya dialog placeholder): cocok 10% → 62%.
- Kartu Manajemen tidak lagi "Online" + "Belum pernah terhubung" (online → "Terhubung sekarang").
- Tautan bawah Hapus/Ganti Nama/Batal Wi-Fi/Update Firmware dinaikkan 16–22 px (frame Figma tanpa nav bar).
- Onboarding sudah jujur: "Menunggu perangkat terhubung", CTA nonaktif — dikunci tes.
- Tes 423 lulus (6 baru), analyze 0 error/0 warning. Sisa: 27/28 (nama kebun), 31 (daftar SSID), 33 (data sensor).

## TAHAP 3 — RESPONSIVITAS + BERANDA/KEBUN (16 Des 2026, 07:10)

Laporan: `docs/ui_full_reconstruction/TAHAP_3_DASHBOARD_GARDEN_REPORT.md`. **Belum di-commit (sesuai §J).**
- Reflow Registrasi (Column + scroll): label 347/431/517/595, kotak 368/452/538/618, footer 810 —
  persis desain; 320 dp tidak lagi mengecil 0,777; teks 1,5× tidak menabrak.
- Splash wordmark 339 → 351,7 px (desain 352); Login "Ingat saya"/"Lupa password?" → 557 (desain 557);
  subjudul Registrasi +11 px → +2 px.
- Beranda: semua nilai sensor dari API, `--`/`Belum ada data sensor` bila kosong; capture menunjukkan
  keadaan galat HTTP-503 (backend menjawab 503) → keadaan terisi BLOCKED (butuh data).
- Kebun kosong: 8/10 baris, dy 1,3 px; filter & cari jalan; satu CTA.
- Tes 417 lulus; analyze 0 error/0 warning. Sisa: UI-SCALE-002 (54 layar lain), 020, 022, 019, 39, 42, 24, 55.

## TAHAP 2 — PRESISI AUTENTIKASI + SKALA FRAME (16 Des 2026, 06:20)

Laporan: `docs/ui_full_reconstruction/TAHAP_2_AUTH_PRECISION_REPORT.md`.
- `DesignCanvas` kini `scale = min(lebar/lebarFrame, 1.0)` → frame 390/413/430 px tidak lagi
  diperbesar 5,6%; di Panduan selisih y turun dari +5…+12 px menjadi −2…+1 px, huruf seukuran desain.
- Registrasi: footer 802→805 (teks 811,4 vs desain 811); label/kotak/field/button dikunci tes.
- OTP: 6 kotak 52×56 jeda 66 (desain 53×57 jeda 65,3), y474; countdown & tombol sesuai.
- 6 tes regresi baru (`test/auth_precision_test.dart`). `flutter test` **417 lulus**;
  analyze 0 error/0 warning (95 info). Emulator: 5 layar di-capture ulang.
- Sisa: UI-AUTH-011 (wordmark splash), 019 (1,5× teks), 020 (hint=label), 021 (login ±6 px),
  UI-SCALE-002 (turun-skala 320 dp).

## TAHAP 1 — PERBAIKAN FONDASI UI (16 Des 2026, 05:40)

Laporan: `docs/ui_full_reconstruction/TAHAP_1_FOUNDATION_AUDIT_REPORT.md`.
8 perbaikan kode: `AppTheme.data` (tema satu sumber), Urbanist dimuat untuk semua widget test
(`test/flutter_test_config.dart`), padding bawah `DesignCanvas` = `viewPadding` (area gestur),
latar opak Detail Peringatan, CTA ganda Kebun Saya, latar Panduan `#F3F1EA`, tombol firmware
`887→881`, import tak terpakai dihapus. Bukti sebelum/sesudah: `docs/ui_full_reconstruction/evidence/tahap1_2/`.

- `flutter analyze`: **0 error, 0 warning**, 94 info. `flutter test`: **411 lulus** (dulu 410 + 1 gagal).
- Matriks responsif: **765/765** tanpa overflow.
- Visual: GAGAL **2 → 0**; SESUAI 12, SEBAGIAN 31, BUTUH DATA 8, TIDAK BISA DIBUKA 2, FRAME KOSONG 2.
- **Koreksi**: "pengaturan sensor overflow 58 px @320/1,3×" = false positive font tes, bukan bug layar.
- Terbuka: UI-SCALE-001 (7 layar ber-frame 390/413/430 px diskalakan +5,6% di 412 dp → perlu
  keputusan A/B/C), 39 (+34 px), 42 (dialog +344 px), 24 & 55 (tanpa preview), 8 layar BUTUH DATA.

## TAHAP 1 — AUDIT PENUH 55 UI (15 Des 2026, 22:15)

Laporan: `docs/ui_full_reconstruction/TAHAP_1_AUDIT_55_UI.md`. Semua **55 entri dibuka di emulator**
(`visual_check/tahap1_emu/`), teks dibandingkan lewat OCR, piksel lewat MAE/IoU, warna lewat
palet dominan. Kolom "Uji" dan "Banding visual" di tabel bawah **masih status Tahap 0** dan
tidak sah untuk 44 desain non-auth.

- Visual terukur: **SESUAI 12 · SEBAGIAN 29 · BUTUH DATA 8 · GAGAL 2 · TIDAK BISA DIBUKA 2 ·
  FRAME KOSONG 2**. GAGAL: `detail peringatan.png` (latar transparan/hitam),
  `kebun saya 2.png` (dua tombol Tambah Tanaman).
- Navigasi: **55/55 pop=1** untuk tombol kembali sistem (tes integrasi lulus).
- Responsif: 51 layar × 5 lebar (320/360/393/412/600) × 3 skala teks = 765 kombinasi,
  **1 overflow**: `pengaturan sensor.png` @320 dp skala 1,3 (58 px ke kanan).
- `flutter analyze`: 0 error, 1 warning, 94 info. `flutter test`: 410 lulus, 1 gagal (tes overflow baru).
- Fungsi: hardware 0 terintegrasi; endpoint OTP/reset, OTA, provisioning Wi-Fi, foto profil, nomor HP belum ada.


| # | PNG | Halaman Flutter | Cara membuka | UI | Fungsi | Uji | Bukti | Banding visual | Bug | Kendala |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Buat Pw baru.png | Buat Password Baru | UI Preview → Autentikasi | selesai | sebagian | PASS | t9_reset.png / evidence/05_reset_design_vs_app.png | judul y393 x76 w260 = PNG (0/0/0); body 2 baris 435-450 & 457-472 vs 435-451 & 460-475; tombol 647-693 vs 648-693; ilustrasi 93-357 = PNG | UI-AUTH-001 (judul 390->385, 28->29), -001b (kotak deskripsi 34->46, teks terpotong), weight body 600 | sisa: body baris 1 w322 vs 330 (mesin huruf Flutter vs Figma, -2,4%); label kolom +4/+5 px; penanda 'Belum tersedia di server' y715 (disengaja, backend belum ada) |
| 2 | login 1.png | Login (varian 1) | UI Preview → Autentikasi | selesai | selesai | PASS (visual) | g5_login_final.png / evidence/03_login_1_design_before_after.png (commit a3c6fbe) | tombol 600-657 x43-368 = PNG 601-657 x43-368; hint y403-414 = PNG; garis 'atau' 686-698 x46-365 = PNG; footer x75 | - (PASS valid, tidak diubah pada TAHAP 1) | sisa lama: hint +3 px, baris Google/Apple +4 px |
| 3 | login.png | — (frame kosong) | UI Preview → Login (dialog) | tidak ada isi | belum | PASS (frame kosong) | analisis warna: 412x917 hanya 1 warna #0C5A2E (377.804 px) | tidak ada UI untuk diukur | UI-AUTH-005: katalog dulu menandai selesai & membuka LoginScreen; kini builder null + status belum | tidak ada yang bisa direkonstruksi |
| 4 | login-1.png | Splash | rute /splash (SessionGate) + UI Preview → Autentikasi → Splash | selesai | sebagian | PASS (visual, tanpa screenshot emulator) | analisis pita: latar #0C5A2E, logo y319-515 x69 w254, wordmark 'SmartHydro' y541-597 x22-374 w353 | UI-AUTH-007: dulu dipetakan ke LoginScreen; kini SplashBrandView (bg #0C5A2E, logo 254x197 y319, wordmark Urbanist 700 @62) | splash tidak tertangkap adb: restoreSession selesai tanpa jaringan (<1 frame); bukti = tes widget session_gate_test ('SmartHydro' + AssetImage) |
| 5 | login-2.png | — (frame kosong) | UI Preview → Login (dialog) | tidak ada isi | belum | PASS (frame kosong) | analisis warna: 412x917 hanya 1 warna #F1EFE8 (377.804 px) | tidak ada UI untuk diukur | UI-AUTH-005: dulu selesai + LoginScreen; kini builder null + status belum | tidak ada yang bisa direkonstruksi |
| 6 | Lupa Password.png | Lupa Password | UI Preview → Autentikasi | selesai | sebagian | PASS | t9_forgot.png / evidence/05_lupa_password_design_vs_app.png | judul 385-410 vs 385-415; body 2 baris 428-442 & 448-461 vs 426-441 & 449-464; label 514-529 vs 516-533; kolom 581-627 = PNG 582-627 | weight body 500 (lebar 311 vs 320) | sisa: baris 2 body w346 vs 357 (-3%); judul -4; penanda backend y651/667 (disengaja) |
| 7 | OTP Lup Pw.png | OTP Lupa Password | UI Preview → Autentikasi | selesai | sebagian | PASS (identik OTP.png) | ukur PNG: pita tinta sama dengan OTP.png | UI-AUTH-006: PNG hanya beda nama frame, layar OTP yang sama dipakai; catatan ditambahkan di katalog | endpoint kirim/verifikasi OTP belum ada (BLOCKED) |
| 8 | OTP.png | Verifikasi OTP | UI Preview → Autentikasi | selesai | sebagian | PASS | t9_otp.png / evidence/05_otp_design_vs_app.png | judul 360-383 x113 w186 vs w184; subjudul 401-415 & 421-431 vs 401-416 & 424-439; kotak OTP 474-528 x14 w382 vs 474-530 x15 w380; resend 564-579 x135 vs 563-581 x135; tombol 605-651 vs 606-651 | UI-AUTH-002 (judul 28->29, y 354->352), UI-AUTH-008 (kotak terukur & cocok), subjudul y 401->397, weight 500 | sisa: baris 2 subjudul beda teks (app 'email Anda' vs desain 'yamut123@gmail.com') sehingga x+36 w-74; resend w137 vs 142 |
| 9 | Pw berhasil diganti.png | Password Berhasil Diganti | UI Preview → Autentikasi | selesai | sebagian | PASS | t9_pwok.png / evidence/05_pw_berhasil_design_vs_app.png | ilustrasi 265-426 = PNG (0/0/0); judul 462-481 x105 w203 vs 461-481 w200; body 2 baris 502-512 & 524-534 vs 500-512 & 523-535; tombol 557-603 vs 559-604 | UI-AUTH-003 (maxLines 1 dihapus, kotak 412x18 -> 200x46, weight 500) | sisa: body baris 1 w178 vs 184 (-3%); tombol -2 y |
| 10 | register.png | Registrasi | UI Preview → Autentikasi | selesai | sebagian | PASS | t9_register.png / evidence/05_register_design_vs_app.png | judul 227-245 x83 w227 vs 228-250 x84 w226; subjudul 2 baris 260-277 & 284-301 (kotak 50 px, tidak terpotong); label 350-360 x49 vs 351; kartu 368-416 x28 w336; tombol 715-775 x27 w337 vs 717-776 x29 w335; footer 807 x86 w196 vs 810 x87 w194 | UI-AUTH-004a (x40 w312 -> x20 w353), -004b (footer x28 -> 16), -004c (judul y 222 -> 220), kotak subjudul 44 -> 50 | sisa: baris 2 subjudul beda teks (app vs 'olahraga & diet'); elemen bawah -2/-3 px |
| 11 | Beranda · Kebun Mary.png | Beranda Kebun Mary | Profil → UI Preview (debug) → Beranda → Beranda Kebun Mary | selesai | selesai | PASS | k1_53_syncfail_final.png | kartu 227-626 & judul 177-194 = desain 178-194; catatan krem tidak tampil (tanpa data) | - | kotak catatan krem belum terlihat di pratinjau |
| 12 | Beranda · Kebun Mary-1.png | Beranda Kebun Mary 1 | Profil → UI Preview (debug) → Beranda → Beranda Kebun Mary 1 | selesai | sebagian | PASS | k1_11_mary1.png | seluruh pita y dalam 1-3 px desain | - | - |
| 13 | Beranda · Kebun Mary-2.png | Beranda Kebun Mary 2 | Profil → UI Preview (debug) → Beranda → Beranda Kebun Mary 2 | selesai | sebagian | PASS | k1_52_mary2_final.png | ilustrasi & tombol = desain (lihat laporan) | - | - |
| 14 | beranda 2.png | Beranda (varian 2) | Profil → UI Preview (debug) → Beranda → Beranda (varian 2) | selesai | selesai | PASS | k1_22_loading.png | 7 blok skeleton & teks y761 vs 763 | - | - |
| 15 | beranda.png | Beranda | Profil → UI Preview (debug) → Beranda → Beranda | selesai | selesai | PASS | k1_00_start.png | pita 1-3 px; tombol 591-646/660-716 = desain | - | - |
| 16 | kebun marry.png | Beranda Kebun (terisi) | Profil → UI Preview (debug) → Beranda → Beranda Kebun (terisi) | selesai | sebagian | PASS | k1_23_terisi.png | sapaan/tagline/kartu perangkat = desain; nilai sensor kosong | - | satuan ppm & level air -- (sensor nyata) |
| 17 | kontrol perangkat.png | Kontrol Perangkat | Profil → UI Preview (debug) → Kontrol → Kontrol Perangkat | selesai | sebagian | BLOCKED | butuh tabel devices + endpoint kontrol di backend | UI sudah ada tapi fungsi tergantung ESP32/device status log | diuji parcial di emulator |
| 18 | jadwal perangkat.png | Jadwal Perangkat | Profil → UI Preview (debug) → Jadwal → Jadwal Perangkat | selesai | selesai | IN_PROGRESS | fokus: verifikasi emulator 5 viewport × 3 skala, responsivitas kanvas 837 px | kanvas 837 px (412+84 px bilah bawah) | belum diuji di emulator fisik |
| 19 | tambah jadwal.png | Tambah Jadwal | Profil → UI Preview (debug) → Jadwal → Tambah Jadwal | selesai | selesai | IN_PROGRESS | fokus: verifikasi emulator, CTA tombol + form perangkat | form tambah jadwal dengan device selection | belum diuji di emulator fisik |
| 20 | Analisis AI · Kebun Mary.png | Analisis AI | Profil → UI Preview (debug) → Statistik → Analisis AI | selesai | sebagian | IN_PROGRESS | fokus: verifikasi desain vs kode, overflow & responsive | DesignCanvas kompleks dengan AI analysis & tren sensor | diuji di emulator B11 partial |
| 21 | laporan panen.png | Laporan Panen | Profil → UI Preview (debug) → Statistik → Laporan Panen | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 22 | riwayat aktifitas.png | Riwayat Aktivitas | Profil → UI Preview (debug) → Statistik → Riwayat Aktivitas | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 23 | detail perangkat bibit.png | Detail Perangkat Bibit | Profil → UI Preview (debug) → Perangkat → Detail Perangkat Bibit | selesai | sebagian | PASS | k2_83_bibit_final.png | kartu 128-286 & 303-440 = desain; catatan 688-714 vs 688-716 | varian offline belum dibedakan; baris Wi-Fi/firmware tetap bisa dibuka saat offline -> diperbaiki: chip status pindah ke x92, sublabel "Perangkat harus online", catatan 2 baris, tombol hapus 3 px | SSID/RSSI/baterai/firmware belum dilaporkan backend
| 24 | detail perangkat.png | Detail Perangkat | Profil → UI Preview (debug) → Perangkat → Detail Perangkat | selesai | sebagian | PASS | k2_11_detail.png | kartu & baris = desain (selisih 1-3 px) | - | nilai jaringan/sinyal/baterai/firmware "Belum dilaporkan"
| 25 | ganti nama perangkat.png | Ganti Nama Perangkat | Profil → UI Preview (debug) → Perangkat → Ganti Nama Perangkat | selesai | selesai | PASS | k2_7_gantinama? (lihat k2_00) | layar penuh; PUT /devices/{id} nyata | - | -
| 26 | hapus perangkat.png | Hapus Perangkat | Profil → UI Preview (debug) → Perangkat → Hapus Perangkat | selesai | selesai | PASS | k2_7_hapus.png | struktur kartu 380-453 & 470-629 cocok | - | DELETE nyata; konfirmasi ganda
| 27 | menejemen perangkat.png | Manajemen Perangkat | Profil → UI Preview (debug) → Perangkat → Manajemen Perangkat | sebagian | selesai | PASS | k2_31_manajemen.png | kartu 299-458 & 476-635 = desain 299-458/475-634; tombol 817 = desain | baris nama kebun hilang -> diperbaiki: kartu: nama/ID/chip/status sebaris; IP pindah kanan-bawah | nama kebun butuh tabel gardens (backend)
| 28 | menejemen perangkat-1.png | Manajemen Perangkat (varian) | Profil → UI Preview (debug) → Perangkat → Manajemen Perangkat (varian) | selesai | selesai | PASS | k2_81_varian_final.png | 1 kartu 299-458; catatan 485-511 vs 475-532 | - | -
| 29 | Pengaturan awal · Hubungkan perangkat.png | Onboarding: Hubungkan Perangkat | Profil → UI Preview (debug) → Perangkat → Onboarding: Hubungkan Perangkat | selesai | sebagian | PASS | k2_7_hubungkan.png | ilustrasi 153-325 vs 153-324; teks 1-7 px | - | sapaan dari akun nyata
| 30 | Pengaturan awal · Kebun siap.png | Onboarding: Kebun Siap | Profil → UI Preview (debug) → Perangkat → Onboarding: Kebun Siap | selesai | sebagian | PASS | k2_7_kebunsiap.png | ilustrasi 153-325 = desain; teks 1-7 px | - | SSID nyata belum ada -> CTA nonaktif
| 31 | Pengaturan awal · Sambungkan Wi-Fi.png | Onboarding: Sambungkan Wi-Fi | Profil → UI Preview (debug) → Perangkat → Onboarding: Sambungkan Wi-Fi | sebagian | sebagian | PASS | k2_41_wifi.png | judul 101-117, hero, kartu 354-560 = desain 354-561 | daftar jaringan tidak ada (butuh provisioning) -> diperbaiki: judul halaman, kartu 207 px, tip 2,4 GHz, label sandi | pemindaian Wi-Fi perangkat + endpoint provisioning belum ada
| 32 | pengaturan sensor.png | Pengaturan Sensor | Profil → UI Preview (debug) → Perangkat → Pengaturan Sensor | selesai | selesai | PASS | k2_7_sensor.png | tiga kartu 160-301/314-455/468-609 = desain | - | PUT /devices/{id}/sensor-settings nyata
| 33 | detail sensor.png | Detail Sensor | Profil → UI Preview (debug) → Sensor → Detail Sensor | selesai | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 34 | kebun saya 1.png | Kebun Saya (isi) | Profil → UI Preview (debug) → Kebun → Kebun Saya (isi) | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 35 | kebun saya 2.png | Kebun Saya (kosong) | Profil → UI Preview (debug) → Kebun → Kebun Saya (kosong) | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 36 | smarthydro_detail_tanaman 1.png | Detail Tanaman | Profil → UI Preview (debug) → Tanaman → Detail Tanaman | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 54 | pengaturan sensor.png | Pengaturan Sensor | Profil → UI Preview (debug) → Sensor → Pengaturan Sensor | selesai | selesai | PASS | emulator_32_pengaturan_sensor_412.png | overflow terdaftar sebelum fix, sudah diperbaiki (Expanded + ellipsis) | DBox width 350→300 px, width input 350→300 px; ellipse pada teks "Reset ke Default Tanaman" | DBox width 300 px (Figma 32) |
| 55 | detail sensor.png | Detail Sensor | Profil → UI Preview (debug) → Sensor → Detail Sensor | selesai | sebagian | PASS | emulator_33_detail_sensor_412.png | overflow terdaftar sebelum fix, sudah diperbaiki (height 135→120, y 155→145) | DBox height 135→120 px, y-position teks 155→145 px | DBox tinggi 120 px (Figma 33) |
| 56 | kebun saya 1.png | Kebun Saya (isi) | Profil → UI Preview (debug) → Kebun → Kebun Saya (isi) | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 37 | smarthydro_tambah_tanaman 1.png | Tambah Tanaman | Profil → UI Preview (debug) → Tanaman → Tambah Tanaman | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 38 | detail peringatan.png | Detail Peringatan | Profil → UI Preview (debug) → Notifikasi → Detail Peringatan | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 39 | notifikasi peringatan.png | Notifikasi Peringatan | Profil → UI Preview (debug) → Notifikasi → Notifikasi Peringatan | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 40 | notifikasi.png | Notifikasi | Profil → UI Preview (debug) → Notifikasi → Notifikasi | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 41 | perangkat notifikasi.png | Perangkat Notifikasi | Profil → UI Preview (debug) → Notifikasi → Perangkat Notifikasi | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 42 | peringatan mati pompa iar.png | Peringatan Pompa Mati | Profil → UI Preview (debug) → Notifikasi → Peringatan Pompa Mati | selesai | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 43 | edit foto profile.png | Edit Profil | Profil → UI Preview (debug) → Profil → Edit Profil | selesai | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 44 | ubah pw keamanan akun.png | Ubah Password Keamanan Akun | Profil → UI Preview (debug) → Profil → Ubah Password Keamanan Akun | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 45 | berhasil di ganti.png | Berhasil Diganti | Profil → UI Preview (debug) → Wi-Fi → Berhasil Diganti | selesai | selesai | PASS | - (sudah commit e9fbd01) | layar sukses registrasi; nama PNG menyesatkan | - | nama berkas PNG = "Akun berhasil di buat"
| 46 | Ganti Wi-Fi · Berhasil.png | Ganti Wi-Fi: Berhasil | Profil → UI Preview (debug) → Wi-Fi → Ganti Wi-Fi: Berhasil | selesai | sebagian | PASS | k3_1_berhasil.png | kartu 222-421 vs 222-427; kartu 448-567 vs 448-568 | - | fixture; bukan hasil koneksi ESP32 nyata
| 47 | Ganti Wi-Fi · Gagal.png | Ganti Wi-Fi: Gagal | Profil → UI Preview (debug) → Wi-Fi → Ganti Wi-Fi: Gagal | selesai | sebagian | PASS | k3_1_gagal.png | kartu 222-421 vs 222-427; kartu 448-573 vs 448-580 | - | fixture; bukan kegagalan perangkat nyata
| 48 | Ganti Wi-Fi · Menghubungkan.png | Ganti Wi-Fi: Menghubungkan | Profil → UI Preview (debug) → Wi-Fi → Ganti Wi-Fi: Menghubungkan | selesai | sebagian | PASS | k3_1_menghubungkan.png | kartu 222-473 vs 222-474; kartu 495-608 vs 495-615 | - | state progres; hanya dipakai setelah provisioning nyata
| 49 | ganti wifi.png | Ganti Wi-Fi | Profil → UI Preview (debug) → Wi-Fi → Ganti Wi-Fi | sebagian | sebagian | PASS | k3_11_gantiwifi_final.png | kartu 128-200 vs 128-201; kolom sandi 608-656 vs 608-657; Batal 894-907 vs 895-906 | field sandi tak terlihat, tombol "Hubungkan" tanpa label PNG, tidak ada Batal -> diperbaiki: field putih bergaris, label "Sambungkan ke Wi-Fi", Batal ditambah | daftar SSID kosong; tombol abu-abu sampai endpoint provisioning ada
| 50 | update fimware.png | Update Firmware | Profil → UI Preview (debug) → Firmware → Update Firmware | selesai | sebagian | PASS | f3_update_v3.png | ink top tiap baris ≤1,6 px; awal kata heading 25,6/144,6/203,3 vs PNG 25/142/199; font Urbanist 24/14/13 sesuai node Figma 135:579 & 135:580 | ukuran huruf lama 12,5/10,5/9,5 → diperbaiki jadi 24/14/13 + Urbanist; nilai versi rata kanan; 3 baris syarat; kotak krem 364x62; tombol 364x48 y817 | paragraf meleset ≤9 px di kata terakhir (≈3%); versi & baterai "--" sampai perangkat/endpoint OTA ada |
| 51 | Update Firmware · Berhasil.png | Firmware: Berhasil | Profil → UI Preview (debug) → Firmware → Firmware: Berhasil | selesai | sebagian | PASS | k4_1_berhasil.png | judul & kartu sesuai; selisih pita ≤7 px | - | fixture; bukan hasil OTA nyata
| 52 | Update Firmware · Gagal.png | Firmware: Gagal | Profil → UI Preview (debug) → Firmware → Firmware: Gagal | selesai | sebagian | PASS | k4_1_gagal.png | judul & kartu sesuai; selisih pita ≤7 px | - | fixture; bukan kegagalan OTA nyata
| 53 | Update Firmware · Memperbarui.png | Firmware: Memperbarui | Profil → UI Preview (debug) → Firmware → Firmware: Memperbarui | selesai | sebagian | PASS | k4_1_memperbarui.png | judul & langkah sesuai; selisih pita ≤7 px | - | fixture progres; tidak ada OTA berjalan
| 54 | panduan & bantuan.png | Panduan dan Bantuan | Profil → UI Preview (debug) → Bantuan → Panduan dan Bantuan | selesai | selesai | IN_PROGRESS | fokus: verifikasi emulator, cakupan topik FAQ | verifikasi tampilan topik dan navigasi | belum diuji di emulator fisik |
| 55 | Bottom navigation.png | Navigasi 5 tab | Profil → UI Preview (debug) → Navigasi → Navigasi 5 tab | selesai | selesai | IN_PROGRESS | fokus: responsivitas 5 viewport × 3 skala, akurasi Figma | implementasi OverflowBox+Transform.scale sudah cocok dengan spec 412×84 px | belum diuji di emulator fisik |
