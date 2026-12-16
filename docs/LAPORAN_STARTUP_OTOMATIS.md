# Laporan — Startup Otomatis SmartHydro

Tanggal: 16 Desember 2026
Root: `D:\SMART-HYDROPONIC`
Status: **Selesai untuk emulator. HP fisik BELUM diuji (tidak ada perangkat terhubung).**

---

## 1. Yang dibuat

| Berkas | Isi |
|---|---|
| `scripts/start_emulator.ps1` | Startup emulator Android Studio + Flutter |
| `scripts/start_android_hp.ps1` | Startup HP Android fisik + Flutter |
| `docs/PANDUAN_MENJALANKAN_SMARTHYDRO.md` | Panduan harian (emulator & HP Vivo) |

## 2. Perilaku kedua skrip

Urutan yang sama untuk keduanya: MySQL → database → Laravel → perangkat → Flutter.

1. **MySQL** — memeriksa proses `mysqld` dan port 3306. Skrip **tidak pernah** merestart
   MySQL. Bila mati: berhenti + instruksi menyalakan lewat Laragon.
2. **Database** — membaca `DB_DATABASE`/`DB_HOST`/`DB_PORT` dari `backend/.env`, lalu
   `SELECT COUNT(*) FROM information_schema.schemata WHERE schema_name='smart_hydroponic'`.
   Bila hasil ≠ 1 → **startup dihentikan** dengan pesan "Database ... TIDAK ditemukan"
   dan larangan membuat database baru. Kredensial tidak pernah dicetak.
3. **Konsistensi datadir** — membandingkan `@@datadir` milik instance yang hidup dengan
   baris `datadir` di `my.ini`, **read-only**. Bila beda, tampil peringatan merah berisi
   kedua path dan larangan restart/ubah datadir.
4. **Laravel** — bila port 8000 kosong, dijalankan di background:
   - emulator: `php artisan serve --port=8000 --host=127.0.0.1`
   - HP: `php artisan serve --port=8000 --host=0.0.0.0`
   Bila tetap tidak aktif → startup dihentikan. Tidak ada proses ganda: yang dicek dulu
   adalah port, bukan dijalankan dua kali.
5. **Perangkat**
   - Emulator: bila `emulator-5554` belum online, skrip menjalankan AVD lewat
     `emulator.exe -avd <nama>` dan menunggu `sys.boot_completed` (maks 180 detik).
   - HP: mendeteksi IPv4 LAN (abaikan `127.*` dan `169.254.*`), lalu **hanya** menerima
     serial ADB non-`emulator-*`. Jika yang ada hanya emulator → berhenti, arahkan ke
     `start_emulator.ps1`. Skrip tidak mengklaim HP berhasil bila HP tidak ada.
6. **Verifikasi API** — memanggil `GET /api/auth/me`. HTTP 401 dianggap **sehat**
   (butuh login), bukan error. Untuk HP, bila IP LAN tidak terjangkau, skrip berhenti
   dengan petunjuk bind `0.0.0.0` dan firewall port 8000.
7. **Flutter** — `flutter run` dengan `--dart-define=API_BASE_URL=...`:
   - emulator: `http://10.0.2.2:8000/api`
   - HP: `http://<IP-LAN>:8000/api` (tidak pernah `10.0.2.2`)

## 3. Hasil pengujian nyata

Lingkungan: Windows, MySQL Laragon, Laravel port 8000, `emulator-5554` (Android 17/API 37).
Tidak ada HP fisik terhubung (`adb devices` hanya menampilkan `emulator-5554`).

### 3.1 `start_emulator.ps1` — BERHASIL

```
=== START EMULATOR & FLUTTER (SmartHydro) ===
[CEK] MySQL dan database...
[OK] MySQL jalan. Database 'smart_hydroponic' tersedia.
     datadir aktif: D:\Laragon\data\mysql-8.4\
[PERINGATAN KONFIGURASI] datadir di my.ini BEDA dengan datadir MySQL yang aktif.
  my.ini   : D:\Laragon\data\mysql-8
  aktif    : D:\Laragon\data\mysql-8.4
[CEK] Laravel port 8000...
[OK] Laravel aktif di port 8000.
[CEK] Emulator Android...
[OK] Emulator emulator-5554 online.
[FLUTTER] API_BASE_URL=http://10.0.2.2:8000/api
✓ Built build\app\outputs\flutter-apk\app-debug.apk
Installing ... app-debug.apk ... 
Syncing files to device sdk gphone64 x86 64...
```

Bukti visual: `docs/evidence_startup_script_20261216.png` — layar **Beranda**
("Selamat datang di SmartHydro", "Belum ada perangkat"), **tanpa layar hijau error koneksi**
dan tanpa data sensor simulasi. Layar ini hanya muncul setelah sesi/token valid, jadi
rantai Flutter → Laravel → MySQL terbukti hidup.

Catatan: sesi login tersimpan dari pengujian sebelumnya, sehingga aplikasi langsung masuk
Beranda. Login ulang tidak dijalankan pada uji ini.

### 3.2 `start_android_hp.ps1` — BELUM DIUJI DENGAN HP

Bagian yang terverifikasi:

- Deteksi IPv4 LAN: `192.168.1.2`, `192.168.1.4` (kandidat). Kode memilih yang pertama.
- Klasifikasi perangkat ADB: `physical=` (kosong), `emulators=emulator-5554`
  → skrip berhenti dengan pesan "Tidak ada HP fisik terdeteksi via ADB" dan mengarahkan
  ke `start_emulator.ps1`.
- Sintaks kedua skrip lolos parser PowerShell (0 error).

Belum terverifikasi (butuh perangkat): jalur `flutter run` dengan IP LAN, dan
`/api/auth/me` dari jaringan Wi-Fi HP.

## 4. Temuan yang perlu keputusan pemilik proyek

`my.ini` berisi `datadir="D:/Laragon/data/mysql-8"`, tetapi proses mysqld yang sedang
hidup melaporkan `D:\Laragon\data\mysql-8.4`.

- Instance aktif (`mysql-8.4`) berisi data asli: database `smart_hydroponic`,
  28 baris `migrations`, 1 user `akbarmoh` (`akbarmoh665@gmail.com`).
- Folder `mysql-8` juga punya subfolder `smart_hydroponic`, isinya tidak diperiksa lebih
  jauh karena tanpa izin.
- Risiko: setelah MySQL di-restart, ia akan membaca `mysql-8`, bukan `mysql-8.4`.
- Tindakan sekarang: **tidak ada perubahan**. Skrip hanya memberi peringatan.

## 5. Kepatuhan aturan keamanan

| Aturan | Status |
|---|---|
| Tidak mengubah/merestart MySQL | Patuh — skrip hanya membaca |
| Tidak mengubah datadir | Patuh — hanya membandingkan dan memperingatkan |
| Tidak membuat ulang database | Patuh — verifikasi via `information_schema` (SELECT) |
| Tidak menghapus data | Patuh |
| Tidak mengubah desain Figma | Patuh — tidak ada akses Figma |
| Tidak menampilkan data sensor simulasi | Patuh — Beranda menampilkan keadaan "Belum ada perangkat" |
| Tidak minta Administrator bila tak perlu | Patuh — firewall hanya disebut sebagai opsi manual |
| Hentikan startup bila konfigurasi DB tidak cocok | Patuh untuk database yang tidak ditemukan / MySQL mati. Untuk `datadir` my.ini yang berbeda, dipilih **peringatan merah + lanjut** karena database aktif terbukti benar; keputusan ini menunggu persetujuan |
| Jangan klaim uji HP berhasil | Patuh — dinyatakan BELUM diuji |

## 6. Cara pakai harian

```powershell
cd D:\SMART-HYDROPONIC
powershell -ExecutionPolicy Bypass -File scripts\start_emulator.ps1   # emulator
powershell -ExecutionPolicy Bypass -File scripts\start_android_hp.ps1 # HP fisik
```
