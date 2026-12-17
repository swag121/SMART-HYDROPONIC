# HERMES — INSTRUKSI MELANJUTKAN PROYEK (SESI BERIKUTNYA)

Dibuat: 16 Desember 2026, 08:35 · untuk melanjutkan setelah sesi Hermes ditutup.

## 1. Lokasi proyek

| Hal | Path |
|---|---|
| Root proyek | `D:\SMART-HYDROPONIC` |
| Flutter app | `D:\SMART-HYDROPONIC\mobile_app` |
| Backend Laravel (jangan diubah tanpa izin) | `D:\SMART-HYDROPONIC\backend` |
| 55 PNG desain resmi (jangan diubah) | `D:\SMARTHYDROPONIK\hydroponik_design\iot` |
| Spesifikasi Figma | `D:\SMART-HYDROPONIC\visual_check\figma_spec.json` |
| Figma | https://www.figma.com/design/Lf4fYZk21AnQToQNZzejeL/iot?node-id=0-1 |
| Aturan penutup tahap (wajib dibaca) | `docs\ATURAN_HANDOFF_TAHAP.md` |
| Checkpoint | `SMART_HYDRO_EXECUTION_CHECKPOINT.md` |
| Tracker | `SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md` |
| Matriks 55 UI | `SMART_HYDRO_55_UI_VERIFICATION_MATRIX.md` |

## 2. Commit GitHub terakhir

- `c4a7976` — `feat(ui): complete tahap 3 responsive auth and garden verification`
  (di-push ke `origin/master`, diverifikasi `HEAD`=`origin/master`).
- Sebelumnya: `30ddcba` — Tahap 1–2.
- Commit Tahap 4 dibuat pada checkpoint ini:
  `feat(ui): complete tahap 4 device onboarding precision`
  (hash final lihat `git log -1`; status push dicatat di bagian 10 laporan Tahap 4).

## 5. Tahap yang sudah selesai (termasih PARTIAL: 5.6-A koreksi audit 55 desain)

| Tahap | Isi | Status |
|---|---|---|
| 1 | Audit 55 UI, tema `AppTheme.data`, tes 411, harness `flutter drive` | SELESAI & di-commit (`30ddcba`) |
| 2 | Presisi Autentikasi + batas skala `DesignCanvas` 1,0 | SELESAI & di-commit (`30ddcba`) |
| 3 | Reflow Registrasi, wordmark splash, login ±6 px, verifikasi Beranda/Kebun | SELESAI & di-commit (`c4a7976`) |
| 4 | Perangkat & Onboarding: entri 24, status kartu, tautan dekat nav bar, onboarding | SELESAI (commit checkpoint ini) |
| 5 | Tahap 5.6-A: Koreksi audit 55 desain (verifikasi emulator, audit backend) | PARTIAL (35 PASS, 1 BLOCKED, 5 IN_PROGRESS, 14 NOT TESTED) |

## 4. Perubahan yang belum di-commit (isi Tahap 4)

```
mobile_app/lib/dev/ui_preview_catalog.dart
mobile_app/lib/screens/devices/manajemen_perangkat_screen.dart
mobile_app/lib/screens/devices/hapus_perangkat_screen.dart
mobile_app/lib/screens/devices/ganti_nama_perangkat_screen.dart
mobile_app/lib/screens/devices/ganti_wifi_screen.dart
mobile_app/lib/screens/devices/device_update_state_screen.dart
mobile_app/lib/screens/devices/update_firmware_screen.dart
mobile_app/test/ui_preview_test.dart            (hitungan galeri 51 -> 52)
mobile_app/test/tahap4_device_test.dart         (baru, 6 tes)
docs/ui_full_reconstruction/TAHAP_4_DEVICE_ONBOARDING_REPORT.md
docs/ui_full_reconstruction/evidence/tahap4/    (33 berkas bukti)
visual_check/tahap4_before/, visual_check/tahap4_emu/  (11 screenshot x 2)
SMART_HYDRO_55_UI_VERIFICATION_MATRIX.md, SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md,
SMART_HYDRO_EXECUTION_CHECKPOINT.md             (blok Tahap 4)
HERMES_RESUME_INSTRUCTIONS.md                   (berkas ini)
```

Tidak di-stage (bukan pekerjaan tahap ini, jangan dihapus): `backup/`, `consolidation/`,
`design_audit/`, `HASIL_FINAL_KONSOLIDASI_GIT.md`, `KONSOLIDASI_GIT_B1_B2_B3_LAPORAN.txt`,
`LAPORAN_PROGRES_AKTUAL_SMARTHYDRO.md`, `OFFICIAL_55_DESIGN_IMPLEMENTATION_AUDIT.txt`,
`SMART_HYDRO_DESIGN_SYNC_MASTER_REPORT.txt`, `TAHAP_B1_*`, `TAHAP_B2_*`, `TAHAP_UI_*`,
`startup_run*.log`.

## 5. Lokasi laporan dan screenshot

| Tahap | Laporan | Bukti |
|---|---|---|
| 1 | `docs/ui_full_reconstruction/TAHAP_1_FOUNDATION_AUDIT_REPORT.md`, `TAHAP_1_AUDIT_55_UI.md` | `docs/ui_full_reconstruction/evidence/tahap1_2/` |
| 2 | `docs/ui_full_reconstruction/TAHAP_2_AUTH_PRECISION_REPORT.md` | `evidence/tahap2/` |
| 3 | `docs/ui_full_reconstruction/TAHAP_3_DASHBOARD_GARDEN_REPORT.md` | `evidence/tahap3/` |
| 4 | `docs/ui_full_reconstruction/TAHAP_4_DEVICE_ONBOARDING_REPORT.md` | `evidence/tahap4/` (sebelum_/sesudah_/banding_) |
| Katalog+OCR mentah | `visual_check/tahap1_catalog_map.json`, `tahap1_ocr.json`, `tahap*_emu/` | — |

Alat ukur: `tools/ocr_winrt.ps1` (OCR Windows, argumen path pakai backslash),
`scripts/tahap1_*.py`. `vision_analyze` tidak dapat dipakai (error koneksi).

## 6. Hasil pengujian terakhir (16 Des 2026, 08:35)

| Perintah | Hasil |
|---|---|
| `flutter test` | **423 lulus**, 0 gagal |
| `flutter analyze lib test` | **0 error, 0 warning**, 96 info (`deprecated_member_use` → `package:material_ui`) |
| Galeri UI Preview (51→52 layar × 5 lebar × 3 skala) | lulus tanpa overflow |
| Emulator `emulator-5554` (Android 17/API 37, 411×915 dp) | aplikasi terpasang, `MainActivity` fokus, 0 FATAL |

## 7. Kendala yang belum selesai

1. **Backend HTTP-503** untuk permintaan data perangkat/sensor (auth route hidup: 401 tanpa token).
   Laravel + MySQL **tidak boleh diubah**; penyebab belum diselidiki. Akibat: keadaan terisi
   Beranda (11), Kebun isi (34), Detail Tanaman (36), jumlah perangkat, dan alur login nyata
   belum bisa diuji/dibandingkan.
2. **Endpoint belum ada**: kirim/verifikasi OTP, reset password, OTA firmware, provisioning Wi-Fi,
   daftar SSID, upload foto, kolom `gardens` (nama kebun di Manajemen 27/28).
3. **ESP32 belum terintegrasi**: `POST /devices/{id}/control` hanya 202 (antrean); SSID/RSSI/
   baterai/firmware tidak dilaporkan perangkat → UI menulis "Belum dilaporkan".
4. **UI-SCALE-002**: 54 layar masih kanvas absolut → 320 dp turun-skala 0,777; teks 1,5× bisa
   menabrak (hanya Registrasi yang sudah direflow).
5. **Dua entri galeri tanpa layar**: 55 `Bottom navigation.png`, dan 2 frame kosong
   (`login.png`, `login-2.png` — bukan UI).
6. **Sisa presisi**: 25/26 dy naik 1,7→4,3 dan 1,4→3,3 karena tautan digeser 22 px dari nav bar;
   27/28 dy 7,1/9,6 (nama kebun belum ada); 33 dy 0,7 tetapi 44% (nilai sensor kosong).
7. `flutter drive` melepas APK dari emulator setiap selesai → jalankan `flutter run` sebelum menutup sesi.

## 8. Instruksi melanjutkan

### Tahap 4 (sudah selesai — hanya verifikasi bila diperlukan)

1. `git log -1` pastikan commit `feat(ui): complete tahap 4 device onboarding precision` ada
   dan `git rev-parse HEAD` = `git rev-parse origin/master`.
2. Bila Tes gagal setelah perubahan lain, baca `test/tahap4_device_test.dart` sebelum mengubah kode.

### Tahap 5 (belum dimulai — usulan)

1. Reflow bertahap layar perangkat yang masih kanvas absolut dan bermasalah di 320 dp /
   skala 1,5× (mulai Hapus Perangkat, pola `register_screen.dart`: Column + jarak dari PNG).
2. Pengaturan & Sensor: tab Detail Sensor + grafik (33), ambang batas (32) — hanya dengan data nyata.
3. Beri layar untuk entri 55 (Bottom navigation) atau tandai resmi "bukan layar".
4. Sisa presisi: 25/26/27/28/33 (lihat bagian 7), notifikasi (39: +34 px), dialog pompa (42).
5. Minta izin untuk menyalakan Laragon/MySQL atau kredensial uji agar alur nyata
   (login → Beranda → Manajemen → Detail) bisa diuji di emulator.

### Aturan yang tidak boleh dilanggar

- **Jangan migrasi Supabase** dan jangan ubah MySQL, backend Laravel, firmware ESP32, atau PNG desain
  tanpa izin eksplisit pengguna. Database tetap MySQL; migrasi ditunda sampai UI selesai.
- Jangan membuat data sensor/perangkat/tanaman palsu; gunakan `--` / "Belum ada data sensor".
- Jangan klaim login/OTP/reset/provisioning/kontrol berhasil tanpa bukti perangkat nyata.
- Jangan `git reset --hard`, `git clean`, atau force push; jangan hapus pekerjaan lama.
- Stage file secara eksplisit (tanpa `git add .`/`-A`); commit+push hanya setelah pemeriksaan
  keamanan dan tes lulus, dan tutup tahap sesuai `docs/ATURAN_HANDOFF_TAHAP.md`
  (termasuk menyiapkan laporan untuk percakapan ChatGPT "Alur Aplikasi Hydroponik (19)" dan
  meminta pengguna meninjau sebelum dikirim — jangan melewati login/captcha).

## 9. Perintah cepat

```bash
cd /d/SMART-HYDROPONIC/mobile_app
flutter analyze lib test
flutter test
flutter run -d emulator-5554 --no-enable-impeller
# capture audit (melepas APK setelah selesai):
AUDIT_OUT="D:/SMART-HYDROPONIC/visual_check/tahapN_emu" flutter drive \
  --driver=test_driver/audit_driver.dart --target=integration_test/audit_capture_test.dart \
  -d emulator-5554 --no-enable-impeller --dart-define=ONLY=02,08,10
```

## 9. Startup otomatis SmartHydro — status per 17 Des 2026, 18:25

Satu pintu: `scripts/start_emulator.ps1`. Shortcut `C:\Users\ASUS\OneDrive\Desktop\SmartHydro Emulator.lnk`
(plus salinan `D:\SmartHydro Emulator.lnk`) menunjuk ke skrip itu. `start_all.ps1` mendelegasikan ke skrip yang sama.

Urutan skrip: mutex satu instance → bersihkan sisa `flutter run` proyek ini (+ peringatan sesi `flutter test`/`drive`)
→ cek MySQL :3306 + database `smart_hydroponic` (read-only) → cek PHP `D:\Laragon\bin\php\php-8.2.36\php.exe` + intl
→ pastikan Laravel :8000 (start otomatis, wajib `/api/auth/me` = 401) → pastikan `emulator-5554` (boot cepat, fallback
boot dingin `-no-snapshot-load`) → cek paket via ADB (sudah ada = tidak build ulang; belum = `build apk` + `install -r`)
→ `am start -S -W` → verifikasi `topResumedActivity` + `pidof`.

Waktu nyata terukur: 4 s (emulator hidup), 8 s (Laravel mati), 12 s (emulator mati, boot cepat berhasil).
Kalau boot cepat macet (pernah terjadi: `offline` >10 menit), skrip menutup emulator lalu boot dingin ~50-60 s.

Yang belum bisa diverifikasi tanpa izin: cabang APK belum terpasang, halaman login tanpa sesi (butuh logout),
cabang MySQL mati (dilarang restart MySQL). Detail: `docs/LAPORAN_PERBAIKAN_STARTUP_EMULATOR.md` §9.

Belum di-commit (sengaja, pekerjaan UI Tahap 5.6): `mobile_app/lib/**`, `mobile_app/test/ui_preview_test.dart`,
`SMART_HYDRO_55_UI_VERIFICATION_MATRIX.md`, `SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md`.
