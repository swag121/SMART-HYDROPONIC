# TAHAP B12.2 — HARDENING KEAMANAN DAN PENYEMPURNAAN INTEGRASI

Tanggal: 14 Desember 2026 · Status: **selesai di working tree, belum di-commit**
HEAD `3c507aa`; perubahan B12/B12.1/B12.2 dipertahankan, tidak ada reset/clean/
`add .`/`add -A`/force push. **Tidak ada migrasi database baru** pada tahap ini.

Verifikasi akhir (sesi lanjutan): seluruh klaim di bawah dijalankan ulang dari nol
— `php artisan test` 170/695, `flutter test` 254, `flutter analyze` 88 info/0
error, `flutter build apk --debug` sukses, plus 29 pemeriksaan `curl` ke server
lokal (rincian di §11). Satu kekurangan ditemukan dan diperbaiki: teks status
mentah server bocor ke layar Riwayat Aktivitas (§11.1).

## 1. Kompatibilitas Flutter HTTP 202

Audit `ApiClient.post` dan semua pemanggilnya:

| Pemanggil | Endpoint | Status sukses |
|---|---|---|
| `NotificationDetailScreen._matikanPompa` | `POST /devices/{id}/control` | 200/201/202, body `{status: pending}` |
| `KontrolTabScreen._sendPompa` | `POST /devices/{id}/control` | idem |
| `AuthService` login/register/logout | `/auth/*` | 200/201 |
| `NotificationService.markRead` | `/notifications/{id}/read` | 200 |
| `PlantService` create/harvest/care-log | `/plants*` | 200/201 |
| `ScheduleService.create` | `/schedules` | 201 |

Perubahan:

- `ApiClient.post` menerima `200, 201, 202`; selain itu tetap `ApiException`.
  (Sudah ada sejak B12.1, tes `POST 202 ... tidak dianggap gagal` di
  `api_auth_header_test.dart`.)
- Pesan setelah kontrol dipusatkan di `pesanPerintahKontrol(body)`:
  - `{"status":"pending"}` → **“Perintah dikirim. Menunggu konfirmasi
    perangkat — pompa belum tentu mati.”**
  - respons lain → “Perintah dikirim ke server. Status relay menunggu
    konfirmasi perangkat.”
- `KontrolTabScreen`: snackbar menjadi “Perintah pompa_X dikirim. Menunggu
  konfirmasi perangkat — relay belum tentu berubah.”; label kartu berubah dari
  “pompa_on terkirim / pompa_off terkirim” menjadi **“Menunggu konfirmasi
  perangkat”**, dan titik hijau (seolah aktif) diganti abu-abu sampai ada ack
  perangkat. Sakelar tetap menampilkan perintah terakhir yang dikirim, bukan
  status relay.
- Tidak ada UI yang menyatakan pompa sudah mati/berubah. Tes regresi:
  `notification_screens_test` (2 tes pesan) dan `pump_off_dialog_test`
  (snackbar + label “Menunggu konfirmasi perangkat”).

## 2. Rate limiting perangkat

Di `AppServiceProvider` (named limiter Laravel), dihitung **per perangkat**
dari `X-Device-Key` — bukan per IP, karena beberapa ESP32 bisa satu NAPT.

| Limiter | Endpoint | Batas | Alasan |
|---|---|---|---|
| `device-ingest` | `POST /sensor-readings` | 30/menit | kirim wajar 1–2/menit; sisa untuk retry |
| `device-heartbeat` | `POST /device/heartbeat` | 12/menit | heartbeat 60 dtk = 1/menit; toleran 5x gagal |
| `device-poll` | `GET /device/{commands,config,schedules,me}` | 60/menit | polling 5–10 dtk = 6–12/menit |
| `device-ack` | `POST /device/commands/{id}/ack` | 30/menit | ack hanya pasca-eksekusi |

Lewat batas → **429** + `Retry-After`; `docs/API_CONTRACT_ESP32.md` meminta
firmware menunggu, bukan memperbesar frekuensi. Bukti: `DeviceRateLimitTest`
(4 tes: 30→201 lalu 31→429, 12→200 lalu 13→429, 60→200 lalu 61→429, dan
perangkat B tetap 201 saat A sudah kena batas), plus curl: setelah kuota habis
`HTTP:429`.

## 3. Validasi payload sensor

Semua di `SensorReadingController@store` (422 kecuali disebut lain):

| Aturan | Perilaku |
|---|---|
| Payload kosong (tanpa `value`/`ph_value`/`tds_value`/`temperature`/`humidity`) | 422 “Payload kosong: kirim minimal satu nilai sensor.” |
| Field asing (mis. `kelembapan`) | 422 “Field tidak didukung: …” — tidak diabaikan diam-diam |
| Tipe bukan angka / di luar rentang (pH 0–14, TDS 0–5000, suhu −10–60, RH 0–100) | 422 |
| `recorded_at` offset ≠ 0 (mis. `+07:00`) | 422 “Timestamp harus UTC…” |
| `recorded_at` > 5 menit ke depan | 422 (toleransi jam) |
| `recorded_at` > 7 hari ke belakang | 422 (batas buffer) |
| Tanpa `recorded_at` | diisi jam server; tidak ada nilai sensor yang dikarang |
| Retry identik (`recorded_at` sama, nilai sama) | **200**, 1 baris, notifikasi tidak dikirim ulang |
| `recorded_at` sama tetapi nilai berbeda | **409** “Timestamp sudah dipakai dengan nilai berbeda.” + `reading_id`; baris lama tidak diubah |

Bukti: `SensorPayloadValidationTest` (11 tes) dan curl: `{}`→422,
`kelembapan`→422, `+07:00`→422, valid 201 lalu retry 200, nilai beda 409.

## 4. Deteksi offline

- `Device::OFFLINE_AFTER_MINUTES = 5` (5 interval heartbeat 60 dtk).
- `php artisan devices:mark-offline`: `status=online` dengan `last_seen` lebih
  tua dari 5 menit **atau** `last_seen` kosong → `offline`.
- Dijadwalkan `Schedule::command('devices:mark-offline')->everyMinute()` di
  `routes/console.php`; terverifikasi `php artisan schedule:list`
  (`* * * * * ... Next Due`).
- Hanya heartbeat/ingest sah yang menandai `online`; 401/403/409/422/429 tidak
  menyentuh `status`/`last_seen` (validasi berjalan sebelum penandaan).
- Perangkat kembali `online` lewat heartbeat/bacaan berikutnya.
- UI sudah membaca `device.status` apa adanya (`Device.isOnline`), jadi label
  Online/Offline/Belum terhubung mengikuti hasil scheduler.

Bukti: `DeviceOfflineTest` (6 tes: basi → offline, baru → tetap online,
`last_seen` null → offline, heartbeat memulihkan, key salah tidak meng-online-kan,
payload invalid tidak meng-online-kan) dan curl: `devices:mark-offline` →
`1 perangkat ditandai offline`, `GET /devices/22` → `status=offline`.

## 5. Audit keamanan perintah pompa

| Kebutuhan | Mekanisme | Tes |
|---|---|---|
| Pending bukan keberhasilan | status `pending`, respons 202, pesan UI “menunggu konfirmasi” | `DeviceControlTest::test_owner_command_is_queued_as_pending`, `pump_off_dialog_test` |
| Expired tidak dijalankan | `expires_at` +5 menit; ditandai `expired` saat polling; ack tidak mengubahnya | `DeviceAuthTest::test_expired_command_is_not_delivered_and_cannot_be_acknowledged` |
| Ack hanya perangkat pemilik | query dibatasi `device_id` dari key | `test_device_only_sees_its_own_commands` |
| Retry tidak menggandakan | ack idempoten (`already_processed`), `GET` tidak membuat baris baru | `test_ack_is_idempotent` |
| Tidak bisa diambil perangkat lain | daftar perintah kosong untuk perangkat lain; ack 404 | `test_device_only_sees_its_own_commands` |
| Status akhir jujur di Flutter | pesan & label “Menunggu konfirmasi perangkat”; tidak ada klaim relay | `notification_screens_test`, `pump_off_dialog_test` |

Relay fisik tetap tidak disentuh; server tidak pernah mengeksekusi perintah.

## 6. Pengujian

- `php artisan test`: **170 lulus / 695 asersi** (sebelum B12.2: 149/539).
  File baru: `SensorPayloadValidationTest` (11), `DeviceRateLimitTest` (4),
  `DeviceOfflineTest` (6).
- `flutter analyze`: **88 info deprecation, 0 error, 0 warning** (baseline sama).
- `flutter test`: **254 lulus** (sebelumnya 251; +2 tes pesan kontrol, +1 tes
  label status Riwayat §11.1).
- `flutter build apk --debug`: **sukses**
  (`build/app/outputs/flutter-apk/app-debug.apk`).
- Tidak ada klaim pengujian ESP32 fisik; tidak ada relay yang diaktifkan.

## 7. Perubahan API (ringkas)

- `POST /sensor-readings`: aturan validasi baru; **409** untuk konflik
  timestamp; **429** saat kuota habis. Sukses tetap 201/200.
- Endpoint perangkat lain: hanya penambahan throttle; bentuk respons tetap.
- Tidak ada migrasi/skema baru pada B12.2.

## 8. Dokumentasi

`docs/API_CONTRACT_ESP32.md` diperbarui: tabel rate limit + alasan, aturan
validasi lengkap (kosong/asing/rentang/UTC/409), kebijakan offline otomatis,
baris 409/429 di tabel error, dan persyaratan firmware (Retry-After, payload
minimal, larangan menimpa timestamp).

## 9. Risiko & pekerjaan yang masih butuh ESP32

1. Firmware belum ada: perilaku 429/backoff, kualitas timestamp NTP, dan
   eksekusi relay belum bisa diuji pada perangkat nyata.
2. Offline otomatis bergantung `schedule:run` berjalan tiap menit; kalau
   scheduler mati (mis. server tidur), status tidak turun.
3. Batas rate limit memakai cache aplikasi; flush cache mengembalikan kuota.
4. Masih HTTP polos di dev; produksi wajib HTTPS.
5. Pin/relay belum ditetapkan; status `acknowledged` belum berarti fisik.
6. `device_id` masih boleh dikirim di body (harus sama); firmware cukup
   mengandalkan key.

## 10. Status Git

HEAD `3c507aa` tidak berubah; tidak ada commit/push dan tidak ada file yang
di-stage. Berkas yang berubah pada B12.2:

```
backend/app/Providers/AppServiceProvider.php        (rate limiter)
backend/app/Console/Commands/MarkDevicesOffline.php (baru)
backend/app/Models/Device.php                       (OFFLINE_AFTER_MINUTES)
backend/routes/api.php                              (throttle per endpoint)
backend/routes/console.php                          (schedule tiap menit)
backend/app/Http/Controllers/SensorReadingController.php (validasi + 409)
backend/tests/Feature/SensorPayloadValidationTest.php   (baru)
backend/tests/Feature/DeviceRateLimitTest.php           (baru)
backend/tests/Feature/DeviceOfflineTest.php             (baru)
backend/tests/Feature/SensorReadingAccessTest.php       (penyesuaian)
mobile_app/lib/screens/notifications/notification_detail_screen.dart
mobile_app/lib/screens/tabs/kontrol_tab_screen.dart
mobile_app/lib/models/activity_log.dart                     (label status §11.1)
mobile_app/lib/screens/sensors/riwayat_aktivitas_screen.dart (memakai label §11.1)
mobile_app/test/notification_screens_test.dart
mobile_app/test/pump_off_dialog_test.dart
mobile_app/test/settings_screens_test.dart                  (tes label §11.1)
docs/API_CONTRACT_ESP32.md
TAHAP_B12_2_INTEGRATION_HARDENING_REPORT.md
SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md
SMART_HYDRO_EXECUTION_CHECKPOINT.md
```

DB dev bersih setelah uji: users=4, devices=1, readings=0, logs=0; akun &
perangkat uji dihapus, key uji tidak pernah dicetak ke laporan ini.

## 11. Verifikasi ulang independen (sesi lanjutan, 14 Des 2026 15:0x WIB)

Semua dijalankan dari working tree yang sama; tidak ada commit.

### 11.1 Kekurangan yang ditemukan & diperbaiki

Sejak B12, `POST /devices/{id}/control` menulis baris `pending` ke
`device_status_logs`, dan layar **Riwayat Aktivitas** (`GET /device-status-logs`,
sudah ada sejak B11) menampilkan kolom `status` **apa adanya** — sehingga user
melihat kata mentah `pending`, `acknowledged`, `expired`, `command_sent` di UI
berbahasa Indonesia. Tidak ada klaim palsu (tidak pernah tertulis "berhasil"),
tetapi "pending" tanpa konteks mudah dibaca sebagai sukses.

Perbaikan (2 berkas + 1 tes, tanpa perubahan tata letak/desain):

- `ActivityLog.statusLabel`: `pending`/`command_sent` → **"Menunggu perangkat"**,
  `acknowledged` → **"Dikonfirmasi perangkat"**, `failed` → **"Gagal di
  perangkat"**, `expired` → **"Kedaluwarsa"**, status lain (online/offline)
  tampil apa adanya, kosong → "Status perangkat".
- `RiwayatAktivitasScreen` memakai label itu; enum server tidak lagi bocor.
- Tes `test/settings_screens_test.dart`: baris `pending` menampilkan "Menunggu
  perangkat", tidak menampilkan "pending"/"Dikonfirmasi perangkat"; `expired`
  → "Kedaluwarsa".

### 11.2 Bukti tes

| Perintah | Hasil |
|---|---|
| `php artisan test` | 170 lulus / 695 asersi (18,9 dtk) |
| `flutter analyze lib test` | 88 info deprecation, 0 error, 0 warning |
| `flutter test` | 254 lulus (+1 tes label status) |
| `flutter build apk --debug` | sukses, `app-debug.apk` 249.578.067 byte |

### 11.3 Bukti `curl` ke server lokal (`php artisan serve`, port 8010)

31 pemeriksaan HTTP (3 di antaranya awalnya gagal karena skrip uji memakai
token pemilik yang salah; diulang dengan benar). Akun/perangkat probe dibuat
lewat skrip sementara di luar repo lalu **dihapus**, dan key tidak pernah
dicetak.

- **Autentikasi/identitas**: tanpa key 401 · key salah 401 · `device_id` milik
  perangkat lain 403 · key perangkat ditolak di endpoint pengguna (401) ·
  token pengguna ke `/device/*` 401 · pemilik lain `GET /devices/{id}` 404 dan
  `POST /devices/{id}/control` 403.
- **Validasi payload**: `{}` → 422 · `{"ph_value":null}` → 422 · field asing
  `kelembapan` → 422 · `recorded_at` `+07:00` → 422 · bacaan sah 201 · retry
  identik 200 dengan `id` sama · timestamp sama nilai beda 409.
- **Rate limit**: 30 bacaan pertama 201, ke-31 **429** dengan
  `Retry-After: 55` detik · 12 heartbeat 200, ke-13 **429** · perangkat lain
  tetap 200 saat satu perangkat kena batas (kuota benar-benar per perangkat).
- **Perintah pompa**: `control` → **202 `pending`** dengan pesan "Relay belum
  berubah…" · perintah terlihat hanya oleh perangkat pemilik · ack perangkat
  lain **404** · ack pemilik `acknowledged`/`already_processed:false` · ack
  ulang `already_processed:true` · perintah final tidak muncul lagi di polling ·
  perintah `expires_at` lampau tidak dikirim dan ack-nya menjawab
  `expired`/`already_processed:true` (tidak dieksekusi).
- **Offline**: `last_seen` 9 menit lalu tetap `online` sebelum scheduler →
  `devices:mark-offline` menurunkan status → request tidak valid (422) **tidak**
  mengembalikan status ke `online` → heartbeat memulihkan `online` dan
  `last_seen` terisi.
- **Scheduler**: `php artisan schedule:list` → `* * * * * devices:mark-offline`
  (Next Due tiap menit).

Catatan: satu batch awal memakai token pemilik yang salah sehingga `GET /devices/{id}`
menjawab 404 dan heartbeat 429 (kuota sudah habis) — keduanya perilaku benar,
diulang dengan token & perangkat yang tepat dan lulus.

### 11.4 Perubahan dokumentasi pada sesi ini

`docs/API_CONTRACT_ESP32.md`:

- §3.2 ditambah: kiriman **tanpa** `recorded_at` tidak idempoten (server memakai
  jam kedatangan), firmware wajib mengirim `recorded_at`.
- §9 ditambah dua batasan: kedaluwarsa perintah bersifat *lazy* (baru ditulis
  saat polling/ack; perintah milik perangkat yang tidak pernah menghubungi
  server tetap `pending` dan aplikasi menampilkannya "Menunggu perangkat"), dan
  perangkat tanpa kredensial tidak akan pernah mengambil perintah.

### 11.5 Yang masih butuh ESP32 fisik

Tidak ada klaim pengujian perangkat. Belum terbukti di dunia nyata: kualitas
timestamp NTP, perilaku firmware saat 429/`Retry-After`, backoff Wi-Fi putus,
buffer lokal, cek `expires_at` sebelum eksekusi, dan tentu saja perubahan relay.
Server hanya sampai `acknowledged` = *klaim* perangkat; relay fisik di luar
kendali dan belum diaktifkan pada tahap ini.
