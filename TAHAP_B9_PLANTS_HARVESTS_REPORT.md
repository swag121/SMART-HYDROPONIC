# TAHAP B9 — KEBUN, TANAMAN, DAN LAPORAN PANEN

Tanggal: 14 Desember 2026 · HEAD = origin/master = `8f8f978` · **B9 belum di-commit**

## 1. Prasyarat yang diperiksa

B8/B8.1 sudah di-commit dan di-push (`703b442..8f8f978`), HEAD = origin/master,
flutter 230 tes lulus, APK debug terpasang. Data uji B8 (user 24, device 10)
sudah tidak ada. Backend baseline 107 tes lulus; Flutter baseline 230 lulus.

Backup database sebelum migrasi:
`backup/smart_hydroponic_pre_b9_20261214.sql` (33 KB, mysqldump).

## 2. Backend (nyata)

### Migrasi
- `2026_12_14_000000_create_plants_table.php` — `user_id`, `device_id`
  nullable nullOnDelete, `name(80)`, `variety(40)`, `stage`
  enum(semai/vegetatif/panen), `planted_at`, `slot_count`, `rack_position(40)`,
  `harvest_days`, `harvested_at`, `notes`, indeks `(user_id, harvested_at)`.
- `2026_12_14_000100_create_harvests_table.php` — `user_id`, `plant_id`
  cascade, `weight_kg decimal(8,2)` nullable, `note`, `harvested_at`,
  indeks `(user_id, harvested_at)`.

### Model & resource
`Plant`, `Harvest`; `PlantResource` menghitung `age_days`,
`days_to_harvest`, `progress_percent`; `HarvestResource` menambah
`plant_name` dan `duration_days`.

### Endpoint (semua `auth:sanctum`)
| Metode | Rute | Catatan |
|---|---|---|
| GET | `/api/plants` | filter `stage`, `device_id`, `status=aktif\|panen` |
| POST | `/api/plants` | 201 |
| GET | `/api/plants/{id}` | 404 bila bukan milik sendiri |
| PUT | `/api/plants/{id}` | field parsial |
| DELETE | `/api/plants/{id}` | 200 `{message: Deleted}` |
| POST | `/api/plants/{id}/harvest` | buat `harvests`, set stage `panen`; ganda → 422 |
| GET | `/api/harvests` | `from`,`to` (default 30 hari), urut terbaru |

### Validasi & authorization
- `name` ≤80, `variety` ≤40, `planted_at` ≤ hari ini **Asia/Jakarta**,
  `slot_count` 1..512, `rack_position` ≤40, `harvest_days` 1..365.
- `device_id` memakai `Rule::exists(...)->where('user_id', token)`; perangkat
  orang lain → 422.
- Semua query `where('user_id', ...)`; tanaman/catatan milik orang lain → 404
  (bukan 403), sehingga keberadaannya tidak bocor.
- Berat panen opsional; `null` disimpan `null`, tidak diubah menjadi 0.

### Tes backend
`tests/Feature/PlantHarvestTest.php` — 7 tes / 42 asersi: auth, daftar hanya
milik sendiri, 404 untuk milik lain, validasi tanggal/perangkat/lubang,
panen membuat catatan + stage, panen tanpa berat, panen ganda 422, filter
rentang laporan, durasi.

`php artisan test`: **114 lulus (428 asersi)**.

## 3. Flutter

- `models/plant.dart` — tambah `deviceId`, `harvestedAt`, `isHarvested`;
  stage huruf kecil server → label berkapital.
- `models/harvest.dart` — berat null tetap null.
- `services/plant_service.dart` — `list(status/stage/deviceId)`, `get`,
  `create(deviceId?, notes?)`, `markHarvested(weightKg?, note?)`, `history(from,to)`;
  respons `{data: ...}` ditangani.
- `kebun_saya_screen.dart` — memuat `status=aktif`, daftar 3 kartu terlihat
  dan bisa digulir untuk tanaman berikutnya; loading, kosong, dan galat +
  "Coba Lagi".
- `tambah_tanaman_screen.dart` — simpan nyata; validasi nama, lubang 1..512,
  tanggal tidak masa depan; pesan validasi 422 dari server.
- `detail_tanaman_screen.dart` — data tanaman nyata, sensor nyata (atau
  "Belum dilaporkan"), tombol panen membuka dialog **berat opsional** +
  catatan; setelah sukses kembali ke Kebun dan daftar dimuat ulang; tanaman
  yang sudah panen menampilkan "Sudah Dipanen".
- `statistik_tab_screen.dart` — menjadi **Laporan Panen**: periode 7/30/90
  hari + Kustom, total kg, jumlah tanaman, rata-rata durasi, grafik harian.
  Semua dari `GET /harvests`; periode kosong dan galat punya keadaan sendiri.
- `main_screen.dart` — tab Statistik memuat ulang laporan setiap dibuka
  (sebelumnya IndexedStack menyimpan data lama).
- `profil_hub_screen.dart` — pintu masuk **Kebun Saya** ditambahkan.

`flutter analyze lib test`: 0 error, 0 warning (81 info deprecation);
`flutter test`: **236 lulus**.

## 4. Bukti emulator (1080x2400 @420)

| Langkah | Hasil |
|---|---|
| Login user uji | Beranda menampilkan perangkat uji, bukan data pengguna nyata |
| Profil → Kebun Saya | daftar kosong "Belum Ada Tanaman" |
| Kebun → Tambah Tanaman → isi nama | `POST /plants` 201, kartu "Selada · Semai · 0 hari" tampil |
| Kartu → Detail Tanaman | nama, varietas, umur 4 hari, rak, sensor "Belum dilaporkan" |
| Tandai Panen → berat 1,5 → Tandai | tanaman hilang dari daftar aktif |
| Tab Statistik | `3,25 kg`, `2 catatan panen`, `2 tanaman`, `12 hari`, grafik dari 2 catatan |

Tangkapan: `design_audit/b9_kebun_isi_emu.png`,
`design_audit/b9_detail_tanaman_emu.png`, `design_audit/b9_laporan_emu.png`,
`design_audit/b9_kebun_error.png` (sebelum login).

### Posisi elemen Laporan Panen (skala 412)
| Elemen | PNG | Emulator |
|---|---|---|
| Judul | y69 | y69 |
| Filter | y135 | y136 |
| RINGKASAN | y253 | y253 |
| Total Panen | y298 | y295 |
| Jumlah Tanaman | y394 | y391 |
| Grafik Hasil Panen | y504 | y503 |
| Catatan bawah | y754 | y753 |

Beda piksel keseluruhan (0..866, ambang >24): **12,5%**. Penyebab utama:
angka dan grafik nyata (desain memakai contoh 5,7 kg), bukan pergeseran
tata letak. Header 7,8%, ringkasan 8,0%, grafik 15,6%, footer 24,3%.

## 5. Temuan yang diperbaiki

- `planted_at` hari ini ditolak "must be a date before or equal to today"
  karena server memakai UTC sementara aplikasi mengirim tanggal lokal.
  Validasi dan `age_days` sekarang memakai `Asia/Jakarta`.
- Laporan panen tidak menyegarkan setelah panen karena tab disimpan di
  `IndexedStack`; sekarang dibuat ulang saat tab dibuka.
- Respons resource terbungkus `{data: ...}`; service dan tes disesuaikan.

## 6. Batas jujur

- **Riwayat Perawatan** belum punya tabel/endpoint; layar tetap menulis
  "Belum ada riwayat perawatan" dan "Riwayat butuh endpoint baru".
- **Ekspor PDF** belum ada; tombol menampilkan pesan bahwa berkas belum dibuat.
- Form Tambah belum memilih perangkat (kontrak `device_id` opsional);
  tanaman tersimpan tanpa `device_id`.
- Detail tanaman memakai `GET /sensor-readings` terbaru milik pengguna, bukan
  perangkat tanaman tertentu; bila pengguna punya beberapa perangkat, angka
  bisa berasal dari perangkat lain.
- Grafik laporan hanya menggambar berat yang benar-benar dicatat; catatan
  tanpa berat tidak dihitung sebagai 0 kg.
- 55 desain: **37 Selesai / 17 Sebagian / 1 Belum** (Analisis AI).
- Data uji B9 (user 25, device 11, 3 tanaman, 2 panen) dihapus; DB kembali
  users=4, devices=1 (device 9 milik user 23 dari verifikasi lama),
  plants=0, harvests=0, readings=0, schedules=0, notifications=0.

## 7. Perintah yang terbukti

```
php artisan migrate --force
php artisan test
flutter test
flutter analyze lib test
flutter build apk --debug
```

B9 **belum di-commit** dan belum di-push.
