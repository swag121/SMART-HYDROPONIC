# TAHAP B12.1 — PENGAMANAN API ESP32 DAN KONTRAK KOMUNIKASI PERANGKAT

Tanggal: 14 Desember 2026 · Status: **selesai di working tree, belum di-commit**
Mulai dari HEAD `3c507aa`; seluruh perubahan B12 yang belum di-commit dipertahankan.
Tidak ada `reset --hard`, `clean`, `add .`, `add -A`, atau force push.

## 1. Perubahan database

| Migrasi | Isi |
|---|---|
| `2026_12_14_100000_add_api_key_to_devices_table` | `devices.api_key_hash` char(64) nullable **unique**, `devices.api_key_issued_at` timestamp nullable |
| `2026_12_14_100100_add_command_queue_fields_to_device_status_logs` | `device_status_logs.expires_at`, `acknowledged_at`; enum `status` diperluas: `online, offline, error, command_sent, pending, acknowledged, failed, expired` |
| `2026_12_14_100200_add_unique_ingest_key_to_sensor_readings` | unique `(device_id, recorded_at)` untuk kunci idempotensi ingest |

Sudah dijalankan di DB dev (`php artisan migrate`). DB testing memakai
`RefreshDatabase` di `smart_hydroponic_test`.

## 2. Kredensial perangkat

- Key acak `dev_` + 48 karakter; **hanya hash SHA-256** yang disimpan
  (`Device::issueApiKey()`), key lama otomatis batal saat rotasi.
- Dikirim firmware lewat header `X-Device-Key`; verifikasi di middleware
  `AuthenticateDevice` (alias `device.auth`), terpisah dari Sanctum.
- Key kosong/salah/dicabut → 401 dengan pesan identik (tidak membocorkan apakah
  key pernah ada).
- `api_key_hash` dan `api_key_issued_at` ada di `$hidden` model `Device` —
  tidak pernah muncul di `GET /devices`, `GET /devices/{id}`, atau respons lain.
- Distribusi key **hanya** lewat CLI (bukan API, bukan log):
  `php artisan device:key {id}` (terbit/rotasi) dan
  `php artisan device:key {id} --revoke` (cabut).

## 3. Endpoint baru / berubah

| Metode | Rute | Auth | Keterangan |
|---|---|---|---|
| POST | `/api/sensor-readings` | device | **Ditutup**: wajib `X-Device-Key`; identitas dari key, `device_id` bodi beda → 403 |
| GET | `/api/device/me` | device | identitas + status + `server_time` |
| POST | `/api/device/heartbeat` | device | `last_seen`, status `online`, saran interval 60 dtk |
| GET | `/api/device/config` | device | ambang sensor milik perangkat itu saja |
| GET | `/api/device/schedules` | device | jadwal aktif milik perangkat itu saja |
| GET | `/api/device/commands` | device | perintah `pending` yang belum kedaluwarsa |
| POST | `/api/device/commands/{id}/ack` | device | `acknowledged`/`failed`, idempoten |
| POST | `/api/devices/{id}/control` | Sanctum | berubah: **202**, status `pending` + `expires_at` (dulu 200 `command_sent`) |

Endpoint pengguna (Sanctum) tidak berubah dan sudah diuji tetap berfungsi.

## 4. Kontrol pompa

Jalur yang sekarang nyata di server:

```
Flutter -> POST /devices/{id}/control (202, pending, expires_at +5 menit)
ESP32   -> GET /device/commands (hanya pending, miliknya sendiri)
ESP32   -> POST /device/commands/{id}/ack (acknowledged|failed, idempoten)
```

- Status: `pending`, `acknowledged`, `failed`, `expired`; `command_sent` lama
  dipertahankan di enum demi baris historis.
- Server tidak pernah menyatakan relay berubah; pesan respons menyebut
  "Relay belum berubah sampai perangkat mengambil dan mengakui perintah."
- Perintah kedaluwarsa ditandai `expired` saat `GET /device/commands` (tidak
  pernah dikirim). Ack perintah final/kedaluwarsa menjawab
  `already_processed: true` tanpa perubahan.
- Perintah perangkat lain → 404; daftar perintah selalu kosong untuk perangkat
  lain. Relay fisik **tidak** disentuh pada tahap ini.

## 5. Hasil pengujian keamanan

`tests/Feature/DeviceAuthTest.php` (17 tes, 53 asersi) + curl ke server lokal:

| Skenario wajib | Hasil |
|---|---|
| Request tanpa `X-Device-Key` ditolak | 401, 0 baris tersimpan — `test_ingest_without_device_key_is_rejected` |
| Key salah ditolak | 401 — `test_ingest_with_wrong_key_is_rejected` |
| Key dicabut ditolak | 401 (curl: `device:key 20 --revoke` → `GET /device/me` 401) — `test_revoked_key_is_rejected` |
| Rotasi membatalkan key lama | key lama 401, key baru 201 — `test_rotated_key_replaces_the_old_one` |
| Perangkat A tidak bisa kirim data sebagai B | 403 — `test_device_cannot_send_reading_as_another_device`; curl memperlihatkan pesan "tidak berhak mengirim data perangkat lain" |
| `device_id` diambil dari key, bukan bodi | 201 dengan `device_id` = A — `test_device_id_comes_from_the_key_not_the_body` |
| A tidak bisa lihat config/perintah B | config B tidak terlihat; ack perintah B → 404, status tetap `pending` — `test_device_only_sees_its_own_config`, `test_device_only_sees_its_own_commands` |
| Retry bacaan tidak menggandakan baris | 201 lalu 200, `count = 1` — `test_retry_with_same_timestamp_does_not_duplicate_reading` |
| Ack ganda tidak mengeksekusi dua kali | ack kedua `already_processed: true`, status tetap `acknowledged`, 1 baris — `test_ack_is_idempotent` |
| Perintah kedaluwarsa tidak dikirim/dieksekusi | daftar kosong, status `expired`, ack tidak mengubah apa pun — `test_expired_command_is_not_delivered_and_cannot_be_acknowledged` |
| Endpoint pengguna tetap berfungsi | `GET /devices` 200 dengan token; `test_user_endpoints_still_work_and_never_expose_the_hash` |
| Token pengguna ≠ key perangkat | dua tes terpisah: token ke `/device/config` 401, key ke `/devices` 401 |
| Data pengguna lain tidak dapat diakses | `test_device_only_sees_its_own_config`, `test_device_only_sees_its_own_commands`, suite isolasi lama tetap lulus |

Verifikasi curl (server lokal, DB dev; data uji dihapus setelahnya):
tanpa key 401 · key salah 401 · device_id lain 403 · ingest 201 lalu retry 200 ·
control 202 `pending` · perintah hanya terlihat perangkat pemilik · ack
`acknowledged` lalu `already_processed: true` · config/heartbeat/me 200 ·
revoke → 401.

## 6. Hasil pengujian aplikasi

- `php artisan test`: **149 lulus / 539 asersi** (sebelum B12.1: 131/484).
- `flutter analyze lib test`: **88 info deprecation, 0 error, 0 warning**
  (baseline sama dengan B11).
- `flutter test`: **251 lulus** (sebelumnya 250; +1 tes 202).
- `flutter build apk --debug`: **sukses**, `build/app/outputs/flutter-apk/app-debug.apk`.
- Tidak ada klaim pengujian ESP32 fisik; firmware belum ada.

## 7. Kompatibilitas Flutter

- `GET /devices`, `GET /devices/{id}`, `PUT`, `DELETE`: bentuk JSON sama;
  `api_key_hash`/`api_key_issued_at` disembunyikan (Flutter memang tidak
  memakainya).
- Satu perubahan nyata: `ApiClient.post` sekarang menerima **202** karena
  `POST /devices/{id}/control` mengembalikan 202. Tanpa ini, tombol "Matikan
  pompa" di Detail Notifikasi akan menampilkan galat padahal perintah masuk
  antrean. Ditambah tes `POST 202 ... tidak dianggap gagal`.
- Tidak ada perubahan layar; tidak ada endpoint perangkat yang dipanggil
  Flutter.

## 8. Persyaratan firmware ESP32 (belum ditulis)

Lihat `docs/API_CONTRACT_ESP32.md`. Ringkas: simpan key di NVS (jangan cetak),
NTP sebelum `recorded_at`, heartbeat 60 dtk, polling perintah 5–10 dtk dengan
backoff, cek `expires_at`, ack hanya setelah relay benar-benar diubah, pakai
`recorded_at` yang sama saat retry.

## 9. Risiko yang tersisa

1. Transport masih HTTP polos (dev); produksi wajib HTTPS.
2. Distribusi/rotasi key manual lewat CLI; belum ada UI pemilik perangkat.
3. Belum ada rate limit per perangkat.
4. `offline` belum diturunkan otomatis dari `last_seen` (butuh scheduler).
5. Perintah `command_sent` lama masih mungkin ada di DB produksi/dev lain;
   aplikasi tidak membacanya sebagai `pending`, jadi aman tetapi tidak tampil.
6. Payload bacaan tanpa nilai sensor tetap diterima (belum ada aturan
   "minimal satu nilai").
7. Firmware, pin GPIO, dan pengujian relay fisik tetap di luar cakupan.
8. Perangkat yang sudah ada (mis. device 9 di DB dev) belum punya key; ingest
   darinya akan 401 sampai `php artisan device:key 9` dijalankan. Tidak ada
   migrasi otomatis yang menerbitkan key.

## 10. Status Git

HEAD `3c507aa` (tidak berubah), belum ada commit/push untuk B12 maupun B12.1.
Perubahan B12.1 (belum di-stage):

```
backend/bootstrap/app.php
backend/app/Http/Middleware/AuthenticateDevice.php                (baru)
backend/app/Http/Controllers/DeviceApiController.php              (baru)
backend/app/Console/Commands/DeviceKeyCommand.php                 (baru)
backend/app/Models/Device.php
backend/app/Models/DeviceStatusLog.php
backend/app/Http/Controllers/DeviceController.php
backend/app/Http/Controllers/SensorReadingController.php
backend/routes/api.php
backend/database/migrations/2026_12_14_100000_*.php               (baru)
backend/database/migrations/2026_12_14_100100_*.php               (baru)
backend/database/migrations/2026_12_14_100200_*.php               (baru)
backend/tests/Feature/DeviceAuthTest.php                          (baru)
backend/tests/Feature/{ApiTest,SensorReadingAccessTest,SensorNotificationTest,DeviceControlTest}.php
mobile_app/lib/services/api_client.dart
mobile_app/test/api_auth_header_test.dart
docs/API_CONTRACT_ESP32.md                                        (baru)
TAHAP_B12_1_DEVICE_AUTH_API_REPORT.md                             (berkas ini)
SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md
SMART_HYDRO_EXECUTION_CHECKPOINT.md
```

Tidak ada kredensial plaintext yang ditulis ke berkas repo, response API, atau
log aplikasi. Key uji yang dipakai curl sudah dicabut bersama perangkat uji
(user 31, device 20–21) yang dihapus; DB dev kembali `users=4, devices=1,
readings=0, logs=0`.
