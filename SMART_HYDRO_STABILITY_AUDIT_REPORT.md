# SMART HYDRO — STABILITY AUDIT REPORT

Tanggal: 15 Desember 2026 · Proyek: `D:\SMART-HYDROPONIC`
Flutter: `D:\SMART-HYDROPONIC\mobile_app` · Laravel: `D:\SMART-HYDROPONIC\backend`
HEAD: `e9fbd01` (= origin/master) · Semua perubahan tahap ini **belum di-commit**.

Batasan yang dipatuhi: tidak ada `git reset/clean`, tidak ada `git add .`, tidak ada commit/push, tidak ada perubahan backend, tidak ada `migrate:fresh`/`db:wipe`, tidak ada perubahan konfigurasi MySQL/Laragon, tidak ada build APK, tidak ada emulator baru.

---

## 1. Kondisi awal proyek (saat sesi dimulai, 12:36)

| Aspek | Kondisi nyata |
|---|---|
| Git | HEAD `e9fbd01`; 7 berkas Beranda-1 termodifikasi + 2 berkas baru, semuanya belum di-commit |
| Laravel | **Tidak berjalan**: tidak ada `php.exe`, port 8000 kosong (`curl` → `000`) |
| MySQL | **Tidak berjalan**: port 3306 kosong, tidak ada `mysqld.exe` |
| Android Emulator | Berjalan (`emulator-5554`), aplikasi `com.example.mobile_app` terbuka dan **menampilkan pesan error startup** |
| Proses Flutter | Tidak ada `flutter run` yang menempel; hanya daemon Android Studio (language server, tooling-daemon, devtools) |
| UI Preview katalog | 55 entri: UI 48 selesai / 7 sebagian / 0 belum; fungsi 30/25/0 |

Bukti pesan di emulator (screenshot `visual_check/emulator_startup_20261215_1258.png`, OCR):

```
Tidak dapat memeriksa sesi. Periksa koneksi ke server.
Coba lagi        Masuk
```

---

## 2. Penyebab error startup

Tiga hal bertumpuk; dua di antaranya masalah lingkungan, satu cacat penanganan galat:

1. **Akar masalah langsung — backend tidak berjalan.** Aplikasi punya token tersimpan, jadi saat dibuka ia memanggil `GET /api/auth/me` untuk memvalidasi sesi. Port 8000 di host tidak ada yang mendengarkan, sehingga koneksi ditolak.
2. **Akar masalah lingkungan — MySQL juga mati.** Proses `mysqld` dan `php artisan serve` adalah anak proses dari sesi Hermes yang tertutup, jadi keduanya ikut mati. Tanpa MySQL, Laravel pun tidak akan bisa memvalidasi token walaupun `serve` dinyalakan.
3. **Cacat kode — semua kegagalan dilaporkan sebagai satu pesan.** `SessionGate` menangkap *apa pun* selain `AuthException` dengan satu pesan statis "Tidak dapat memeriksa sesi. Periksa koneksi ke server." Akibatnya server 500, respons non-JSON, dan kegagalan penyimpanan token semuanya tampil seolah-olah jaringan putus; sebaliknya pengguna tidak pernah diberi tahu bahwa server yang bermasalah.

Bukan penyebab: alamat API sudah benar (`http://10.0.2.2:8000/api`), INTERNET permission ada, cleartext HTTP diizinkan untuk build debug, timeout 10 detik wajar, dan penanganan 401 sudah benar (token dihapus → login).

---

## 3. Bukti log dan kode

**Logcat emulator, 15 Des 12:36:22 (sebelum perbaikan):**

```
I flutter : API /api/auth/me gagal: ClientException with SocketException:
Connection refused (OS Error: Connection refused, errno = 111),
address = 10.0.2.2, port = 60666, uri=http://10.0.2.2:8000/api/auth/me
```

**Host:** `netstat` tidak menunjukkan listener di `:8000` maupun `:3306`; `curl -m 4 http://127.0.0.1:8000/api/health` → `000`.

**`backend/storage/logs/serve_8000.log`:** permintaan terakhir `2026-12-14 21:51:02 /api/auth/me` — server berhenti setelah itu (sesi sebelumnya tertutup). Log Laravel tidak memuat galat baru setelah `2026-12-14 12:57`, jadi tidak ada error server saat aplikasi dipakai terakhir kali.

**Kode sebelum perbaikan** (`lib/screens/splash/session_gate.dart`):

```dart
} catch (_) {
  setState(() {
    _error = 'Tidak dapat memeriksa sesi. Periksa koneksi ke server.';
```

`AuthService.restoreSession()` hanya menangani 401/403 (token dihapus → login), lalu `rethrow` untuk galat lain — jadi `ApiException` dari jaringan maupun server berakhir di blok `catch (_)` di atas.

---

## 4. Status Laravel

- Dinyalakan dengan skrip proyek sendiri: `scripts/start_backend.bat` (idempoten: cek port 3306 & 8000 dulu, tidak menyalakan ulang yang sudah jalan).
- `php artisan serve --host=0.0.0.0 --port=8000` berjalan (log: `backend/storage/logs/serve_8000.log`).
- Endpoint diuji tanpa token: `GET /api/auth/me` → **401**, `GET /api/devices` → **401** (benar: `auth:sanctum` menolak permintaan tanpa token; bukan 500).
- `php artisan migrate:status` → semua migrasi **Ran**, termasuk `2026_12_14_100200_add_unique_ingest_key_to_sensor_readings`. Koneksi database sehat.
- Tidak ada perubahan konfigurasi Laravel, tidak ada migrasi baru dijalankan.

## 5. Status MySQL

- Sebelum: mati. Sesudah: hidup di `0.0.0.0:3306` (PID 22572) dengan datadir yang benar `D:/Laragon/data/mysql-8` sesuai `my.ini` (218 MB; instance `mysql-8.4` tetap tidak dipakai).
- Dinyalakan oleh `scripts/start_backend.bat`, bukan perintah manual, dan tidak ada proses MySQL yang dihentikan.
- Data pengguna tidak disentuh: tidak ada `migrate:fresh`, `db:wipe`, atau reset apa pun.

## 6. Status koneksi emulator

| Butir | Hasil |
|---|---|
| Perangkat | `emulator-5554` (sdk gphone64 x86, sudah berjalan; tidak membuat emulator baru) |
| Base URL | `http://10.0.2.2:8000/api` (`lib/config/api_config.dart`, dapat di-override `--dart-define=API_BASE_URL=…` untuk HP fisik) |
| Port | 8000 (Laravel `serve`) |
| Timeout | 10 detik per request (`ApiClient`) |
| INTERNET permission | Ada (`AndroidManifest.xml` utama dan debug) |
| Cleartext HTTP | Hanya build debug & profile (`usesCleartextTraffic="true"`); release tetap wajib HTTPS — sesuai desain, bukan bug |
| Endpoint | `/api/auth/me` 401 tanpa token; `/api/devices` 401 tanpa token |
| Hasil sesudah perbaikan | Aplikasi dijalankan ulang di emulator (`flutter run -d emulator-5554 --debug`): masuk ke **Beranda** ("Selamat datang di SmartHydro", "Belum ada perangkat") tanpa pesan galat; logcat tidak lagi memuat `API /api/auth/me gagal` |

Screenshot bukti: `visual_check/emulator_after_fix_20261215.png`.

---

## 7. Hasil audit seluruh fitur

Metode: baca kode + jalankan tes yang ada (`flutter test`, `php artisan test`) + satu uji manual di emulator (startup). Kolom "Bukti" menyebut sumber verifikasi; **tidak** diklaim lolos uji perangkat keras.

| Fitur | Status | Bukti / catatan |
|---|---|---|
| Splash / gerbang sesi | Selesai | 7 widget test (`session_gate_test.dart`), uji emulator: token sah → Beranda |
| Login | Selesai | `auth_service_test`, `login_remember_email_test`, `auth_responsive_test`; 401/429/500/offline dipetakan ke pesan berbeda |
| Registrasi | Selesai | `register_success_flow_test`; backend `AuthController` diuji `php artisan test` |
| Lupa password | Sebagian (jujur) | Layar menyatakan "Belum tersedia di server" — tidak ada klaim email terkirim |
| OTP | Sebagian (jujur) | Sama: belum ada endpoint OTP di backend, UI menyatakan itu |
| Reset password | Sebagian (jujur) | Layar ada; alur nyata menunggu endpoint |
| Beranda (terisi/offline/gagal sinkron/tanpa internet) | Selesai | `dashboard_states_test` (9 tes), `screen_states_test` |
| Navigasi bawah 5 tab | Selesai | `bottom_nav_scroll_test`, `widget_test` |
| Manajemen perangkat | Selesai | `device_service_test`, `device_rename_delete_test` |
| Detail perangkat | Selesai | `ui_foundation_test` (responsif 390x844) |
| Monitoring sensor | Selesai | `sensor_service_test`, `sensor_screens_test` |
| Grafik sensor | Selesai (tanpa data = kosong) | `fl_chart`; layar AI menegaskan "bukan simulasi"; data butuh ESP32 |
| Notifikasi | Sebagian | `notification_screens_test`, `notification_preference_test`; push FCM belum aktif (tidak ada `google-services.json`, backend FCM belum dikonfigurasi) |
| Profil / pengaturan | Selesai | `settings_screens_test`, `password_validation_test` |
| Wi-Fi setup & firmware | Sebagian | `wifi_firmware_test` (6 state); eksekusi nyata butuh ESP32 |
| Onboarding & bibit | Selesai | `onboarding_test`, `plant_harvest_test` |
| UI Preview (galeri 55 desain) | Selesai | `ui_preview_test`, `preview_security_test` (aksi tulis diblokir di mode pratinjau) |
| Kontrol aktuator (pompa/lampu) | Sebagian | UI + antrean perintah; eksekusi butuh ESP32 |

Catatan kejujuran data: tidak ditemukan data sensor/status/nilai simulasi di `lib/` (pencarian `simulasi|dummy|mock|fake` hanya menemukan komentar penegasan). Layar tanpa data menampilkan "Belum ada perangkat"/"--"/"Belum ada data sensor", bukan angka karangan.

---

## 8. Bug yang ditemukan

| # | Bug | Penyebab | Dampak |
|---|---|---|---|
| 1 | Pesan "Tidak dapat memeriksa sesi…" untuk semua kegagalan | `SessionGate` menangkap semua galat dengan satu pesan | Pengguna salah mendiagnosis: server 500 / galat storage dianggap masalah jaringan |
| 2 | Respons 200 non-JSON dianggap "server mati" | `restoreSession` melakukan cast paksa `as Map<String, dynamic>` | `TypeError` jatuh ke pesan koneksi — diagnosis salah |
| 3 | Tombol "Hubungi Bantuan" di layar gagal-sinkron membuka rute yang tidak terdaftar | `Navigator.pushNamed(context, '/help')`, padahal `/help` tidak ada di `AppRoutes` | Ketuk tombol → exception "Could not find a generator for route /help" |
| 4 | Uji backend `DeviceRateLimitTest` gagal sekali (200 vs 201) pada jalankan penuh | Belum dipastikan; 200 hanya mungkin dari cabang idempoten (recorded_at sama). Lolos saat dijalankan sendiri dan lolos pada jalankan penuh berikutnya | Hanya memengaruhi uji; bukan perilaku aplikasi |
| 5 | Backend & MySQL mati membuat aplikasi tidak bisa masuk walau token masih sah | Proses anak sesi sebelumnya ikut mati | Aplikasi tampak "rusak" padahal server yang tidak ada |

## 9. Bug yang berhasil diperbaiki

| # | Perbaikan | Berkas |
|---|---|---|
| 1 | `SessionGate` kini memetakan galat: tanpa respons HTTP → "Tidak dapat terhubung ke server. Periksa jaringan lalu coba lagi."; ada respons 4xx/5xx → "Server sedang bermasalah (HTTP-500). Coba lagi beberapa saat lagi." (tanpa detail internal); galat tak dikenal → pesan netral yang tidak menyalahkan jaringan | `lib/screens/splash/session_gate.dart` |
| 2 | `restoreSession` memeriksa bentuk respons: 200 tapi bukan objek JSON → `AuthException` ("Respons server saat memeriksa sesi tidak dikenali"), token **tidak** dihapus karena sesi tidak terbukti basi | `lib/services/auth_service.dart` |
| 3 | "Hubungi Bantuan" membuka `PanduanBantuanScreen` langsung (pola yang sama dengan tombol lain), bukan rute yang tidak ada | `lib/screens/dashboard/dashboard_screen.dart` |

Tes regresi baru (7): 4 di `session_gate_test.dart` (API tak terhubung, HTTP 500, "Coba lagi" memanggil ulang lalu masuk, "Masuk" membuka login), 2 di `auth_service_test.dart` (respons non-objek, galat jaringan tanpa status), 1 di `dashboard_states_test.dart` (Hubungi Bantuan membuka layar bantuan).

Perilaku yang sudah benar dan tidak diubah: tanpa token → langsung login; 401/403 → token dihapus, login (bukan "server mati"); "Masuk" tidak memalsukan keberhasilan sesi.

## 10. Bug yang masih tertunda

1. **`DeviceRateLimitTest` flaky** (200 vs 201 pada 30 kiriman berurutan). Butuh keputusan Anda karena perbaikannya menyentuh `backend/tests` atau `SensorReadingController` — keduanya di luar izin tahap ini.
2. **Push notification (FCM) belum aktif**: tidak ada `google-services.json` dan backend belum punya kredensial FCM. Notifikasi in-app berjalan.
3. **Endpoint lupa password / OTP / reset password belum ada** di backend; UI jujur menyatakan belum tersedia.
4. **7 berkas desain masih "sebagian"** (lihat §13).
5. Uji perangkat keras (sensor, pompa, relay, firmware) belum mungkin dilakukan; 0 dari 23 butir hardware terverifikasi.

## 11. Hasil pengujian Flutter

- `flutter analyze lib test` → **89 info, 0 error, 0 warning** (semua info `deprecated_member_use` pada `package:flutter/material.dart`, sudah ada sebelum tahap ini; tidak ada temuan baru).
- `flutter test` → **272 lulus, 0 gagal** (sebelum tahap ini 265; +7 tes regresi).
- Uji manual emulator: aplikasi start → Beranda, tanpa pesan galat (setelah backend & MySQL dinyalakan).

## 12. Hasil pengujian Laravel

- `php artisan test` → **170 lulus, 695 assertion, 8.9 detik**.
- Satu jalankan penuh sebelumnya gagal pada `Tests\Feature\DeviceRateLimitTest > ingest allows thirty per minute then rejects` (menerima 200, mengharap 201); uji itu **lulus** saat dijalankan sendiri maupun pada jalankan penuh berikutnya → tidak stabil, bukan kegagalan tetap. Tidak ada perubahan backend dilakukan.
- Database uji: `smart_hydroponic_test` (terisolasi via `phpunit.xml`); database utama tidak dipakai untuk tes.

## 13. Status UI dari 55 desain

Tidak berubah pada tahap ini (audit, bukan penambahan UI):

| Ukuran | Jumlah |
|---|---|
| UI selesai | **48** |
| UI sebagian | **7** |
| UI belum | **0** |
| Fungsi selesai / sebagian / belum | 30 / 25 / 0 |

7 berkas yang masih sebagian: `kebun marry.png`, `detail perangkat bibit.png`, `menejemen perangkat.png` + `-1`, `Pengaturan awal · Sambungkan ke Wi-Fi.png`, `ganti wifi.png`, `update fimware.png`.

## 14. Status Git

HEAD `e9fbd01` (= origin/master). Belum ada commit/push pada tahap ini.

Berkas termodifikasi (11):

```
SMART_HYDRO_EXECUTION_CHECKPOINT.md
SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md
mobile_app/lib/dev/ui_preview_catalog.dart
mobile_app/lib/screens/dashboard/dashboard_screen.dart
mobile_app/lib/screens/splash/session_gate.dart
mobile_app/lib/services/auth_service.dart
mobile_app/lib/theme/app_theme.dart
mobile_app/test/auth_service_test.dart
mobile_app/test/screen_states_test.dart
mobile_app/test/session_gate_test.dart
mobile_app/test/ui_preview_test.dart
```

Berkas baru (belum dilacak) yang relevan: `mobile_app/lib/dev/dashboard_preview_states.dart`, `mobile_app/test/dashboard_states_test.dart`, `TAHAP_UI_BERANDA_1_REPORT.md`, `TAHAP_UI_BERANDA_1_PLAN.md`, `SMART_HYDRO_STABILITY_AUDIT_REPORT.md`, `visual_check/emulator_startup_20261215_1258.png`, `visual_check/emulator_after_fix_20261215.png`. File untracked lama (laporan tahap sebelumnya, `backup/`, `design_audit/`) tidak dihapus.

Perubahan tahap ini (stability audit) ada 6 berkas: `session_gate.dart`, `auth_service.dart`, `dashboard_screen.dart` (tombol bantuan), `auth_service_test.dart`, `session_gate_test.dart`, `dashboard_states_test.dart`, ditambah 2 dokumen laporan.

## 15. Risiko yang masih ada

1. **Semua pekerjaan (Beranda-1 + perbaikan startup) belum masuk Git** — satu `git clean`/reset bisa menghapusnya. Ini risiko terbesar saat ini.
2. **Backend tidak otomatis hidup.** Setiap sesi/PC restart, aplikasi akan kembali menampilkan galat sampai `scripts/start_backend.bat` dijalankan. Ini penyebab keluhan berulang; belum ada solusi otomatis.
3. **Tidak ada endpoint health** (`/api/health` tidak ada), jadi sulit membedakan "Laravel hidup tapi DB mati" dari "Laravel mati" tanpa membuka log.
4. **Uji backend flaky** (`DeviceRateLimitTest`) bisa menutupi regresi nyata di masa depan.
5. **Verifikasi visual** Beranda-1 masih berbasis OCR PNG, bukan tangkapan layar aplikasi; selisih 1–3 px mungkin ada. Belum ada uji layar offline di emulator (perlu mematikan backend).
6. **HP fisik** butuh `--dart-define=API_BASE_URL=http://<IP-LAN>:8000/api`; alamat `10.0.2.2` hanya untuk emulator. Release build menolak HTTP biasa (disengaja).
7. Token tersimpan di Keystore; bila Keystore di-reset (reinstall/kloning emulator), `read()` bisa gagal — kini muncul pesan netral, bukan klaim "koneksi".

## 16. Rekomendasi tahap selanjutnya

1. **Commit sekarang** (tanpa push) untuk mengamankan Beranda-1 + perbaikan startup, dengan `git add` per berkas (bukan `-A`).
2. Tambahkan pemeriksaan backend di awal kerja: satu perintah yang menjalankan `start_backend.bat` lalu memverifikasi `/api/auth/me` = 401.
3. Pertimbangkan endpoint `GET /api/health` (DB + versi) agar aplikasi bisa membedakan "server mati" vs "DB mati" — perlu persetujuan karena menyentuh backend.
4. Putuskan perbaikan `DeviceRateLimitTest` (uji dibuat deterministik, mis. jarak antar-`recorded_at` > 1 detik atau `travel` waktu).
5. Baru setelah itu lanjut UI Beranda-2 sesuai urutan desain, tetap 55 PNG resmi.

---

## Lampiran — perintah yang dijalankan pada tahap ini

```
flutter analyze lib test          -> 89 info, 0 error, 0 warning
flutter test                      -> 272 lulus
php artisan test                  -> 170 lulus, 695 assertion
php artisan migrate:status        -> semua Ran
curl http://127.0.0.1:8000/api/auth/me   -> 401 (tanpa token)
scripts/start_backend.bat         -> MySQL 3306 + Laravel 8000 hidup
flutter run -d emulator-5554      -> aplikasi masuk Beranda tanpa galat
```
