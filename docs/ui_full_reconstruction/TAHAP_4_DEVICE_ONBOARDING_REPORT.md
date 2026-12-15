# TAHAP 4 — REKONSTRUKSI PRESISI UI PERANGKAT & ONBOARDING

Tanggal: 16 Desember 2026, 08:05
Tes: `flutter test` **423 lulus** · `flutter analyze lib test` **0 error / 0 warning / 96 info**
Perubahan Tahap 4 **belum di-commit** (sesuai §J).

## 1. Hasil commit/push Tahap 3

| Langkah | Hasil |
|---|---|
| `git status` sebelum | 9 berkas `M` (3 dokumen + 3 lib auth/splash + 3 tes auth) + `docs/TAHAP_3...md` + `evidence/tahap3/` + `visual_check/tahap3_emu/` |
| Pemeriksaan keamanan | grep kunci privat/token/`sk-`/`ghp_`/`AKIA`/`password=` → kosong; tidak ada `reset --hard`/`clean`; tidak ada APK; backend/MySQL/firmware/PNG tidak disentuh |
| Uji ulang sebelum commit | `flutter analyze lib test` 95 info (0 error/0 warning) · `flutter test` **417 lulus** |
| Stage | eksplisit per berkas (tanpa `git add .`/`-A`) → 35 berkas |
| Commit | `c4a7976` `feat(ui): complete tahap 3 responsive auth and garden verification` |
| Push | `30ddcba..c4a7976 master -> master` (tanpa force) |
| Verifikasi | `git rev-parse HEAD` = `git rev-parse origin/master` = `c4a79768e075…f527c` |

## 2. Layar yang diperbaiki

| # | PNG | Berkas | Perbaikan |
|---|---|---|---|
| 24 | `detail perangkat.png` | `lib/dev/ui_preview_catalog.dart` | entri galeri dibuka dengan **layar nyata** (`DetailPerangkatScreen`), bukan dialog placeholder |
| 27, 28 | `menejemen perangkat(-1).png` | `manajemen_perangkat_screen.dart` | kartu tidak lagi menampilkan "Online" + "Belum pernah terhubung" |
| 26 | `hapus perangkat.png` | `hapus_perangkat_screen.dart` | tautan "Batal, pertahankan perangkat" −22 px dari tepi bawah |
| 25 | `ganti nama perangkat.png` | `ganti_nama_perangkat_screen.dart` | tautan "Batal" −22 px |
| 31, 48, 49 | `ganti wifi` keluarga | `ganti_wifi_screen.dart` | tautan Batal −16 px |
| 46-48 | onboarding `device_update_state` | `device_update_state_screen.dart` | tautan bawah −16 px |
| 50-53 | `update fimware` keluarga | `update_firmware_screen.dart` | "Kembali ke detail" −16 px |
| 29-31 | onboarding | `onboarding_screen.dart` | **tidak diubah** — sudah jujur (lihat §3.4) |

## 3. Penyebab setiap bug

1. **Dialog "Belum diimplementasikan" (24).** Entri katalog dibuat saat
   `DetailPerangkatScreen` belum ada, lalu `builder` dibiarkan `null`; galeri
   menampilkan dialog generik untuk setiap entri tanpa builder. Layar aslinya
   sudah ada dan lengkap (status, kartu info, pengaturan, tautan hapus).
   Perbaikan: tambah perangkat pratinjau online (`_previewDeviceOnline`) dan
   sambungkan `builder`. Dialog kini hanya untuk 2 frame kosong + 1 layar tanpa
   implementasi (Bottom navigation).
2. **"Online" + "Belum pernah terhubung" (27/28).** Kartu memilih teks status
   hanya dari `lastSeen == null`, tanpa memeriksa `isOnline`. Backend boleh
   melaporkan `status=online` dengan `last_seen` kosong (perangkat baru
   tersambung), sehingga dua teks saling bertentangan. Perbaikan: `online`
   dicabang lebih dulu → "Terhubung sekarang"; "Belum pernah terhubung" hanya
   untuk perangkat offline yang belum pernah melapor.
3. **Tautan terlalu dekat navigation bar (25/26/31/46-53).** Frame Figma 412×921
   tidak menggambar navigation bar Android, dan beberapa desain menaruh tautan
   terakhir di y884-887 (5–12 px dari tepi). Di perangkat nyata area sistem
   menutupi/menempel. Perbaikan minimal: tautan yang dapat ditekan digeser
   16–22 px ke atas (bukan seluruh tata letak). Catatan informasi tidak digeser
   agar tetap setia desain (y884 pada 27/28 dipertahankan).
4. **"Menunggu perangkat terhubung" (30).** Bukan bug: `ssid` hanya terisi bila
   perangkat benar-benar terhubung (belum ada jalur provisioning), jadi layar
   menampilkan "Menunggu perangkat terhubung", "Belum terhubung ke jaringan",
   dan CTA "Mulai berkebun" nonaktif — tidak ada klaim berhasil. Dikunci tes.
5. **Tombol yang butuh ESP32.** OTA ("Update firmware") tetap nonaktif dengan
   catatan endpoint belum ada; Wi-Fi provisioning menampilkan catatan
   "belum tersedia"; tombol kontrol perangkat mengandalkan
   `POST /devices/{id}/control` (202, hanya antrean). Tidak ada klaim berhasil.

## 4. Berkas yang diubah

```
mobile_app/lib/dev/ui_preview_catalog.dart
mobile_app/lib/screens/devices/manajemen_perangkat_screen.dart
mobile_app/lib/screens/devices/hapus_perangkat_screen.dart
mobile_app/lib/screens/devices/ganti_nama_perangkat_screen.dart
mobile_app/lib/screens/devices/ganti_wifi_screen.dart
mobile_app/lib/screens/devices/device_update_state_screen.dart
mobile_app/lib/screens/devices/update_firmware_screen.dart
mobile_app/test/ui_preview_test.dart        (hitungan galeri 51 -> 52)
mobile_app/test/tahap4_device_test.dart     (baru, 6 tes)
docs/ui_full_reconstruction/evidence/tahap4/ (33 berkas bukti)
visual_check/tahap4_before|tahap4_emu/       (11 screenshot x 2)
```

## 5. Bukti screenshot

`docs/ui_full_reconstruction/evidence/tahap4/`: `sebelum_*` (build sebelum
perbaikan), `sesudah_*` (build sekarang), `banding_*` (kiri/kanan, keduanya
dinormalkan 412×917). Contoh paling jelas: `banding_24_detail_perangkat.png`
(dialog → layar penuh), `banding_26_hapus_perangkat.png` (tautan naik),
`banding_27_menejemen_perangkat.png` (teks status kartu berubah).

## 6. Perbandingan dengan PNG (OCR, cocok teks >=0,72 / rata |dy|)

| PNG | Sebelum | Sesudah | Keterangan |
|---|---|---|---|
| 23 detail bibit | 16/23 (70%), dy 3,8 | 16/23 (70%), 3,8 | tidak diubah |
| 24 detail perangkat | **2/21 (10%), dy 488,9** (dialog) | **13/21 (62%), 3,8** | layar nyata |
| 25 ganti nama | 8/14 (57%), 1,7 | 8/14 (57%), 4,3 | "Batal" −22 px |
| 26 hapus | 11/18 (61%), 1,4 | 11/18 (61%), 3,3 | "Batal" −22 px |
| 27 manajemen | 10/19 (53%), 7,1 | 10/19 (53%), 7,1 | nama kebun belum ada |
| 28 manajemen-1 | 7/15 (47%), 9,6 | 7/15 (47%), 9,6 | idem |
| 29 hubungkan perangkat | 17/21 (81%), 2,6 | idem | — |
| 30 kebun siap | 11/19 (58%), 3,5 | idem | teks "Menunggu…" jujur ≠ desain "Berhasil" |
| 31 sambungkan Wi-Fi | 15/23 (65%), 2,8 | idem | daftar SSID nyata belum ada |
| 32 pengaturan sensor | 16/18 (89%), 1,2 | idem | — |
| 33 detail sensor | 12/27 (44%), 0,7 | idem | nilai sensor butuh data |

Baris yang tidak cocok bukan posisi salah: teks desain memuat nilai contoh
(SSID "Rumah Mary", angka OTP/sensor, "SH-001B26") yang tidak boleh dikarang,
atau kolom `gardens` yang belum ada di backend.

## 7. Hasil navigasi

Diuji dengan widget test yang memakai layar dan service nyata
(`test/tahap4_device_test.dart`), bukan hanya galeri:

| Alur | Hasil |
|---|---|
| Manajemen → tap kartu → Detail Perangkat | PASS (`DetailPerangkatScreen`) |
| Detail → "Ganti nama" | PASS (`GantiNamaPerangkatScreen`) |
| Detail → "Hapus perangkat" | PASS (`HapusPerangkatScreen`) |
| Hapus → "Batal, pertahankan perangkat" → Detail | PASS (pop kembali) |
| Onboarding langkah 3 tanpa perangkat | PASS: "Menunggu perangkat terhubung", tidak ada "Berhasil terhubung" |
| Tautan batal di atas navigation bar | PASS: dasar tautan 880,7 ≤ 891 dp |
| Alur nyata di emulator (login → Beranda → Manajemen → …) | **BLOCKED**: login butuh kredensial pengguna, data perangkat menjawab HTTP-503 |

## 8. Hasil pengujian

| Perintah | Hasil |
|---|---|
| `flutter analyze lib test` | 0 error, 0 warning, 96 info (`deprecated_member_use`) |
| `flutter test` | **423 lulus** (417 + 6 tes Tahap 4) |
| Tes perangkat baru | katalog entri 24, status kartu, navigasi Detail→GantiNama, Detail→Hapus→Batal, SafeArea, onboarding, 5 layar × 5 lebar × 3 skala |
| Emulator (galeri) | 11 layar perangkat/onboarding dibuka dua kali (sebelum & sesudah), tiap layar 1 pop |
| Aplikasi | dipasang ulang lewat `flutter run`, `MainActivity` fokus, tanpa FATAL |

Penyesuaian tes: `ui_preview_test` menghitung layar yang bisa dibuka (51 → 52)
karena 24 kini punya layar nyata. Bukan pelemahan — angka itu memang penjaga
jumlah entri.

## 9. Kendala backend/ESP32

| Fungsi | Status |
|---|---|
| Daftar/manajemen perangkat | kode jalan; data nyata HTTP-503 (backend hidup, permintaan bersanctum gagal) |
| Ganti nama / hapus perangkat | endpoint nyata (PUT/DELETE); **tidak dijalankan** agar tidak mengubah data |
| OTA firmware | endpoint belum ada → tombol nonaktif |
| Wi-Fi provisioning / SSID nyata | belum ada endpoint → catatan "belum tersedia", langkah menunggu |
| Kontrol pompa | `POST /devices/{id}/control` → 202 antrean; ESP32 belum terintegrasi |
| Sensor (SSID, RSSI, baterai, firmware) | device row hanya menyimpan name/type/status/last_seen/ip/port → "Belum dilaporkan" |

## 10. Status Git

- HEAD `c4a7976` (Tahap 3 sudah di-push, lokal = origin).
- Tahap 4: 7 berkas `lib` + 2 berkas `test` berubah, 1 tes baru, 33 bukti, 22 screenshot — **belum di-commit**.
- Tidak ada `reset --hard`, `git clean`, force push, perubahan backend/MySQL/firmware/PNG, atau penghapusan berkas lain.

## 11. Rencana Tahap 5

1. Reflow bertahap layar perangkat yang masih kanvas absolut & bermasalah di 320 dp/1,5× (mulai Hapus Perangkat, pola Registrasi).
2. Presisi sisa: nama kebun di Manajemen (butuh tabel `gardens`), daftar SSID (butuh endpoint), 33 (butuh data sensor).
3. Layar pengaturan/sensor: `detail sensor` tab + grafik, `pengaturan sensor` ambang batas.
4. Beri layar untuk entri 55 (Bottom navigation) dan selesaikan 2 frame kosong sebagai catatan desain, bukan UI.
5. Uji alur nyata login → perangkat setelah backend sehat (minta izin menyalakan Laragon/MySQL atau kredensial uji).
