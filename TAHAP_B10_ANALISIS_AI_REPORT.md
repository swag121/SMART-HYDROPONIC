# TAHAP B10 — ANALISIS AI

Tanggal: 14 Desember 2026 · HEAD = origin/master = `3625c1f` (B9/B9.1) · **B10 belum di-commit**

## 1. Finalisasi B9/B9.1

- Commit `3625c1f` — `feat(plants): implement plant management, care logs and harvest reports`.
- 45 berkas, 2.917 insertions, 285 deletions.
- Push `8f8f978..3625c1f` ke origin/master, tanpa force.
- HEAD = origin/master = `3625c1f` setelah push.
- Staged hanya migrasi, model, resource, controller, rute, tes plants/harvests/care,
  service/model/screen Flutter, pubspec pdf/printing, registrant plugin, tes,
  tracker/checkpoint/laporan.
- Registrant Windows/Linux/macOS hanya menambahkan `printing`; tidak dihapus.
- Tidak ada `.env`, token, APK, backup database, atau kredensial di commit.
- Sebelum commit: PHP 122 lulus (458 asersi), Flutter 239 lulus, analyze 0
  error/0 warning, APK debug sukses.

## 2. Audit desain Analisis AI

PNG `Analisis AI · Kebun Mary.png` berukuran **412x2258**, satu halaman gulir:

| Bagian | Isi desain | Data yang dibutuhkan |
|---|---|---|
| Header | "Analisis AI", subjudul, pil kebun | nama perangkat/kebun |
| RINGKASAN AI | status "Perlu perhatian", jumlah parameter | hasil model AI |
| Kondisi saat ini | pH, TDS, suhu air, kelembapan + target | pembacaan sensor terbaru |
| Tren sensor | grafik pH & TDS 7 hari | riwayat pembacaan |
| Mengapa ini terjadi? | dua dugaan AI + saran cek | hasil model AI |
| Rekomendasi AI | dua tindakan | hasil model AI |
| Prediksi panen | rentang tanggal, usia, progres | model + data tanaman |
| Tombol | "Analisis ulang" | endpoint analisis |

Sensor yang dipakai: **pH, TDS, suhu air, kelembapan** dari satu perangkat.
Desain sendiri memberi label "Data contoh", "Simulasi pengukuran bukan data
sensor aktual", dan "Simulasi AI" — angka di PNG tidak boleh dipakai.

Backend yang sudah ada: `sensor_readings` (pH, TDS, suhu, kelembapan),
`devices`, `plants`, `care_logs`, `harvests`. Tidak ada tabel/model/provider AI.

## 3. Implementasi

### Backend — kontrak jujur
`GET /api/ai-analysis?device_id=` (auth:sanctum, perangkat harus milik sendiri):

```json
{
  "available": false,
  "provider": null,
  "reason": "Layanan analisis AI belum dikonfigurasi di server.",
  "contract_version": 1,
  "required_data": ["sensor_readings: ph_value, tds_value, temperature, humidity"],
  "generated_at": null,
  "summary": null,
  "findings": [],
  "recommendations": [],
  "prediction": null
}
```

Tidak ada temuan, ringkasan, rekomendasi, atau prediksi yang dikarang. Endpoint
ini hanya menyatakan kesiapan kontrak dan validasi kepemilikan perangkat.
Tes `AiAnalysisTest`: auth wajib, `available:false` tanpa isi palsu, perangkat
orang lain 404.

### Flutter
Berkas baru:
- `lib/models/ai_analysis.dart`
- `lib/services/ai_analysis_service.dart`
- `lib/screens/ai/analisis_ai_screen.dart`
- `test/analisis_ai_test.dart`

Perubahan:
- `SensorData` menambah `humidity` (sebelumnya dibuang).
- Profil → **Analisis AI**; UI Preview membuka layar yang sama.
- Kanvas 412x2180 mengikuti PNG, dengan bagian:
  - pil perangkat + pemilih perangkat;
  - ringkasan AI dari status server;
  - 4 kartu kondisi nyata + status `Rendah/Ideal/Tinggi` (perbandingan ambang,
    bukan AI);
  - dua grafik tren dari riwayat 7 hari perangkat terpilih;
  - "Mengapa ini terjadi?", "Rekomendasi AI", "Prediksi panen" berisi status
    belum tersedia, tanpa temuan karangan;
  - "Analisis ulang" memuat ulang sensor dan status.
- Loading, empty (tanpa perangkat), error, offline, dan status AI gagal.
- Data hanya dari `device_id` perangkat terpilih.

## 4. Status integrasi AI sebenarnya

**Belum terintegrasi.** Tidak ada model, API key, provider, atau pengiriman
data ke pihak ketiga. Yang selesai adalah UI + kontrak API.

Syarat implementasi nyata berikutnya (butuh persetujuan):
1. Model/LLM **self-hosted atau on-premise**, bukan layanan berbayar baru.
2. Input terstruktur: agregat 7 hari pH/TDS/suhu/kelembapan, jenis & umur
   tanaman, target ambang, catatan perawatan.
3. Keluaran wajib memakai format kontrak di atas (`summary`, `findings`,
   `recommendations`, `prediction`) dan ditandai sebagai dugaan.
4. Evaluasi dengan data berlabel; tanpa itu, hasil tidak boleh disebut AI.
5. Persetujuan tertulis sebelum data pengguna dikirim ke luar server.

Perhitungan ambang batas di kartu kondisi **tidak** disebut AI.

## 5. Bukti emulator

Data uji: user 27, device 14 "ESP32 Kebun Mary", 6 pembacaan 8–13 Des
(pH 5,3 → 5,1; TDS 700 → 1.450; suhu 24–25; kelembapan 66–69).

| Berkas | Isi |
|---|---|
| `design_audit/b10_analisis_ai.png` | Header, ringkasan "Layanan AI belum tersedia", 4 kartu kondisi, tren |
| `design_audit/b10_analisis_ai_bawah.png` | Grafik TDS, "Mengapa ini terjadi?", rekomendasi |
| `design_audit/b10_analisis_ai_bawah2.png` | Prediksi panen, catatan, tombol Analisis ulang |

Hasil di layar:
- Perangkat: ESP32 Kebun Mary.
- pH 5,1 → `Rendah · Target 5,5–6,5`.
- TDS 1.450 → `Tinggi · Target 560–840 ppm`.
- Suhu 24,0 °C → `Ideal · 18–26 °C`.
- Kelembapan 68% → `Ideal · 60–70%`.
- Grafik pH dan TDS berisi 6 titik nyata, label tanggal 8/12 dan 13/12.
- Ringkasan/rekomendasi/prediksi hanya menyatakan belum tersedia.

Bug ditemukan saat uji pertama: 1.450 terbaca sebagai 1,45 karena parser
memakai string tampilan bertitik ribuan, sehingga status menjadi "Rendah".
Diperbaiki dengan meneruskan nilai numerik langsung; uji ulang menampilkan
"Tinggi · Target 560–840 ppm".

## 5b. Verifikasi ulang emulator — 14 Des 2026, 06:06–06:10

Emulator `Medium_Phone_API_37` 1080x2400 @420, APK debug dipasang ulang.
Harness sementara (bukan bagian commit, sudah dihapus) membuka layar yang sama
dengan service stub untuk tiap state. Bukti: `design_audit/b10_verify/`.

| State | Hasil di layar |
|---|---|
| Data perangkat (2 perangkat, 7 hari) | 4 kartu kondisi, 2 grafik tren, status AI jujur |
| Pilih perangkat | bottom sheet 2 perangkat; pilih "ESP32 Beta" → nama & data berganti |
| Memuat | spinner + "Memuat analisis…" |
| Tanpa perangkat | "Belum ada perangkat" + arahan hubungkan ESP32 |
| Offline | "Kamu sedang offline" + pesan + tombol "Coba Lagi" |
| Status AI gagal | data sensor tetap tampil, hanya kartu AI yang menyatakan gagal |
| Server nyata tanpa login | "Gagal memuat analisis / Server menolak permintaan (401)" — tanpa data palsu |
| Navigasi kembali | tombol kembali menutup layar, tanpa exception |

Tidak ada overflow/exception di semua state. Perbandingan berdampingan dengan
PNG: `design_audit/b10_verify/banding_b10.png` (metrik kasar; kesesuaian visual
tetap perlu diperiksa mata).

Catatan di luar lingkup B10 (sudah ada sebelum B10, berlaku untuk semua rute
`auth:sanctum`): request tanpa header `Accept: application/json` yang tidak
terautentikasi menghasilkan 500 `Route [login] not defined`, bukan 401
(`/api/plants`, `/api/harvests` sama). Klien Flutter selalu mengirim
`Accept: application/json` sehingga menerima 401 dengan benar.

## 6. Perbandingan posisi dengan PNG (skala 412)

| Elemen | PNG | Emulator | Beda |
|---|---|---|---|
| Judul "Analisis AI" | y57 | y56,5 | 0,5 |
| Subjudul | y87 | y86,6 | 0,4 |
| RINGKASAN AI | y175 | y174,7 | 0,3 |
| Kondisi saat ini | y300 | y299,1 | 0,9 |
| Tren sensor | y534 | y534 | 0 |
| Label pH tren | y582 | y575,7 | 6,3 |

Kartu ringkasan memakai hijau tua seperti PNG; kartu "Mengapa" kuning muda.
Bagian AI sengaja berisi empty state, bukan temuan contoh.

## 7. Pengujian

| Perintah | Hasil |
|---|---|
| `php artisan test` | **125 lulus (467 asersi)** |
| `flutter analyze lib test` | 0 error, 0 warning, 84 info deprecation |
| `flutter test` | **243 lulus** |
| `flutter build apk --debug` | sukses, terpasang di emulator |
| Emulator | Profil → Analisis AI, data perangkat nyata, semua state tampil |

Tes baru: kontrak AI (3 tes PHP), layar AI (5 tes Flutter: data nyata, empty,
offline, status AI gagal, responsif 4 ukuran).

Angka di atas adalah hasil jalankan ulang 14 Des 2026 06:0x dari kondisi kode
terbaru (bukan salinan laporan sebelumnya): PHP 125/467, Flutter 243, analyze
84 info / 0 error / 0 warning (exit code 1 karena info, bukan error), APK debug
dibangun ulang setelah layar diuji di emulator.


## 8. Database

```
users=4  devices=1  plants=0  harvests=0
care_logs=0  sensor_readings=0
```

User 27, device 14, dan 6 pembacaan uji sudah dihapus. Device 9 milik user 23
adalah data verifikasi lama dan tidak diubah.

## 9. Status 55 desain

**39 Selesai / 16 Sebagian / 0 Belum.**

Analisis AI menjadi **Sebagian**: UI dan kontrak selesai, model AI belum ada.

## 10. Git

- HEAD `3625c1f` = origin/master (B9/B9.1).
- B10 belum di-commit/di-push.
- Working tree B10: `AiAnalysisController`, `AiAnalysisTest`, rute, model,
  service, layar, tes, `SensorData.humidity`, katalog, tracker, checkpoint,
  laporan.
- Tidak ada `.env`, token, APK, backup, atau data sensitif baru.

### Berkas aman untuk di-commit (usulan, belum di-stage)

Baru:
- `backend/app/Http/Controllers/AiAnalysisController.php`
- `backend/tests/Feature/AiAnalysisTest.php`
- `mobile_app/lib/models/ai_analysis.dart`
- `mobile_app/lib/services/ai_analysis_service.dart`
- `mobile_app/lib/screens/ai/analisis_ai_screen.dart`
- `mobile_app/test/analisis_ai_test.dart`
- `TAHAP_B10_ANALISIS_AI_REPORT.md`

Diubah:
- `backend/routes/api.php`
- `mobile_app/lib/models/sensor_data.dart`
- `mobile_app/lib/screens/settings/profil_hub_screen.dart`
- `mobile_app/lib/dev/ui_preview_catalog.dart`
- `mobile_app/test/ui_preview_test.dart`
- `SMART_HYDRO_EXECUTION_CHECKPOINT.md`
- `SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md`

Jangan di-stage: `backup/`, `backup_fase1.6_20261213_132417/`, `consolidation/`,
`design_audit/` (43 MB), `visual_check/`, `mobile_app/build/`, laporan lama
`tahap3.9.8_*`/`tahap3.9.7_*`/`TAHAP_B1_*`/`TAHAP_B2_*`, `.env`, APK, dump DB.


## 11. Kendala & langkah berikutnya

1. Model AI belum ada; endpoint hanya kontrak.
2. Grafik memakai titik pembacaan mentah, belum agregat harian.
3. Prediksi panen masih kosong; tidak ada model/data pertumbuhan.
4. Perlu persetujuan untuk model self-hosted dan skema data sebelum integrasi.
5. Status "Rendah/Tinggi/Ideal" adalah perbandingan ambang, bukan AI.
