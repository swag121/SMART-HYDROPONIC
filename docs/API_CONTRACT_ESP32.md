# KONTRAK API — PERANGKAT ESP32

Status: **berjalan 14 Desember 2026** (Tahap B12.1). Semua endpoint di bawah
sudah hidup dan diuji dengan tes otomatis (`DeviceAuthTest`, 17 tes) serta curl
ke server lokal. **Firmware belum ditulis** — dokumen ini adalah spesifikasi,
bukan bukti perangkat fisik bekerja.

Dua jenis autentikasi yang terpisah dan tidak saling menggantikan:

| Pemakai | Kredensial | Header | Middleware |
|---|---|---|---|
| Aplikasi Flutter / pengguna | token Sanctum dari `POST /api/auth/login` | `Authorization: Bearer <token>` | `auth:sanctum` |
| Perangkat ESP32 | kredensial perangkat (acak) | `X-Device-Key: dev_...` | `device.auth` |

Token pengguna **tidak** berlaku untuk endpoint perangkat dan sebaliknya.
Mengirim token Sanctum ke endpoint perangkat tetap ditolak 401.

---

## 1. Autentikasi perangkat

### 1.1 Membuat / merotasi kredensial

Kredensial **tidak pernah** dibuat lewat API. Hanya lewat CLI, supaya key tidak
masuk response HTTP, log server, atau Git:

```
cd D:/SMART-HYDROPONIC/backend
php artisan device:key 12             # terbitkan kredensial baru (rotasi)
php artisan device:key 12 --revoke    # cabut kredensial
```

Keluaran (contoh bentuk):

```
Kredensial baru perangkat #12 (SmartHydro Kebun).
dev_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
Simpan sekarang: hanya hash yang tersimpan, key tidak bisa ditampilkan ulang.
```

Aturan:

- Panjang key 52 karakter: `dev_` + 48 karakter acak.
- Database hanya menyimpan **hash SHA-256** (`devices.api_key_hash`); plaintext
  tidak disimpan di mana pun.
- Rotasi langsung membatalkan key lama (hash ditimpa).
- Pencabutan mengosongkan hash; semua request berikutnya 401.
- `api_key_hash` dan `api_key_issued_at` tidak pernah muncul di response API
  (ada di `$hidden` model `Device`).

### 1.2 Header wajib

```
X-Device-Key: dev_...
```

Key kosong, salah, atau sudah dicabut → **401** dengan pesan identik
(`Kredensial perangkat tidak valid.`) supaya tidak membocorkan apakah sebuah key
pernah ada.

### 1.3 Identitas perangkat

Identitas selalu diambil dari key, bukan dari body. Bila body menyertakan
`device_id` yang bukan milik key tersebut → **403**. Bila `device_id` dihilangkan,
server memakai perangkat dari key.

---

## 2. Endpoint

Semua di bawah prefix `/api`.

| Metode | Rute | Auth | Isi |
|---|---|---|---|
| POST | `/sensor-readings` | device | Kirim bacaan sensor |
| GET | `/device/me` | device | Identitas + status perangkat |
| POST | `/device/heartbeat` | device | Tanda hidup, perbarui `last_seen` |
| GET | `/device/config` | device | Ambang sensor milik perangkat |
| GET | `/device/schedules` | device | Jadwal pompa aktif milik perangkat |
| GET | `/device/commands` | device | Perintah pending milik perangkat |
| POST | `/device/commands/{id}/ack` | device | Acknowledgment eksekusi |

Endpoint pengguna (Sanctum) yang terkait: `POST /devices/{id}/control`
(memasukkan perintah ke antrean, **202**), `GET /devices`,
`GET /devices/{id}`, `GET /device-status-logs`.

### 2.1 Batas request (rate limit)

Dihitung **per perangkat** (bukan per IP), karena beberapa ESP32 bisa berada di
satu jaringan/NAPT. Key dibaca dari header walau middleware throttle berjalan
lebih dulu.

| Endpoint | Batas | Alasan |
|---|---|---|
| `POST /sensor-readings` | 30/menit | kirim wajar 30–60 detik = 1–2/menit; sisa kuota untuk retry |
| `POST /device/heartbeat` | 12/menit | heartbeat disarankan 60 detik = 1/menit; toleran 5x gagal-kirim |
| `GET /device/commands` | 60/menit | polling 5–10 detik = 6–12/menit; ruang polling cepat sesekali |
| `GET /device/{config,schedules,me}` | 60/menit | idem polling |
| `POST /device/commands/{id}/ack` | 30/menit | ack hanya setelah eksekusi; retry tetap di bawah batas |

Lewat batas → **429** dengan header `Retry-After` (detik). Firmware wajib
menunggu, bukan memperbesar interval polling.

Batas diterapkan lewat named limiter Laravel (`device-ingest`,
`device-heartbeat`, `device-poll`, `device-ack`) di `AppServiceProvider`.

---

## 3. Kirim bacaan sensor

```
POST /api/sensor-readings
X-Device-Key: dev_...
Content-Type: application/json

{
  "ph_value": 6.35,
  "tds_value": 800,
  "temperature": 27.5,
  "humidity": 61,
  "recorded_at": "2026-12-14T03:00:00Z"
}
```

| Field | Tipe | Wajib | Aturan |
|---|---|---|---|
| `ph_value` | number | tidak | 0 – 14 |
| `tds_value` | number | tidak | 0 – 5000 |
| `temperature` | number | tidak | −10 – 60 |
| `humidity` | number | tidak | 0 – 100 |
| `value` | number | tidak | nilai generik (dipakai bersama `sensor_type_id`) |
| `sensor_type_id` | integer | tidak | harus ada di `sensor_types` |
| `recorded_at` | ISO 8601 UTC | tidak | wajib berakhiran `Z`/`+00:00` bila dikirim; default waktu server |
| `device_id` | integer | tidak | bila diisi harus sama dengan perangkat pemilik key |

Aturan validasi (semua ditolak **422**):

- **Payload kosong**: tidak ada satu pun dari `value`, `ph_value`,
  `tds_value`, `temperature`, `humidity` → `{"errors":{"payload":["Payload kosong: kirim minimal satu nilai sensor."]}}`.
- **Field asing** (mis. `kelembapan`) ditolak, bukan diabaikan: lebih baik
  firmware tahu namanya salah daripada datanya hilang diam-diam.
- Tipe harus angka; di luar rentang ditolak. Tidak ada nilai yang dikarang:
  field yang tidak dikirim tetap `null` di database.
- `recorded_at` dengan offset bukan nol (mis. `+07:00`) ditolak.
- `recorded_at` lebih dari **5 menit ke depan** ditolak (toleransi jam).
- `recorded_at` lebih dari **7 hari ke belakang** ditolak (buffer maksimum).
- `recorded_at` tanpa zona waktu dianggap UTC (zona aplikasi).

Retry: kiriman identik dengan `recorded_at` yang sama → **200** (idempoten).
`recorded_at` sama dengan nilai berbeda → **409** dan baris lama tidak diubah —
retry tidak boleh menimpa data secara diam-diam.

Respons **201** (baru) atau **200** (retry dengan `recorded_at` sama):

```json
{
  "id": 32,
  "device_id": 20,
  "ph_value": "6.35",
  "tds_value": "800.00",
  "temperature": null,
  "humidity": null,
  "recorded_at": "2026-12-14T03:00:00.000000Z",
  "created_at": "2026-12-14T02:47:11.000000Z",
  "device": { "id": 20, "name": "B12.1 Probe", "status": "online", "last_seen": "..." }
}
```

Setiap bacaan yang diterima juga menandai perangkat `online` dan mengisi
`last_seen`.

### 3.1 Timestamp

- Semua waktu API dalam **UTC**, format ISO 8601 (`2026-12-14T03:00:00Z`).
- `recorded_at` = waktu pengukuran di perangkat. Kirim dari RTC/NTP perangkat;
  tanpa itu server memakai jam kedatangan.
- Zona tampilan (WIB) hanya urusan aplikasi; firmware tidak perlu mengirim
  offset.
- Jam server tersedia di `GET /device/me` dan respons heartbeat
  (`server_time`) untuk sinkronisasi sederhana.

### 3.2 Retry dan pencegahan duplikasi

- Kunci idempotensi ingest = (`device_id`, `recorded_at`) yang unik di database.
- Kirim ulang payload yang sama (mis. setelah timeout) → **200** dengan baris
  yang sudah ada; tidak ada baris kedua dan notifikasi tidak dikirim ulang.
- Firmware wajib memakai `recorded_at` yang sama saat retry; jangan membuat
  timestamp baru untuk pengukuran yang sama.
- Kiriman **tanpa** `recorded_at` tidak idempoten: server memakai jam
  kedatangan, jadi dua kiriman identik tanpa timestamp = dua baris (dianggap
  dua pengukuran). Firmware selalu mengirim `recorded_at`.

---

## 4. Heartbeat dan status online/offline

```
POST /api/device/heartbeat
X-Device-Key: dev_...
```

```json
{ "status": "online", "server_time": "2026-12-14T02:47:46+00:00", "next_heartbeat_seconds": 60 }
```

- Heartbeat mengisi `devices.last_seen` dan `status = online`.
- Mengirim bacaan sensor juga menandai `online` (termasuk retry yang sah).
- **Offline otomatis**: scheduler Laravel menjalankan `devices:mark-offline`
  tiap menit. Perangkat berstatus `online` yang `last_seen`-nya lebih lama dari
  **5 menit** (5 interval heartbeat) — atau `last_seen` kosong — diturunkan
  menjadi `offline`.
- Request yang ditolak (401/403/409/422/429) **tidak** mengubah `status` atau
  `last_seen`; validasi berjalan sebelum penandaan hidup.
- Perangkat kembali `online` pada heartbeat/bacaan sah berikutnya (tidak perlu
  intervensi admin).
- UI membaca `status` apa adanya dari `GET /devices`, jadi label Online/Offline
  mengikuti hasil scheduler ini.
- Firmware disarankan heartbeat tiap 60 detik.

---

## 5. Konfigurasi (ambang sensor)

```
GET /api/device/config
X-Device-Key: dev_...
```

```json
{
  "device": { "id": 20, "name": "B12.1 Probe" },
  "thresholds": [
    { "sensor": "ph", "min": 6.0, "max": 7.0 }
  ],
  "server_time": "2026-12-14T02:47:46+00:00"
}
```

- Hanya ambang milik perangkat terautentikasi; perangkat lain selalu `[]` atau
  datanya sendiri.
- `sensor` ∈ `ph`, `tds`, `temp`. `min`/`max` bisa `null` bila pemilik
  mengosongkan ambang.
- Ambang diisi pengguna lewat `PUT /api/devices/{id}/sensor-settings`.

---

## 6. Jadwal pompa

```
GET /api/device/schedules
X-Device-Key: dev_...
```

```json
[
  { "id": 3, "name": "Pagi", "cron_expression": "0 6 * * *", "duration_minutes": 10 }
]
```

- Hanya jadwal aktif (`is_active = true`) milik perangkat ini.
- `cron_expression` memakai format cron 5 kolom; evaluasi waktu dilakukan di
  perangkat (RTC/NTP) — server tidak mengirim perintah terjadwal.

---

## 7. Perintah dan acknowledgment

### 7.1 Alur

```
Flutter --POST /devices/{id}/control--> Laravel (status: pending, expires_at +5 menit)
ESP32   --GET /device/commands-------> daftar perintah pending
ESP32   --POST /device/commands/{id}/ack--> acknowledged | failed
```

Perintah **tidak** dianggap berhasil saat tersimpan; hanya acknowledgment
perangkat yang mengubah status.

### 7.2 Membuat perintah (aplikasi)

```
POST /api/devices/20/control
Authorization: Bearer <token pengguna>

{ "command": "pompa_on", "parameters": { "duration_seconds": 30 } }
```

**202 Accepted**

```json
{
  "message": "Perintah masuk antrean. Relay belum berubah sampai perangkat mengambil dan mengakui perintah.",
  "command": "pompa_on",
  "device_id": 20,
  "command_id": 7,
  "status": "pending",
  "expires_at": "2026-12-14T02:52:13+00:00"
}
```

`command` ∈ `mati`, `pompa_on`, `pompa_off`, `peringatan`, `status_refresh`.
Hanya pemilik perangkat yang boleh membuat perintah (perangkat lain → 403).

### 7.3 Status perintah

| Status | Arti |
|---|---|
| `pending` | Masuk antrean, belum diambil/dieksekusi perangkat |
| `acknowledged` | Perangkat menyatakan perintah dieksekusi |
| `failed` | Perangkat menyatakan eksekusi gagal |
| `expired` | Lewat `expires_at` (5 menit) sebelum di-ack; tidak boleh dieksekusi |

### 7.4 Mengambil perintah

```
GET /api/device/commands
X-Device-Key: dev_...
```

```json
[
  { "id": 7, "command": "pompa_on", "parameters": { "duration_seconds": 30 },
    "created_at": "2026-12-14T02:47:13.000000Z", "expires_at": "2026-12-14T02:52:13.000000Z" }
]
```

- Hanya `pending` dan belum kedaluwarsa; perintah kedaluwarsa ditandai
  `expired` saat endpoint ini dipanggil.
- Mengambil berulang **tidak** menggandakan perintah: daftar yang sama
  dikembalikan sampai di-ack.
- Perintah milik perangkat lain tidak pernah muncul.

### 7.5 Acknowledgment

```
POST /api/device/commands/7/ack
X-Device-Key: dev_...

{ "status": "acknowledged", "message": "relay on 30s" }
```

```json
{ "id": 7, "status": "acknowledged", "already_processed": false }
```

- `status` wajib `acknowledged` atau `failed` (nilai lain → 422).
- Ack ulang (retry setelah timeout) → **200** dengan `already_processed: true`
  dan status final yang sudah ada; tidak ada eksekusi/ubah status kedua.
- Perintah yang sudah `expired`/final tidak bisa diubah; ack menjawab
  `already_processed: true`.
- Perintah milik perangkat lain → **404**.
- Ack juga memperbarui `last_seen` perangkat.

---

## 8. Format error

Semua error JSON:

```json
{ "message": "Kredensial perangkat tidak valid." }
```

| HTTP | Kapan |
|---|---|
| 401 | Key tidak ada / salah / dicabut (termasuk token pengguna di endpoint perangkat) |
| 403 | Body `device_id` bukan milik perangkat pemilik key |
| 404 | Perintah bukan milik perangkat ini |
| 409 | `recorded_at` sudah dipakai dengan nilai berbeda (retry dengan data berubah) |
| 422 | Field tidak valid (payload kosong, field asing, rentang, timestamp bukan UTC) |
| 429 | Batas request terlampaui; tunggu `Retry-After` |
| 500 | Kesalahan server (jangan retry buta; cek ulang payload) |

Retry aman untuk 5xx/timeout; **jangan** retry 401/403/422 tanpa memperbaiki
penyebabnya.

---

## 9. Batasan yang perlu diketahui firmware

1. Transport masih HTTP polos (dev). Untuk produksi wajib HTTPS.
2. Relay/GPIO **belum** ditetapkan; perintah hanya sampai status
   `acknowledged` — eksekusi fisik adalah tanggung jawab firmware, bukan server.
3. Tidak ada pengiriman firmware OTA pada tahap ini.
4. Offline otomatis bergantung pada scheduler Laravel (`schedule:run` tiap
   menit); jika scheduler tidak dijalankan, status hanya berubah oleh request
   berikutnya.
5. Rate limit memakai cache aplikasi; kalau cache dibersihkan, kuota perangkat
   ikut kembali ke nol.
6. Kedaluwarsa perintah bersifat *lazy*: `expired` baru ditulis saat perangkat
   memanggil `GET /device/commands` atau `ack`. Perintah yang perangkatnya tidak
   pernah menghubungi server tetap `pending` di database; aplikasi
   menampilkannya sebagai "Menunggu perangkat", bukan sebagai berhasil.
7. Perangkat yang belum punya kredensial (`api_key_hash` kosong) tidak akan
   pernah mengambil perintah; perintah untuk perangkat itu tetap `pending`.
   Terbitkan key lewat `php artisan device:key {id}`.

## 10. Persyaratan firmware (ringkas)

- Simpan key di NVS/EEPROM, jangan cetak ke Serial atau log jaringan.
- Sinkron waktu (NTP) sebelum mengirim `recorded_at`; kirim UTC (`Z`).
- Kirim minimal satu nilai sensor; jangan pakai nama field karangan (ditolak 422).
- Gunakan ulang `recorded_at` yang sama saat retry bacaan; jangan menimpa
  dengan nilai berbeda (409).
- Heartbeat 60 detik; polling perintah 5–10 detik; backoff saat gagal.
- Hormati 429 `Retry-After`: tunggu, jangan memperbesar frekuensi.
- Cek `expires_at` sebelum eksekusi; ack `acknowledged`/`failed` setelah relay
  benar-benar diubah (atau gagal).
- Jangan mengeksekusi perintah yang tidak diambil lewat key miliknya sendiri.
