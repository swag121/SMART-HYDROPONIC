# TAHAP B5 — DETAIL SENSOR & PENGATURAN SENSOR

Tanggal: 13 Desember 2026
Desain acuan: `D:\SMARTHYDROPONIK\hydroponik_design\iot\detail sensor.png`,
`pengaturan sensor.png` (keduanya 412x921)
Status: SELESAI untuk satu tahap, **belum di-commit** (menunggu persetujuan).

## 1. Yang dikerjakan

| Berkas | Perubahan |
|---|---|
| `backend/database/migrations/2026_12_13_160000_add_threshold_columns_to_sensor_settings_table.php` | baru — kolom `device_id`, `sensor`, `min_value`, `max_value`, unik (device, sensor) |
| `backend/app/Models/SensorSetting.php` | fillable + cast float + relasi `device()` |
| `backend/app/Http/Controllers/SensorSettingController.php` | baru — `index`, `update` |
| `backend/routes/api.php` | `GET/PUT /api/devices/{id}/sensor-settings` (auth:sanctum) |
| `backend/tests/Feature/SensorSettingTest.php` | baru — 9 tes / 29 asersi |
| `mobile_app/lib/models/sensor_threshold.dart` | baru |
| `mobile_app/lib/services/sensor_service.dart` | `getThresholds`, `saveThresholds` |
| `mobile_app/lib/screens/sensors/sensor_detail_screen.dart` | dibangun ulang dari PNG |
| `mobile_app/lib/screens/sensors/sensor_settings_screen.dart` | dibangun ulang dari PNG, simpan nyata |
| `mobile_app/lib/widgets/design_kit.dart` | `DField` dapat `fillColor`/`borderColor` (bawaan tidak berubah) |
| `mobile_app/lib/screens/dashboard/dashboard_screen.dart` | kartu "Kondisi air" membuka Detail Sensor |
| `mobile_app/lib/screens/devices/device_detail_screen.dart` | kirim `{id, name}` ke Pengaturan Sensor |
| `mobile_app/lib/dev/ui_preview_catalog.dart` | dua entri jadi `selesai` + pembuka |
| `mobile_app/test/sensor_screens_test.dart` | ditulis ulang (24 tes) |
| `mobile_app/test/ui_preview_test.dart` | 31 selesai / 7 sebagian / 17 belum, 34 pembuka |

Tabel `sensor_settings` sebelumnya hanya `id` + timestamps (stub dari pekerjaan
3.9.8, sudah termigrasi). Migrasi lama **tidak diubah**; kolom ditambahkan lewat
migrasi baru.

## 2. Kontrak API baru

```
GET  /api/devices/{id}/sensor-settings   -> [{device_id, sensor, min_value, max_value}]
PUT  /api/devices/{id}/sensor-settings   body: {"thresholds":[{"sensor":"ph","min":6,"max":7}, ...]}
```

- Hanya pemilik perangkat (sisanya 404, bukan 403 — pola `DeviceController@show`).
- `sensor` ∈ `ph|tds|temp`, `min < max` bila keduanya diisi (422 + pesan).
- `null` pada min/max = ambang dikosongkan (dipakai tombol "Reset").

## 3. Bukti visual (emulator 1080x2400 @420, skala 412)

Diukur dari `design_audit/detail_sensor_emu.png` dan
`design_audit/pengaturan_sensor_emu.png` yang diskalakan ke lebar 412:

| Elemen | PNG | Emulator | Selisih |
|---|---|---|---|
| Kartu nilai hijau | x22..385, y142..276 | x22..385, y142..276 | 0 px |
| Kartu grafik | x24..387, y293..608 | x24..387, y293..607 | 1 px |
| Kartu ringkasan | x24..387, y647..723 | x24..387, y647..723 | 0 px |
| Kartu riwayat | x24..387, y761..818 | x24..387, y761..818 | 0 px |
| Chip sensor (5 pil) | y86..120, w 67/80/93/59/38 | sama | 0 px |
| Kartu pengaturan 1 | x32..381, y160..301 | x32..381, y160..301 | 0 px |
| Kartu pengaturan 2 | y314..455 | y314..454 | 1 px |
| Kartu pengaturan 3 | y468..609 | y468..609 | 0 px |
| Baris reset | x33..380, y626..665 | x33..379, y626..663 | 1–2 px |
| Tombol simpan | x32..381, y684..731 | x32..380, y684..729 | 1–2 px |

Nilai yang tampil berasal dari server: `pH 6.6`, `Diperbarui 04:06:30`, badge
**Normal** (karena ambang pH 6..7 tersimpan), ringkasan 6.2/6.2/6.2, riwayat
6.6 dan 6.3. Pengaturan menampilkan 6/7, 800/1200, 22/28 — hasil PUT nyata.

## 4. Pengujian

- `flutter analyze lib`: 0 error, 0 warning.
- `flutter test`: 216 lulus (24 tes layar sensor baru).
- `php artisan test`: 101 lulus (9 tes baru `SensorSettingTest`).
- `flutter build apk --debug`: sukses, terpasang di emulator.
- `curl` langsung: `PUT /devices/6/sensor-settings` → 200 (3 baris),
  `GET` → 3 baris; data uji dihapus setelah tangkapan layar
  (`users 3, devices 0, readings 0, sensor_settings 0`).

## 5. Yang tidak dikerjakan (jujur)

- Bilah tab di `detail sensor.png` (y838) tidak digambar: layar ini dibuka dari
  Beranda, bukan tab; pola sama dengan Notifikasi.
- Ikon kanan-atas PNG (dua glyph kecil hasil ekspor Figma) dipakai sebagai
  tombol Pengaturan Sensor; bentuk ikonnya berbeda dari PNG.
- Chip "Kelembapan" dan "Air": belum ada kolom di `sensor_readings`, jadi selalu
  "--" (tidak ada angka karangan). Ambangnya tetap bisa diatur.
- "Reset ke Default Tanaman": mengosongkan ambang tersimpan, bukan memuat
  bawaan tanaman — tabel `plants` belum ada.
- Grafik: grid, pita batas normal, dan garis data nyata; posisi puncak/lekuk
  mengikuti pembacaan sungguhan, jadi tidak akan identik dengan garis contoh PNG.
- Sum of data uji memakai jam UTC server; label jam mengikuti waktu lokal
  perangkat (WIB).

## 6. Langkah berikutnya

Sisa 17 desain BELUM: `Analisis AI`, `detail perangkat bibit`, 3 layar
`Pengaturan awal · *`, 5 layar Wi-Fi (`ganti wifi`, 3 state, `berhasil di ganti`),
4 layar `Update Firmware · *`, `detail peringatan`, `perangkat notifikasi`,
`peringatan mati pompa iar`. Batch paling dekat secara kontrak: notifikasi
(`detail peringatan` memakai `GET /notifications/{id}` yang sudah ada).
