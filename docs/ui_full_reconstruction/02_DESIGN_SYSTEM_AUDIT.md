# 02 — FONT RESMI & REKONSTRUKSI LAYAR PERTAMA (FASE 2)

Tanggal: 15 Desember 2026 · HEAD `f948646` · Emulator `emulator-5554` (1080×2400, DPR 2,6214)

---

## 1. FONT ASLI DITEMUKAN — Urbanist

Figma MCP terautentikasi (`m.alif31070@smk.belajar.id`) dan file desain
`Lf4fYZk21AnQToQNZzejeL` dapat dibaca. Bukti langsung dari node:

| Node | Keluaran Figma |
|---|---|
| `128:1522` "Beranda label" | `font-['Urbanist:SemiBold']`, 11 px, lh 15, `#398580` |
| `135:579` "Perangkat lebih optimal" | `font-['Urbanist:Bold']`, **24 px**, lh 34, `#173F35` |
| `135:580` isi pengantar firmware | `font-['Urbanist:Medium']`, **14 px**, lh 20, `#63766F` |

Font dipasang dari CDN resmi Google Fonts (`fonts.gstatic.com`,
`L0xjDF02…ttf`, v18) — bukan sumber tidak resmi:

- `mobile_app/assets/fonts/Urbanist-400.ttf` … `-700.ttf` (4 bobot)
- `pubspec.yaml`: blok `fonts:` diaktifkan, family `Urbanist`
- `main.dart`: `ThemeData(fontFamily: 'Urbanist')`

Akibatnya seluruh aplikasi sekarang memakai huruf desain, bukan Roboto.

## 2. TEMUAN SISTEMATIS: UKURAN HURUF LAMA TERLALU KECIL

Ini penyebab utama kesan "font aneh": ukuran yang dipakai di kode jauh di
bawah angka Figma. Diukur dari posisi awal kata (OCR), bukan perkiraan.

Contoh `update fimware.png` sebelum perbaikan:

| Elemen | Ukuran kode lama | Figma | Akibat |
|---|---|---|---|
| Judul halaman | 16 | 20 | terlalu kecil |
| Heading bagian | 12,5 | **24** | 48% dari ukuran asli |
| Paragraf isi | 10,5 | **14** | 75% |
| Label kartu | 9,5 | 13 | 73% |
| Butir "APA YANG BARU" | 10 | 13 | 77% |

Bukti kuantitatif (jarak awal kata, satuan px desain):
kata "lebih" di heading duduk di x=88 padahal PNG x=142; kata
"peningkatan" di paragraf di x=216 padahal PNG x=268.

## 3. REKONSTRUKSI `update fimware.png`

Sumber nilai: geometri node Figma (`Update Firmware` 412×921, `Device
content` 0/112, `Selected device` 24/16 364×74, `Firmware introduction`
24/106, `Version comparison` 24/208 364×203, `Update requirements` 24/427,
`Important information` 24/534 364×62, `Screen actions` 0/801) ditambah
ukuran huruf dari node teks.

| Elemen | Sebelum | Sesudah |
|---|---|---|
| Padding kiri/kanan | 24 / 363 lebar | 24 / **364** (sesuai Figma) |
| Judul | 16/700 @y64 | **20/700** @y64 |
| Nama perangkat | 13/600 x90 | **16/600** x80 |
| ID perangkat | 9,5 x90, tanpa "ID:" | **12** x80, "ID: SH-…" |
| Heading | 12,5/700 @225 | **24/700 lh1,42** @225 |
| Paragraf | 10,5 @268 w340 | **14/500 lh1,43** @268 w364 |
| Label versi | 9,5 | **13** |
| Nilai versi | 12 rata kanan x220 | **16/600** rata kanan x212 w158 |
| APA YANG BARU | 8,5 | **12/600** + tracking 0,6 |
| Butir | 10 | **13** |
| Syarat | 11/600 | **16/700** |
| Baris centang | 9,5, ikon 12 | **13**, ikon 14 |
| Kotak catatan | 363×61, teks 9,5 x42 | **364×62**, teks **13** lh1,46 **x66 w310** |
| Tombol | 363×47 r14, label 12,5 | **364×48 r12**, label **16** |
| Kembali ke detail | tinggi 24, label 11,5 | **tinggi 40**, label **14** |

Tidak ada data karangan: versi tetap `--`, baterai tetap
"Baterai belum dilaporkan perangkat", tombol tetap abu-abu (nonaktif)
karena server belum punya endpoint OTA.

## 4. Verifikasi emulator (OCR, posisi tinta)

Sesudah perbaikan, ink top aplikasi vs PNG (satuan px desain):

| Baris | Aplikasi | PNG | Selisih |
|---|---|---|---|
| Judul | 63,3 | 64 | −0,7 |
| Heading | 226,6 | 225 | +1,6 |
| Paragraf baris 1 | 269,3 | 268 | +1,3 |
| "Versi saat ini" | 344,8 | 345 | −0,2 |
| "APA YANG BARU" | 418,8 | 419 | −0,2 |
| "Sebelum memperbarui" | 543,2 | 544 | −0,8 |
| Baris centang 1–3 | 574,6 / 596 / 616 | 574/595/615 | ≤1 |
| Kotak catatan | 663,3 | 662 | +1,3 |
| Tombol | 834,3 | 835 | −0,7 |

Horizontal (awal kata): heading 25,6/144,6/203,3 vs PNG 25/142/199;
paragraf 24,8/81,3/143,8/183,1/277,3 vs PNG 25/79/139/177/268 — selisih
≤9 px di kata terakhir (≈3%).

Screenshot: `visual_check/f3_update_v2.png` (+ iterasi akhir `f3_update_v3.png`).

## 5. Batas yang masih ada

- Selisih horizontal ≤3% pada paragraf: kemungkinan bobot/letter-spacing
  Figma sedikit berbeda dari konfigurasi Flutter. Tidak diklaim identik.
- MCP Figma kena batas paket Starter setelah 3 panggilan, jadi ukuran huruf
  layar lain belum bisa dibaca dari Figma. Untuk layar berikutnya ukuran
  diturunkan dari PNG (tinggi tinta) lalu diverifikasi OCR seperti di atas.
- `Transform.scale` di `DesignCanvas` belum diubah (lihat 01 §4).

## 6. Pengujian

- `flutter analyze lib test`: 0 error, 0 warning.
- `flutter test`: **297 lulus**, 0 gagal.

## 7. Status Git

Belum ada commit. Perubahan FASE 2: `pubspec.yaml`, `lib/main.dart`,
`assets/fonts/*` (4 berkas), `lib/screens/devices/update_firmware_screen.dart`,
`lib/widgets/design_canvas.dart` (FASE 1), `docs/ui_full_reconstruction/*`.
