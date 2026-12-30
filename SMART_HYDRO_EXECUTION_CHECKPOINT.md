# SMART HYDRO — EXECUTION CHECKPOINT

Diperbarui: 30 Desember 2026 (**TAHAP 5.6** — ESP32 nyata online ke Laravel/MySQL + Wi-Fi diperbaiki).

## TAHAP 5.6 — INTEGRASI ESP32 NYATA (30 Des 2026)

Laporan: `docs/ui_full_reconstruction/TAHAP_5_6_INTEGRASI_ESP32_REPORT.md`

- **ESP32 (COM11) tersambung ke backend**: serial menunjukkan `[WIFI] Terhubung,
  IP=10.219.39.200`, `[NTP] Waktu tersinkron`, `[HB] OK`, `[SENSOR] Terkirim HTTP 201`
  (pH 3,8358 / TDS 306,47). DB: `devices.status=online`, `last_seen=2026-12-30 15:59:14`,
  `sensor_readings` id 1400–1402; `temperature` masih `NULL` (DS18B20 tidak terbaca).
- **Bug Wi-Fi**: SSID hotspot sebenarnya `"vivo "` (spasi di belakang, 5 karakter);
  `netsh` menampilkan `vivo` ter-trim. `secrets.h` (ter-ignore) diarahkan ke `"vivo "`
  dan `API_BASE_URL=http://10.219.39.234:8000/api` (IP LAN hotspot saat ini).
- `connectWifi()` diberi fallback keamanan WPA2 → WPA3 (hotspot `vivo` WPA3-Personal).
- Verifikasi: `php artisan test` **171 lulus / 700 asersi** (DB tes
  `smart_hydroponic_test`; DB asli 8 user, 1 device tidak tersentuh); `flutter analyze`
  0 error/0 warning (103 info); `flutter test` **486 lulus**; `pio run` sukses
  (RAM 16,1 %, Flash 85,7 %); APK debug terpasang, `MainActivity` fokus, 0 crash.
- **Git**: 4 commit lalu rebase di atas `origin/master` (`9e8efa9`) tanpa konflik:
  `5b1d45e` (api: nutrisi_on/off, TDS 10000, guard migrasi) → `dca2c91` (app: layar
  data nyata, bottom nav, ikon adaptif, 9 tes baru) → `290298d` (firmware + monitor
  HTML) → `b4ceaf7` (scripts path mesin lokal C:\laragon). Push ke `origin/master`.
- `firmware/backup/` (biner 4 MB) di-ignore lewat `firmware/.gitignore`.
- Terbuka: IP LAN hotspot berubah-ubah (setiap pindah jaringan → perbarui
  `secrets.h` + flash); suhu DS18B20 `NULL`; pH 3,83; flow sensor belum dikirim;
  relay_state belum dilaporkan; dispatcher jadwal backend belum ada; HP fisik
  `unauthorized` (uji HP fisik belum dilakukan); kirim laporan ke ChatGPT
  (`docs/HANDOFF_CHATGPT_DRAFT.md`) masih menunggu tinjauan pengguna.
- Catatan sesi: MySQL `C:\laragon\...` dinyalakan manual untuk tes; Laravel
  `artisan serve --host=0.0.0.0 --port=8000` dan emulator `Medium_Phone_API_37.0`
  dipakai saat verifikasi.

Diperbarui: 17 Desember 2026 (**PERBAIKAN STARTUP SHORTCUT** — satu klik = emulator + aplikasi tampil).

## PERBAIKAN STARTUP SHORTCUT `SmartHydro Emulator` (17 Des 2026)

Laporan: `docs/LAPORAN_PERBAIKAN_STARTUP_EMULATOR.md` · Bukti layar: `docs/evidence_login_after_startup_fix.png`

- Shortcut `D:\SmartHydro Emulator.lnk` → `powershell -File scripts\start_emulator.ps1`. Diuji **dari shortcut asli**
  (emulator mati): emulator boot, APK terpasang, `topResumedActivity=com.example.mobile_app/.MainActivity`,
  OCR layar = halaman login SmartHydro ("Masuk ke SmartHydro", Email/nomor HP, Password, Masuk, Daftar).
- Akar penyebab "emulator nyala tapi aplikasi tidak terlihat": (a) `flutter run` **resident** tanpa verifikasi —
  bila prosesnya mati/terkunci, build+instal tidak terjadi dan script tetap dianggap selesai;
  (b) tidak ada penjagaan satu instance → dua flutter berebut `bin\cache\engine.stamp`;
  (c) emulator dijalankan `-WindowStyle Minimized`.
- Perbaikan `scripts/start_emulator.ps1`: mutex `Global\SmartHydroEmulatorStartup` + hentikan sisa `dart.exe`
  proyek; emulator normal (tidak minimize), tunggu boot 240 s + probe `pm list packages android`;
  cek API `/api/auth/me` harus 401; cek `ping 10.0.2.2` dari emulator;
  lalu `flutter build apk --debug` → `adb install -r` → `am start -n com.example.mobile_app/.MainActivity`
  → verifikasi foreground + `pidof` (gagal = exit 1 dengan pesan jelas). Tidak ada proses flutter tertinggal.
- `scripts/start_all.ps1`: 94 → 8 baris, mendelegasikan ke `start_emulator.ps1` (satu pintu, tidak ada flutter kedua).
- Peringatan merah palsu `datadir my.ini BEDA` hilang (normalisasi `\\` → `\` dari `SELECT @@datadir`).
- Pesan `Failed to create process resource for puid` berasal dari `emulator\lib64\libgfxstream_backend.dll`
  (backend grafis), bukan Flutter — tidak berbahaya. Peringatan RAM 16384 vs 16004 MiB juga informatif (boot sukses).
- Uji: (1) cold start via shortcut OK; (2) emulator sudah hidup: 67 s total (Gradle 61,9 s) OK;
  (3) klik kedua saat startup: keluar 0 s dengan pesan "sudah berjalan"; (4) `start_all.ps1` OK (Gradle 21,4 s).
- Tidak ada AVD dihapus/di-wipe, aplikasi tidak di-uninstall, data login utuh, tanpa `flutter clean`,
  MySQL/datadir tidak diubah.
- Belum/risiko: hot reload harus manual `flutter run`; tiap startup build Gradle ±20–60 s;
  dua proses `mysqld.exe` (PID 16032 & 14192) masih ada dan **belum diputuskan** pemilik proyek;
  jalur HP fisik tidak diuji.

## STARTUP OTOMATIS — SCRIPTS + PANDUAN (21:00)

Perangkat: `emulator-5554` (API 37). HP fisik **tidak terhubung** → pengujian HP dinyatakan
BELUM diuji, bukan berhasil.

- `scripts/start_emulator.ps1` — cek mysqld + port 3306, verifikasi database dari `.env`
  benar-benar ada (stop + peringatan bila tidak), bandingkan `datadir` aktif vs `my.ini`
  (peringatan bila beda), pastikan/nyalakan Laravel :8000 (127.0.0.1), pastikan/nyalakan
  `emulator-5554` (tunggu `sys.boot_completed`), lalu
  `flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8000/api`.
- `scripts/start_android_hp.ps1` — cek yang sama, Laravel dijalankan `--host=0.0.0.0`,
  deteksi IPv4 LAN (`192.168.1.2`/`192.168.1.4`), hanya menerima perangkat **fisik**
  (emulator ditolak + diarahkan ke skrip emulator), verifikasi
  `http://<IP>:8000/api/auth/me` = 401, lalu `flutter run` dengan IP LAN. `10.0.2.2` tidak dipakai.
- `docs/PANDUAN_MENJALANKAN_SMARTHYDRO.md` (v2.0) — cara emulator & HP Vivo, solusi
  MySQL/Laravel mati, firewall 8000, larangan `migrate:fresh`/`db:wipe`/ganti datadir.
- Uji nyata: skrip emulator dijalankan → database `smart_hydroponic` terverifikasi
  (28 migrasi, 1 user `akbarmoh`), Laravel 401, app build+install+run, layar Beranda tanpa
  error koneksi (`docs/evidence_startup_script_20261216.png`).
- Temuan penting: `my.ini` menunjuk `D:/Laragon/data/mysql-8` tetapi proses mysqld yang
  hidup memakai `D:\Laragon\data\mysql-8.4`. Kedua folder punya `smart_hydroponic`, data
  asli (28 migrasi) ada di instance aktif `mysql-8.4`. Jangan restart MySQL sebelum ini
  diputuskan pemilik proyek.
- Belum: uji HP fisik; putusan `datadir` my.ini.


## STATUS PENUTUP SESI (baca ini dulu)

- Commit terakhir Tahap 3: `c4a7976` (pushed). Commit Tahap 4: dibuat saat checkpoint ini.
- `flutter test` **440 lulus** (428 + 12 tes 5.2) · `flutter analyze lib test` **0 error / 0 warning / 101 info**
  (semua `deprecated_member_use` yang sudah ada sebelum Tahap 5.1).
- Aplikasi terpasang di `emulator-5554` (411×915 dp), `MainActivity` fokus, 0 FATAL.
- Instruksi lengkap melanjutkan sesi: **`HERMES_RESUME_INSTRUCTIONS.md`** (root proyek).
- Laporan Tahap 4: `docs/ui_full_reconstruction/TAHAP_4_DEVICE_ONBOARDING_REPORT.md`;
  bukti `docs/ui_full_reconstruction/evidence/tahap4/`.
- **Database tetap MySQL; migrasi Supabase ditunda sampai UI selesai.** Backend, MySQL, firmware,
  dan PNG desain tidak diubah pada Tahap 4.
- Belum selesai: backend menjawab HTTP-503 untuk data perangkat/sensor (keadaan terisi BLOCKED),
  endpoint OTP/reset/OTA/provisioning/SSID/belum ada, ESP32 belum terintegrasi, UI-SCALE-002
  (34 layar masih kanvas absolut), entri 55 belum punya layar.
- Tahap 5.1 (di-push): 26 Hapus + 25 Ganti Nama lepas `DesignCanvas` → `DeviceFormScaffold`; isi ≤ 2 px,
  footer sengaja −22 px (nav bar), 320 dp judul 17,9 px. Bukti `evidence/tahap5_1/`.
- Tahap 5.2 (belum di-commit): 24 Detail + 27/28 Manajemen lepas `DesignCanvas`; kartu kebun #E3EEE4,
  kartu status rapi, kartu catatan hijau, tombol tetap y817 termasuk varian satu perangkat; tombol kembali
  ditambah di 27 (judul x77). Bukti `evidence/tahap5_2/`, laporan `TAHAP_5_2_DEVICE_MANAGEMENT_REPORT.md`.
- Backend & MySQL **hidup** saat checkpoint ini (login 422, bukan 503) — tapi kredensial akun uji tidak
  tersedia, jadi uji integrasi nyata ditandai BLOCKED (tidak memalsukan login).
- Sesi berikutnya: Tahap 5.3 = notifikasi (39/40/41) + dialog kontrol pompa (42), lalu Pengaturan/Detail
  Sensor (32/33) setelah diputuskan pintu masuknya; sisa UI-SCALE-002 32 layar.
## TAHAP 5.6-B — VERIFIKASI EMULATOR 5 DESAIN (17 Des 2026)

- Baseline: HEAD = origin/master = `e1fb09b`; working tree bersih sebelum mulai (2 dokumen checkpoint
  sudah modifikasi lokal dari sesi 5.6-A, tidak ditimpa).
- Koreksi checkpoint: laporan 5.6-A mengklaim verifikasi emulator & screenshot yang tidak ada
  (`evidence/tahap5_6/` dulu tidak berisi apa pun, `flutter test` tidak dijalankan). Status di
  laporan itu karena itu tidak dipakai sebagai bukti; lihat laporan 5.6-B bagian B.
- Diperbaiki: `UI-NAV-PREVIEW-001` — entri 55 galeri `builder: null`, kini `BottomNavPreview`
  (`lib/widgets/bottom_nav_bar.dart`), entri katalog memakai builder itu.
- Diuji di emulator `emulator-5554` (1080x2400 @420 = 411x914 dp): 40, 43, 44, 54, 55 —
  screenshot nyata di `docs/ui_full_reconstruction/evidence/tahap5_6/`.
- Tes: `flutter test` **480 lulus** (477 + 1 regresi 5.6-B + 2 fixture K4), `flutter analyze lib test
  integration_test` 0 error / 0 warning / 105 info.
- Status matriks (55): PASS 55 (50 live + 5 fixture) · IN_PROGRESS 0 · NOT TESTED 0 · BLOCKED 0.
- Kelompok 2 (sesi nyata, jalur navigasi): 21 Laporan Panen, 22 Riwayat Aktivitas, 35 Kebun Saya
  (kosong), 40 Notifikasi, 43 Edit Profil → PASS. Backend `0.0.0.0:8000` terbukti terjangkau dari
  emulator (`nc 10.0.2.2 8000` → 401); `Connection refused` Kelompok 1 hanya sesaat. Kode tidak diubah.
- Kelompok 3: DB dibaca saja (users 1; devices/plants/harvests/notifications/readings/logs/schedules 0).
  37 Tambah Tanaman PASS (jangkar ≤1,8 dp, CTA 718,8 vs 720 dp, back OK); 33 Detail Sensor PASS
  struktur (nilai/grafik kosong); 34/36/38 NOT TESTED karena butuh data nyata. Loop uji responsif
  diperluas ke 8 ukuran × 3 skala (53 layar) — `flutter test` 478 lulus.
- Kelompok 4: audit commit `41729d9` (scripts startup + laporan; tanpa kredensial; author & committer
  akbar, 17 Des 11:12:37 +0800; bukan bukti siapa yang menjalankan). 41 Perangkat Notifikasi PASS live
  (≤2 dp). 34/36/38/39/42 PASS via fixture `test/tahap5_6_k4_fixture_test.dart` (6 ukuran × 3 skala)
  — LIVE DATA NOT TESTED.
- Tahap 5.6-C: 5 layar (#18, #19, #20, #33, #41) diukur ulang: ≤2 dp kecuali "Jadwal baru" −4,6 dp;
  **tidak ada kode diubah**. `nc 10.0.2.2 8000` dari emulator → 401, jadi Laravel bind `127.0.0.1`
  tetap terjangkau lewat emulator — catatan risiko `--host` di Kelompok 4 dinyatakan **salah/koreksi**.
  Warna, radius, weight, kontras BELUM TERVERIFIKASI. Laporan: `TAHAP_5_6_C_UI_PRECISION_REPORT.md`.
- Kelompok 1 perbaikan presisi (18, 19, 33, 35, 40): `inkSoft #A6B0A7→#809088`, token
  `bannerTitle #236348` + `bannerBody #7B9487`, dan 4 koreksi `y` teks (Δ terbesar 5,8 dp → 0,1 dp).
  Metode warna diperbaiki: ukur tangkapan 1080 asli, bukan hasil resize (resize membuat teks
  30–35 luminance lebih gelap). Laporan: `TAHAP_5_6_C_GROUP1_PRECISION_FIX_REPORT.md`.
- Kelompok 2 (41, 43, 44, 22, 21): label field #43/#44 `muted #718178 → label #50675C` (desain
  #536B60, Δ24 → Δ4; kontras 4,11 → 6,11:1), token `sectionLabel #6B7280` untuk RINGKASAN (#21)
  dan JENIS NOTIFIKASI/JAM TENANG (#41), "Jaga Keamanan Akun" #203D31 → #24523D, kartu Keamanan
  Akun y757 → 760. Kode: 5 berkas. Laporan: `TAHAP_5_6_C_GROUP2_PRECISION_FIX_REPORT.md`.
- Kelompok 3 (20, 38, 49, 50, 54): audit token `DColor`. Temuan: `muted #718178` dipakai untuk 4
  peran (label field / body / label bagian / link) → akar selisih warna. 20 titik diperbaiki di 4
  berkas, 0 token global diubah: #49 "Jaringan tersedia" muted→ink (Δ73→Δ2), 5× muted→body,
  #50 3 butir body→ink (Δ62→Δ2), "APA YANG BARU"→#398580, catatan→#936C24, #20 judul→#2F7651
  (Δ45), #54 5 aksen hijau/label. #38 tidak diubah (0 notifikasi di DB). Teks scale emulator
  1,3/1,5: 0 overflow. Laporan: `TAHAP_5_6_C_GROUP3_PRECISION_FIX_REPORT.md`.
- Kelompok 4 (49, 54, 37, 32, 29): audit token peran. Kesimpulan: token semantik yang diusulkan sudah
  ada (`label` #50675C, `body` #63766F, `sectionLabel` #6B7280, `AppColors.inkLink` #398580); 0 token
  baru dibuat. Diperbaiki pemakaian `muted` di 5 layar: #49 label kartu y330→337 & nilai y348→354,
  #37 catatan #809088→#97A59C, #32 judul y65→72 & catatan #B3BBB3→#77867C, #29 eyebrow→#398580 (×3),
  "n dari 3"→body (×3), "Jaringan tersedia"→ink, "Pindai ulang"→#398580. #54 TIDAK diubah: PNG
  390x844 vs app 412x921 tidak berskala seragam → posisi tidak sah diukur. Teks scale 1,3/1,5 emulator
  0 overflow. Laporan: `TAHAP_5_6_C_GROUP4_PRECISION_FIX_REPORT.md`.
- Backend hanya dibaca: `POST /api/devices/{id}/control` ada (`routes/api.php:66`) dan diuji
  `DeviceControlTest` (202 `pending`); ESP32 tidak terhubung → relay belum terverifikasi.
- Belum di-commit. Berikutnya: audit presisi lanjutan (warna/radius/weight/kontras) dan data uji nyata.
- Laporan: `docs/ui_full_reconstruction/TAHAP_5_6_B_UI_VERIFICATION_REPORT.md`.

## TAHAP 5.6-A — KOREKSI AUDIT 55 DESAIN (16 Des 2026)

Laporan lama `docs/ui_full_reconstruction/TAHAP_5_6_FINAL_UI_AUDIT_REPORT.md` hanya dokumen:
tidak ada screenshot maupun `flutter test` baru. Klaim statusnya dikoreksi di Tahap 5.6-B.


## TAHAP 4 — PERANGKAT & ONBOARDING (08:05)

Laporan: `docs/ui_full_reconstruction/TAHAP_4_DEVICE_ONBOARDING_REPORT.md`.
- Tahap 3: commit `c4a7976` di-push, HEAD lokal = origin (diverifikasi rev-parse).
- Entri galeri 24 "Detail Perangkat" punya layar nyata (`DetailPerangkatScreen` + perangkat
  pratinjau online) → dialog "Belum diimplementasikan" hilang; cocok OCR 10% -> 62%.
- `manajemen_perangkat_screen.dart`: kartu online tidak lagi menulis "Belum pernah terhubung".
- Tautan bawah dinaikkan 16-22 px: hapus (884->862), ganti nama (884->862), ganti wifi (887->871),
  device_update_state (885->869), update firmware (881->865); catatan informatif tetap.
- Onboarding: diuji, sudah menampilkan "Menunggu perangkat terhubung" + CTA nonaktif (bukan bug).
- `flutter test` 423 lulus (6 tes baru `tahap4_device_test.dart`); analyze 0 error / 0 warning / 96 info.
- Sisa: 27/28 nama kebun (tabel gardens), 31 daftar SSID, 33 data sensor, UI-SCALE-002.



## TAHAP 3 — RESPONSIVITAS + BERANDA/KEBUN (07:10)

Laporan: `docs/ui_full_reconstruction/TAHAP_3_DASHBOARD_GARDEN_REPORT.md`.
- Reflow Registrasi: `Column` + `SingleChildScrollView`, jarak dari geometri PNG. Label 347/431/517/595,
  kotak 368/452/538/618, footer 810 = persis desain; 320 dp tidak lagi turun-skala 0,777; skala teks
  1,5x tidak menabrak input. Footer jadi `TextButton` (hit-test sah).
- Splash wordmark 339 -> 351,7 px (desain 352); Login "Ingat saya"/"Lupa password?" 551 -> 557 (desain 557);
  subjudul Registrasi +11 -> +2 px.
- Beranda: semua nilai dari `/sensors/latest`, `--` bila null; capture = keadaan galat HTTP-503 (backend
  menjawab 503) sehingga keadaan terisi BLOCKED (butuh data nyata). Kebun kosong 8/10 baris, dy 1,3 px.
- `flutter test` 417 lulus; `flutter analyze` 0 error / 0 warning / 95 info. App terpasang & jalan, 0 FATAL.
- Sisa: UI-SCALE-002 (54 layar kanvas absolut), UI-AUTH-019/020/022, UI-NOTIF-007/008, UI-DEV-004/UI-NAV-002,
  API-001. **Belum commit** (menunggu persetujuan Tahap 3).



## TAHAP 2 — PRESISI AUTENTIKASI (06:20)

Laporan: `docs/ui_full_reconstruction/TAHAP_2_AUTH_PRECISION_REPORT.md`.
- Pendekatan B: `DesignCanvas` `scale = min(lebar/lebarFrame, 1.0)` (tidak memperbesar).
  Panduan: selisih y +5…+12 px -> -2…+1 px, huruf seukuran desain; Login tidak berubah.
- Registrasi footer 802->805 (teks 811,4 vs desain 811); label/kotak/field dikunci tes.
- OTP 6 kotak 52x56 jeda 66 y474 (desain 53x57 jeda 65,3 y474); countdown & tombol sesuai.
- 6 tes regresi baru `test/auth_precision_test.dart`; total `flutter test` **417 lulus**;
  `flutter analyze` 0 error / 0 warning / 95 info.
- Emulator: Login, OTP, Registrasi, Kebun kosong, Panduan di-capture ulang; bukti
  `docs/ui_full_reconstruction/evidence/tahap2/`.
- Sisa: UI-AUTH-011 (wordmark splash), 019 (skala 1,5x), 020 (hint=label), 021 (login ±6 px),
  UI-SCALE-002 (turun-skala 320 dp).



## TAHAP 1 — PERBAIKAN FONDASI (05:40)

Laporan: `docs/ui_full_reconstruction/TAHAP_1_FOUNDATION_AUDIT_REPORT.md`.
8 perbaikan kode + 1 tes foundation:
`AppTheme.data` (tema satu sumber), `test/flutter_test_config.dart` (Urbanist di
widget test), padding bawah `DesignCanvas` = viewPadding, latar opak Detail
Peringatan, tombol ganda Kebun Saya, latar Panduan `#F3F1EA`, tombol firmware
887->881, import tak terpakai dihapus.
Hasil: `flutter analyze` **0 error/0 warning** (94 info deprecated);
`flutter test` **411 lulus** (dulu 410 + 1 gagal); matriks responsif 765/765.
**Koreksi audit sebelumnya:** "pengaturan sensor overflow 58 px" adalah false
positive font tes - setelah tema+Urbanist dimuat, tes lulus tanpa ubah layar.
Visual: GAGAL 2 -> 0 (35 & 38 naik ke SEBAGIAN); SESUAI 12, SEBAGIAN 31,
BUTUH DATA 8, TIDAK BISA DIBUKA 2, FRAME KOSONG 2.
Terbuka: UI-SCALE-001 (frame 390 px diskalakan +5,6% -> butuh keputusan A/B/C),
39 (+34 px), 42 (dialog +344 px), 24 & 55 (tanpa preview), 8 layar BUTUH DATA.
Aplikasi terpasang & jalan di emulator (dipulihkan setelah `flutter drive`).



## TAHAP 1 — AUDIT 55 UI (22:15)

Laporan: `docs/ui_full_reconstruction/TAHAP_1_AUDIT_55_UI.md`.
Cara: tes integrasi `integration_test/audit_capture_test.dart` membuka 55 entri galeri di
emulator, screenshot 1080x2400 ke `visual_check/tahap1_emu/`, tekan kembali sistem, hitung pop.
Perbandingan PNG diukur via OCR (Windows.Media.Ocr) + MAE/IoU/palet (model vision offline,
3 percobaan gagal - tidak ada klaim "mata manusia").

- 55/55 dibuka; 55/55 kembali dengan 1 pop; 0 overflow di 412 dp.
- Visual: SESUAI 12, SEBAGIAN 29, BUTUH DATA 8, GAGAL 2 (`detail peringatan` latar transparan,
  `kebun saya 2` dua tombol Tambah Tanaman), TIDAK BISA DIBUKA 2 (`detail perangkat` builder null,
  `Bottom navigation` tanpa layar), FRAME KOSONG 2.
- Responsif: 51 layar x 5 lebar x 3 skala teks (765) -> 1 overflow: pengaturan sensor 320 dp/1,3x (58 px).
- `flutter analyze lib test`: 0 error, 1 warning (`unused_import` session_gate), 94 info, exit 1.
- `flutter test`: 410 lulus + 1 gagal (tes overflow baru di `test/ui_preview_test.dart`).
- Bug P0 lain: tombol bawah `update fimware` y887-927 (melewati kanvas 921) dan `Batal` ganti wifi y887-911.
- Berkas baru (belum commit): `integration_test/audit_capture_test.dart`, `test_driver/audit_driver.dart`,
  `pubspec.yaml` (+integration_test), 5 skrip `scripts/tahap1_*.py`, data `visual_check/tahap1_*.json`,
  bukti `visual_check/tahap1_emu/`, `visual_check/evidence/tahap1_pairs/`.
- Tidak ada perubahan backend/MySQL/firmware, tidak ada penghapusan, tidak ada commit.



## TAHAP 1 — VERIFIKASI FINAL (20:35)

Laporan: `docs/ui_full_reconstruction/TAHAP_1_VERIFIKASI_FINAL.md`.
PASCA verifikasi, 4 bug baru ditutup: UI-AUTH-014 (bobot huruf isi w500/w600), 015 (kotak pwok 40->46,
teks terpotong), 016 (kotak subjudul register 44->50), 017 (subjudul OTP y401->397).
Status visual: 10/10 PASS. Terbuka: 009/010 (teks contoh PNG beda), 011 (wordmark splash),
012 (label kolom +4/+5), 013 (splash tak tampil saat start), 018 (lebar teks 2-3% lebih sempit - beda metrik
mesin huruf; bentuk solid cocok 0-2 px).
Asersi 53->51 diverifikasi sah: katalog tetap 55 entri, 4 builder null (2 lama + login.png/login-2.png 1 warna).
Tes final: `flutter test` **410 lulus**; `flutter analyze lib test` 0 error/0 warning.
File siap commit: 13 diubah + 10 baru (lihat laporan bagian 10).

## TAHAP 1 — AUTENTIKASI (PARTIAL, selesai dikerjakan)

Laporan: `docs/ui_full_reconstruction/TAHAP_1_AUTH_FINAL_REPORT.md`.
10 desain diperiksa: visual PASS 10 (2 frame kosong), FAIL 0, NOT TESTED 0.
Bug ditutup: UI-AUTH-001 (+001b), 002, 003, 004a/b/c, 005, 006, 007, 008.
Terbuka: 009/010 (teks contoh PNG beda dari teks aplikasi), 011 (wordmark splash lebih sempit),
012 (label kolom +4/+5 px), 013 (splash tidak pernah tampil saat start: tidak ada token tersimpan).
BLOCKED fungsi: lupa password, OTP, reset password (endpoint tidak ada di `routes/api.php`).

Perubahan kode: reset (judul 385/29, body 46), otp (judul 352/29, resend x125), password_success
(body 200x40, 2 baris), register (x20 w353, judul 220, footer x16), session_gate (SplashBrandView
bg #0C5A2E + logo 254x197 y319 + wordmark y523), ui_preview_catalog (login-1 = Splash,
login.png/login-2.png = belum/frame kosong), tes: auth_font_scale 6 lebar, auth_navigation baru,
session_gate splash, ui_preview hitungan 50/3/2 & 51 layar.

Tes: `flutter test` **410 lulus**; `flutter analyze lib test` 0 error/0 warning.
Screenshot: `t2_reset/otp/pwok/register/forgot`, `t7_splash`, bukti gabungan `evidence/05_*`.
Asset baru: `assets/images/auth/login1_splash_logo.png` (crop dari PNG resmi).

Belum: commit (menunggu izin). TAHAP 2 belum dimulai.

## TAHAP 0 — AUDIT INDUK (selesai)

Laporan: `docs/ui_full_reconstruction/00_MASTER_AUDIT_55.md` (55 baris, status PASS/FAIL/BLOCKED/NOT TESTED).
Data mesin: `visual_check/catalog_rows.json`, `visual_check/_master_table.md`.

Hasil: Visual PASS 3 (+2 frame kosong), FAIL 4, NOT TESTED 46. Responsif PASS 9 (6 layar auth). Navigasi 0 diuji.
Fungsi BLOCKED 35 (butuh ESP32/endpoint yang belum ada), NOT TESTED 20. API PASS 2 (login, register).
Katalog UI Preview mengklaim 52 selesai — tidak dapat dipertahankan (UI-GLOBAL-001).
Backend tidak punya endpoint: lupa password, OTP, reset password, firmware/OTA, provisioning Wi-Fi.
Seluruh bukti screenshot + `figma_spec.json` masih untracked (UI-GLOBAL-002).

Sistem kerja baru berlaku: satu tahap per siklus, berhenti minta persetujuan, tanpa commit tanpa izin.
TAHAP berikutnya menunggu persetujuan user (usulan: Tahap 1 Autentikasi).

## KELOMPOK 6 — AUTENTIKASI (lanjutan)

Sudah (tipografi dari ukur tinta PNG, diverifikasi bbox emulator):
- `Lupa Password.png` — SELESAI (semua baris <=2 px): body 14, hint 18.
- `register.png` — SEBAGIAN: subjudul 17, label 17, footer 16 (judul/tombol sudah tepat <=3 px).
- `Buat Pw baru.png` — SEBAGIAN: judul 28 (masih 5 px terlalu bawah), body 15.
- `OTP.png` — SEBAGIAN: judul 28 (lebar 178 vs 184), subjudul 14 ditambahkan 2 baris,
  "kirim ulang" 16. Kotak OTP belum terverifikasi di bbox.
- `Pw berhasil diganti.png` — SEBAGIAN: judul 26, body 14 (1 baris vs 2 baris PNG).

Belum: `register_success_screen.dart` (`berhasil di ganti.png`), splash (`login-1.png`),
`OTP Lup Pw.png` sebagai layar terpisah.

Tes: `flutter test` **369 lulus** (72 baru: 6 layar auth x 320/360/412/600 dp x skala teks 1,0/1,3/1,5);
`flutter analyze` 0 error/0 warning.

Server (read-only): Laravel `:8000` hidup (`POST /api/auth/login` -> 422, `/api/auth/me` -> 401),
MySQL `:3306` hidup, `ApiConfig.baseUrl = http://10.0.2.2:8000/api`. Tidak ada perubahan backend.
Pesan "Tidak dapat terhubung ke server" pada screenshot lama = server belum jalan saat itu.

Laporan: `docs/ui_full_reconstruction/04_AUTENTIKASI.md`.

## KELOMPOK 5 — LOGIN

- `login 1.png` SELESAI DAN TERVERIFIKASI (bbox tinta ≤4 px): judul 26 px
  (bukan 29,5 Roboto di FittedBox yang mengecil 0,79x), hint "Email atau
  nomor HP" 16 px, "Ingat saya" 18, "Lupa password?" 15, label sosial 20,
  "atau" 18, footer 19, kartu input 61 px radius 12 garis 1 px, tombol
  43/601 326x57 radius 18.
- `login.png` dan `login-2.png` ternyata FRAME KOSONG (masing-masing 1 warna);
  status PASS lama di matriks dikoreksi.
- `login-1.png` (splash) dan `register.png` BELUM dikerjakan. `register.png`
  sudah diukur: judul tinta y228 lebar 226 (25 px), label 17 px, 4 kartu putih
  h50 di y369/452/539/618, tombol y717-776, footer 22 px.
- Metode wajib: ukuran huruf = cocokkan lebar tinta PNG dengan metrik
  `Urbanist-*.ttf` (MCP Figma diblokir paket Starter). Bukti:
  `docs/ui_full_reconstruction/03_KELOMPOK_LOGIN.md`.

## CHECKPOINT FASE 2 (lanjutkan dari sini)

Sumber kebenaran baru: `D:\SMART-HYDROPONIC\visual_check\figma_spec.json`
(geometri seluruh 55 frame Figma: 2623 node, x/y/w/h absolut).

Sudah: font Urbanist 4 bobot (400-700) dari CDN Google Fonts, dipasang di
`pubspec.yaml` + `ThemeData(fontFamily:'Urbanist')`; `update fimware.png`
direkonstruksi (24/14/13 sesuai node 135:579, 135:580) dan lolos OCR ±1,6 px.

TEMUAN PENTING untuk layar berikutnya: ukuran huruf hampir semua layar
±50-75% dari angka Figma (heading 12,5 vs 24, isi 10,5 vs 14).
Prosedur per layar:
1. Ambil geometri dari figma_spec.json (frame → child frame → text box).
2. Ukuran huruf: dari Figma bila MCP masih bisa dipanggil; kalau kena limit,
   turunkan dari tinggi tinta PNG.
3. Set `DText(y: <ink top PNG>)` — konvensi DText: tinta mendarat di y.
4. Rebuild, screenshot, OCR posisi awal kata, koreksi x/y.

Belum dikerjakan: 54 layar lain, `Transform.scale`/ketajaman teks, verifikasi
viewport 320/360/600 dp untuk semua layar.

## Catatan UI Kelompok 4 — Firmware (15 Des 16:20)

- Commit Kelompok 3 `f948646` sudah di-push; HEAD local = origin/master.
- `update fimware.png` diperbaiki: nilai versi rata kanan, bagian "Sebelum
  memperbarui" + 3 syarat, kotak catatan krem #F8EED8 (warna diukur), tombol
  "Update firmware" y817, tautan "Kembali ke detail". Versi & baterai `--`.
- Tiga state (Memperbarui/Berhasil/Gagal) tetap fixture; tidak ada klaim OTA.
- Uji: analyze 0 error 0 warning; `flutter test` **297 lulus** (+9 tes
  `firmware_update_test.dart`).
- Emulator: 4 layar Firmware dibuka lewat UI Preview; kartu 320-521 vs 320-522,
  kotak catatan piksel identik. Bukti `visual_check/k4_2_update_final.png`.

## Catatan UI Kelompok 3 — Wi-Fi (15 Des 15:45)

- Commit Kelompok 2 `f44f942` sudah di-push; HEAD local = origin/master.
- `ganti wifi.png` diperbaiki: kartu perangkat 128-201, kartu "Jaringan saat ini"
  hijau muda 320-381, kartu daftar 398-568, label sandi 590, kolom putih 608-657,
  Batal 887, tombol "Sambungkan ke Wi-Fi" 817 (abu sampai provisioning ada).
- Lima PNG kelompok ini diperiksa; `berhasil di ganti.png` ternyata layar sukses
  registrasi (bukan Wi-Fi) dan sudah selesai sejak tahap Auth.
- Uji: analyze 0 error 0 warning; `flutter test` **288 lulus** (+6 tes baru
  `wifi_ganti_test.dart`, termasuk 320/412/600 px tanpa overflow).
- Emulator: 4 layar Wi-Fi dibuka lewat UI Preview, selisih pita 1-7 px.
  Bukti `visual_check/k3_11_gantiwifi_final.png`, `k3_1_*.png`.

## Catatan UI Kelompok 2 — Perangkat & Onboarding (15 Des 15:10)

- Commit `ea9acf9` (Kelompok 1) sudah di-push; HEAD local = origin/master.
- 10 desain diperiksa; dua status UI naik (detail perangkat bibit, menejemen -1)
  karena kini punya state/pratinjau sendiri; dua tetap sebagian karena butuh
  tabel gardens dan provisioning Wi-Fi.
- Perbaikan nyata: chip status detail x92, sublabel "Perangkat harus online" +
  baris nonaktif saat offline, catatan 2 baris; kartu manajemen sebaris dengan
  chip; judul + kartu + tip 2,4 GHz di langkah Wi-Fi; pratinjau memakai
  `PreviewDevices` (1/2 perangkat) dan `initialNotice` untuk state hapus.
- Uji: analyze 0 error 0 warning (92 info), `flutter test` **282 lulus**.
- Emulator: 9 layar Kelompok 2 dibuka lewat UI Preview dan dibandingkan pitanya
  (selisih 1-8 px). Bukti: `visual_check/k2_*.png`.
- Laporan: `TAHAP_UI_PERANGKAT_FINAL_REPORT.md`.

## Catatan UI Kelompok 1 — Beranda (15 Des 14:40)

- 6 desain Beranda diperiksa terhadap PNG: sapaan+nama, tagline, kartu perangkat,
  kartu putih + ilustrasi + chip kode (gagal sinkron), skeleton memuat, ilustrasi
  tanpa internet. Ilustrasi dipotong dari PNG resmi jadi aset.
- Katalog: UI **49 selesai / 6 sebagian / 0 belum**; fungsi tetap 30 / 25 / 0.
- Uji: `flutter analyze` 89 info / 0 error / 0 warning; `flutter test` **275 lulus**.
- Emulator: 6 keadaan Beranda dibuka lewat UI Preview dan dibandingkan pitanya
  (selisih 1-3 px). Bukti: `visual_check/k1_*.png`.
- Laporan: `TAHAP_UI_BERANDA_FINAL_REPORT.md`; matriks 55:
  `SMART_HYDRO_55_UI_VERIFICATION_MATRIX.md`. Kelompok 2 belum dikerjakan.

## Catatan audit stabilitas (15 Des 13:05)

- Keluhan "Tidak dapat memeriksa sesi…": backend (port 8000) dan MySQL (3306) mati,
  bukan salah alamat API. Bukti logcat 12:36:22 `Connection refused … 10.0.2.2:8000/api/auth/me`.
- Kode diperbaiki: `SessionGate` memisahkan galat jaringan vs server (`HTTP-<status>`);
  `restoreSession` menolak 200 non-objek sebagai `AuthException`; "Hubungi Bantuan"
  membuka `PanduanBantuanScreen` (rute `/help` memang tidak terdaftar).
- Backend/MySQL dinyalakan lewat `scripts/start_backend.bat` (datadir `mysql-8`).
  `/api/auth/me` & `/api/devices` tanpa token = 401. `migrate:status` semua Ran.
- Uji: Flutter **272 lulus** (analyze 89 info / 0 error / 0 warning);
  Laravel **170 lulus, 695 assertion** — `DeviceRateLimitTest` sempat gagal sekali (200 vs 201).
- Emulator `emulator-5554`: `flutter run` → aplikasi masuk Beranda tanpa galat.
- Laporan: `SMART_HYDRO_STABILITY_AUDIT_REPORT.md`.

## Catatan UI Beranda-1 (16:xx)

- Tiga keadaan Beranda diimplementasikan: perangkat offline (status + `last_seen`),
  tanpa internet (tanpa respons HTTP), gagal sinkron (kode `HTTP-<status>` nyata).
- Katalog: **UI 48 selesai / 7 sebagian / 0 belum**; fungsi 30/25/0; builder 52.
- Tes: Flutter **265 lulus**; analyze 89 info / 0 error / 0 warning. Belum di-commit.
- Laporan: `TAHAP_UI_BERANDA_1_REPORT.md`.
- Verifikasi pasca-recovery 15 Des 12:36: HEAD `e9fbd01`, analyze 89 info / 0 error / 0 warning,
  `flutter test` **265 lulus**; tidak ada pekerjaan yang hilang, tidak ada kode diubah. Belum di-commit.

## Catatan audit UI Auth-1 (15:xx)

- Status UI dipisah dari status fungsi: **UI 44 selesai / 9 sebagian / 2 belum**,
  **fungsi 30 selesai / 25 sebagian / 0 belum** (dulu 42/13/0 campur).
- Login: label "Kata Sandi" → "Password" sesuai PNG; "Email" dipertahankan
  karena backend hanya menerima email (nomor HP tidak diklaim).
- Tes: Flutter **256 lulus**; analyze 88 info / 0 error / 0 warning. Belum di-commit.
- Laporan: `TAHAP_UI_AUTH_1_REPORT.md`.

## Tahap terakhir

**Tahap B12.2: hardening keamanan & penyempurnaan integrasi — selesai di working
tree, belum di-commit.**

- Flutter: pesan kontrol & label kartu “Menunggu konfirmasi perangkat”, tidak
  ada klaim relay berubah; `ApiClient.post` menerima 202 (tes). Riwayat
  Aktivitas memakai label Indonesia (`pending` → “Menunggu perangkat”,
  `acknowledged` → “Dikonfirmasi perangkat”, `expired` → “Kedaluwarsa”).
- Rate limit per perangkat: ingest 30/menit, heartbeat 12/menit, polling
  60/menit, ack 30/menit → 429 + `Retry-After`.
- Validasi ingest: payload kosong/field asing/rentang/timestamp non-UTC → 422;
  retry identik 200; timestamp sama nilai beda → 409.
- Offline otomatis 5 menit (`devices:mark-offline`, scheduler tiap menit);
  request invalid tidak menandai online; heartbeat memulihkan.
- Tes: PHP 170 lulus (695 asersi), Flutter 254 lulus, analyze 88 info / 0 error,
  APK debug sukses; 31 pemeriksaan `curl` ke server lokal lulus (401/403/404/
  409/422/429/202/200/201). DB dev bersih: users=4, devices=1, readings=0, logs=0.
- Laporan: `TAHAP_B12_2_INTEGRATION_HARDENING_REPORT.md`.

**Tahap B12.1: pengamanan API ESP32 — selesai di working tree, belum di-commit.**

- Kredensial perangkat: `devices.api_key_hash` (SHA-256, unique), header
  `X-Device-Key`, middleware `device.auth` terpisah dari Sanctum.
  Terbit/rotasi/cabut: `php artisan device:key {id} [--revoke]` (bukan API).
- `POST /api/sensor-readings` kini wajib key; identitas dari key; `device_id`
  lain → 403; retry `recorded_at` sama → 200 tanpa duplikat
  (unique `device_id, recorded_at`).
- Endpoint perangkat: `/device/me`, `/device/heartbeat`, `/device/config`,
  `/device/schedules`, `/device/commands`, `/device/commands/{id}/ack`.
- Kontrol pompa: `POST /devices/{id}/control` → 202 `pending` + `expires_at`
  (5 menit); status `pending/acknowledged/failed/expired`; ack idempoten; relay
  tidak dianggap berubah tanpa ack perangkat.
- Kontrak: `docs/API_CONTRACT_ESP32.md`.
- Tes: PHP 149 lulus (539 asersi; `DeviceAuthTest` 17 tes), Flutter 251 lulus,
  analyze 88 info / 0 error, APK debug sukses. DB dev bersih: users=4,
  devices=1, readings=0, logs=0.
- Laporan: `TAHAP_B12_1_DEVICE_AUTH_API_REPORT.md`.

**Tahap B12: audit integrasi ESP32 ↔ Laravel ↔ MySQL ↔ Flutter — selesai di
working tree, belum di-commit.**

- Rantai ingest terbukti nyata: `POST /api/sensor-readings` (tanpa token) →
  MySQL → `GET /api/sensor-readings?device_id=` → dibaca Flutter.
- 3 bug diperbaiki: sesi MySQL `+00:00` (`recorded_at`/`logged_at` tadinya 8 jam
  di depan), ingest menandai perangkat `online` + `last_seen`, `age_days`
  tanaman kurang 1 hari (bug lama, gagal juga di HEAD `3c507aa`).
- Celah P0 menunggu keputusan: ingest tanpa autentikasi perangkat; perintah
  kontrol tidak bisa diambil ESP32; jadwal/ambang tidak bisa dibaca perangkat;
  belum ada firmware dan `docs/API_CONTRACT_ESP32.md`.
- Tes: PHP 131 lulus (484 asersi). Flutter tidak diubah.
- Laporan: `TAHAP_B12_INTEGRASI_AUDIT_REPORT.md`.
- Berkas berubah: `backend/config/database.php`,
  `backend/app/Http/Controllers/SensorReadingController.php`,
  `backend/app/Http/Resources/PlantResource.php`,
  `backend/tests/Feature/SensorReadingAccessTest.php` + 3 dokumen. DB bersih:
  users=4, devices=1, readings=0.

**Tahap B11 selesai dan sudah di-push: `3c507aa`**
(`fix(app): complete B11 UI and functional audit improvements`, 16 berkas,
b0ef1a0..3c507aa, tanpa force push). HEAD == origin/master == `3c507aa`.
Laporan: `TAHAP_B11_FINAL_UI_FUNCTIONAL_AUDIT_REPORT.md`.
Working tree bersih: 0 berkas berubah, 72 berkas untracked lama (backup/,
design_audit/, consolidation/, visual_check/, laporan lama) — sengaja tidak
di-commit dan tidak dihapus.

### Pekerjaan berikutnya (belum dimulai, menunggu persetujuan)
0. ~~P0 B12: autentikasi perangkat + endpoint perintah/config/heartbeat~~ —
   **selesai B12.1**; ~~rate limit & offline otomatis~~ — **selesai B12.2**.
   Sisa: firmware ESP32 (pin/relay belum dikonfirmasi) dan UI pemilik untuk
   mencetak/mencabut key (sekarang lewat CLI).
1. Backend reset password: `POST /auth/forgot-password` (OTP),
   `POST /auth/verify-otp`, `POST /auth/reset-password` — membebaskan 5 desain
   (Lupa Password, OTP, OTP Lup Pw, Buat Pw baru, Pw berhasil diganti).
2. Telemetri perangkat: migrasi + endpoint `connected_ssid`/`rssi`/`battery`/
   `firmware_version` — membebaskan `detail perangkat bibit.png`.
3. Firmware ESP32 pembaca sensor (pH/TDS/suhu/kelembapan) + relay pompa — satu-
   satunya jalan menaikkan 23 desain berstatus "perlu ESP32".
4. Provisioning Wi-Fi (`POST /devices/{id}/wifi`) dan OTA (`/devices/{id}/firmware`)
   setelah ESP32 punya endpoint lokal — membebaskan 9 desain Wi-Fi/Firmware.
5. Layanan AI hanya bila penyedia/kunci tersedia; sampai itu `available:false`.
6. Pemeriksaan mata atas `design_audit/b11/banding_*.png` (median Δy 1,7-4,1 px,
   metrik histogram 0,064-0,125) untuk koreksi piksel kecil.
7. Tinjau `consolidation/` (152 KB patch lama B1/B2); hapus/arsipkan bila disetujui.
8. Pertimbangkan hapus `mobile_app/lib/screens/tabs/coming_soon_screen.dart`
   (tidak dipakai di mana pun) dan tambah tombol kembali di Manajemen Perangkat.

### Cara melanjutkan sesi berikutnya
- Baca berkas ini + `SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md` (status 42/13/0).
- Angka acuan: PHP 170 lulus / 695 asersi · Flutter 254 lulus · analyze 88 info,
  0 error, 0 warning · APK debug sukses (`mobile_app/build/app/outputs/flutter-apk/app-debug.apk`).
- Emulator `Medium_Phone_API_37` 1080x2400 @420, paket `com.example.mobile_app`.
- MySQL Laragon tidak auto-start; jalankan `mysqld` manual bila perlu data nyata.
- Bukti audit: `design_audit/b11/`. Akun uji `b11.audit@example.com` sudah dihapus;
  DB berisi 4 user, 1 device.

## Tahap B11 — audit final + 5 bug diperbaiki

- 55 PNG diperiksa terhadap katalog & kode: **42 selesai / 13 sebagian / 0 belum**,
  32 desain punya endpoint nyata, 23 perlu ESP32, hardware terverifikasi 0.
- Diperbaiki: `PUT /devices/{id}` mengabaikan `name`; crash `ParentDataWidget`
  di Manajemen Perangkat; 401→500 untuk klien tanpa `Accept` JSON
  (`ForceJsonResponse`); umpan balik "Perangkat berhasil dihapus"; dialog
  ganti nama & hapus diganti layar penuh sesuai PNG.
- Koreksi kejujuran: alur reset password (5 desain) belum punya endpoint;
  tracker dikoreksi dari "ada" menjadi "belum".
- Tes: PHP 130 lulus (480 asersi), Flutter 250 lulus, analyze 0 error/0
  warning (88 info), APK debug sukses dan diuji di emulator.
- Bukti: `design_audit/b11/`.
- Di-commit & di-push sebagai `3c507aa` (16 berkas, 1081+/117-).

## Tahap B10 — Analisis AI (sudah di-push `b0ef1a0`)

- `AnalisisAiScreen` dibangun dari PNG 412x2258: header, pilih perangkat,
  ringkasan AI, kondisi 4 sensor, tren 7 hari, mengapa/rekomendasi/prediksi,
  tombol analisis ulang.
- Kontrak `GET /api/ai-analysis?device_id=` (auth:sanctum) menjawab
  `available:false` + alasan; tidak ada provider/temuan/rekomendasi/prediksi.
- Kondisi dan tren memakai `GET /sensor-readings?device_id=` perangkat
  terpilih. Tanpa perangkat/data → empty state / `--`.
- Loading, empty, error, offline, dan status AI gagal tersedia.
- Navigasi Profil → Analisis AI; UI Preview membuka layar yang sama.
- Tes: PHP 125 lulus (467 asersi), Flutter 243 lulus, analyze 0 error/0
  warning (84 info), APK debug sukses.
- Verifikasi ulang emulator 14 Des 06:06: memuat, kosong, offline, galat AI,
  401, ganti perangkat, kembali — semua lulus; bukti
  `design_audit/b10_verify/` (unduhan APK di-build ulang setelah uji).
- Data uji user 27, device 14, 6 pembacaan dihapus; DB bersih.
- Status 55 desain: **42 Selesai / 13 Sebagian / 0 Belum** (audit B11).
- Sudah di-push dalam `b0ef1a0`.

## Tahap B9.1 — isolasi perangkat, riwayat perawatan, PDF

- Form Tambah punya pilihan **Perangkat** (field sebaris dengan rak); satu
  perangkat otomatis terpilih, dua perangkat memaksa pilih; `device_id`
  dikirim dan divalidasi `exists` + milik pengguna di backend.
- Detail Tanaman memakai `GET /sensor-readings?device_id=<plant.device_id>`.
  Tanpa perangkat/data → `--` dan "Belum ada data sensor"; tidak ada angka
  dari perangkat lain. Dashboard juga diperbaiki membaca perangkat yang
  ditampilkan, bukan pembacaan terbaru seluruh pengguna.
- Riwayat Perawatan: migrasi `care_logs`, endpoint GET/POST
  `/api/plants/{id}/care-logs`, kartu menampilkan catatan terbaru, ketuk untuk
  daftar + tambah catatan; empty state jujur.
- Ekspor PDF: `pdf` + `printing`, data dari `GET /harvests` sesuai filter.
  Berkas uji 1 halaman 4,3 KB dibagikan lewat lembar Android
  (`laporan-panen-20261214.pdf`).
- Bukti isolasi dua perangkat user yang sama: Alpha pH 6,4 / TDS 800 /
  26,5 °C; Beta pH 5,6 / TDS 600 / 29,0 °C di layar Detail masing-masing.
- Tes: PHP 122 lulus (458 asersi), Flutter 239 lulus, analyze 0 error/0
  warning (82 info deprecation), APK debug sukses.
- Data uji (user 26, device 12–13, 2 tanaman, 1 panen, 2 catatan) dihapus;
  DB users=4, devices=1 (device 9 verifikasi lama), plants=0, harvests=0,
  care_logs=0, readings=0.
- Status 55 desain: **39 Selesai / 15 Sebagian / 1 Belum**.
- Sudah di-push dalam `3625c1f`.

## Tahap B9 — kebun, tanaman, panen (sudah di-push `3625c1f`)

- Backend baru: migrasi `plants` + `harvests`, `Plant`, `Harvest`,
  `PlantResource`, `HarvestResource`, `PlantController` (index/store/show/
  update/destroy/harvest), `HarvestController@index`.
- Rute `auth:sanctum`: `GET/POST /plants`, `GET/PUT/DELETE /plants/{id}`,
  `POST /plants/{id}/harvest`, `GET /harvests?from&to`. Semua difilter
  `user_id`; milik pengguna lain → 404.
- Aturan: tanggal tanam ≤ hari ini **WIB**, lubang 1..512, `device_id` harus
  milik sendiri, panen ganda → 422, berat panen opsional (null tetap null).
- Flutter: `Plant`/`Harvest`, `PlantService` (list/get/create/harvest/history);
  Kebun memuat tanaman aktif dengan daftar bergulir + loading/empty/error;
  Tambah menyimpan 201; Detail menandai panen lewat dialog berat opsional;
  tab Statistik menjadi **Laporan Panen** (total kg, jumlah tanaman, rata-rata
  durasi, grafik harian) dari `/harvests`.
- Navigasi: Profil → Kebun Saya; Beranda → Tambahkan tanaman; tab Statistik
  memuat ulang data setiap dibuka.
- Emulator: simpan `Pakcoy B9` 201, detail umur 4 hari, panen berat 1,5 kg,
  laporan `3,25 kg / 2 catatan / 2 tanaman / 12 hari`.
- Temuan diperbaiki: `planted_at` hari ini ditolak karena server UTC →
  validasi + umur memakai `Asia/Jakarta`.
- Tes: `php artisan test` 114 lulus (428 asersi); `flutter test` 236 lulus;
  analyze 0 error/0 warning (81 info deprecation).
- Data uji B9 (user 25, device 11, 3 tanaman, 2 panen) sudah dihapus; DB
  kembali users=4 (user 23 & device 9 adalah data verifikasi lama), plants=0,
  harvests=0, readings=0.
- Status 55 desain: **37 Selesai / 17 Sebagian / 1 Belum**.
- Sudah di-push dalam `3625c1f`.

## Tahap B8.1 — enam state + ilustrasi onboarding (sudah di-push `8f8f978`)

- Baru `lib/screens/devices/device_update_state_screen.dart`: satu layar untuk
  `Ganti Wi-Fi · Menghubungkan/Berhasil/Gagal` dan `Update Firmware ·
  Memperbarui/Berhasil/Gagal` (enum kind/phase). SSID/versi/frekuensi hanya
  dari pemanggil; tanpa nilai → `--` atau teks jujur. Badge dipotong dari PNG.
- Ilustrasi onboarding = crop 1:1 `onboarding_plant.png`; terukur
  x151,1..268,6 y153,4..324,6 vs PNG x151..268 y153..324 (≤0,6 px).
- Langkah 1 onboarding dikoreksi (baris y579/627/674, "Dekatkan ponsel").
- `berhasil di ganti.png` ternyata layar sukses registrasi ("Akun berhasil di
  buat") → `/register-success`, bukan Wi-Fi; status Selesai.
- Navigasi diuji: Profil → Manajemen → Detail → Ganti Wi-Fi / Update firmware;
  Beranda → + Tambah Perangkat → langkah 1 → 2.
- Bukti: `design_audit/b8_*_emu.png` (6 state, 3 onboarding, berhasil diganti).
- `flutter analyze lib test` 0 error/0 warning; `flutter test` 230 lulus;
  APK debug terpasang. Data uji (user 24, device 10) sudah dihapus.
- Status 55 desain: **35 Selesai / 19 Sebagian / 1 Belum** (saat B8.1).
- Sudah di-push `8f8f978`.

## Tahap B5 — Detail Sensor & Pengaturan Sensor (arsip)

Tahap sebelumnya (masih belum di-commit): Tahap 0 (bug bottom navigation) dan Tahap B4
(`TAHAP_B4_TANAMAN_KEBUN_REPORT.md`, `UI_PREVIEW_MODE_REPORT.md`).

## Yang dikerjakan di B5

### Backend (nyata, bukan stub)
- `backend/database/migrations/2026_12_13_160000_add_threshold_columns_to_sensor_settings_table.php`
  — menambah `device_id`, `sensor`, `min_value`, `max_value` + unik (device_id, sensor)
  ke tabel `sensor_settings` yang sudah ada sejak 3.9.8. Migrasi lama tidak diubah.
- `backend/app/Models/SensorSetting.php` — fillable, cast float, relasi `device()`.
- `backend/app/Http/Controllers/SensorSettingController.php` — `index` & `update`.
- `backend/routes/api.php` — `GET/PUT /api/devices/{id}/sensor-settings` di grup
  `auth:sanctum`; bukan pemilik → 404 (pola `DeviceController@show`).
- `backend/tests/Feature/SensorSettingTest.php` — 9 tes / 29 asersi.

Kontrak:
```
GET  /api/devices/{id}/sensor-settings -> [{device_id, sensor, min_value, max_value}]
PUT  /api/devices/{id}/sensor-settings  {"thresholds":[{"sensor":"ph","min":6,"max":7}, ...]}
sensor in ph|tds|temp - min < max (422) - null = ambang dikosongkan
```

### Flutter
- `mobile_app/lib/models/sensor_threshold.dart` (baru)
- `mobile_app/lib/services/sensor_service.dart` — `getThresholds`, `saveThresholds`
- `mobile_app/lib/screens/sensors/sensor_detail_screen.dart` — dibangun ulang 1:1
  dari `detail sensor.png` (chip 5 metrik, kartu nilai, grafik CustomPainter,
  ringkasan hari ini, riwayat)
- `mobile_app/lib/screens/sensors/sensor_settings_screen.dart` — 1:1 dari
  `pengaturan sensor.png` (3 kartu ambang, reset, simpan nyata)
- `mobile_app/lib/widgets/design_kit.dart` — `DField` dapat `fillColor`/`borderColor`
- `mobile_app/lib/screens/dashboard/dashboard_screen.dart` — kartu "Kondisi air"
  membuka Detail Sensor (sasaran ketuk 33,136,348x222)
- `mobile_app/lib/screens/devices/device_detail_screen.dart` — kirim `{id,name}`
- `mobile_app/lib/dev/ui_preview_catalog.dart` — 2 entri jadi `selesai`
- `mobile_app/test/sensor_screens_test.dart` — 24 tes
- `mobile_app/test/ui_preview_test.dart` — 31 selesai / 7 sebagian / 17 belum, 34 pembuka

## Verifikasi (bukti, bukan klaim)

Geometri diukur dari screenshot emulator 1080x2400 @420 yang diskalakan ke lebar 412
terhadap PNG asli:

| Elemen | PNG | Emulator | Selisih |
|---|---|---|---|
| Kartu nilai hijau | x22..385 y142..276 | sama | 0 px |
| Kartu grafik | x24..387 y293..608 | y293..607 | 1 px |
| Ringkasan | x24..387 y647..723 | sama | 0 px |
| Riwayat | x24..387 y761..818 | sama | 0 px |
| Chip 5 metrik | y86..120 w 67/80/93/59/38 | sama | 0 px |
| Kartu pengaturan 1 / 3 | x32..381 y160..301 / y468..609 | sama | 0 px |
| Kartu pengaturan 2 | y314..455 | y314..454 | 1 px |
| Baris reset | x33..380 y626..665 | x33..379 y626..663 | 1-2 px |
| Tombol simpan | x32..381 y684..731 | x32..380 y684..729 | 1-2 px |

Data di layar berasal dari server: pH 6.6, "Diperbarui 04:06:30", badge **Normal**
(ambang 6..7 tersimpan), pengaturan menampilkan 6/7 - 800/1200 - 22/28 hasil PUT nyata
(bukan nilai contoh).
Bukti: `design_audit/detail_sensor_emu.png`, `design_audit/pengaturan_sensor_emu.png`.

## Hasil tes

- `flutter analyze lib`: **0 error, 0 warning** (50 info deprecation lama, di luar B5)
- `flutter test`: **216 lulus** (baseline 174; termasuk 24 tes sensor baru)
- `php artisan test`: **101 lulus / 365 asersi** (baseline 92; +9 `SensorSettingTest`)
- `flutter build apk --debug`: sukses, terpasang di emulator
- Data uji sudah dihapus: `users 3, devices 0, readings 0, sensor_settings 0`
- Tidak ada data sensor palsu: layar hanya menampilkan respons API; metrik tanpa
  kolom backend (Kelembapan, Air) tampil "--"

## Tahap B6 (lanjutan sesi ini)

- Commit B5 `8416e65` sudah di-commit dan **di-push** (HEAD = origin/master).
- B6: dialog `peringatan mati pompa iar.png` (`PumpOffDialogPanel`, dipasang di tab
  Kontrol sebelum `pompa_off`) dan `notification_detail_screen.dart` 1:1 dari
  `detail peringatan.png` dengan data nyata. Laporan:
  `TAHAP_B6_NOTIFIKASI_DETAIL_POMPA_REPORT.md`.
- Kendala: ketuk baris daftar notifikasi belum membuka layar detail di emulator,
  jadi kedua desain tetap **Sebagian**.

## Tahap B6 selesai (sesi 13 Des 2026, lanjutan)

- `detail peringatan.png` **Selesai**: akar masalah `_open()` di daftar notifikasi
  (dialog generik, bukan navigasi) diperbaiki; bukti `design_audit/detail_peringatan_emu.png`.
- `peringatan mati pompa iar.png` **Selesai**: dialog sebelum `pompa_off`, Batal tidak
  mengirim (log server 21:49:44 → 21:51:15 kosong), konfirmasi mengirim satu request.
- `perangkat notifikasi.png` **Selesai**: `notification_preferences` + GET/PUT,
  6 tes backend, layar 1:1, masuk lewat Pengaturan; simpan terbukti di DB.
- Tes: flutter 221 lulus, paginate 107 lulus (386 asersi), analyze bersih, APK ok.
- Rincian: `TAHAP_B6_SELESAI_NOTIFIKASI_PREFERENSI_REPORT.md`.
- **Belum di-commit** (menunggu persetujuan).

## Tahap B8 — onboarding & detail bibit (belum di-commit)

- `lib/screens/onboarding/onboarding_screen.dart`: 3 desain Pengaturan Awal dalam
  satu layar. Langkah 1 → 2 nyata; daftar jaringan/kata sandi/provisioning jujur
  nonaktif; langkah 3 menampilkan "Menunggu perangkat terhubung" kecuali
  `connectedSsid` benar-benar ada.
- Masuk dari Manajemen Perangkat → + Tambah Perangkat dan rute `/onboarding/device`
  (sebelumnya placeholder "belum tersedia").
- `detail perangkat bibit.png` = varian duplikat (beda 4,1% vs `detail perangkat.png`),
  tidak dibuat layar kedua; status Sebagian.
- Bukti emulator: `design_audit/onb1_emu.png`, `onb2_emu.png`, `onb3_emu.png`.
- Tes: analyze 0 error/0 warning, `flutter test` 226 lulus, APK debug terpasang.
- Status 55 desain: **34 Selesai / 12 Sebagian / 9 Belum**.
- Laporan: `TAHAP_B8_ONBOARDING_DAN_BIBIT_REPORT.md`.

## Commit B7

- `5cfb8f4 fix(api): log network errors in debug mode`
- `703b442 feat(device): implement Wi-Fi and firmware UI`
- Push `78cc41f..703b442`; HEAD == origin/master == `703b442aa6f3090e2c0efe958db84bf0569021a3`.
- Perangkat uji (device 9) dikembalikan ke pemilik aslinya, user 23
  (`verif.wifi@example.com`, akun verifikasi yang dibuat hari ini) — bukan
  perangkat pengguna nyata.

## Tahap B7.1 — layar putih & verifikasi Wi-Fi/Firmware

- Layar putih bukan bug aplikasi: `mCurrentFocus=null` (WindowManager emulator
  kehilangan fokus setelah `pm clear` + sapuan ketukan); pulih dengan `am start`.
- `ApiClient` sekarang mencatat exception jaringan (`debugPrint`) — sebelumnya
  semua kegagalan disamarkan jadi "Tidak dapat terhubung ke server".
- `ganti wifi.png` dan `update fimware.png` diverifikasi di emulator lewat alur
  nyata (Profil → Manajemen Perangkat → Detail → baris), kartu selisih 2–3 px;
  nomor perangkat kini 6 digit seperti desain.
- `flutter analyze` bersih, `flutter test` 223 lulus, APK debug terpasang.
- Laporan: `TAHAP_B7_1_WHITE_SCREEN_FIX_REPORT.md`. Belum di-commit.

## Tahap B7 (Wi-Fi & Firmware UI)

- B6 sudah di-commit dan di-push: `78cc41f` (HEAD == origin/master).
- Layar baru: `ganti_wifi_screen.dart`, `update_firmware_screen.dart` (UI 1:1,
  masuk dari Detail Perangkat). 2 tes widget; `flutter test` 223 lulus.
- Status desain: **34 Selesai / 9 Sebagian / 12 Belum**. Wi-Fi & Firmware =
  Sebagian (UI + navigasi, API provisioning/OTA belum ada).
- Blocker sesi ini: setelah login akun uji baru, emulator menampilkan layar
  putih kosong (belum ketemu sebabnya) — tangkapan layar Wi-Fi/Firmware belum ada.

## Status 55 desain

| Status | Jumlah |
|---|---|
| Selesai | 39 |
| Sebagian | 16 |
| Belum | 0 |
| Terintegrasi API nyata | 25 |

## Status Git

- HEAD `3625c1f` = `origin/master`; B9/B9.1 sudah di-push.
- Perubahan B10 di working tree: `AiAnalysisController`, `AiAnalysisTest`,
  rute `/ai-analysis`, model/service/screen AI, tes Flutter, tracker,
  checkpoint, laporan.
- Belum ada commit/push untuk B10; tidak ada `reset --hard`, `clean`,
  `add .`, atau force push.

**Catatan penting untuk commit B5:** beberapa berkas B5 mengimpor berkas B4 yang
belum di-commit (`lib/config/preview_mode.dart`, `lib/screens/garden/*`,
`lib/screens/settings/*`, `lib/screens/preview/*`, `lib/models/plant.dart`,
`lib/models/activity_log.dart`, `lib/services/plant_service.dart`,
`lib/services/activity_service.dart`, `lib/utils/format_tanggal.dart`,
`lib/screens/sensors/riwayat_aktivitas_screen.dart`, `lib/dev/ui_preview_catalog.dart`,
`mobile_app/assets/images/garden/`). Commit B5 tanpa berkas itu membuat HEAD tidak
bisa dikompilasi.

## Kendala / batas yang jujur

- Bilah tab di `detail sensor.png` (y838) tidak digambar: layar dibuka dari Beranda.
- Ikon kanan-atas PNG dipakai sebagai tombol Pengaturan Sensor; bentuk ikon berbeda.
- Chip "Kelembapan"/"Air" selalu "--" (belum ada kolom di `sensor_readings`).
- "Reset ke Default Tanaman" mengosongkan ambang, bukan memuat bawaan tanaman —
  tabel `plants` belum ada (lihat `docs/API_CONTRACT_PLANTS.md`).
- Grafik memakai pembacaan nyata sehingga bentuk garis tidak identik dengan contoh
  PNG; tanpa data tampil pesan kosong, bukan angka contoh.
- Login akun uji baru sempat gagal ("Email atau kata sandi salah") karena kata sandi
  berbeda dengan saat registrasi; verifikasi akhir berhasil setelah diisi ulang —
  bukan bug aplikasi.

## 1 desain BELUM (prioritas berikutnya)

1. `Analisis AI` — butuh layanan analisis/PID; tidak ada data karangan.

Sisanya 19 Sebagian: menunggu tabel/endpoint (plants, harvests, telemetri,
Wi-Fi provisioning, firmware OTA), state UI, atau dialog yang belum 1:1.

## Cara melanjutkan (perintah yang sudah terbukti)

```
D:/Laragon/bin/mysql/mysql-8.4.3-winx64/bin/mysqld.exe --datadir=D:/Laragon/data/mysql-8 --console
cd /d/SMART-HYDROPONIC/backend && php artisan serve --host=0.0.0.0 --port=8000
cd /d/SMART-HYDROPONIC/mobile_app && flutter build apk --debug && adb install -r build/app/outputs/flutter-apk/app-debug.apk
# OCR bukti: powershell -NoProfile -ExecutionPolicy Bypass -File tools/ocr_winrt.ps1 'D:\path\bukti.png'
# (WinRT menolak path bergaris miring; skrip sekarang menormalkannya sendiri)
```

Catatan sesi: cadangan checkpoint B4 disimpan di
`C:\Users\ASUS\AppData\Local\hermes\cache\scratch\checkpoint_b4_backup.md`.

## Tahap 5.4 — sensor settings & detail responsiveness · 16 Des 2026

- Flutter: `screens/sensors/sensor_settings_screen.dart` + `sensor_detail_screen.dart` dibangun ulang dari PNG (DesignCanvas). Overflow diperbaiki dengan Expanded + TextOverflow.ellipsis dan pengurangan DBox width 350→300 px (Settings) + height 135→120 px (Detail).
- Verifikasi visual: 2 halaman sensor (Pengaturan no. 32, Detail no. 33 Figma) diujikan terhadap emulator 412×921 pada text scale 1.0/1.3/1.5. Semua 37 kombinasi widget test lulus.
- Perbaikan kode:
  • `sensor_settings_screen.dart`: DBox width 350→300 px; width input 350→300 px; menambah Expanded + TextOverflow.ellipsis pada tombol "Reset ke Default Tanaman"
  • `sensor_detail_screen.dart`: DBox height 135→120 px; y-position teks 155→145 px
- Hasil pengujian: 477 Flutter tests PASS (termasuk 37 sensor widget tests × 5 viewports × 3 skala).
- `flutter analyze`: 0 error, 0 warning baru (104 info lama tentang deprecated member `package:flutter/material.dart`).
- `flutter build apk --debug`: sukses.
- HEAD & origin/master sama: `b4a799e` — `feat(ui): complete tahap 5.4 sensor settings and detail responsiveness`.
- Git: working tree bersih untuk file proyek yang terkait (hanya 2 source file + 1 test berubah).
- Laporan: `docs/ui_full_reconstruction/TAHAP_5_4_SENSOR_SETTINGS_DETAIL_REPORT.md`.
- Bukti screenshot: `emulator_32_pengaturan_sensor_412.png`, `emulator_33_detail_sensor_412.png`.
- Status: SEMUA TES LULUS, overflow terperbaiki, commit dan push berhasil.

## Startup emulator — putaran 3 (lanjutan sesi terputus) · 17 Des 2026, 18:25

- TARGET: klik dua kali `C:\Users\ASUS\OneDrive\Desktop\SmartHydro Emulator.lnk` → MySQL/database dicek (read-only),
  Laravel otomatis, emulator dijalankan/ditunggu, aplikasi SmartHydro di depan layar. **Tercapai dan diuji nyata.**
- Putaran 2 dari sesi sebelumnya sudah diterapkan (tidak diulang).
- Kegagalan nyata yang ditemukan: resume snapshot cepat-boot AVD `Medium_Phone_API_37.0` macet —
  `emulator-5554 offline` >10 menit, tamu tidak boot. Ditutup dengan `adb emu kill` lalu boot dingin
  (`-no-snapshot-load`); paket + data aplikasi tetap utuh.
- Perubahan `scripts/start_emulator.ps1`: fungsi `Wait-EmulatorBoot` (mengenali `offline` >45 s sebagai macet),
  fallback boot dingin, cek `extension_loaded('intl')` di PHP 8.2.36, peringatan bila ada sesi `flutter test`/`drive`.
- Uji nyata: emulator hidup + APK terpasang **4 s**; klik shortcut saat emulator mati → aplikasi depan layar **12 s**;
  klik kedua → keluar via mutex; Laravel dimatikan → skrip menyalakannya kembali (8 s); dari dalam emulator
  `GET /api/auth/me` → 401 (`PHP/8.2.36`) dan `POST /api/auth/login` → 422.
- Bukti: `docs/evidence_round3_cold_shortcut.png`, `docs/evidence_round3_warm.png`,
  `docs/evidence_round3_after_laravel_restart.png` (OCR: Beranda, "Belum ada perangkat", tab bar; tanpa data sensor palsu).
- Tidak dilakukan: uninstall, wipe data AVD, `migrate:fresh`, restart MySQL, logout, perubahan UI/Figma.
  Belum diuji: cabang "APK belum terpasang", fallback boot dingin otomatis, halaman login tanpa sesi (butuh logout), cabang MySQL mati.
- Laporan: `docs/LAPORAN_PERBAIKAN_STARTUP_EMULATOR.md` §9.
- Catatan: berkas UI Tahap 5.6 (`mobile_app/lib/...`) tetap **belum di-commit** dan tidak disentuh pada putaran ini.
