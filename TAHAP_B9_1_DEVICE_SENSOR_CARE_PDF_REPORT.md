# TAHAP B9.1 — ISOLASI PERANGKAT, RIWAYAT PERAWATAN, EKSPOR PDF

Tanggal: 14 Desember 2026 · HEAD = origin/master = `8f8f978` · **B9 + B9.1 belum di-commit**

## 1. Ringkasan

| Prioritas | Hasil |
|---|---|
| 1. Relasi tanaman–perangkat | Selesai. Form memilih perangkat; `device_id` tersimpan & divalidasi; Detail dan Dashboard membaca sensor per perangkat |
| 2. Riwayat perawatan | Selesai. Tabel `care_logs`, GET/POST endpoint, kartu + sheet + dialog tambah |
| 3. Ekspor PDF | Selesai. PDF 1 halaman dari data nyata, dibagikan lewat Android |
| 4. Verifikasi UI | Selesai. Geometri laporan tetap; Tambah hanya menambah field perangkat sebaris |

## 2. Berkas dibuat/diubah

### Backend — baru
- `database/migrations/2026_12_14_000200_create_care_logs_table.php`
- `app/Models/CareLog.php`
- `app/Http/Controllers/CareLogController.php`
- `tests/Feature/CareLogTest.php` (5 tes)
- `tests/Feature/DeviceIsolationTest.php` (3 tes)

### Backend — diubah
- `app/Models/Plant.php` — relasi `careLogs()`
- `routes/api.php` — dua rute care-logs
- `PlantController.php`, `HarvestController.php`, resource, migrasi plants/harvests dari B9 (tetap)

### Flutter — baru
- `lib/models/care_log.dart`
- `lib/services/harvest_pdf.dart`
- `test/plant_harvest_test.dart` (tes PDF + laporan, dari B9)

### Flutter — diubah
- `lib/screens/garden/tambah_tanaman_screen.dart` — pilih perangkat
- `lib/screens/garden/detail_tanaman_screen.dart` — sensor per `device_id`, riwayat perawatan
- `lib/screens/dashboard/dashboard_screen.dart` — sensor perangkat yang ditampilkan
- `lib/services/plant_service.dart` — `careLogs`, `addCareLog`
- `lib/screens/tabs/statistik_tab_screen.dart` — tombol Ekspor PDF nyata
- `lib/dev/ui_preview_catalog.dart` — status 39/15/1
- `pubspec.yaml` + `pubspec.lock` — `pdf ^3.13.1`, `printing ^5.15.1`
- Registrant plugin generated (windows/linux/macos) ikut berubah karena plugin baru

### Dokumentasi
- `SMART_HYDRO_EXECUTION_CHECKPOINT.md`
- `SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md`
- `docs/API_CONTRACT_PLANTS.md`
- laporan ini

## 3. Migration & endpoint baru

### `care_logs`
`id`, `plant_id` FK cascade, `user_id` FK cascade, `kind`
(`nutrisi`, `penggantian_air`, `pengecekan`, `panen`), `note` nullable,
`logged_at` timestamp, timestamps, indeks `(plant_id, logged_at)`.

### Endpoint
| Metode | Rute | Aturan |
|---|---|---|
| GET | `/api/plants/{id}/care-logs` | hanya tanaman milik token; terbaru dulu |
| POST | `/api/plants/{id}/care-logs` | `kind` wajib enum, `note` ≤1000, `logged_at` ≤ sekarang |

Tanaman milik pengguna lain → **404**. Tidak ada catatan contoh: daftar kosong
dikembalikan sebagai `[]`.

### Validasi `device_id`
Sudah ada sejak B9 dan dipakai form baru:
`Rule::exists('devices','id')->where('user_id', token)`; perangkat orang lain
→ 422, bukan tersimpan.

## 4. Perilaku Flutter

### Tambah Tanaman
- Memuat `GET /devices` milik pengguna.
- Satu perangkat → otomatis terpilih; lebih dari satu → pengguna memilih;
  tidak ada perangkat → "Tanpa perangkat" (boleh simpan, sensor nanti `--`).
- Field "Perangkat" sebaris dengan "Posisi rak" di y508/y524; panel estimasi
  (y590) dan tombol simpan (y699) tidak bergeser.
- Pilihan dikirim sebagai `device_id`; server memvalidasi kepemilikan.

### Detail Tanaman
- `GET /sensor-readings?device_id=<plant.device_id>`; bukan pembacaan global.
- Tanpa perangkat atau belum ada data → nilai `--` dan label
  "Belum ada data sensor"; tidak ada angka perangkat lain.
- Riwayat perawatan dimuat dari server; kartu menampilkan catatan terbaru.
- Ketuk kartu → bottom sheet daftar lengkap + tombol "Tambah catatan";
  dialog memilih jenis dan catatan, menyimpan ke endpoint nyata.
- Empty state: "Belum ada riwayat perawatan" / "Belum ada catatan perawatan
  untuk tanaman ini."

### Dashboard
Bug ditemukan saat uji: beranda menampilkan pH/TDS perangkat Beta padahal
kartu perangkat Alpha. Penyebab: `getLatestReading()` tanpa `device_id`.
Diperbaiki memakai `devices.first.id`; bukti Alpha kembali 6,4 / 800 / 26,5.

### Laporan Panen + PDF
- Angka dan filter tetap dari `GET /harvests`.
- "Ekspor PDF" membuat PDF dari `_rows` yang sedang tampil (rentang sama),
  lalu `Printing.sharePdf`.
- Jika tidak ada catatan: tidak membuat PDF, muncul pesan.
- PDF: total kg, jumlah tanaman, rata-rata durasi, tabel tanggal/tanaman/
  berat/durasi/catatan; berat kosong ditulis `--`.
- Berkas uji: `design_audit/b91_laporan_panen.pdf` — 4.351 byte, 1 halaman,
  teks terverifikasi berisi `1,20 kg` dan `PakcoyBeta`.
- Lembar Android: `design_audit/b91_pdf_share.png`, nama
  `laporan-panen-20261214.pdf`.

## 5. Bukti isolasi dua perangkat

Dua perangkat milik user yang sama (user 26):

| Perangkat | pH | TDS | Suhu | Layar |
|---|---|---|---|---|
| ESP32 Alpha (id 12) | 6,4 | 800 ppm | 26,5 °C | `b91_detail_alpha.png` |
| ESP32 Beta (id 13) | 5,6 | 600 ppm | 29,0 °C | `b91_detail_beta.png` |

Tanaman `Selada` memakai device 12 dan `PakcoyBeta` memakai device 13
(diverifikasi di database). Detail masing-masing menampilkan angka
perangkatnya; Beta tidak pernah menampilkan 6,4/800, dan sebaliknya.
Dashboard juga menampilkan 6,4/800 untuk Alpha setelah perbaikan.

Pengguna lain: tes `DeviceIsolationTest` membuktikan
`?device_id=<perangkat orang lain>` mengembalikan `[]`, dan tes
`PlantHarvestTest` membuktikan `device_id` perangkat orang lain ditolak 422.

## 6. Screenshot emulator

| Berkas | Isi |
|---|---|
| `design_audit/b91_beranda.png` | Beranda Alpha: pH 6,4 / TDS 800 / 26,5 °C |
| `design_audit/b91_kebun_dua.png` | Kebun 2 tanaman (Alpha & Beta) |
| `design_audit/b91_tambah_perangkat.png` | Form dengan field Perangkat |
| `design_audit/b91_detail_alpha.png` | Detail Selada (Alpha) |
| `design_audit/b91_detail_beta.png` | Detail PakcoyBeta (Beta) |
| `design_audit/b91_detail_care.png` | Riwayat perawatan + snackbar tersimpan |
| `design_audit/b91_laporan.png` | Laporan 1,20 kg / 1 catatan |
| `design_audit/b91_pdf_share.png` | Lembar bagikan Android + nama PDF |
| `design_audit/b91_laporan_panen.pdf` | PDF hasil ekspor |

## 7. Verifikasi UI terhadap PNG

- **Laporan Panen**: tidak diubah tata letaknya; judul y69, ringkasan y253,
  grafik y503–504, footer y753–754. Beda piksel tetap 12,5% karena angka dan
  grafik nyata (desain memakai contoh).
- **Detail Tanaman**: kerangka tidak berubah; hanya isi kartu riwayat yang
  kini data nyata. Kartu tetap 350x72 di y686.
- **Tambah Tanaman**: satu-satunya perubahan sengaja — field rak (164 px) dan
  perangkat (166 px) sebaris di y524 untuk memuat pilihan perangkat tanpa
  menggeser panel estimasi dan tombol. Label perangkat terukur y506 vs 508.

## 8. Pengujian

| Perintah | Hasil |
|---|---|
| `php artisan migrate --force` | `care_logs` dibuat |
| `php artisan test` | **122 lulus (458 asersi)** |
| `flutter analyze lib test` | 0 error, 0 warning, 82 info deprecation |
| `flutter test` | **239 lulus** |
| `flutter build apk --debug` | sukses (plugin `printing` ikut terdaftar) |
| Emulator | login, pilih 2 perangkat, 2 tanaman, 2 sensor berbeda, panen 1,2 kg, PDF dibagikan |

Tes baru Flutter: sensor memakai `device_id` tanaman (dan tidak memakai angka
perangkat lain), perangkat tunggal terpilih otomatis, riwayat perawatan nyata,
PDF berawalan `%PDF-`.

## 9. Status database

Setelah data uji dihapus:

```
users=4  devices=1  plants=0  harvests=0
care_logs=0  sensor_readings=0  schedules=0  notifications=0
```

User 26, device 12–13, 2 tanaman, 1 panen, 2 catatan perawatan sudah tidak
ada. Device 9 milik user 23 adalah data verifikasi lama, bukan milik pengguna
nyata; tidak diubah.

## 10. Status Git

- HEAD `8f8f978` = `origin/master`; belum ada commit/push untuk B9/B9.1.
- Working tree: 25 berkas tracked berubah + berkas baru (migrasi, model,
  controller, resource, tes, model/service Flutter, laporan).
- Tidak ada `.env`, token, APK, atau keystore di working tree.
- Tidak memakai `git reset --hard`, `git clean`, `git add .`, atau force push.

## 11. Kendala yang belum selesai

- Tanaman "Tanpa perangkat" belum bisa diberi perangkat belakangan karena
  belum ada layar edit tanaman.
- Sensor adalah pembacaan terbaru perangkat, bukan pembacaan pada tanggal
  tanam.
- Catatan perawatan tidak otomatis dibuat saat panen (jenis `panen` tersedia
  tetapi belum dipakai otomatis).
- PDF memakai font bawaan Helvetica; belum ada nomor halaman/logo.
- B9.1 belum di-commit dan belum di-push.
