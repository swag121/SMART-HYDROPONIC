# TAHAP UI — KELOMPOK 2 (PERANGKAT & ONBOARDING) — LAPORAN

Tanggal: 15 Desember 2026 · HEAD `ea9acf9` (Kelompok 1 sudah di-commit & di-push)
Perubahan Kelompok 2: **belum di-commit** (menunggu persetujuan).
Desain acuan: 10 PNG resmi di `D:\SMARTHYDROPONIK\hydroponik_design\iot` (tidak diubah).

---

## 1. Cakupan & status

| # | PNG | Status UI | Status fungsi | Uji emulator |
|---|---|---|---|---|
| 1 | detail perangkat bibit.png | **selesai** (naik) | sebagian | PASS |
| 2 | detail perangkat.png | selesai | sebagian | PASS |
| 3 | ganti nama perangkat.png | selesai | selesai | PASS |
| 4 | hapus perangkat.png | selesai | selesai | PASS |
| 5 | menejemen perangkat.png | sebagian | selesai | PASS (1 elemen kurang) |
| 6 | menejemen perangkat-1.png | **selesai** (naik) | selesai | PASS |
| 7 | Pengaturan awal · Hubungkan perangkat.png | selesai | sebagian | PASS |
| 8 | Pengaturan awal · Kebun siap.png | selesai | sebagian | PASS |
| 9 | Pengaturan awal · Sambungkan Wi-Fi.png | sebagian | sebagian | PASS (struktur) |
| 10 | pengaturan sensor.png | selesai | selesai | PASS |

Total katalog: **UI 51 selesai / 4 sebagian / 0 belum** · Fungsi **30 / 25 / 0**.

## 2. Selisih yang ditemukan dan diperbaiki

### `detail perangkat bibit.png` (varian offline — sebelumnya tanpa pratinjau)
- Chip status ada di x250 (kanan); PNG menaruhnya di x92 (samping ikon) → dipindah.
- Nama perangkat 200 → 194, ID 228 → 230, baris "terakhir online" 252 → 254.
- Baris pengaturan 508/550/592 → 515/555/598 sesuai PNG.
- PNG menampilkan dua sublabel **"Perangkat harus online"** (Ganti Wi-Fi & Update
  firmware) dan catatan 2 baris di y688. Keduanya belum ada → ditambahkan, dan
  kedua baris **benar-benar tidak bisa dibuka** saat perangkat offline (bukan
  sekadar teks): `onTap` jadi null.
- "Hapus Perangkat" → "Hapus perangkat" (huruf sesuai PNG), y812 → 806.

### `menejemen perangkat.png`
- Kartu: nama 24 → 22, ID 48 → 46 (PNG 321/345), keterangan status dipindah
  sebaris dengan chip di x211 (PNG y381), IP pindah dari kanan-atas ke kanan-bawah.
- Teks offline "Sinyal belum dilaporkan perangkat" → **"Tidak terhubung"** (sesuai PNG).
- Pratinjau galeri sebelumnya memakai layanan jaringan nyata sehingga selalu
  kosong; sekarang memakai `PreviewDevices` (2 perangkat: 1 online, 1 offline)
  sehingga tata letak kartu bisa dibandingkan seperti PNG.

### `menejemen perangkat-1.png` (state setelah hapus)
- Dulu tidak bisa dipratinjau (harus menghapus perangkat sungguhan). Sekarang
  layar menerima `initialNotice` dan galeri memakai `PreviewDevices(onlyFirst: true)`.
- PNG menaikkan catatan ke y475 saat hanya tersisa 1 kartu → catatan kini
  mengikuti jumlah kartu (483 vs 665), terukur 485-511 vs 475-532.

### `Pengaturan awal · Sambungkan Wi-Fi.png`
- Judul halaman "Sambungkan ke Wi-Fi" di y103 belum ada (hanya hero) → ditambah.
- Kartu daftar jaringan 366-549 → 354-561 (207 px, sama dengan PNG).
- Kartu tip 2,4 GHz (y691-738: "Gunakan Wi-Fi 2,4 GHz" + "Jaringan 5 GHz belum
  didukung") belum ada → ditambah (informasi perangkat keras, bukan data).
- Label "Menunggu perangkat" di kolom sandi → "Pilih jaringan dulu".
- Daftar jaringan tetap **empty state jujur**: pemindaian dilakukan perangkat dan
  endpoint provisioning belum ada, jadi tidak ada SSID yang dikarang.

### Tiga desain lain (ganti nama, hapus, hubungkan, kebun siap, sensor)
Sudah sesuai PNG pada pita yang terukur (selisih 1-7 px); tidak ada perubahan
struktural selain perbaikan bersama di layar detail.

## 3. Bukti emulator (layar Flutter asli, emulator-5554)

| Keadaan | Screenshot | Hasil banding pita |
|---|---|---|
| Detail Perangkat Bibit | `visual_check/k2_83_bibit_final.png` | kartu 128-286 & 303-440 = desain; catatan 688-714 vs 688-716; hapus 816-830 vs 819-835 |
| Detail Perangkat | `visual_check/k2_11_detail.png` | kartu & baris = desain (1-3 px) |
| Manajemen Perangkat | `visual_check/k2_31_manajemen.png` | kartu 299-458 & 476-635 vs 299-458 & 475-634; tombol 817-865 |
| Manajemen (varian) | `visual_check/k2_81_varian_final.png` | 1 kartu 299-458; catatan 485-511 vs 475-532 |
| Onboarding Hubungkan | `visual_check/k2_7_hubungkan.png` | ilustrasi 153-325 vs 153-324; teks selisih ≤7 px |
| Onboarding Kebun Siap | `visual_check/k2_7_kebunsiap.png` | ilustrasi sama; teks selisih ≤7 px |
| Onboarding Wi-Fi | `visual_check/k2_41_wifi.png` | judul 101-117, kartu 354-560 vs 354-561 |
| Pengaturan Sensor | `visual_check/k2_7_sensor.png` | tiga kartu 160-301 / 314-455 / 468-609 = desain |
| Hapus Perangkat | `visual_check/k2_7_hapus.png` | kartu 380-453 & 470-629 sesuai |

Semua dibuka lewat **Profil → UI Preview (debug) → grup Perangkat/Onboarding**.
Keterbatasan: perangkat ini bukan perangkat fisik, jadi tombol yang butuh ESP32
(provisioning Wi-Fi, laporan RSSI/baterai/firmware) hanya menampilkan status jujur.

## 4. Pengujian otomatis

- `flutter analyze lib test` → **92 info, 0 error, 0 warning**.
- `flutter test` → **282 lulus, 0 gagal** (sebelumnya 275).
- Berkas tes baru `test/perangkat_offline_test.dart` (7 tes): catatan "Perangkat
  harus online" muncul 2×, "Belum dilaporkan" 4× (tidak dikarang), tap Ganti Wi-Fi
  saat offline **tidak** membuka layar, tanpa overflow di 320 px, kartu manajemen
  menulis "Tidak terhubung", subjudul "Perangkat berhasil dihapus" sebagai state,
  judul + tip + empty state Wi-Fi, tombol Kembali kembali ke langkah 1.
- Tes lama yang disesuaikan karena label/layar memang berubah (bukan agar lulus):
  `device_rename_delete_test` memakai label "Hapus perangkat" pada layar detail,
  `ui_preview_test` menghitung ulang katalog (51/4/0, 53 builder).

## 5. Kendala yang tersisa

1. **Nama kebun** di `menejemen perangkat.png` (y150 "Kebun Mary") tidak bisa
   diisi: backend tidak punya tabel/kolom gardens, dan mengarang nama dilarang.
   Ini satu-satunya elemen yang menahan status UI manajemen di "sebagian".
2. **Daftar Wi-Fi + kata sandi** butuh pemindaian oleh ESP32 dan endpoint
   provisioning; UI-nya lengkap tapi isinya empty state.
3. RSSI ("Kuat • -48 dBm"), baterai ("24%"), firmware ("v1.20") pada PNG tidak
   tersedia di API; ditampilkan "Belum dilaporkan"/"Tidak terhubung".
4. Status bar emulator tetap digambar sistem di atas kanvas 921 px (kanvas
   aplikasi 916 px) — perbedaan 5 px ini disengaja dan tidak diubah.
5. Pratinjau memakai data contoh untuk **tata letak** (nama perangkat dari PNG);
   alur aplikasi nyata tetap memakai `GET /devices`.

## 6. Git

- Commit Kelompok 1: `ea9acf9` "feat(ui): complete dashboard visual verification
  and states", sudah di-push; `origin/master` = `ea9acf9` (terverifikasi).
- Kelompok 2: perubahan belum di-stage, belum di-commit, belum di-push.
  Berkas: `detail_perangkat_screen.dart`, `manajemen_perangkat_screen.dart`,
  `onboarding_screen.dart`, `ui_preview_catalog.dart`, `device_preview_states.dart`
  (baru), `perangkat_offline_test.dart` (baru), `ui_preview_test.dart`,
  `device_rename_delete_test.dart`, plus dokumen ini/matriks/tracker/checkpoint.

## 7. Berhenti di sini

Kelompok 2 selesai pada bagian yang tidak butuh backend/ESP32. Menunggu
persetujuan sebelum commit dan sebelum masuk Kelompok 3.
