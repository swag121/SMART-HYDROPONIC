# Laporan Perbaikan Startup Otomatis — SMART HYDROPONIC (Emulator)

Tanggal: 17 Desember 2026 · Root: `D:\SMART-HYDROPONIC` · Perangkat uji: `emulator-5554` (Medium_Phone_API_37.0)
Setiap klaim di bawah berasal dari perintah yang benar-benar dijalankan pada mesin ini. Yang tidak dapat dibuktikan ditulis apa adanya.

---

## 1. Ringkasan

Shortcut **`D:\SmartHydro Emulator.lnk`** → `powershell -NoProfile -ExecutionPolicy Bypass -File "D:\SMART-HYDROPONIC\scripts\start_emulator.ps1"` sekarang membuka emulator **dan** memasang serta membuka aplikasi sampai halaman login tampil.

Hasil akhir (terbukti, bukan asumsi):

- `topResumedActivity = com.example.mobile_app/.MainActivity` setelah startup dijalankan dari shortcut.
- Halaman login benar-benar tergambar (OCR layar emulator, `docs/evidence_login_after_startup_fix.png`):
  "Masuk ke SmartHydro", "Email atau nomor HP", "Password", "Masuk", "Lupa password?", "Daftar".
- Tidak ada proses `dart.exe`/`flutter` yang tertinggal setelah script selesai.
- Klik kedua saat startup masih berjalan langsung keluar tanpa menjalankan flutter kedua.

---

## 2. Temuan pemeriksaan (tugas 1–6)

| No | Yang diperiksa | Hasil nyata |
|---|---|---|
| 1 | Isi `scripts/start_emulator.ps1` + skrip yang dipanggil | Script memanggil `adb.exe`, `flutter.bat`, `php.exe` (8.2.36), `mysql.exe`, `emulator.exe` langsung. `start_all.ps1` adalah jalur kedua yang juga menjalankan `flutter run` sendiri. |
| 2 | Kesiapan `emulator-5554` | Boot dicek lewat `getprop sys.boot_completed = 1` dan benar-benar siap (`emulator-5554 device`), tetapi **package manager belum tentu siap** saat itu → sekarang ada probe `pm list packages android` sebelum instalasi. |
| 3 | APK masih terpasang | `adb shell pm list packages` → `package:com.example.mobile_app` ada. Paket **tidak** pernah di-uninstall pada perbaikan ini. |
| 4 | Flutter berhenti / gagal build / gagal instal / tidak membuka app | `flutter run` **resident** adalah titik rapuh: dua proses flutter bersamaan membuat `bin\cache\engine.stamp` terkunci dan `flutter.bat` keluar senyap ("Unable to determine engine version", terdokumentasi `docs/STARTUP_ERROR_FIX_REPORT.md`). Script lama juga **tidak memverifikasi apa pun** setelah `flutter run` — jadi bila flutter mati, yang terlihat hanya emulator menyala dengan layar beranda. |
| 5 | Log Flutter & Android | Log perbaikan lama di `docs/` dan stdout `flutter run`: tidak ada FATAL/crash aplikasi; baris `W/libc: Access denied finding property "vendor.mesa.virtgpu.kumquat"` tidak berbahaya (muncul juga pada run yang berhasil). Data aplikasi tidak disentuh. |
| 6 | MySQL, Laravel, API | `mysqld` hidup di 3306, `SELECT @@datadir` = `D:\Laragon\data\mysql-8.4\`, database `smart_hydroponic` ada. Laravel :8000 dijawab API: `GET /api/auth/me` → **401** (benar, tanpa token). Emulator bisa `ping 10.0.2.2` (1 received) sehingga `API_BASE_URL=http://10.0.2.2:8000/api` terjangkau. |

### Tentang dua pesan yang dilaporkan

| Pesan | Sumber sebenarnya | Dampak |
|---|---|---|
| `Warning: Suggested minimum system RAM ... 16384 MiB (available: 16004 MiB)` | Emulator (AVD butuh 16 GB, host 15,6 GB) | Informatif — boot tetap selesai, aplikasi terpasang dan jalan. |
| `Failed to create process resource for puid` | **Bukan** Flutter/Windows loader. String ini hanya ada di `emulator\lib64\libgfxstream_backend.dll` (dibuktikan `grep -l`), backend grafis (gfxstream) emulator | Tidak menghalangi; aplikasi tampil normal. |

---

## 3. Akar penyebab & perbaikan

| Akar penyebab | Bukti | Perbaikan |
|---|---|---|
| **Tidak ada penjagaan satu instance.** Klik dua kali / jendela lama masih hidup = dua `flutter` → lock cache bentrok → build/instal dilewati tanpa pesan jelas | `flutter.bat.lock` & `engine.stamp` bertumpuk pada menit yang sama (laporan 17 Des 10:25) | Mutex `Global\SmartHydroEmulatorStartup`: instance kedua keluar dengan pesan jelas. Sisa `dart.exe` milik proyek ini dihentikan sebelum build (tidak menyentuh data aplikasi). |
| **`flutter run` resident** menjadi syarat aplikasi tampil: begitu proses itu mati/terkunci, aplikasi tidak pernah dipasang, dan script tetap "sukses" | Script lama berakhir tepat di `& $flutterPath run ...` tanpa verifikasi | Diganti alur deterministik: `flutter build apk --debug` → `adb install -r` → `am start` → verifikasi `topResumedActivity` + `pidof`. Tidak ada proses flutter tertinggal setelah script selesai. |
| **Emulator dijalankan `-WindowStyle Minimized`** | `Start-Process ... -WindowStyle Minimized` di script lama | Dijalankan normal (jendela emulator terlihat). |
| Batas tunggu boot 180 s dan tanpa cek package manager | Kode lama (`90 × 2 s`) | 240 s + probe `pm list packages android` sebelum instalasi. |
| Peringatan merah palsu "datadir my.ini BEDA" | `SELECT @@datadir` mengembalikan `D:\\Laragon\\data\\mysql-8.4\\` (backslash ganda) sehingga dibandingkan dengan `D:\Laragon\data\mysql-8.4` selalu beda | Normalisasi `\\` → `\` sebelum dibandingkan. Sekarang: `[OK] datadir my.ini konsisten dengan instance aktif.` |
| **`start_all.ps1` jalur kedua** yang juga menjalankan `flutter run` | Isi lama: `start_backend.bat` → `adb reverse` → `flutter run` | Dijadikan satu pintu: mendelegasikan ke `start_emulator.ps1` (94 baris → 8 baris). |

---

## 4. Perubahan berkas

| Berkas | Perubahan |
|---|---|
| `scripts/start_emulator.ps1` | +mutex & pembersihan sisa flutter; emulator tanpa minimize, tunggu boot 240 s + probe package manager; cek API 401 sebelum lanjut; cek `ping 10.0.2.2`; build → `install -r` → `am start` → verifikasi aplikasi di depan layar; normalisasi datadir |
| `scripts/start_all.ps1` | 94 → 8 baris, mendelegasikan ke `start_emulator.ps1` |
| `docs/LAPORAN_PERBAIKAN_STARTUP_EMULATOR.md` | laporan ini |
| `docs/evidence_login_after_startup_fix.png` | tangkapan layar emulator: halaman login SmartHydro setelah startup dari shortcut |
| `SMART_HYDRO_EXECUTION_CHECKPOINT.md` | checkpoint diperbarui |

Tidak ada: AVD dihapus/di-wipe, aplikasi di-uninstall, `flutter clean`, data login dihapus, database/datadir diubah, desain Figma diubah, data sensor simulasi.

---

## 5. Hasil pengujian (nyata)

| # | Skenario | Perintah | Hasil |
|---|---|---|---|
| 1 | Cold start dari **shortcut asli** (emulator mati, tidak ada proses flutter) | `Start-Process "D:\SmartHydro Emulator.lnk"` | Emulator boot, APK dipasang, `topResumedActivity=com.example.mobile_app/.MainActivity`, OCR halaman login OK |
| 2 | Emulator sudah hidup (jalur paling sering) | `start_emulator.ps1` dengan output dicatat | **67 s** total (Gradle 61,9 s) → `[OK] Aplikasi SmartHydro berjalan di depan layar emulator.` |
| 3 | Klik kedua saat startup berjalan | dua instance bersamaan | Instance ke-2 keluar **0 s**: `[INFO] Startup SmartHydro sudah berjalan di jendela lain. Keluar tanpa menjalankan flutter kedua.` |
| 4 | Jalur `start_all.ps1` | `powershell -File scripts/start_all.ps1` | Selesai normal, log identik, aplikasi tampil (Gradle 21,4 s) |
| 5 | API & DB | `curl 127.0.0.1:8000/api/auth/me`, `SELECT @@datadir`, `ping 10.0.2.2` | 401 · `D:\Laragon\data\mysql-8.4\` · 1 received |
| 6 | Verifikasi layar (3×) | `adb exec-out screencap` + OCR | Halaman login sama pada ketiga run |

---

## 6. Yang belum / risiko yang perlu diketahui

- **Hot reload** tidak lagi otomatis (startup tidak lagi memakai `flutter run` resident). Untuk ngoding: `flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8000/api` (dicetak di akhir script).
- Setiap startup membangun Gradle ulang (±20–60 s). Itu harga dari build eksplisit; sengaja dipilih supaya APK yang dipasang selalu sesuai kode terakhir.
- **Dua proses `mysqld.exe`** terlihat hidup (PID 16032 dan 14192; port 3306 dipegang 14192). Sesuai aturan, tidak disentuh. Perlu keputusan pemilik proyek sebelum dibereskan.
- Jalur **HP fisik** (`scripts/start_android_hp.ps1`) tidak diubah dan tidak diuji (tidak ada perangkat terhubung).
- `ANDROID_SDK_ROOT` (C:\development\Android\Sdk) masih berbeda dari `ANDROID_HOME` yang dipakai Flutter. Tidak memengaruhi startup; tidak diubah.
- Jika emulator gagal boot dalam 240 s, script berhenti dengan pesan jelas (bukan diam-diam) dan aplikasi lama di emulator tetap utuh.

## 7. Temuan tambahan saat penutupan sesi (17 Des, 15:40)

Setelah pengujian selesai, APK **hilang dari emulator** tanpa ada perintah `adb uninstall` dari perbaikan ini.

Penyebab yang terbukti dari logcat: sisa sesi uji integrasi dari sesi sebelumnya (`flutter test integration_test`) masih hidup,
membangun ulang `build\app\outputs\flutter-apk\app-debug.apk` pukul 15:25 dengan **entrypoint tes**, lalu melepas aplikasi
dari emulator saat selesai. Aplikasi yang terpasang saat itu menjalankan harness tes (logcat: `AUDIT_LOG`, `All tests passed!`),
bukan aplikasi asli — layar kosong.

Tindakan: `flutter build apk --debug --dart-define=API_BASE_URL=http://10.0.2.2:8000/api` ulang, `adb install -r`, `am start`.
Sekarang `topResumedActivity=com.example.mobile_app/.MainActivity`, tanpa `AUDIT_LOG`, tangkapan layar 478 KB
(halaman login) `docs/evidence_login_after_startup_fix.png`.

Pelajaran: penyebab "aplikasi tidak terlihat" punya dua wajah — `flutter run` yang mati, dan sesi `flutter test`/`flutter drive`
yang melepas aplikasi. Penjagaan mutex + pembersihan `dart.exe` di `start_emulator.ps1` menutup keduanya.

Catatan: data lokal aplikasi (sesi login tersimpan) ikut hilang bersama uninstall tadi. Kode dan database tidak tersentuh;
pengguna cukup login ulang.

