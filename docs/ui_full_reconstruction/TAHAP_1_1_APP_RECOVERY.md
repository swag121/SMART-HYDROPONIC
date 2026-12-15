# TAHAP 1.1 — PEMULIHAN APLIKASI SMART HYDROPONIC

Tanggal: 16 Desember 2026, 05:00 (waktu emulator bergeser; jam host 22:5x 15 Des)
Emulator: `emulator-5554` · Android 17 (API 37) · 1080×2400 @420 dpi
Proyek: `D:\SMART-HYDROPONIC\mobile_app` · HEAD `75a2a9a` · tanpa commit baru

Hasil: **aplikasi kembali terpasang, ikon ada di launcher, dibuka dari ikon,
tidak crash**. Tidak ada berkas kode yang diubah.

## 1. Penyebab aplikasi hilang

Aplikasi **benar-benar tidak terpasang** setelah audit Tahap 1 — bukan sekadar
ikonnya hilang, bukan crash, bukan package berubah.

Penyebabnya prosedur audit, bukan kode: `flutter drive` (untuk
`integration_test/audit_capture_test.dart`) menginstal APK debug yang
diinstrumentasi dengan **applicationId yang sama** (`com.example.mobile_app`),
lalu perkakas Flutter **melepas pemasangan APK itu** saat tes selesai.
Hasilnya paket hilang dari perangkat dan ikonnya lenyap dari launcher.

Bukti yang tersedia:
- Konfigurasi tidak berubah: `applicationId = "com.example.mobile_app"`,
  `namespace` sama, `AndroidManifest.xml` masih `android:label="Smart Hydroponic"`
  + `MainActivity` dengan kategori `LAUNCHER`.
- `git diff mobile_app/lib/main.dart mobile_app/android/` → **kosong**.
- Log audit menunjukkan siklus pasang-jalan-berhenti:
  `Installing build\app\outputs\flutter-apk\app-debug.apk...` lalu
  `am force-stop com.example.mobile_app` dari perkakas Flutter.
- Kondisi setelah audit: `pm path com.example.mobile_app` → kosong;
  `pm list packages -3` → **0 paket**.
- `flutter run` biasa memasang ulang dan aplikasi jalan normal → masalahnya
  pemasangan, bukan build atau kode.

Batas bukti yang jujur: baris log "uninstall" itu sendiri **tidak tertangkap**
karena buffer logcat sudah berputar. Kesimpulan di atas bersandar pada empat
fakta di atas, bukan pada satu baris log penghapusan.

## 2. Bukti kondisi sebelum perbaikan

| Pemeriksaan | Hasil sebelum perbaikan |
|---|---|
| `adb devices` | `emulator-5554  device` (emulator sehat) |
| `adb shell pm list packages -3` | kosong (0 paket pihak ketiga) |
| `adb shell pm path com.example.mobile_app` | kosong |
| `adb shell dumpsys package com.example.mobile_app` | `Unable to find package` |
| `pm list packages` total | 264 paket (hanya sistem) |
| `flutter devices` | emulator terdeteksi normal |
| `git diff` pada `main.dart`, `android/` | kosong |
| `applicationId` / `namespace` | `com.example.mobile_app` (tidak berubah) |

## 3. Berkas yang diperiksa

| Berkas | Hasil |
|---|---|
| `mobile_app/lib/main.dart` | tidak berubah; `initialRoute: AppRoutes.splash`, entry point tetap `lib/main.dart` |
| `mobile_app/android/app/build.gradle.kts` | `applicationId` & `namespace` = `com.example.mobile_app` |
| `mobile_app/android/app/src/main/AndroidManifest.xml` | label "Smart Hydroponic", `MainActivity`, `LAUNCHER` utuh |
| `mobile_app/lib/routes/app_routes.dart` | 16 rute tetap; tidak diubah selama audit |
| `mobile_app/pubspec.yaml` / `.lock` | ditambah `dev_dependency: integration_test` (satu-satunya perubahan konfigurasi Tahap 1) |
| `mobile_app/integration_test/audit_capture_test.dart` | entry point tes; tidak menyentuh `lib/main.dart` |
| `mobile_app/test_driver/audit_driver.dart` | driver tes; hanya menulis screenshot |
| `mobile_app/test/ui_preview_test.dart` | ditambah tes overflow; tidak mengubah aplikasi |
| `scripts/tahap1_*.py`, `visual_check/*` | skrip & data audit; di luar APK |

Kesimpulan: dari 15 berkas yang dimodifikasi (bukan 29 — 29 adalah angka
`git status` termasuk untracked), **tidak ada satu pun** yang mengubah entry
point, applicationId, manifest, atau routing aplikasi. Yang berubah hanya
katalog preview, 5 layar Autentikasi, tes, dan dokumen pelacak.

## 4. Berkas yang diubah saat pemulihan

**Tidak ada.** Tidak ada kode, manifest, gradle, atau konfigurasi yang disentuh.
Yang dihasilkan hanya:
- APK debug hasil build (`mobile_app/build/app/outputs/flutter-apk/app-debug.apk`,
  artefak build, bukan sumber),
- 4 screenshot bukti di `visual_check/tahap1_1_*.png`,
- laporan ini.

Data aplikasi: paket sudah tidak ada sebelum pemulihan, jadi **tidak ada data
yang saya hapus**. Konsekuensi yang harus Anda tahu: sesi login tersimpan
(token di `flutter_secure_storage`) ikut hilang bersama paket, sehingga aplikasi
kini membuka di layar Login. Data di server (akun, tanaman, jadwal, sensor)
tidak tersentuh.

## 5. Langkah pemulihan

1. `flutter devices` → emulator-5554 terdeteksi.
2. `flutter pub get` → `Got dependencies!` (tidak ada perubahan dependensi baru).
3. `flutter run -d emulator-5554 --no-enable-impeller` (entry point default
   `lib/main.dart`, build debug) → memasang ulang APK, aplikasi terbuka.
4. Screenshot `tahap1_1_run1.png`; `pm path` kembali berisi `base.apk`.
5. Sesi `flutter run` ditutup dengan `q` → log `Application finished.`;
   `am force-stop` mematikan proses tetapi **tidak** melepas pemasangan
   (`pm path` masih ada setelah sesi ditutup).
6. Uji dari launcher: `KEYCODE_HOME` → buka app drawer → `uiautomator dump`
   menemukan node `text="Smart Hydroponic"` (ikon launcher), screenshot
   `tahap1_1_launcher_ikon.png`, lalu **mengetuk ikon itu** (`input tap 412 1983`).
7. Verifikasi: `mCurrentFocus=...MainActivity`, 1 proses hidup, screenshot
   `tahap1_1_dibukadari_launcher.png`, layar Login dirender (bukan layar putih
   atau hitam).

## 6. Hasil `flutter run`

- Build debug sukses, APK terpasang, `Application finished.` saat `q` ditekan.
- Selama sesi: `D/ProfileInstaller: Installing profile for com.example.mobile_app`,
  `DesktopExperienceFlags` normal, tanpa `FATAL EXCEPTION`, tanpa `E/flutter`.
- Saat dijalankan, aktivitas terdepan: `com.example.mobile_app/.MainActivity`.
- Layar yang tampil: **Login** ("Masuk ke SmartHydro", field Email/Password,
  tombol Masuk, Google/Apple) — sesuai harapan karena token lokal hilang.

## 7. Screenshot

| Berkas | Isi |
|---|---|
| `visual_check/tahap1_1_run1.png` | aplikasi setelah `flutter run` (layar Login) |
| `visual_check/tahap1_1_launcher.png` | aplikasi setelah diluncurkan lewat intent launcher |
| `visual_check/tahap1_1_launcher_ikon.png` | app drawer: ikon berlabel "Smart Hydroponic" |
| `visual_check/tahap1_1_dibukadari_launcher.png` | hasil mengetuk ikon tersebut |

## 8. Status ikon di launcher

- `cmd package query-activities -a MAIN -c LAUNCHER` → `com.example.mobile_app/.MainActivity`.
- `cmd package resolve-activity com.example.mobile_app` → `MainActivity`.
- `uiautomator dump` pada app drawer (launcher Pixel) → node
  `text="Smart Hydroponic"`, `clickable="true"`, `bounds="[285,1838][540,2129]"`.
- Mengetuk node itu membuka aplikasi (bukan dialog "aplikasi tidak ditemukan").

## 9. Hasil membuka ulang aplikasi

| Uji | Hasil |
|---|---|
| Buka dari ikon launcher | LULUS — `MainActivity` jadi fokus, proses hidup |
| Crash saat start | Tidak ada (`logcat` bersih dari FATAL/AndroidRuntime crash) |
| Layar awal | Login, dirender penuh (OCR membaca judul, 2 field, tombol) |
| Data aplikasi | Kosong karena paket sebelumnya sudah dilepas; tidak ada yang saya hapus |

## 10. Status Git

- Branch `master`, HEAD `75a2a9a`, **tanpa commit/push**.
- Tidak ada `git reset --hard`, tidak ada `git clean`, tidak ada berkas dihapus.
- Tidak ada perubahan backend, MySQL, firmware, Figma, atau PNG desain.
- Perubahan Tahap 1 tetap utuh di working tree (15 berkas dimodifikasi +
  berkas baru audit).

## Catatan untuk Tahap 2 (pencegahan)

1. Setiap `flutter drive` / `flutter test integration_test` akan **melepas
   aplikasi** setelah selesai. Setelah audit, jalankan `flutter run` sekali
   supaya ikon kembali. Ini sudah dilakukan sekarang.
2. Usulan Tahap 2: beri `applicationIdSuffix ".audit"` pada buildType khusus
   audit, supaya APK uji tidak pernah menimpa/menghapus aplikasi utama.
3. Jangan jalankan `flutter drive` sebagai langkah terakhir sebelum demo;
   urutkan `flutter run` di akhir.

STOP — aplikasi sudah kembali berjalan normal. Menunggu persetujuan sebelum Tahap 2.
