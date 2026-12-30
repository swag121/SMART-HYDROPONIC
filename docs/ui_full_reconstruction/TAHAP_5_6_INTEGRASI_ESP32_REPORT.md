# TAHAP 5.6 — INTEGRASI ESP32 NYATA, PERBAIKAN WI-FI, COMMIT + PUSH

Tanggal: 30 Desember 2026 · Status: SELESAI (commit & push)

## 1. Ringkasan pekerjaan

Tahap ini menutup pekerjaan yang sebelumnya tertinggal di working tree (Tahap 5.5–5.6)
dan membuktikan rantai penuh **ESP32 → Laravel → MySQL**.

1. **ESP32 tersambung nyata ke backend.** Firmware di papan (COM11, ESP32 DevKit +
   CH340) menyambung ke hotspot laptop, mengirim heartbeat + pembacaan sensor.
2. **Bug Wi-Fi ditemukan dan diperbaiki:** SSID hotspot sebenarnya `"vivo "` dengan
   spasi di belakang (5 karakter) — `netsh` menampilkan ter-trim sebagai `vivo`.
   Firmware gagal karena SSID tidak cocok.
3. `secrets.h` (tidak ikut git) diarahkan ke hotspot aktif dan IP LAN laptop saat ini
   (`10.219.39.234`).
4. `connectWifi()` di `main.cpp` diberi fallback ambang keamanan: coba WPA2 lalu WPA3
   (hotspot `vivo` memakai WPA3-Personal/SAE; default library menolak SAE).
5. Pekerjaan working tree di-commit dalam 4 commit terpisah, rebase ke atas
   `origin/master`, lalu di-push.

## 2. Berkas yang berubah (commit `5b1d45e`, `dca2c91`, `290298d`, `b4ceaf7`)

### Backend (`5b1d45e`)
- `backend/app/Http/Controllers/DeviceController.php` — perintah `nutrisi_on` dan
  `nutrisi_off` diterima di antrean kontrol (202).
- `backend/app/Http/Controllers/SensorReadingController.php` — batas atas TDS
  `5000 → 10000` pada store dan update.
- Migrasi `device_status_logs` — `status` jadi `varchar`; guard driver non-MySQL
  (migrasi dibiarkan apa adanya atas keputusan pemilik proyek).
- `backend/tests/Feature/DeviceControlTest.php` — tes antrean perintah nutrisi.

### Aplikasi Flutter (`dca2c91`)
- `dashboard_screen.dart` — state skeleton/terisi/offline/galat, chip status, lonceng
  badge, kartu tanaman, bagian Pemeriksaan (pompa dari `device_status_logs`, pH dari
  ambang tersimpan).
- `bottom_nav_bar.dart` — pill aktif beranimasi (`AnimatedPositioned`), ikon aktif
  membesar, garis atas + bayangan.
- `statistik_tab_screen.dart` — laporan panen nyata + grafik harian + ekspor PDF.
- `kontrol_tab_screen.dart`, `jadwal_tab_screen.dart` — sakelar jujur, konfirmasi mati
  pompa, CRUD jadwal.
- `profil_hub_screen.dart`, `profile_screen.dart`, `notification_preference_screen.dart`,
  `panduan_bantuan_screen.dart`, `edit_profil_screen.dart`, `ubah_password_screen.dart`.
- `kebun_saya_screen.dart`, `detail_tanaman_screen.dart`, `tambah_tanaman_screen.dart`.
- `riwayat_aktivitas_screen.dart`, `sensor_detail_screen.dart`,
  `sensor_settings_screen.dart`, `notification_detail_screen.dart`, `notifikasi_screen.dart`.
- `main_screen.dart` — sapaan dari `AuthSession`, callback ke tab Kontrol.
- `design_kit.dart`, `device_update_state_screen.dart`, `ganti_wifi_screen.dart`,
  `update_firmware_screen.dart`.
- Ikon adaptif Android: `mipmap-anydpi-v26/ic_launcher.xml`, 5 `ic_launcher_foreground.png`,
  `values/ic_launcher_background.xml`; ikon lama 5 densitas + `assets/images/nav/jadwal.png`.
- `test/dashboard_extras_test.dart` — 9 tes baru; `garden_screens_test.dart` 1 baris.

### Firmware + tooling (`290298d`)
- `firmware/platformio.ini`, `include/config.h`, `include/secrets.example.h`,
  `src/main.cpp`, `.gitignore`.
- `visual_check/ph_monitor*.html`, `realtime_monitor*.html`.
- `visual_check/tahap5_6_emu_login.png` — tangkapan emulator.

### Skrip (`b4ceaf7`)
- `scripts/start_emulator.ps1`, `scripts/start_backend.bat` — path mesin lokal
  (`C:\development\android-sdk`, `C:\laragon\...`, PHP 8.4.24 + intl), `projectRoot`
  relatif dari lokasi skrip, `ANDROID_HOME`/`JAVA_HOME`/`PATH`, `ping` pengganti
  `timeout` di .bat.

### Tidak di-commit (sengaja)
- `firmware/backup/aquacore_original_4mb.bin` — biner 4 MB, ditambahkan ke
  `firmware/.gitignore` (`backup/`).
- `firmware/include/secrets.h` — berisi SSID/sandi Wi-Fi/device key, sudah ter-ignore.

## 3. Verifikasi yang dijalankan

| Pemeriksaan | Hasil |
|---|---|
| `php artisan test` (DB tes `smart_hydroponic_test`) | **171 lulus, 700 asersi** |
| `flutter analyze lib test` | **0 error, 0 warning**, 103 info (deprecation lama) |
| `flutter test` | **486 lulus** |
| `pio run` | sukses — RAM 16,1 %, Flash 85,7 % |
| Upload ke ESP32 (COM11) | sukses, hash terverifikasi |
| Serial: `[WIFI] Terhubung, IP=10.219.39.200` | tersambung ke hotspot laptop |
| Serial: `[NTP] Waktu tersinkron (UTC)` | NTP OK |
| Serial: `[HB] OK` | heartbeat diterima backend |
| Serial: `[SENSOR] Terkirim HTTP 201` | pH 3,8358 / TDS 306,47 masuk MySQL |
| DB: `devices.status=online`, `last_seen=2026-12-30 15:59:14` | perangkat dianggap online |
| DB: `sensor_readings` id 1400–1402 | pembacaan hari ini tersimpan |
| `flutter build apk --debug` | sukses |
| Emulator: `MainActivity` fokus, crash log kosong | aplikasi jalan, layar Beranda login terlihat |
| DB asli `smart_hydroponic` | 8 user, 1 device — tidak tersentuh oleh tes |

Catatan: tes backend memerlukan MySQL hidup; MySQL dinyalakan untuk sesi ini dan
database tes `smart_hydroponic_test` dibuat terpisah dari database asli.
`flutter build apk --debug` dijalankan dengan `API_BASE_URL=http://10.0.2.2:8000/api`
untuk emulator. HP fisik (7x4dytnzto4teukv) masih berstatus `unauthorized` (USB
debugging belum diizinkan di HP) sehingga uji HP fisik belum dilakukan.

## 4. Status Git

- Rebase 3 commit lokal di atas `origin/master` (`9e8efa9`) → tanpa konflik.
- Urutan commit terakhir: `5b1d45e` (api) → `dca2c91` (app) → `290298d`
  (firmware) → `b4ceaf7` (scripts).
- `origin/master` sebelumnya 4 commit di depan (dokumen + perbaikan startup
  emulator), semuanya sudah ikut terbawa.
- Working tree akhir: hanya `firmware/backup/` (di-ignore) — bersih.

## 5. Kendala / temuan terbuka

1. **Hotspot `vivo` WPA3-Personal.** Firmware kini mencoba WPA2 lalu WPA3; bila
   hotspot diganti ke jaringan WPA2 biasa, cukup ganti `secrets.h`.
2. **IP LAN hotspot berubah-ubah** (sekarang `10.219.39.234`, ESP dapat
   `10.219.39.200`). Setiap kali laptop pindah jaringan, `API_BASE_URL` di
   `secrets.h` harus disesuaikan lalu flash ulang.
3. **Suhu `NULL`** — DS18B20 tidak terbaca (`temperature` tidak ada di payload).
   Perlu periksa sensor/GPIO D4.
4. **pH 3,83** — nilai rendah; perlu cek kalibrasi/probe (nilai TDS 306 stabil).
5. **Flow sensor** dihitung tapi belum dikirim; `relay_state` belum dilaporkan;
   dispatcher jadwal backend belum ada (catatan dari audit working tree).
6. **Klaim UI tanpa data**: chip "Kelembapan/Air" selalu `--`, jam tenang
   preferensi belum berefek di backend, mode Otomatis/Manual belum didukung.
7. **Laporan/checkpoint**: dokumen ini + pembaruan checkpoint mencatat status
   Tahap 5.6; evaluasi ChatGPT (`docs/HANDOFF_CHATGPT_DRAFT.md`) belum dikirim
   (menunggu tinjauan pengguna).
