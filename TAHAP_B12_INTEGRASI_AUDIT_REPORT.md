# TAHAP B12 — AUDIT INTEGRASI ESP32 ↔ LARAVEL ↔ MYSQL ↔ FLUTTER

Tanggal: 14 Desember 2026 · Status: **audit selesai, 3 bug diperbaiki, belum di-commit**
Mulai dari HEAD `3c507aa` (B11 sudah di-push). Tidak ada reset/clean/force push.

## 1. Lingkup

Rantai yang diperiksa, bukan UI:

```
ESP32 --HTTP--> Laravel (routes/api.php) --> MySQL --> Flutter (services + layar)
aplikasi --HTTP--> Laravel --??--> ESP32 (kontrol pompa, jadwal, ambang sensor)
```

## 2. Peta rantai dan hasil

| Bagian | Bukti | Status |
|---|---|---|
| ESP32 → `POST /api/sensor-readings` | POST tanpa token, HTTP 201, baris masuk DB | **ADA**, tanpa autentikasi |
| Laravel → MySQL `sensor_readings` | baris id 30: `ph/temperature/humidity` tersimpan | ADA |
| MySQL → Flutter `GET /api/sensor-readings?device_id=` | Flutter menerima baris yang sama | ADA |
| Flutter → `GET /api/devices` (status, `last_seen`) | Flutter memakai field ini di Beranda/Detail | ADA (setelah fix #2) |
| Flutter → `POST /api/devices/{id}/control` | HTTP 200, baris `device_status_logs` (`command_sent`) | **ADA, tetapi tidak sampai ke ESP32** |
| ESP32 mengambil perintah/status | semua rute `device-status-logs` memakai `auth:sanctum` → 401 untuk perangkat | **TIDAK ADA** |
| ESP32 membaca jadwal (`schedules`) | hanya CRUD untuk pengguna | **TIDAK ADA** |
| ESP32 membaca ambang (`sensor-settings`) | hanya GET/PUT untuk pengguna | **TIDAK ADA** |
| Firmware ESP32 di repo | `find` 0 berkas `.ino`/sumber ESP32 | **TIDAK ADA** |
| Kontrak API perangkat | `docs/` hanya `API_CONTRACT_PLANTS.md` | **TIDAK ADA** |

## 3. Temuan yang diperbaiki (terverifikasi)

### Bug #1 — `recorded_at`/`logged_at` melenceng 8 jam

- Sebelum: `POST /sensor-readings` → `recorded_at: 2026-12-14T10:24:53Z`,
  `created_at: 2026-12-14T02:24:53Z` (selisih tepat 8 jam).
- Sebab: `config/app.php` `timezone = UTC`, tetapi sesi MySQL memakai zona sistem
  (WIB). Kolom `TIMESTAMP ... CURRENT_TIMESTAMP` ditulis jam dinding WIB lalu
  dibaca PHP sebagai UTC.
- Dampak nyata di Flutter: `dashboard_screen.dart` memanggil `.toLocal()` →
  "Diperbarui 18:24" untuk data jam 10:24; jendela grafik 7 hari dan filter
  "hari ini" bergeser; `SensorNotificationService` menilai bacaan tidak basi
  karena terlihat 8 jam ke depan.
- Perbaikan: `backend/config/database.php` → `'timezone' => '+00:00'` pada
  koneksi `mysql` (satu baris, akar masalah di sesi DB).
- Sesudah: `recorded_at: 2026-12-14T02:29:55Z` = `created_at` (respons GET).

### Bug #2 — perangkat tetap `offline` walau mengirim data

- Sebelum: setelah POST bacaan, `GET /api/devices/18` → `status: offline`,
  `last_seen: null` (kolom hanya diubah manual oleh `PUT /devices/{id}`).
- Perbaikan: `SensorReadingController@store` menandai
  `status=online, last_seen=now()` pada perangkat pemilik bacaan.
- Sesudah: respons POST dan GET menampilkan `status: online`,
  `last_seen: 2026-12-14T02:29:55Z`.

### Bug #3 — `age_days` tanaman kurang satu hari (bug lama, ditemukan suite tes)

- `PlantHarvestTest` gagal di HEAD `3c507aa` juga (dibuktikan dengan `git stash`
  atas perubahan B12): `planted_at` (tanggal, Carbon 00:00 UTC) dibandingkan
  dengan tengah malam WIB sebagai *instant* → selisih selalu N−1 hari.
  Contoh: tanam 4 Des, hari ini 14 Des → `age_days = 9`, seharusnya 10.
- Perbaikan: `PlantResource` menyamakan `planted_at` ke `Asia/Jakarta`
  `startOfDay()` sebelum `diffInDays`.

## 4. Celah yang belum diperbaiki (butuh keputusan Anda)

### P0 — semua perangkat berbagi kredensial kosong

`POST /api/sensor-readings` menerima `device_id` apa pun tanpa autentikasi.
Bukti: POST `{"device_id":9,"ph_value":1.0}` (milik user 23) dijawab **201**
dan baris tersimpan — siapa pun di jaringan bisa memalsukan data sensor atau
memicu notifikasi palsu. Tabel `devices` tidak punya kolom rahasia/token, dan
`SensorReadingAccessTest` justru mengunci perilaku ini
(`test_esp32_post_endpoint_still_accepts_data_without_authentication`).
Perbaikan = perubahan kontrak: migrasi `device_secret`/`api_key`, header
`X-Device-Key`, dan firmware wajib mengirimnya.

### P0 — perintah kontrol tidak pernah sampai ke perangkat

`POST /devices/{id}/control` hanya menulis `device_status_logs`; ESP32 tidak
punya rute untuk mengambilnya (semua butuh token pengguna). Tombol pompa di
aplikasi karenanya **belum menggerakkan relay**. Dibutuhkan (setelah firmware
ada): `GET /device/commands` (polling, auth perangkat), `POST /device/commands/{id}/ack`,
dan heartbeat `POST /device/heartbeat`.

### P1 — konfigurasi perangkat tidak bisa dibaca perangkat

Jadwal (`schedules`) dan ambang (`sensor-settings`) hanya tersedia untuk
pengguna; otomatisasi pompa berbasis ambang di sisi ESP32 belum mungkin.
Rekomendasi: `GET /device/config` yang mengembalikan ambang + jadwal aktif
untuk perangkat tersebut (satu endpoint, bukan tiga).

### P1 — belum ada firmware & kontrak tertulis

Tidak ada satu baris pun kode ESP32 di repo maupun `docs/API_CONTRACT_ESP32.md`.
23 desain berstatus "perlu ESP32" tidak bisa naik status sebelum ini ada.
Yang perlu diputuskan: format payload (sudah ada di controller), interval
kirim, sumber waktu (NTP vs `recorded_at` dari server), dan perilaku saat Wi-Fi
putus (buffer lokal).

## 5. Hasil tes

- `php artisan test`: **131 lulus / 484 asersi** (sebelumnya 130/480; +1 tes
  integrasi ingest B12, +4 asersi).
- Flutter tidak diubah pada tahap ini (250 tes lulus pada baseline B11).
- Kebersihan DB setelah audit: `users=4 devices=1 readings=0 logs=0`; perangkat
  id 9 dikembalikan ke `offline`/`last_seen=null`; akun `b12.audit@example.com`
  (user 30) dan 2 perangkat probe sudah dihapus.

## 6. Perubahan berkas (belum di-commit)

```
backend/config/database.php                            (+ 'timezone' => '+00:00')
backend/app/Http/Controllers/SensorReadingController.php (+ status/last_seen)
backend/app/Http/Resources/PlantResource.php           (perbaikan age_days)
backend/tests/Feature/SensorReadingAccessTest.php      (+1 tes ingest)
TAHAP_B12_INTEGRASI_AUDIT_REPORT.md                    (berkas ini)
SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md
SMART_HYDRO_EXECUTION_CHECKPOINT.md
```

## 7. Yang tidak dikerjakan (sengaja)

- Tidak menambah autentikasi perangkat: mengubah kontrak yang juga dipakai
  firmware yang belum ditulis; menunggu persetujuan desain di bagian P0.
- Tidak membuat `docs/API_CONTRACT_ESP32.md` final sebelum keputusan di atas.
- Tidak menyentuh layar Flutter; tidak ada perubahan UI yang diminta.
