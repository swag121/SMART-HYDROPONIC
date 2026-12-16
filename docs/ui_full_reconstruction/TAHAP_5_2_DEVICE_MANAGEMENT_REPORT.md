# TAHAP 5.2 — DETAIL PERANGKAT & MANAJEMEN PERANGKAT

Tanggal: 16 Desember 2026 · Emulator `emulator-5554` (Android 17 / API 37, 1080×2400,
DPR 2,6214 → 411,4 dp), `font_scale` 1,0 · Desain: `D:\SMARTHYDROPONIK\hydroponik_design\iot`

Cakupan: `detail perangkat.png` (24), `menejemen perangkat.png` (27),
`menejemen perangkat-1.png` (28). Tahap 5.3 **belum** dikerjakan.

---

## 1. Commit dan push Tahap 5.1

```
HEAD sebelum pekerjaan ini : 8841d27  fix(api): arahkan baseUrl ke IP LAN agar login HP fisik berhasil
                             (commit pengguna, 16 Des 09:39 — bukan c3d38f6 seperti di dokumen lama)
commit Tahap 5.1           : 332a87d  feat(ui): complete tahap 5.1 device screen responsive reflow
push                       : 8841d27..332a87d  master -> master
HEAD == origin/master      : 332a87dcadd180f6b701ff4aca9b9c69c4b0b659
```

18 berkas di-stage satu per satu (tanpa `git add .` / `-A`): 2 layar, `device_form_scaffold.dart`,
`preview_main.dart`, 2 berkas tes, laporan 5.1, 8 bukti `evidence/tahap5_1/`, 3 dokumen status.
Pemeriksaan sebelum commit: `git diff` tanpa pola sensitif (password/token/key/IP), tidak ada berkas asing,
`build/` dan `*.apk` tidak ikut.

Dokumentasi 5.1 yang tertunda sudah diselesaikan **sebelum** commit:

- `SMART_HYDRO_55_UI_VERIFICATION_MATRIX.md` — blok "TAHAP 5.1" + baris `Diperbarui`.
- `SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md` — blok 5.1 di atas Tahap 4 + baris `Diperbarui`.
- `SMART_HYDRO_EXECUTION_CHECKPOINT.md` — kepala checkpoint, angka tes, sisa UI-SCALE-002 (34 layar).
- `TAHAP_5_1_DEVICE_REFLOW_REPORT.md` §6 — angka kotak diganti hasil pengukuran final
  (bahaya 128,2–361,3; perangkat 378,4–452,4; penjelasan 470,7–627,5; catatan 645,1–706,5;
  kartu 25 128,2–201,8; kolom isian 345,6–395,2 di x38,9–372,7; pita info 444,8–506,2), salah ketik
  nama dokumen checkpoint di §3 diperbaiki, dan footer −22 px dinyatakan sebagai pergeseran sengaja
  (keamanan navigation bar Android).

## 2. Masalah sebelum perbaikan (terukur dari `sebelum_*_412.png`)

Ketiga layar masih memakai `DesignCanvas`: kanvas absolut 412 px yang menskalakan **seluruh** isi,
termasuk huruf, sehingga di bawah 412 dp semua teks mengecil (0,777 di 320 dp) dan teks yang
membungkus menabrak kotak bertinggi tetap.

| Layar | PNG | Sebelum | Masalah |
|---|---|---|---|
| 24 judul | y64..83 h20 | y63,7..82,4 h19,7 | ukuran ok |
| 24 kartu status | 128..286, ikon 148..192 (x42), nama y194 x43 w193, seri y231 w71, status y256 h12 w224 | ikon+chip 155..179, nama y193 h17,8 w190, "ID. #7" h7,9 w28, status y253 h10,9 w240 | nama & status **di samping** ikon (x103) padahal desain **di bawah** ikon (x43); huruf 17/10/10,5 vs 20/12/13 |
| 24 baris info | 323/352/381/408 h13 | 319,3/349,1/379,2/409,3 h11,7 | huruf 11 vs 13 |
| 24 judul bagian | y462..477 h16 w159 | y461,2 h12,8 w123 | 12 vs 15 px |
| 24 baris pengaturan | 511/554/594 pitch 43 | 524,2/564,2/606,2 pitch 40 | geser +13, pitch salah |
| 24 tautan hapus | y819..835 h17 w134 (merah) | y817,9..829,3 h12,4 w94,6 | huruf 12 vs 15 |
| 27 kartu kebun | #E3EEE4 364×114 y128..242 (baris kecil y150, judul y174, statistik y209) | **tidak ada** — teks melayang di latar | satu blok desain hilang |
| 27 kartu catatan | #E3EEE4 364×57 y651..708 | teks polos y665/681 tanpa kartu | kartu hilang |
| 27 judul bagian | y264..281 h18 | y263,2 h12,8 | 12 vs 15 px |
| 27 kartu perangkat | 160 px (299 & 475), ikon 43 px x40 y315, nama y321, seri y345, status y380, kaki y426 | ikon 56 px x40 y323, status y378 x122, kaki y429 | ukuran/posisi ikon & teks tidak sama |
| 28 varian | tombol tetap y817..864 walau tinggal 1 kartu | tombol **ikut naik** ke ~637 | tombol melayang di tengah layar |

Selain itu: nama kebun pada 27/28 memakai teks "Perangkat kebunmu" tanpa blok kebun; tidak ada tombol
kembali di 27 (dibuka lewat Profil → pengguna terkurung kecuali memakai gesture sistem).

## 3. Berkas yang diubah

| Berkas | Perubahan |
|---|---|
| `mobile_app/lib/screens/devices/detail_perangkat_screen.dart` | ditulis ulang: `DesignCanvas` → `DeviceFormScaffold`, kartu status 2 baris, huruf 20/13/15, tautan merah 15 px, catatan 1 baris |
| `mobile_app/lib/screens/devices/manajemen_perangkat_screen.dart` | ditulis ulang: `DeviceFormScaffold`, kartu kebun #E3EEE4, kartu perangkat baru, kartu catatan, padding 1 kartu |
| `mobile_app/lib/widgets/device_form_scaffold.dart` | tombol & tautan jadi opsional, `linkColor`, `linkFontSize`, `footerNote` (dipakai ulang 24/27, 25/26 tetap) |
| `mobile_app/lib/dev/preview_main.dart` | `SCREEN=detail\|detailoff\|manajemen\|manajemen1` untuk tangkapan layar |
| `mobile_app/test/tahap5_2_device_detail_management_test.dart` | **baru**: 12 tes |
| `docs/ui_full_reconstruction/TAHAP_5_2_DEVICE_MANAGEMENT_REPORT.md` | laporan ini |
| `docs/ui_full_reconstruction/evidence/tahap5_2/` | 3 sebelum + 6 sesudah (412 & 320) + 3 banding |
| 3 dokumen status | blok Tahap 5.2 |

Tidak ada berkas lama dihapus, tidak ada perubahan backend/MySQL/firmware/PNG desain.

## 4. Perbaikan yang dilakukan

**24 Detail Perangkat**
1. Kepala + isi memakai `DeviceFormScaffold` (Column + scroll, maxWidth 412, SafeArea, keyboard).
2. Kartu status: `Row(ikon 44 px, 16, chip)` lalu nama 20 px / `ID. #id` 12 px / status 13 px di bawahnya,
   sesuai PNG (teks mulai x44, bukan di samping ikon).
3. Kartu info 4 baris jejak 29 px, huruf 13 px, nilai tetap "Belum dilaporkan".
4. Judul bagian 15 px; kartu pengaturan 3 baris 43 px dengan chevron; baris nonaktif abu saat offline.
5. Tautan "Hapus perangkat" merah 15 px + catatan 1 baris.

**27/28 Manajemen Perangkat**
1. Kartu kebun `#E3EEE4` 364×114: baris kecil, "Perangkat kebunmu" 20 px, statistik
   `N perangkat • X online • Y offline` 13 px.
2. "Perangkat Saya" 15 px + jumlah 11 px; kartu perangkat 160 px (ikon 43 px, nama 17 px, seri 11 px,
   chip 11 px + keterangan 12,5 px, kaki 12 px + chevron + IP bila ada).
3. Kartu catatan `#E3EEE4` 364×57 di bawah daftar.
4. Tombol `+ Tambah Perangkat` 48 px tetap di y817 juga pada varian satu perangkat (ruang kosong 180 px
   sesuai `menejemen perangkat-1.png`).
5. Tombol kembali ditambahkan. PNG 27 tidak punya chevron karena halaman itu di Figma adalah halaman
   akar; di aplikasi halaman ini dibuka dari Profil (push) sehingga tanpa tombol kembali pengguna
   terkurung. Konsekuensinya judul bergeser dari x25 → x77 (pola header 24/25/26) — **deviasi sengaja**.
6. Status jujur: chip `Online` selalu berpasangan dengan "Terhubung sekarang"/"Terhubung ke server",
   chip `Offline` dengan "Tidak terhubung"/"Belum pernah terhubung". RSSI tidak dikarang
   (desain menulis "Kuat -48 dBm" — backend belum melaporkannya).

## 5. Screenshot

| Berkas | Isi |
|---|---|
| `evidence/tahap5_2/sebelum_detail_412.png` | 24 kode lama |
| `evidence/tahap5_2/sesudah_detail_412.png` / `_320.png` | 24 kode baru |
| `evidence/tahap5_2/sebelum_manajemen_412.png` | 27 kode lama |
| `evidence/tahap5_2/sesudah_manajemen_412.png` / `_320.png` | 27 kode baru |
| `evidence/tahap5_2/sebelum_manajemen1_412.png` | 28 kode lama |
| `evidence/tahap5_2/sesudah_manajemen1_412.png` / `_320.png` | 28 kode baru |
| `evidence/tahap5_2/banding_24_detail.png` | PNG \| sebelum \| sesudah |
| `evidence/tahap5_2/banding_27_manajemen.png` | PNG \| sebelum \| sesudah |
| `evidence/tahap5_2/banding_28_manajemen_varian.png` | PNG \| sebelum \| sesudah |
| `evidence/tahap5_2/emulator_manajemen_412.png` | Manajemen Perangkat, emulator + backend nyata (empty state) |
| `evidence/tahap5_2/emulator_kembali_profil_412.png` | tombol kembali → Profil |
| `evidence/tahap5_2/emulator_tambah_perangkat_412.png` | + Tambah Perangkat → Onboarding |
| `evidence/tahap5_2/aplikasi_normal_login_412.png` | aplikasi normal (entry `lib/main.dart`) terbuka |
| `evidence/tahap5_2/emulator_beranda_setelah_dibuka_ulang_412.png` | dibuka ulang dari launcher |
| `evidence/tahap5_2/emulator_launcher_setelah_back_412.png` | (jujur) dua kali BACK sistem menutup aplikasi ke launcher |

Screenshot "sebelum" diambil dari kode yang di-`git checkout` ke `332a87d`, bukan dari ingatan.
Satuan = piksel desain (screenshot 1080 px ÷ 2,6214).

## 6. Perbandingan dengan PNG (sesudah, 412 dp)

**24 Detail Perangkat**

| Elemen | PNG | Aplikasi | Δ |
|---|---|---|---|
| judul halaman | 64..83 | 63,7..81,3 | −0,3 |
| chip Online | y148 (20 px dari atas kartu) | 153,7 (teks), kotak 148..178 | +0..+5 |
| nama perangkat | 194..216, x43, w193 | 196,1..215,9, x44,3, w172 | +2,1 (lebar −11% font) |
| baris id | 231..239 | 231,9..240,0 | +0,9 |
| status | 256..267 | 256,0..269,3 | 0 |
| kartu info | 303..440 | 303..440 | 0 |
| 4 baris info | 323 / 352 / 381 / 408 | 323,1 / 351,7 / 381,1 / 410,1 | ≤ 0,7 |
| judul bagian | 462..477 | 462,7..477,2 | +0,7 |
| kartu pengaturan | 496..639 | 495..638 | −1 |
| 3 baris pengaturan | 511 / 554 / 594 | 513,1 / 555,8 / 591,3 | +2,1 / +1,8 / −2,7 |
| tautan "Hapus perangkat" | 819..835, w134 | 823,6..838,1, w117 | +4,6 |
| catatan kaki | 857..867 (1 baris) | 862,9..874,7 (1 baris) | +5,9 |

**27 Manajemen Perangkat**

| Elemen | PNG | Aplikasi | Δ |
|---|---|---|---|
| judul | 58..77, x25 | 63,7..81,3, x37,8 | +5,7 (lihat §4.5) |
| baris kebun | 150..161 | 146,5..154,9 | −3,5 (teks berbeda) |
| "Perangkat kebunmu" | 174..197, w214 | 172,0..191,9, w182 | −2 |
| statistik | 209..223 | 202,9..216,3 | −6 |
| kartu kebun | 128..242 | 128..242 | 0 |
| "Perangkat Saya" | 264..281 | 267,4..281,9 | +3,4 |
| kartu 1 / kartu 2 | 299..458 / 475..634 | 299..459 / 476..636 | jejak 177,4 vs 176 |
| ikon kartu | 43 px, x40, y315 | 43 px, x40, y315,5 | +0,5 |
| nama kartu 1 | 321..341 | 318,5..338 | −2,5 |
| status kartu 1 | 380..391 | 377,7..390,3 | −2,3 |
| kaki kartu 1 | 426..440 | 424,6..436,4 | −1,4 |
| status kartu 2 | 557..568 | 555,1..567,6 | −1,9 |
| kartu catatan | 651..708 | 649..706 | −2 |
| tombol | 817..864 | 821,3..869,0 | +4,3 |
| catatan kaki | 885..896 | 885,0..896,9 | ≤ 0,9 |

**28 varian (1 perangkat, subjudul "Perangkat berhasil dihapus")**

| Elemen | PNG | Aplikasi | Δ |
|---|---|---|---|
| subjudul | 174..197, w292 | 172,0..191,9, w250 | −2 |
| kartu catatan | 491..519 | 492,5..521,5 | +1,5 |
| tombol | 817..864 | 824,0..871,7 | +7 |
| catatan kaki | 885..896 | 888,1..899,9 | +3 |

**Perbedaan yang tidak bisa ditutup**

1. Lebar tinta −10%…+6% (font Figma belum diketahui; Urbanist dipakai sesuai instruksi).
2. Nomor seri alat: PNG "SH-001B26", backend tidak punya kolom seri → `ID. #7`. Tidak dikarang.
3. Nama kebun: PNG "Kebun Mary" (tabel `gardens`) → "Nama kebun belum tersedia" (**BLOCKED**).
4. SSID "Rumah Mary", "Kuat -48 dBm", "Kondisi baik", versi firmware: tidak dilaporkan perangkat →
   "Belum dilaporkan".
5. Ikon 4 baris info pada PNG (x41) belum digambar; Material tidak punya padanan aset yang sama.
6. Tombol kembali di 27 menggeser judul (deviasi sengaja, lihat §4.5).

## 7. Hasil navigasi

| Alur | Bukti | Hasil |
|---|---|---|
| Manajemen → kartu → Detail (perangkat benar) | widget test | PASS (`ID. #8`, chip `Offline` untuk kartu yang ditekan) |
| Detail → tombol kembali → Manajemen | widget test | PASS |
| Detail → Ganti nama | widget test | PASS |
| Detail → Hapus perangkat | widget test | PASS |
| Detail → Ganti Wi-Fi / Update firmware (online) | `tahap4_device_test`, `perangkat_offline_test` | PASS (offline: baris nonaktif + catatan) |
| Manajemen → + Tambah Perangkat | `perangkat_offline_test` | PASS (membuka Onboarding) |
| Beranda → Profil → Manajemen Perangkat | **emulator + backend nyata** | PASS (`emulator_manajemen_412.png`) |
| Manajemen → tombol kembali → Profil | **emulator + backend nyata** | PASS (`emulator_kembali_profil_412.png`) |
| Manajemen → + Tambah Perangkat → Onboarding | **emulator + backend nyata** | PASS (`emulator_tambah_perangkat_412.png`) |
| Onboarding → "Nanti saja" → kembali | **emulator + backend nyata** | PASS (kembali tanpa menulis apa pun) |
| Aplikasi normal dibuka dari launcher | **emulator** | PASS (`emulator_beranda_setelah_dibuka_ulang_412.png`, fokus `MainActivity`) |
| Detail → Detail Sensor / Pengaturan Sensor | — | **tidak ada di desain 24**; kedua layar sensor belum punya pintu masuk di alur produksi (hanya galeri UI Preview) |

Emulator: backend Laravel (`:8000`) dan MySQL (`:3306`) **hidup**, dan emulator masih menyimpan sesi
login pengguna, sehingga alur Beranda → Profil → Manajemen Perangkat → *Tambah Perangkat* diuji dengan
**data backend nyata** (bukan fixture). Hasilnya: akun ini belum punya perangkat, jadi Manajemen
menampilkan empty state jujur ("0 perangkat • 0 online • 0 offline", "Belum ada perangkat") — tidak ada
kartu atau ID karangan. Karena daftar kosong, **Detail Perangkat dengan data nyata BLOCKED** (tidak ada
perangkat untuk dibuka); tampilan Detail diuji lewat widget test + pratinjau fixture yang ditandai jelas.

Sesi login lama sempat dipakai ulang; tidak ada login baru, token, atau data perangkat yang dibuat.
Sesi itu juga yang membuktikan aplikasi normal dapat dibuka kembali dari launcher setelah pekerjaan
pratinjau (`emulator_beranda_setelah_dibuka_ulang_412.png`).

## 8. Hasil responsivitas

`test/tahap5_2_...test.dart`: 5 lebar (320/360/393/412/600) × 3 skala (1,0/1,3/1,5) × 5 keadaan
(Detail online, Detail offline, Manajemen 2 kartu, Manajemen 1 kartu + pemberitahuan, Manajemen kosong)
= **75 kombinasi, 0 overflow, 0 exception**. Tombol Manajemen di 412 dp: `bottom` 869 ≤ 915−24 (tidak
masuk navigation bar); `top` > 700.

Emulator 320 dp (840×1490 px): judul Detail tetap 17,9 px, judul Manajemen 18,5 px — sama seperti di
412 dp (kanvas lama: 13,9 px). Halaman dapat digulir; tidak ada elemen bertabrakan.

## 9. Hasil tes

```
flutter analyze lib test  → 0 error, 0 warning, 101 info (semua deprecated_member_use
                            package:flutter/material.dart; sudah ada sebelum Tahap 5.2)
flutter test              → 440 lulus, 0 gagal (428 sebelumnya + 12 tes 5.2)
```

Tes baru: identitas & 4 baris info jujur, tombol kembali, tautan hapus → layar hapus, kartu Manajemen →
Detail yang benar, kembali, state setelah hapus, empty state, state gagal server, 75 kombinasi
lebar×skala, tombol tidak masuk nav bar, baris Ganti nama → layar ganti nama.
Tidak ada tes lama yang dilemahkan; `device_rename_delete_test`, `perangkat_offline_test`,
`tahap4_device_test`, `ui_preview_test` tetap lulus tanpa diubah pada 5.2.

## 10. Bug yang tersisa

1. **Nama kebun (BLOCKED)** — butuh tabel/endpoint `gardens`; sekarang "Nama kebun belum tersedia".
2. **Nomor seri alat** — backend tidak menyimpan serial; tampil `ID. #id`.
3. **Sensor 32/33 tanpa pintu masuk** — `SensorDetailScreen`/`SensorSettingsScreen` hanya dipakai galeri
   UI Preview; PNG 24 tidak punya baris untuk keduanya. Perlu keputusan: baris baru di Detail (deviasi
   desain) atau pintu masuk dari Beranda.
4. **Font Figma** — lebar tinta menyimpang −10%…+6%.
5. **Ikon baris info** pada 24 belum digambar.
6. **Pil header `#E3EEE4` di belakang chevron** (PNG 24/25/26/27) belum digambar — keputusan seragam
   55 layar.
7. **UI-SCALE-002** tinggal **32 layar** (sebelumnya 34).
8. Dialog kontrol pompa (42) masih berpotensi overflow 328 px di 320 dp — Tahap 5.3.

## 11. Status Git

```
HEAD        332a87d  feat(ui): complete tahap 5.1 device screen responsive reflow  (= origin/master)
perubahan Tahap 5.2: belum di-commit, belum di-push (menunggu persetujuan)
  modified : detail_perangkat_screen.dart, manajemen_perangkat_screen.dart,
             device_form_scaffold.dart, preview_main.dart,
             SMART_HYDRO_55_UI_VERIFICATION_MATRIX.md,
             SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md,
             SMART_HYDRO_EXECUTION_CHECKPOINT.md
  new      : tahap5_2_device_detail_management_test.dart,
             TAHAP_5_2_DEVICE_MANAGEMENT_REPORT.md, evidence/tahap5_2/ (12 berkas)
```

Tidak ada `git add`, `commit`, `push`, `reset --hard`, `clean`, atau `add .` untuk Tahap 5.2.

## 12. Rencana Tahap 5.3

1. Notifikasi (39/40/41): offset +34 px, status baca, navigasi ke layar terkait.
2. Dialog kontrol pompa (42): reflow agar tidak overflow di 320 dp (328 px saat ini).
3. Keputusan pintu masuk Pengaturan/Detail Sensor (32/33) — menunggu arahan pengguna.
4. Lanjut reflow layar lain yang masih `DesignCanvas` (32 layar), satu sub-tahap per kelompok.
