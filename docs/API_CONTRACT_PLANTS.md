# KONTRAK API — TANAMAN (`/plants`)

Status: **dijalankan 14 Desember 2026**. Migrasi `plants` dan `harvests` sudah
ada di database; endpoint sudah hidup dan diuji (114 tes backend).

Pemakai: `mobile_app/lib/screens/garden/` (`KebunSayaScreen`,
`TambahTanamanScreen`, `DetailTanamanScreen`) lewat
`mobile_app/lib/services/plant_service.dart`.

## 1. Tabel `plants`

| Kolom | Tipe | Aturan |
|---|---|---|
| `id` | bigint unsigned, PK | |
| `user_id` | FK `users.id`, cascade | pemilik kebun; semua query difilter ini |
| `device_id` | FK `devices.id`, nullable, nullOnDelete | perangkat tempat tanaman tumbuh |
| `name` | string(80) | wajib, mis. "Selada Rak A" |
| `variety` | string(40), nullable | mis. "Keriting" |
| `stage` | enum `semai,vegetatif,panen` | default `semai` |
| `planted_at` | date | wajib, tidak boleh masa depan |
| `slot_count` | unsigned smallint | jumlah lubang/pot, 1..512 |
| `rack_position` | string(40) | mis. "Rak A - Tingkat 1" |
| `harvest_days` | unsigned smallint | estimasi total hari sampai panen |
| `harvested_at` | timestamp, nullable | diisi saat "Tandai Panen" |
| `notes` | text, nullable | catatan tanaman |
| `created_at`, `updated_at` | timestamp | |

Indeks: `(user_id, harvested_at)`, `(device_id)`.

Turunan (tidak disimpan, dihitung di resource): `age_days`,
`days_to_harvest`, `progress_percent`
(`age_days / harvest_days * 100`, dibatasi 0..100).

## 2. Tabel pendukung `harvests` (dijalankan)

`id`, `user_id` FK, `plant_id` FK cascade, `weight_kg` decimal(8,2) nullable,
`note` text nullable, `harvested_at` timestamp, `created_at`, `updated_at`.

Satu baris dibuat saat `POST /plants/{id}/harvest`. `weight_kg` null berarti
belum ditimbang dan tidak pernah diganti angka contoh.

`plant_care_logs` (riwayat perawatan) **sudah dibuat** sebagai `care_logs`:
`id`, `plant_id` FK cascade, `user_id`, `kind`
(`nutrisi,penggantian_air,pengecekan,panen`), `note`, `logged_at`, timestamps.

## 3. Endpoint

Semua di bawah `auth:sanctum`; setiap query dibatasi `user_id` pemilik token.

| Metode | Rute | Isi | Balasan |
|---|---|---|---|
| GET | `/api/plants` | filter opsional `?stage=`, `?device_id=`, `?status=aktif\|panen` | 200, array tanaman |
| POST | `/api/plants` | `name`, `variety?`, `planted_at`, `slot_count`, `rack_position`, `device_id?`, `harvest_days?` | 201, objek tanaman |
| GET | `/api/plants/{id}` | — | 200 / 404 |
| PUT | `/api/plants/{id}` | field yang boleh diubah (tanpa `id`, `user_id`) | 200 |
| DELETE | `/api/plants/{id}` | — | 204 |
| POST | `/api/plants/{id}/harvest` | `weight_kg?`, `note?`, `harvested_at?` (default sekarang) | 200, objek tanaman (stage `panen`) |
| GET | `/api/harvests` | `?from=`, `?to=` (default 30 hari) | 200, array catatan + `plant_name`, `duration_days` |
| GET | `/api/plants/{id}/care-logs` | — | 200, array catatan (terbaru dulu) |
| POST | `/api/plants/{id}/care-logs` | `kind`, `note?`, `logged_at?` | 201, catatan |

### Validasi `POST /plants`

```
name          required|string|max:80
variety       nullable|string|max:40
planted_at    required|date|before_or_equal:today
slot_count    required|integer|min:1|max:512
rack_position required|string|max:40
device_id     nullable|exists:devices,id  (harus milik user)
harvest_days  nullable|integer|min:1|max:365
```

### Contoh balasan

```json
{
  "id": 12,
  "name": "Selada Rak A",
  "variety": "Keriting",
  "stage": "vegetatif",
  "planted_at": "2026-11-30",
  "slot_count": 24,
  "rack_position": "Rak A - Tingkat 1",
  "harvest_days": 35,
  "age_days": 13,
  "days_to_harvest": 22,
  "progress_percent": 37,
  "harvested_at": null,
  "notes": null
}
```

## 4. Pemetaan ke layar

| Layar | Butuh |
|---|---|
| `kebun saya 1.png` (Kebun Saya isi) | `GET /plants` → kartu: nama, varietas, stage, umur, sisa hari |
| `kebun saya 2.png` (kosong) | `GET /plants` mengembalikan `[]` |
| `smarthydro_tambah_tanaman 1.png` | `POST /plants`; estimasi panen dihitung lokal dari `harvest_days` |
| `smarthydro_detail_tanaman 1.png` | `GET /plants/{id}` + `GET /sensor-readings?device_id=` (perangkat tanaman) + `POST /plants/{id}/harvest` + `GET/POST /plants/{id}/care-logs` |

## 5. Migrasi yang sudah dijalankan

1. `2026_12_14_000000_create_plants_table.php`
2. `2026_12_14_000100_create_harvests_table.php`
3. `app/Models/Plant.php`, `app/Models/Harvest.php`,
   `app/Http/Controllers/PlantController.php`, `HarvestController.php`,
   `app/Http/Resources/PlantResource.php`, `HarvestResource.php`
4. Rute di `routes/api.php` dalam grup `auth:sanctum`
5. `tests/Feature/PlantHarvestTest.php` (7 tes, 42 asersi)
6. `2026_12_14_000200_create_care_logs_table.php`, `CareLogController`,
   `tests/Feature/CareLogTest.php` (5 tes)

**Backup sebelum migrasi:** `mysqldump` database `smart_hydroponic` ke
`D:\SMART-HYDROPONIC\backup\` lalu hitung baris tiap tabel sesudahnya.

## 6. Yang belum diputuskan

- Apakah `rack_position` harus tabel `racks` (butuh data fisik rak) atau tetap
  string bebas.
- Apakah `harvest_days` per jenis tanaman disimpan di tabel master
  (`plant_types`) alih-alih per tanaman.
- Sumber estimasi panen: saat ini konstanta di klien (Selada 35, Kangkung 30,
  Pakcoy 30 hari) dan ditampilkan sebagai `*Estimasi`.
