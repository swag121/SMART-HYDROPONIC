# TAHAP 5.1 — REFLOW HAPUS PERANGKAT & GANTI NAMA PERANGKAT

Tanggal: 16 Desember 2026 · HEAD `c3d38f6` (= origin/master) · Emulator `emulator-5554`
(Android 17 / API 37, 1080×2400, DPR 2,6214 → 411,4 dp) · `font_scale` 1,0

Desain acuan: `hapus perangkat.png` (26), `ganti nama perangkat.png` (25) — 412×921.
Laporan ini hanya meliputi Sub-Tahap 5.1. Tahap 5.2–5.6 **belum** dikerjakan.

---

## 1. Perbedaan sebelum (terukur dari screenshot `sebelum_*_412.png`)

Angka = piksel desain (screenshot 1080 px dibagi 2,6214).

| Elemen | PNG | Sebelum (kode kanvas) | Selisih |
|---|---|---|---|
| **26 Hapus** — judul pertanyaan | 25 px, 2 baris tinta y217/y254 | 18 px, 1 baris tinta y220..237 | font −28%, baris 2 hilang |
| keterangan bahaya | 15 px, 2 baris y302/y323 | 10,5 px, 1 baris y305..315 | font −30%, lebar 300 vs 310 |
| ikon peringatan | tinta x54..81 (kiri) | di tengah layar x187..223 | posisi salah |
| kartu bahaya 364×236 #F9EAE5 | ada (y128..363) | **tidak ada** | elemen hilang |
| judul bagian | 16 px (tinta h17) | 12 px (h12,2) | −25% |
| butir penjelasan | 14–15 px, 4 baris y531/552/573/594 | 10,5 px, 3 baris, butir-3 tidak membungkus | −28% |
| catatan #F8EED8 + ikon | ikon x37, teks x67, 13 px | teks x44,6, 10 px, tanpa ikon, #FFF7E6 | warna & tata letak |
| nama/ID perangkat | 15 px / 13–14 px | 13,5 px / 10 px | −10% / −25% |
| tautan batal | 13 px, tinta x112..299 | 11 px, x131..281 | −15% |
| **25 Ganti Nama** — judul bagian | 24 px (tinta w341) | 12 px (w175,5) | −50% |
| keterangan | 15 px, 2 baris | 10,5 px, 2 baris | −30% |
| label & nilai field | 16 px, x58 | 9,5 px x25 / 12,5 px x37,8 | posisi & ukuran |
| kotak isian | 334×50 di x39 | 364×52 di x24 | +15 px lebar |
| petunjuk | 12 px (w288) | 9,5 px (w240) | −21% |
| pita info #E3EEE4 + ikon | 364×62 y444, ikon x37, teks x67 | 364×60 y444, teks x44,6, tanpa ikon, #E7F3EA | warna & tata letak |
| tombol | 364×48 x24 | 362×48 x25 | 2 px |

Keduanya juga memakai `DesignCanvas` (kanvas absolut 412 px + `Transform.scale`), sehingga di
320 dp **seluruh** isi — termasuk huruf — mengecil 0,777 (judul 18 px → efektif 14 px).

## 2. Penyebab

1. `DesignCanvas` menempatkan setiap elemen pada koordinat absolut dan menskalakan seluruh
   kanvas ke lebar perangkat. Tinggi kotak tetap → teks yang membungkus (skala 1,3×/1,5×)
   menabrak, dan di bawah 412 dp semua huruf ikut mengecil.
2. Ukuran huruf pada kedua layar diwarisi dari audit lama yang **belum mengukur tinta PNG**:
   judul bagian 12 px padahal tinta PNG 24 px, keterangan 10,5 vs 15, dan seterusnya.
3. Dua elemen desain belum pernah digambar: kartu bahaya merah muda (26) dan ikon pada
   catatan/pita info. Ikon peringatan juga diletakkan di tengah, padahal PNG di kiri (x54).
4. Warna catatan (26) `#FFF7E6` dan pita info (25) `#E7F3EA` tidak sama dengan piksel PNG
   (`#F8EED8`, `#E3EEE4`).

## 3. Berkas yang diubah

| Berkas | Perubahan |
|---|---|
| `mobile_app/lib/widgets/device_form_scaffold.dart` | **baru** (172 baris): kerangka Column + scroll, header, kartu `DFormCard`, tombol, tautan batal |
| `mobile_app/lib/screens/devices/hapus_perangkat_screen.dart` | ditulis ulang: kanvas absolut → `DeviceFormScaffold`; +kartu bahaya, ikon kiri, warna catatan, ukuran huruf terukur |
| `mobile_app/lib/screens/devices/ganti_nama_perangkat_screen.dart` | ditulis ulang: kanvas absolut → `DeviceFormScaffold`; kotak isian x39/334, label/nilai 16 px, pita info + ikon |
| `mobile_app/lib/dev/preview_main.dart` | **baru**: entry tangkapan layar (`--dart-define=SCREEN=hapus\|ganti`), tanpa login/backend |
| `mobile_app/test/tahap5_1_device_reflow_test.dart` | **baru**: 5 tes reflow/responsif/keyboard/nav bar |
| `mobile_app/test/device_rename_delete_test.dart` | `theme: AppTheme.data` + `ensureVisible` sebelum menekan tombol footer (layar kini digulir) |
| `docs/ui_full_reconstruction/TAHAP_5_1_DEVICE_REFLOW_REPORT.md` | laporan ini |
| `docs/ui_full_reconstruction/evidence/tahap5_1/` | 6 screenshot + 2 gambar banding |
| `SMART_HYDRO_55_UI_VERIFICATION_MATRIX.md`, `SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md`, `SMART_HYDRO_EXECUTION_CHECKPOINT.md` | status Tahap 5.1 |

Tidak ada berkas lama yang dihapus. 36 layar `DesignCanvas` lain **tidak** disentuh.

## 4. Perubahan reflow

```
DeviceFormScaffold
 ├─ Scaffold(backgroundColor: #F1EFE8)
 ├─ SingleChildScrollView(padding.bottom = viewInsets + max(24, viewPadding.bottom + 8))
 │   └─ Center → ConstrainedBox(maxWidth: 412) → Padding(horizontal: 24)
 │       └─ Column
 │           ├─ SizedBox(top = max(57, viewPadding.top + 33))
 │           ├─ header: chevron 28 px (x28) + judul 18 px (tinta x77 / y64)
 │           ├─ ...isi layar (kartu minHeight dari PNG, tinggi ikut teks)...
 │           ├─ SizedBox(footerGap)                  // 26: 88, 25: 288
 │           ├─ tombol pil 48 px, radius 25, label 15 px
 │           ├─ SizedBox(18)
 │           └─ tautan batal (kotak 36 px, teks 13 px)
```

- Huruf memakai ukuran desain apa adanya (25/24/16/15/13/12) — tidak ada `Transform.scale`.
- Kartu memakai `minHeight` (74 / 62 / 160) sehingga tetap setinggi desain pada 412 dp, tetapi
  **tumbuh** bila teks membungkus (320 dp atau skala 1,5×) — tidak ada overflow.
- `top = max(57, viewPadding.top + 33)`: PNG memuat status bar 24 px; pada perangkat status bar
  lebih tinggi, kepala digeser agar judul tidak tertimpa jam.
- `bottom = max(24, viewPadding.bottom + 8)`: 24 px cadangan navigation bar (frame Figma 921 px
  tidak menyisakannya).

## 5. Screenshot

| Berkas | Isi |
|---|---|
| `evidence/tahap5_1/sebelum_26_hapus_412.png` | kode lama, 412 dp (sebelum) |
| `evidence/tahap5_1/sesudah_26_hapus_412.png` | kode baru, 412 dp |
| `evidence/tahap5_1/sesudah_26_hapus_320.png` | kode baru, 320 dp (840×1490 px) |
| `evidence/tahap5_1/sebelum_25_ganti_nama_412.png` | kode lama, 412 dp |
| `evidence/tahap5_1/sesudah_25_ganti_nama_412.png` | kode baru, 412 dp |
| `evidence/tahap5_1/sesudah_25_ganti_nama_320.png` | kode baru, 320 dp |
| `evidence/tahap5_1/banding_26_hapus.png` | PNG desain \| sebelum \| sesudah |
| `evidence/tahap5_1/banding_25_ganti_nama.png` | PNG desain \| sebelum \| sesudah |

Screenshot diambil dari emulator dengan `lib/dev/preview_main.dart` (tanpa backend/login) lalu
diukur ulang dengan piksel (bukan hanya OCR). OCR dipakai hanya untuk memastikan isi teks.

## 6. Hasil banding PNG (sesudah, 412 dp)

**26 Hapus Perangkat** — tinta & kotak, satuan px desain:

| Elemen | PNG | Aplikasi | Δ y |
|---|---|---|---|
| judul halaman | 64..83 | 63,7..81,3 | −0,3 |
| judul pertanyaan baris 1/2 | 216..242 / 253..273 | 216,3..241,5 / 252,2..271,2 | +0,3 / −0,8 |
| keterangan baris 1/2 | 302..317 / 323..338 | 301,4..315,9 / 324,3..335,3 | −0,6 / +1,3 |
| kartu bahaya #F9EAE5 | 128..363, x24..387 | 128,2..361,3, x24..387,6 | +0,2 / −1,7 |
| kartu perangkat | 380..453 | 378,4..452,4 | −1,6 / −0,6 |
| kartu penjelasan | 470..629 | 470,7..627,5 | +0,7 / −1,5 |
| judul bagian | 495..511 | 493,6..509,7 | −1,4 |
| butir 1–4 | 531 / 552 / 573 / 594 | 531,0 / 552,0 / 573,0 / 594,3 | ≤ +0,3 |
| kartu catatan #F8EED8 | 646..707 | 645,1..706,5 | −0,9 / −0,5 |
| tombol | 817..864 | 795,0..842,7 | **−22,0** |
| tautan batal | 895..909 | 873,6..886,9 | **−22,0** |

**25 Ganti Nama Perangkat**:

| Elemen | PNG | Aplikasi | Δ y |
|---|---|---|---|
| judul halaman | 64..83 | 63,7..81,3 | −0,3 |
| kartu perangkat | 128..201 | 128,2..201,8 | +0,2 / +0,8 |
| judul bagian (24 px) | 225..248, w341 | 226,2..250,3, w343,7 | +1,2 |
| keterangan baris 1/2 | 268..283 / 290..300 | 267,8..282,7 / 291,5..302,5 | −0,2 / +1,5 |
| label | 328..342, x58 | 328,5..344,5, x59,1 | +0,5 |
| nilai dalam kotak | 364..378, x58 | 363,9..380,0, x59,1 | −0,1 |
| kotak isian (kartu putih) | 345..394, x39..372 | 345,6..395,2, x38,9..372,7 | +0,6 |
| petunjuk | 415..426 | 415,4..427,3 | +0,4 |
| pita info #E3EEE4 | 444..505 | 444,8..506,2 | +0,8 / +1,2 |
| teks pita baris 1/2 | 460..491 | 460,4..473,8 / 477,2..490,6 | +0,4 |
| tombol | 817..864 | 795,0..842,7 | **−22,0** |
| tautan "Batal" | 895..905 | 873,6..883,5 | **−22,0** |

**Pergeseran yang disengaja**

- Footer (tombol + tautan) **−22 px**. Frame Figma 921 px tidak menyisakan navigation bar
  Android; tanpa pergeseran ini tautan batal berada di y895..909, yaitu di dalam area sistem
  (24 dp terakhir). Aturan ini sudah dipakai Tahap 4 untuk 8 layar lain dan dikunci tes.
- Ikon peringatan: Material `warning_amber_rounded` 34 px menghasilkan tinta 27×24 px di
  y161,7..185,9; PNG 28×32 px di y156..187 (bentuk ikon Figma lebih tinggi daripada lebar).
  Rasio glyph Material tidak bisa dipaksa tanpa distorsi, jadi selisih ini diterima dan dicatat.
- Lebar tinta berbeda −10%…+6% tergantung ukuran (lihat §11) karena keluarga font Figma belum
  diketahui; jumlah baris dan titik patah baris mengikuti desain.

## 7. Hasil uji 5 viewport × 3 skala teks

`flutter test test/tahap5_1_device_reflow_test.dart` — 5 lebar (320×568, 360×800, 393×851,
412×915, 600×960) × 3 skala (1,0 / 1,3 / 1,5) untuk kedua layar: **30 kombinasi, 0 overflow,
0 exception**. Tidak ada `RenderFlex overflowed`, teks tidak terpotong, tombol dapat digulir
dan tetap bisa ditekan (`ensureVisible` di uji navigasi).

Pada 320 dp tinggi tinta judul tetap 17,9 px dan judul bagian 24,4 px — sama dengan di 412 dp
(sebelumnya 13,9 / 9,5 px). Uji khusus mengunci hal ini
(`320 dp: huruf tidak mengecil 0,777 seperti kanvas lama`).

Pada 320×568 isi lebih tinggi dari layar (judul bagian 24 px membungkus 2 baris) → halaman
digulir; tombol tidak pernah tertutup navigation bar karena ada padding bawah 24 px.

## 8. Keyboard

`keyboard 280 px @320×568`: tidak ada overflow; setelah `drag` −600 px tombol "Simpan Nama"
terlihat penuh (0 ≤ top, bottom ≤ 568). Kotak isian `autofocus` tetap seperti sebelumnya.

## 9. Hasil navigasi (widget test)

| Alur | Hasil |
|---|---|
| Detail Perangkat → Ganti nama | PASS (`tahap4_device_test`) |
| Detail Perangkat → Hapus perangkat | PASS |
| Hapus → Batal, pertahankan perangkat → Detail | PASS (pop `null`, tidak memanggil server) |
| Ganti nama → tombol kembali (chevron) → Detail | PASS (`maybePop`) |
| Ganti nama → Simpan Nama | PASS (`rename()` dipanggil, nama dikembalikan) |
| Ganti nama → nama kosong | PASS (pesan galat, server tidak dipanggil) |
| Hapus → Ya, Hapus Perangkat | PASS (`remove()` + pop `true`) |
| Server gagal (rename/remove) | PASS (pesan galat, layar tetap terbuka) |
| Status offline pada kartu | PASS (`Offline` dari `device.status`, tanpa klaim palsu) |

Emulator: alur nyata Detail → Ganti/Hapus **BLOCKED** — backend `127.0.0.1:8000` dan MySQL
mati (sesuai instruksi: tidak dinyalakan/diubah). Tidak ada perangkat sungguhan yang dihapus;
semua uji memakai `_FakeDevices`.

## 10. Flutter analyze & test

```
flutter analyze lib test   → 0 error, 0 warning, 100 info (semua deprecated_member_use
                             package:flutter/material.dart — sudah ada sebelum Tahap 5.1)
flutter test               → 428 lulus (423 sebelumnya + 5 tes baru), 0 gagal
```

## 11. Bug / perbedaan tersisa

1. **Font Figma belum diketahui** (BLOCKED sejak Fase 1). Dengan Urbanist, lebar tinta
   menyimpang −10%…+6% pada ukuran yang sama; beberapa paragraf patah di kata yang berbeda
   (mis. keterangan 26: 281,5 px vs 310 px). Posisi baris pertama tetap dikunci.
2. **Ikon peringatan** 26: Material 27×24 px vs PNG 28×32 px (lihat §6).
3. **Header**: PNG 25/26 punya pil latar `#E3EEE4` di belakang chevron (x24..56, y57..86);
   belum digambar di layar mana pun. Bukan bagian reflow — perlu keputusan seragam 55 layar.
4. **Nama kebun pada teks 26**: PNG menulis "…dan kebun Mary" (nama kebun dari tabel
   `gardens`), aplikasi memakai "…dan kebunmu." karena tabel/endpoint kebun belum ada.
5. Footer −22 px (disengaja, lihat §6).
6. UI-SCALE-002 tinggal **34 layar** lain (sebelumnya 36; Registrasi + 2 layar ini selesai).

## 12. Status Git

```
HEAD        c3d38f6  feat(ui): complete tahap 4 device onboarding precision
origin/master c3d38f6 (identik)
perubahan   belum di-commit, belum di-push (menunggu persetujuan)
berkas      modified: hapus_perangkat_screen.dart, ganti_nama_perangkat_screen.dart,
            device_rename_delete_test.dart, 3 dokumen status
            new:      device_form_scaffold.dart, preview_main.dart,
            tahap5_1_device_reflow_test.dart, laporan + 8 berkas bukti
```

Tidak ada `git add`, `commit`, `push`, `reset --hard`, atau `clean`.
