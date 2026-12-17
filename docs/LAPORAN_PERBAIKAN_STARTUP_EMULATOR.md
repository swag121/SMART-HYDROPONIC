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

## 8. Putaran 2 — audit ulang & penyesuaian (17 Des, 16:05)

Permintaan: cukup klik dua kali shortcut, aplikasi harus benar-benar tampil; periksa paket lewat ADB dulu dan
utamakan membuka aplikasi yang sudah terpasang.

### Yang diaudit ulang (hasil nyata)

| Pemeriksaan | Hasil |
|---|---|
| `adb devices` / `sys.boot_completed` | `emulator-5554 device`, `boot_completed=1` |
| `flutter devices` | `sdk gphone64 x86 64 (mobile) • emulator-5554 • android-x64 • Android 17 (API 37)` |
| Paket aplikasi (`pm list packages`) | `package:com.example.mobile_app` ada — **APK tidak hilang** |
| `dumpsys package` | `versionName=1.0.0`, `firstInstallTime 15:37:54`, `lastUpdateTime 15:49:39` |
| PHP yang dipakai Laravel | `D:\Laragon\bin\php\php-8.2.36\php.exe artisan serve --host=127.0.0.1` (+ proses `-S 127.0.0.1:8000` anaknya) — **bukan** PHP XAMPP |
| Apakah skrip berhenti setelah membuka emulator | Tidak; skrip lanjut ke pemasangan/pembukaan aplikasi (log tercatat) |
| Proses flutter ganda | tidak ada `dart.exe`/`flutter` saat startup dijalankan |
| Layar saat audit | **Galeri 55 desain** (route debug di dalam aplikasi) masih di depan — sisa task dari sesi sebelumnya, bukan halaman aplikasi |

### Akar penyebab tambahan yang ditemukan

1. `am start` tanpa `-S` **mewarisi task lama**: aplikasi dibuka tetapi yang tampil layar terakhir
   (galeri preview), sehingga terlihat seperti "aplikasi tidak muncul".
2. Skrip selalu `flutter build apk` walau APK sudah terpasang (buang waktu 20–60 s dan tidak perlu).

### Perubahan pada `scripts/start_emulator.ps1` (putaran 2)

- Cek paket lewat ADB lebih dulu (`pm list packages com.example.mobile_app`):
  - **terpasang** → tidak build ulang, langsung buka (data login tetap);
  - **belum** → `flutter build apk --debug --dart-define=API_BASE_URL=http://10.0.2.2:8000/api` → `adb install -r` → buka.
- Peluncuran memakai `am start -S -W`: task bersih, tidak mewarisi galeri/tab lama.
- Verifikasi tetap: `topResumedActivity` = `com.example.mobile_app` **dan** `pidof` mengembalikan PID.

### Hasil uji putaran 2

| # | Skenario | Hasil |
|---|---|---|
| 1 | Emulator hidup + APK terpasang, jalankan skrip | **10 s** selesai: `[OK] APK sudah terpasang ... tidak build ulang`, aplikasi di depan layar |
| 2 | Klik dua kali **shortcut Desktop** saat emulator mati | Emulator boot (`boot_completed=1`), aplikasi di depan layar dalam **±8 s** (resume snapshot quickboot) |
| 3 | Bukti layar setelah uji #2 | OCR `docs/evidence_startup_cold_via_shortcut.png`: "Beranda", "Selamat datang di SmartHydro", "Belum ada perangkat", "Tambah Perangkat", tab Beranda/Kontrol/Jadwal/Statistik/Profil |
| 4 | Bukti halaman login | `docs/evidence_login_after_startup_fix.png` (15:45, saat APK baru dipasang tanpa sesi): "Masuk ke SmartHydro", "Email atau nomor HP", "Password", "Masuk", "Lupa password?", "Daftar" |

Catatan penting: emulator sekarang **punya sesi login tersimpan**, jadi aplikasi langsung membuka **Beranda**
(setelah `install -r` dua kali, sesi tidak hilang — bukti `install -r` memang mempertahankan data).
Halaman login muncul bila belum ada sesi (mis. instalasi baru) atau setelah pengguna menekan Keluar di Profil.
Sesi sengaja **tidak** dihapus karena aturan melarang menghapus data login tanpa izin.

### Shortcut

- `D:\SmartHydro Emulator.lnk` (dipakai skrip ini) dan salinannya
  `C:\Users\ASUS\OneDrive\Desktop\SmartHydro Emulator.lnk` — keduanya menunjuk skrip yang sama.

### Sisa risiko putaran 2

- Cabang "APK belum terpasang" **belum dijalankan ulang** pada putaran ini karena meng-uninstall aplikasi akan
  menghapus data login tanpa izin. Perintah di dalamnya (`build apk`, `install -r`, `am start -S`) adalah perintah
  yang sama yang berhasil pada 15:44–15:45.
- Verifikasi halaman login memakai OCR (WinRT) karena model vision tidak tersedia di sesi ini.

## 9. Putaran 3 — melanjutkan setelah sesi terputus (17 Des, 18:05–18:25)

Sesi sebelumnya tertutup saat menulis bagian Putaran 2. Kondisi awal saat dilanjutkan:

- `git status`: HEAD `95de7cd` = `origin/master`. Perubahan belum di-commit: `scripts/start_emulator.ps1`
  (isi Putaran 2: cek paket via ADB + `am start -S -W`), laporan ini (§8), checkpoint, resume instructions,
  plus berkas UI Tahap 5.6 (tidak disentuh pada putaran ini).
- **Putaran 2 ternyata sudah diterapkan** (skrip + laporan) → tidak diulang.
- Lingkungan: MySQL jalan (2 `mysqld`, port 3306 dipegang PID 20208), Laravel :8000 (PHP 8.2.36),
  emulator **mati**, shortcut Desktop ada dan targetnya benar.
- `dart.exe` yang hidup (5 proses) semuanya tooling Android Studio (`daemon`, `language-server`,
  `devtools`), **bukan** `flutter run` proyek ini → tidak dibunuh (aturan: jangan matikan proses pekerjaan lain).

### Temuan baru (kegagalan nyata, bukan teori)

Menjalankan skrip saat emulator mati pada 17:58: emulator **hidup tapi tamu tidak pernah boot** —
`adb devices` menampilkan `emulator-5554 offline` selama lebih dari 10 menit (`sys.boot_completed` tidak
pernah bisa dibaca), qemu memakan 485 s CPU. Penyebab: resume snapshot cepat-boot (`fastboot.forceFastBoot=yes`)
macet; `snapshot.trace` menulis `load_succeeded` tetapi tamu tidak lanjut. Skrip lama berhenti di batas
240 s dengan pesan `[GAGAL] Emulator tidak selesai boot...` — jelas, tetapi aplikasi tetap tidak tampil.

Verifikasi penyebab: emulator ditutup (`adb emu kill`, tidak ada wipe) lalu dijalankan
`emulator.exe -avd Medium_Phone_API_37.0 -no-snapshot-load` → boot normal, `boot_completed=1`,
**paket tetap terpasang** (`firstInstallTime=2026-12-17 15:37:54` tidak berubah).

### Perubahan kode putaran 3 (`scripts/start_emulator.ps1`)

| Tambahan | Alasan |
|---|---|
| `Wait-EmulatorBoot($timeout)` | Satu tempat menunggu boot; mengembalikan `$false` bila device tertahan `offline` > 45 s (macet) atau timeout — bukan hanya menunggu 240 s |
| Fallback boot dingin | Bila cepat-boot macet: `adb emu kill` → start ulang `-no-snapshot-load` (maks 300 s). Data/aplikasi di AVD tidak dihapus |
| Cek PHP + `extension_loaded('intl')` | Sebelumnya intl hanya diuji tidak langsung lewat 401; sekarang ada pesan gagal eksplisit (intl mati = endpoint data 503) |
| Peringatan sesi `flutter test`/`drive` | Sesi itu yang melepas aplikasi dari emulator pada 17 Des 15:40. Tidak dibunuh otomatis (bisa milik pekerjaan lain), hanya diperingatkan |
| Pesan akhir diperbaiki | "halaman login tampil" → "aplikasi tampil (login bila belum ada sesi, beranda bila sudah login)" |

### Hasil uji nyata putaran 3

| # | Skenario | Hasil |
|---|---|---|
| A | Emulator mati → jalankan skrip | 17:58 **GAGAL** (boot cepat macet >10 menit, lihat temuan di atas). Setelah fallback boot dingin ditambahkan, boot dingin manual berhasil |
| B | Emulator hidup + APK terpasang | **4 s**, `EXIT=0`, `topResumedActivity=com.example.mobile_app/.MainActivity`, `pidof`=4071 |
| C | **Klik dua kali shortcut Desktop saat emulator mati** | `emulator-5554` online **t=12 s** dan aplikasi di depan layar **t=12 s** (resume snapshot kali ini berhasil) |
| D | Klik kedua saat startup berjalan | Instance ke-2 keluar: `[INFO] Startup SmartHydro sudah berjalan di jendela lain...` |
| E | Aplikasi di belakang (Home ditekan) → jalankan skrip | 4 s, aplikasi kembali ke depan (`t316`) |
| F | Laravel dimatikan (PID 4948 & 15644) → jalankan skrip | 8 s: `[INFO] Laravel belum aktif, start di background...` → `[OK] Laravel aktif... 401` → aplikasi tampil |
| G | Layar setelah uji C & B | OCR `docs/evidence_round3_cold_shortcut.png` & `docs/evidence_round3_warm.png`: "Beranda", "Selamat datang di SmartHydro", "Belum ada perangkat", "Hubungkan perangkat SmartHydroponik pertamamu", "+ Tambah Perangkat", "Tambah Tanaman Manual", tab Beranda/Kontrol/Jadwal/Statistik/Profil — **tidak ada angka sensor palsu** |
| H | Jaringan dari dalam emulator | `GET /api/auth/me` via `toybox nc 10.0.2.2:8000` → **401**, `X-Powered-By: PHP/8.2.36` |
| I | Endpoint login dari dalam emulator (kredensial sengaja salah) | `POST /api/auth/login` → **422** + `X-RateLimit-Limit: 6` — jalur login terjangkau, bukan 503/timeout |
| J | Proses ganda | 1 × `qemu-system-x86_64`, 1 × `emulator.exe`, 0 `dart.exe` milik proyek (dihitung dengan `Get-CimInstance` filter `SMART-HYDROPONIC`/`flutter_tools.snapshot run`) |
| K | Crash / data palsu di log | `logcat -b crash` kosong; hitungan `FATAL EXCEPTION` + `AUDIT_LOG` = **0**; satu-satunya warning = `InputDispatcher channel ... closed` (efek `am start -S`, normal) |
| L | Data aplikasi | `firstInstallTime=15:37:54`, `lastUpdateTime=15:49:39` tetap sama sepanjang putaran ini; tidak ada `adb uninstall`, tidak ada wipe |

### Yang BELUM diuji (butuh izin karena menghapus data)

- Cabang **"APK belum terpasang"** (`flutter build apk --debug` → `install -r`): menguji butuh meng-uninstall
  aplikasi lebih dulu = menghapus sesi login. Perintahnya sama dengan yang berhasil 15:44–15:45.
- **Fallback boot dingin otomatis** di dalam skrip: pemicunya (snapshot macet) muncul hari ini tetapi tidak
  bisa dibuat ulang dengan sengaja. Yang terbukti: boot dingin manual berhasil dan fungsi tunggu mengenali
  kondisi `offline`.
- **Halaman login** saat sesi kosong: butuh logout (menghapus sesi). Bukti lama tetap berlaku:
  `docs/evidence_login_after_fix.png`.
- Cabang **MySQL mati**: dilarang merestart MySQL tanpa izin.

### Shortcut Desktop (diperiksa, tidak diubah)

| Berkas | Target | Status |
|---|---|---|
| `C:\Users\ASUS\OneDrive\Desktop\SmartHydro Emulator.lnk` | `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "D:\SMART-HYDROPONIC\scripts\start_emulator.ps1"` | benar, dipakai uji C |
| `D:\SmartHydro Emulator.lnk` | sama | benar (salinan) |

Tidak ada shortcut duplikat baru; `C:\Users\ASUS\Desktop\…` tidak ada (Desktop asli = OneDrive). Tidak butuh Administrator.



