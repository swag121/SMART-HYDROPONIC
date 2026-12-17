# Laporan Diagnosis & Perbaikan Startup — SMART HYDROPONIC

Tanggal: 17 Desember 2026 · Root: `D:\SMART-HYDROPONIC`
Metode: setiap kesimpulan di bawah berasal dari perintah yang benar-benar dijalankan pada mesin ini, bukan asumsi. Yang tidak dapat direproduksi ditulis apa adanya.

---

## 1. Ringkasan

Lima gejala dilaporkan. Tiga di antaranya punya akar penyebab yang terbukti dan sudah diperbaiki.
Satu gejala (pesan Windows "This app can't run on your PC") **tidak dapat direproduksi** — tidak ada satu pun executable yang rusak atau salah arsitektur di mesin ini.
Satu jalur (HP fisik) **belum bisa diuji** karena tidak ada perangkat yang terhubung.

Hasil akhir: MySQL hidup, Laravel API 200 di semua endpoint, Flutter 3.50.2 utuh, emulator API 37 boot, aplikasi terpasang dan berjalan, dan aplikasi benar-benar memanggil API + database.

---

## 2. Akar penyebab (gejala → penyebab → bukti)

| Gejala | Akar penyebab | Bukti | Status |
|---|---|---|---|
| **API balas HTTP 503 / data kosong** (tercatat di `HERMES_RESUME_INSTRUCTIONS.md` §7.1 sebagai kendala tak terselidiki) | Ekstensi PHP **`intl` tidak aktif**. Laravel memakai `Illuminate\Support\Number::format()` di endpoint data → `RuntimeException` → 503 | `php -r extension_loaded("intl")` = **NO**; `php.ini` baris 934 `;extension=intl` (DLL `ext/php_intl.dll` ada); `laravel.log` 2026-12-17 02:56 `The "intl" PHP extension is required` | **DIPERBAIKI** |
| Script Laravel memakai **PHP yang salah** | `start_backend.bat` / kedua `.ps1` memanggil `php` polos dari PATH. `where php` → `C:\xampp\php\php.exe` (8.2.12) yang **juga tanpa `intl`** → walau php.ini diperbaiki, server tetap rusak | `where php` urutan pertama XAMPP; `php -r 'echo extension_loaded("intl")'` → NO | **DIPERBAIKI** |
| **"Unable to determine engine version"** | Bukan dari Flutter/Dart. Pesan ini hanya dicetak `C:\development\flutter\bin\internal\shared.bat:123` ketika helper PowerShell `update_engine_version.ps1` keluar dengan kode ≠ 0. Helper itu menulis `bin/cache/engine.stamp` lewat `Move-Item` dengan retry hanya 3×50 ms; kalau file sedang dipegang proses flutter lain → gagal tulis → `shared.bat` berhenti sebelum Flutter jalan | `grep` menemukan string hanya di `shared.bat:123`; mtime `engine.stamp` **dan** `flutter.bat.lock` sama-sama 10:25 (dua proses flutter bertumpuk); setelah lock basi dibuang, helper keluar **0** dan `flutter --version` normal | **SELF-HEALED** (lock basi dihapus) |
| **"Access is denied"** | Dua sumber, bukan satu: (a) kegagalan tulis `bin/cache/engine.stamp` saat file terkunci (jalur yang sama dengan gejala di atas); (b) baris logcat emulator `W/libc: Access denied finding property "vendor.mesa.virtgpu.kumquat"` yang **tidak berbahaya** | Pesan (b) muncul di `flutter run` yang berhasil; `flutter.bat.lock` 0 byte tertinggal di `bin/cache` | **SELF-HEALED** |
| **"This app can't run on your PC"** | **Tidak ditemukan penyebabnya di mesin ini.** Tidak ada file yang rusak/salah arsitektur. Pesan itu berasal dari loader Windows (bukan Flutter), muncul hanya saat file yang bukan executable valid dijalankan | PE header 7 executable diperiksa: `dart.exe` x64, `dartvm.exe` x64, `emulator.exe` x64, `qemu-system-x86_64` x64, `mysqld.exe` x64, `php.exe` x64, `adb.exe` x86 (normal). `flutter --version`, `flutter doctor -v`, `gradlew`, `emulator -version` semuanya jalan. Tidak ada `.exe/.dll` asing di proyek | **TIDAK DIREPRODUKSI** |
| **Skrip `scripts/start_all.ps1` tidak pernah bisa jalan** | Menunjuk `D:\flutter\flutter.bat` (tidak ada; Flutter di `C:\development\flutter`), meneruskan `API_BASE_URL=...` sebagai argumen biasa (bukan `--dart-define`), dan mengeksekusi string perintah lewat `& $command` | `where.exe flutter` → `C:\development\flutter\bin\flutter.bat`; `ls D:\flutter` → tidak ada | **DIPERBAIKI** |
| **"MySQL tidak berjalan"** | Tidak terbukti saat ini. MySQL hidup di 3306 dan `my.ini` konsisten. Yang historis: 32 baris `Unknown database 'smart_hydroponic'` di `laravel.log` — terjadi saat instance MySQL yang jalan memakai datadir lain | `mysqld` PID 14192 listen 3306; `SELECT @@datadir` = `D:\Laragon\data\mysql-8.4\` = `datadir` di `my.ini`; 24 tabel ada | **OK** |

Catatan: `ANDROID_SDK_ROOT=C:\development\Android\Sdk` berbeda dengan `ANDROID_HOME=C:\Users\ASUS\AppData\Local\Android\Sdk`. SDK di `ANDROID_HOME` yang dipakai Flutter dan Gradle (terbukti dari `local.properties` dan `flutter doctor`), jadi tidak merusak apa pun — hanya membingungkan. Tidak diubah.

---

## 3. File yang diperbaiki

| File | Perubahan |
|---|---|
| `D:\Laragon\bin\php\php-8.2.36\php.ini` (baris 934) | `;extension=intl` → `extension=intl` |
| `scripts/start_backend.bat` | Tambah `set "PHP=D:\Laragon\bin\php\php-8.2.36\php.exe"` + cek keberadaan; `php artisan ...` (2 tempat) → `"%PHP%" artisan ...` |
| `scripts/start_emulator.ps1` | Tambah `$phpExe` dan pakai untuk `artisan serve` (host 127.0.0.1) |
| `scripts/start_android_hp.ps1` | Tambah `$phpExe` dan pakai untuk `artisan serve` (host 0.0.0.0) |
| `scripts/start_all.ps1` | Path Flutter dibetulkan; `API_BASE_URL` dikirim lewat `--dart-define`; eksekusi string → `& $flutterPath run ...`; interpolasi `!$var` yang salah dihapus; fungsi retry mati dihapus |

Tidak ada database, proyek, desain, atau data yang dihapus/diubah isinya.

---

## 4. Status komponen (hasil pengujian ulang)

| Komponen | Status | Bukti |
|---|---|---|
| **MySQL** | OK | `mysqld` jalan, port 3306 listen; `smart_hydroponic` ada, **24 tabel**; `artisan migrate:status` "OK - koneksi database dan migrasi terbaca"; `artisan db:show` → MySQL 8.4.3, DB `smart_hydroponic`, Open Connections 1 |
| **Laravel** | OK | `Laravel Framework 12.77.0`; `artisan serve --host=0.0.0.0 --port=8000` jalan di atas PHP 8.2.36 (+intl); tanpa token `/api/auth/me` → **401** (benar); dengan token: `/api/auth/me`, `/api/devices`, `/api/harvests`, `/api/schedules`, `/api/profile` → **200, ~0.17 s** (sebelumnya ~513 ms + 503) |
| **Flutter** | OK | `where.exe flutter` → `C:\development\flutter\bin\flutter.bat`; `flutter --version` → 3.50.2 stable, Dart 3.14.2, engine `243fd89367`; `bin/internal/engine.version` cocok dengan `flutter.version.json`; repo SDK bersih (`git status` kosong); `flutter doctor -v`: Flutter ✓, Windows ✓, Chrome ✓, Connected device ✓ |
| **Android SDK** | Sebagian | SDK dipakai dari `C:\Users\ASUS\AppData\Local\Android\Sdk` (build-tools 36.0.0, platforms 34/35/36/37, ndk, emulator 37.3.10). `flutter doctor` peringatan: **cmdline-tools komponen tidak ada** dan status lisensi tak terbaca → tidak menghalangi build/run (dibuktikan dengan APK & run nyata) |
| **ADB + emulator** | OK | `adb devices` → `emulator-5554 device` (sdk_gphone64_x86_64, API 37); AVD `Medium_Phone_API_37.0` (x86_64, google_apis_playstore); `sys.boot_completed` = 1 |
| **Aplikasi Flutter di emulator** | OK | Lewat `scripts/start_emulator.ps1`: APK terpasang, `pidof com.example.mobile_app` → PID aktif, `topResumedActivity=com.example.mobile_app/.MainActivity`, 0 error Flutter di logcat; OCR tangkapan layar membaca UI asli: "Masuk ke SmartHydro", "selamat datang kembali", "Email atau nomor HP", "Password", "Masuk", "Belum punya akun? Daftar" (dan layar "Notifikasi" → "Belum ada notifikasi") |
| **Koneksi Flutter → Laravel → DB** | OK | Log server mencatat request dari aplikasi: `/api/auth/me`, `/api/devices`, `/api/harvests`, `/api/schedules` (10:50 dan 10:54) |
| **HP fisik** | Belum diuji | `adb devices` tidak mendeteksi perangkat fisik. `start_android_hp.ps1` berhenti dengan pesan jelas di langkah 4 |

---

## 5. Pengujian yang dijalankan

1. `flutter --version`, `flutter doctor -v` → SDK sehat, engine version terbaca.
2. `powershell ... update_engine_version.ps1` → exit **0** (penyebab "Unable to determine engine version" tidak lagi muncul).
3. `scripts/start_emulator.ps1` dijalankan penuh → MySQL ✓, database ✓, Laravel ✓, emulator ✓, `flutter run` ✓, aplikasi hidup.
4. `adb shell pidof` + `dumpsys activity` + `logcat` → aplikasi fokus, tanpa exception.
5. Tangkapan layar emulator → OCR Windows (`tools/ocr_winrt.ps1`) membaca teks UI.
6. `curl` ber-token ke 5 endpoint → semua HTTP 200.
7. `artisan db:show` dan `artisan migrate:status` → DB terbaca.
8. Token uji yang dipakai untuk pengujian sudah **dihapus** (`personal_access_tokens` nama `hermes-diag` = 0 baris).

---

## 6. Sisa masalah di luar lingkup startup

1. **HP fisik belum terverifikasi.** Perlu perangkat tersambung.
2. **Windows Firewall tidak punya rule inbound port 8000.** `curl` ke `http://10.10.7.46:8000/api/auth/me` dari laptop sendiri menghasilkan 401, tetapi itu belum menguji inbound dari perangkat lain. Menambah rule butuh hak Administrator (sesi ini bukan admin). Kalau HP tidak bisa menghubungi API, inilah penyebabnya.
3. `flutter doctor` masih melaporkan **cmdline-tools** tidak ada dan **Visual Studio C++ workload** tidak lengkap. Keduanya tidak menghalangi Android (dibuktikan APK terbangun dan aplikasi jalan); hanya menghalangi build Windows desktop.
4. `ANDROID_SDK_ROOT` menunjuk SDK duplikat (`C:\development\Android\Sdk`). Tidak mengganggu, tapi sebaiknya diselaraskan.
5. Gejala "This app can't run on your PC" belum tertangkap ulang. Kalau muncul lagi, mohon kirim **nama file** yang tertulis di judul dialog — itu satu-satunya data yang belum bisa saya peroleh sendiri.

---

## 7. Cara menjalankan (setelah perbaikan)

```powershell
# emulator Android — MySQL + Laravel + emulator + aplikasi
powershell -ExecutionPolicy Bypass -File D:\SMART-HYDROPONIC\scripts\start_emulator.ps1

# HP fisik (USB debugging aktif, kabel tersambung)
powershell -ExecutionPolicy Bypass -File D:\SMART-HYDROPONIC\scripts\start_android_hp.ps1
```

API emulator: `http://10.0.2.2:8000/api` · API HP fisik: `http://<IP-LAN>:8000/api` (IP saat ini 10.10.7.46).
