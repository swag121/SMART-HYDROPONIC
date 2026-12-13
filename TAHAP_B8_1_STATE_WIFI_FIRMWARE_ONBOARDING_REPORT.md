# TAHAP B8.1 — ENAM STATE WI-FI/FIRMWARE + ILUSTRASI ONBOARDING

Tanggal: 14 Des 2026 · HEAD = origin/master = `703b442` · **belum di-commit**

## 1. Kondisi awal (diperiksa, bukan diulang)

Saat sesi dibuka, B8 sebagian sudah tersimpan di working tree:
`onboarding_screen.dart` (baru), `onboarding_test.dart` (baru),
`manajemen_perangkat_screen.dart`, `app_routes.dart`, `ui_preview_catalog.dart`,
`ui_preview_test.dart`, tracker, checkpoint, laporan B8.
Pekerjaan itu **tidak diulang**; yang belum ada adalah enam state
`Ganti Wi-Fi · ×3` dan `Update Firmware · ×3`, ilustrasi onboarding, dan
pembaruan status.

## 2. Enam state layar

Berkas baru: `lib/screens/devices/device_update_state_screen.dart` — satu layar
untuk 6 desain, memakai enum `DeviceUpdateKind {wifi, firmware}` dan
`DeviceUpdatePhase {working, success, failed}`.

Isi tiap state dibaca dari PNG resmi (Windows.Media.Ocr + pengukuran piksel),
bukan dari layar lain:

| Desain | Judul | Isi nyata | Nilai tanpa data |
|---|---|---|---|
| Ganti Wi-Fi · Menghubungkan | Menghubungkan perangkat | langkah 2/3, 3 baris progres, catatan | SSID → "jaringan tujuan" |
| Ganti Wi-Fi · Berhasil | Wi-Fi berhasil diganti | kartu ringkasan 3 baris, catatan, CTA | SSID/frekuensi → `--`, status → "Belum dilaporkan" |
| Ganti Wi-Fi · Gagal | Belum bisa terhubung | 3 tip, catatan status terakhir, Coba Lagi / Pilih jaringan lain | SSID terakhir → "belum dilaporkan" |
| Update Firmware · Memperbarui | Memperbarui firmware | langkah unduh/pasang/restart, catatan 3–5 menit | versi → "baru" |
| Update Firmware · Berhasil | Firmware sudah terbaru | versi terpasang, "Berhasil", status perangkat | versi → `--` |
| Update Firmware · Gagal | Pembaruan belum selesai | 3 tip, catatan firmware lama, Coba Lagi / Kembali | versi → "Firmware lama" |

Aset badge 64x64 dipotong apa adanya dari PNG state:
`assets/images/onboarding/badge_connecting.png`, `badge_fw_progress.png`,
`badge_success.png`, `badge_failed.png` (sukses Wi-Fi/Firmware identik,
gagal Wi-Fi/Firmware identik — dihash, duplikat dihapus).

Tidak ada SSID, versi, atau keberhasilan karangan: layar hanya menampilkan
nilai yang diberikan pemanggil; tanpa nilai → `--` / teks jujur.

## 3. Ilustrasi onboarding

Ilustrasi bukan lagi kotak + ikon Material. Dipotong 1:1 dari
`Pengaturan awal · Hubungkan perangkat.png` bbox (140,143) 140x191 →
`assets/images/onboarding/onboarding_plant.png`, dipakai di langkah 1 dan 3.

Diukur di emulator (skala 1080/412):

| Elemen | PNG | Emulator | Selisih |
|---|---|---|---|
| BBox ilustrasi langkah 1 | x151..268 y153..324 | x151,1..268,6 y153,4..324,6 | ≤0,6 px |
| BBox ilustrasi langkah 3 | sama | sama | ≤0,6 px |

Tata letak langkah 1 juga dikoreksi dari OCR: judul y103, deskripsi y459,
kartu "Sebelum mulai" y520–724, tiga baris y579/627/674, dan baris ketiga
menjadi "Dekatkan ponsel — Tetap berada di dekat perangkat." (sebelumnya
"Sambungkan ke aplikasi", tidak ada di PNG).

## 4. Pengukuran state terhadap PNG (skala 412)

| Elemen | PNG | Emulator |
|---|---|---|
| Kartu perangkat | y130..199 | y133..196 (sudut membulat, x30) |
| Kartu status progres | y222..474 | y222..473,8 |
| Kartu status sukses/gagal | y222..421 | y222..421,5 |
| Badge | x174..237 y244..307 | x174..237,7 y244,1.. |
| Kartu progres | y495..609 | y495,2..608,5 |
| Kartu ringkasan | y448..568 | y447,9..567,6 |
| Kartu tip | y448..574 | y453..568 (sudut, x30) |
| Kotak catatan progres | y638..699 | y640..696,6 (sudut, x30) |
| Kotak catatan sukses | y591..652 | y593,2..649,7 |
| Kotak catatan gagal | y603..664 | y605..661,5 |
| Tombol | x24..387 y817..864 | x24..386,4 y817,1..863,7 |

Beda piksel keseluruhan (>24) setelah diskalakan ke 412 px:

| Screenshot | Beda |
|---|---|
| `b8_wifi_connecting_emu.png` | 5,6% |
| `b8_wifi_success_emu.png` | 4,8% |
| `b8_wifi_failed_emu.png` | 5,6% |
| `b8_fw_progress_emu.png` | 5,9% |
| `b8_fw_success_emu.png` | 5,2% |
| `b8_fw_failed_emu.png` | 5,9% |
| `b8_onb1_emu.png` | 7,6% |
| `b8_onb3_emu.png` | 11,6% |
| `b8_berhasil_diganti_emu.png` | 1,5% |

Selisih berasal dari jam status bar, nama/akun nyata ("Verif", "Perangkat"),
nilai `--`/“Belum dilaporkan” (bukan SSID/versi contoh), dan antialiasing.
**Tidak diklaim 1:1.**

## 5. Koreksi temuan: `berhasil di ganti.png`

OCR PNG itu berbunyi "Akun berhasil di buat / selamat datang di aplikasi kami",
bukan hasil ganti Wi-Fi. Layarnya sudah ada dan nyata:
`lib/screens/auth/register_success_screen.dart` (rute `/register-success`),
dipetakan ke PNG itu. Tracker dan UI Preview diperbaiki; statusnya **Selesai**,
bukan Wi-Fi.

## 6. Navigasi yang diuji di emulator

| Jalur | Bukti |
|---|---|
| Profil → Manajemen Perangkat → baris perangkat → Detail Perangkat | dump UI: "Detail Perangkat", "Ganti Wi-Fi", "Update firmware" |
| Detail → Ganti Wi-Fi | dump: judul "Ganti Wi-Fi", "D. SH-000010 · Offline" |
| Detail → Update firmware | dump: judul "Update Firmware", "Perangkat lebih optimal" |
| Beranda → + Tambah Perangkat → langkah 1 → tombol → langkah 2 | dump: "2 dari 3", "Daftar jaringan belum tersedia" |
| UI Preview → 9 entri baru (6 state + onboarding + berhasil diganti) | screenshot `b8_*.png` |

## 7. Batas jujur

- Enam state **belum bisa dicapai dari alur nyata** karena server belum punya
  `POST /devices/{id}/wifi` / endpoint firmware dan ESP32 belum melaporkan
  SSID/versi. Mereka dibuka dari UI Preview; di alur nyata tombol
  "Hubungkan"/"Perbarui sekarang" tetap nonaktif. Tidak ada proses palsu.
- Frekuensi "2,4 GHz" hanya tampil jika pemanggil memberikannya; default `--`.
- Langkah 3 onboarding tetap hanya tercapai lewat UI Preview sampai
  provisioning nyata selesai.
- `detail perangkat bibit.png` tetap varian duplikat (status Sebagian).

## 8. Pengujian

- `flutter analyze lib test`: 0 error, 0 warning (75 info deprecation lama).
- `flutter test`: **230 lulus** (226 sebelumnya + 4 tes state baru).
  Tes baru menjaga: 6 state render tanpa exception, tidak ada "SmartHome"/
  "Rumah Mary", sukses tanpa laporan menampilkan `--` + "Belum dilaporkan",
  gagal memakai tip jujur, progres menyebut langkah berjalan.
- `flutter build apk --debug`: sukses, dipasang di emulator 1080x2400.
- Data uji dihapus: user `verif.b8@example.com` (id 24) dan device 10
  (DELETE 200) tidak ada lagi; `sensor_readings=0`, `sensor_settings=0`,
  `notification_preferences=0`, `notifications=0`.

## 9. Status 55 desain & Git

`35 selesai / 19 sebagian / 1 belum` (dari 34/12/9). Satu yang belum:
`Analisis AI · Kebun Mary.png` (layanan AI/PID belum ada). UI Preview: 49
layar bisa dibuka (dari 42).

Belum di-commit dan belum di-push — menunggu persetujuan.
