# Panduan Menjalankan SmartHydro

Panduan ini menjelaskan cara menjalankan aplikasi SmartHydro setiap hari, baik melalui
**emulator Android Studio** maupun **HP Android fisik (Vivo dll)**.

Semua langkah di bawah **tidak** mengubah/merestart MySQL, **tidak** mengubah datadir,
dan **tidak** membuat atau menghapus database.

---

## Ringkasan Cepat

| Skenario | Perintah |
|---|---|
| Emulator Android Studio | `powershell -ExecutionPolicy Bypass -File scripts\start_emulator.ps1` |
| HP Android fisik | `powershell -ExecutionPolicy Bypass -File scripts\start_android_hp.ps1` |
| Laravel saja (manual) | `cd D:\SMART-HYDROPONIC\backend` lalu `php artisan serve --host=0.0.0.0 --port=8000` |

Kedua skrip melakukan pemeriksaan berurutan dan **berhenti dengan pesan jelas** jika ada
yang tidak memenuhi syarat. Skrip tidak pernah membuat database baru atau merestart MySQL.

---

## Prasyarat

- Windows, proyek di `D:\SMART-HYDROPONIC`
- MySQL Laragon aktif di port 3306, database `smart_hydroponic` tersedia
- PHP 8.2 tersedia di PATH (untuk `php artisan serve`)
- Flutter SDK: `C:\development\flutter\bin\flutter.bat`
- Android SDK: `C:\Users\ASUS\AppData\Local\Android\Sdk`
- MySQL client: `D:\Laragon\bin\mysql\mysql-8.4.3-winx64\bin\mysql.exe`
- (HP fisik) Kabel USB + USB Debugging aktif + HP & laptop di Wi-Fi yang sama

---

## Cara 1 — Emulator Android Studio

### Otomatis (disarankan)

```powershell
cd D:\SMART-HYDROPONIC
powershell -ExecutionPolicy Bypass -File scripts\start_emulator.ps1
```

Yang dilakukan skrip, berurutan:

1. Pastikan proses `mysqld` hidup dan port 3306 menerima koneksi.
2. Verifikasi database dari `.env` (`DB_DATABASE=smart_hydroponic`) benar-benar ada di
   instance MySQL yang sedang jalan. Jika tidak ada, **startup dihentikan**.
3. Pastikan Laravel port 8000 aktif; kalau belum, dijalankan di background
   (`php artisan serve --port=8000 --host=127.0.0.1`).
4. Pastikan `emulator-5554` online; kalau belum, coba jalankan AVD dari `emulator.exe`
   dan tunggu `sys.boot_completed`.
5. Jalankan Flutter dengan `API_BASE_URL=http://10.0.2.2:8000/api`.

`10.0.2.2` adalah alias khusus emulator untuk localhost laptop. Jangan dipakai di HP fisik.

### Manual (jika ingin kontrol penuh)

1. Nyalakan MySQL lewat Laragon (jangan restart paksa).
2. `cd D:\SMART-HYDROPONIC\backend` lalu `php artisan serve --port=8000 --host=127.0.0.1`
3. Jalankan AVD dari Android Studio > Device Manager, tunggu sampai boot.
4. `cd D:\SMART-HYDROPONIC\mobile_app`
5. `flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8000/api`

### Login

Gunakan akun asli yang terdaftar di database. Tidak ada data DEMO/simulasi.

---

## Cara 2 — HP Android Fisik (Vivo dll)

### Persiapan HP

1. Settings > About phone > ketuk Build number 7x untuk membuka Developer Options.
2. Developer Options > aktifkan **USB Debugging**.
3. Sambungkan kabel USB, pilih mode **File transfer / MTP**.
4. Setujui prompt **"Allow USB debugging"** di layar HP.
5. Pastikan HP dan laptop di jaringan Wi-Fi yang sama.

Cek deteksi:

```powershell
& "C:\Users\ASUS\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices
```

Harus muncul serial HP (contoh `R58M12ABCDE  device`). `emulator-5554` **bukan** HP fisik.

### Otomatis (disarankan)

```powershell
cd D:\SMART-HYDROPONIC
powershell -ExecutionPolicy Bypass -File scripts\start_android_hp.ps1
```

Yang dilakukan skrip:

1. Cek MySQL hidup + port 3306 terbuka.
2. Verifikasi database `smart_hydroponic` ada (startup berhenti jika tidak).
3. Pastikan Laravel port 8000 aktif; kalau belum, dijalankan dengan `--host=0.0.0.0`
   supaya bisa diakses dari HP.
4. Deteksi IPv4 LAN laptop (contoh `192.168.1.2`), abaikan `127.*` dan `169.254.*`.
5. Cari perangkat **fisik** via ADB. Jika yang ada hanya `emulator-*`, skrip berhenti
   dan menyarankan memakai `start_emulator.ps1`.
6. Verifikasi `http://<IP-LAPTOP>:8000/api/auth/me` terjangkau (HTTP 401 = normal,
   artinya server hidup dan menuntut login).
7. Jalankan `flutter run` dengan `API_BASE_URL=http://<IP-LAPTOP>:8000/api`.

**Penting:** HP fisik tidak boleh memakai `10.0.2.2`. Alamat itu hanya berlaku di
jaringan virtual emulator.

---

## Solusi Jika Laravel atau MySQL Belum Aktif

### MySQL tidak jalan

- Buka Laragon > Start All (atau klik Start pada MySQL).
- Skrip **tidak** akan merestart MySQL sendiri; ia berhenti dan meminta Anda menyalakannya.
- Jika MySQL jalan tapi database tidak ditemukan, skrip berhenti dengan pesan
  "Database 'smart_hydroponic' TIDAK ditemukan". Artinya instance MySQL yang aktif
  menunjuk datadir lain — periksa `my.ini` (`datadir`) sebelum melakukan apa pun.

### Laravel tidak jalan (port 8000 kosong)

Skrip emulator akan menjalankannya otomatis dengan host `127.0.0.1`.
Skrip HP menjalankannya dengan host `0.0.0.0`.

Jika ingin manual:

```powershell
cd D:\SMART-HYDROPONIC\backend
php artisan serve --host=0.0.0.0 --port=8000
```

### Laravel hidup tapi HP tidak bisa terhubung

1. Pastikan Laravel bind `0.0.0.0`, bukan `127.0.0.1`.
   Hentikan proses artisan lama, lalu jalankan ulang dengan `--host=0.0.0.0`.
2. Izinkan port 8000 di Windows Firewall untuk jaringan **Private**:
   ```powershell
   New-NetFirewallRule -DisplayName "SmartHydro Laravel 8000" -Direction Inbound -LocalPort 8000 -Protocol TCP -Action Allow -Profile Private
   ```
   (Butuh Administrator — jalankan hanya jika memang perlu.)
3. Uji dari browser HP: buka `http://<IP-LAPTOP>:8000/api/auth/me`.
   Muncul JSON `Unauthenticated` = koneksi berhasil.

### Emulator tidak mau boot

- Buka Android Studio > Device Manager, jalankan AVD secara manual, tunggu boot.
- Cek `adb devices` sampai muncul `emulator-5554  device`.
- Jika AVD tidak ada, buat baru di Device Manager.

### APK lama masih menempel konfigurasi lama

`API_BASE_URL` dikirim lewat `--dart-define`, jadi nilainya ikut saat build/run.
Setelah mengganti IP atau skrip, jalankan ulang lewat skrip (bukan membuka APK lama).

---

## Troubleshooting Cepat

| Gejala | Penyebab umum | Solusi |
|---|---|---|
| Skrip berhenti: "MySQL tidak berjalan" | Laragon belum Start | Nyalakan MySQL di Laragon |
| "Database 'smart_hydroponic' TIDAK ditemukan" | Instance MySQL menunjuk datadir lain | Periksa `datadir` di my.ini, jangan buat database baru |
| "Laravel tidak aktif di port 8000" | artisan gagal start | Jalankan `php artisan serve --host=0.0.0.0 --port=8000` manual, baca error |
| Aplikasi menampilkan error koneksi (emulator) | URL bukan `10.0.2.2` | Pakai `start_emulator.ps1` |
| Aplikasi menampilkan error koneksi (HP) | Pakai `10.0.2.2`, atau IP salah | Pakai `start_android_hp.ps1`, cek IP LAN |
| HP tidak terdeteksi ADB | USB Debugging / driver / kabel | Aktifkan USB Debugging, ganti kabel, setujui prompt di HP |
| "Tidak ada HP fisik terdeteksi" | Hanya emulator terhubung | Sambungkan HP, atau pakai skrip emulator |
| API 401 di browser | Belum login / tanpa token | Normal — artinya server sehat |

---

## Aturan Keamanan (Wajib)

- **Jangan** menjalankan `php artisan migrate:fresh`, `db:wipe`, atau seeder yang
  menghapus data.
- **Jangan** merestart MySQL secara paksa atau mengubah `datadir` tanpa persetujuan.
- **Jangan** membuat database baru saat database lama tidak ditemukan — hentikan dan
  laporkan dulu.
- **Jangan** menampilkan kredensial (isi `.env`) di log atau tangkapan layar.
- **Jangan** mengubah desain Figma atau menambahkan data sensor simulasi.
- Jika konfigurasi database tidak cocok, startup **harus** dihentikan dengan peringatan.

---

## Catatan Hasil Pengujian

- `start_emulator.ps1`: diuji pada emulator `emulator-5554` — MySQL & database
  terverifikasi, Laravel port 8000 aktif, Flutter berhasil build + install + run.
- `start_android_hp.ps1`: alur MySQL/Laravel/deteksi IP/deteksi perangkat sudah
  dijalankan; **pengujian dengan HP fisik belum dilakukan** karena tidak ada perangkat
  fisik terhubung (hanya emulator). Skrip menolak berjalan dan tidak mengklaim berhasil.

**Versi**: 2.0 — 16 Desember 2026
