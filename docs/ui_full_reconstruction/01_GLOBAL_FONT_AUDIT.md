# 01 — AUDIT FONT & MASALAH GLOBAL (FASE 1)

Tanggal: 15 Desember 2026 · HEAD `f948646` · Emulator `emulator-5554`
Build debug, DPR 2,6214 (1080 px / 411,4 dp), `font_scale = 1.0`.

---

## 1. Garis kuning pada banyak halaman — PENYEBAB DITEMUKAN

**Bukan** bug tema, font, atau overlay debug. Ini akibat widget `Text`
digambar tanpa leluhur `Material`.

Fakta terukur:

| Bukti | Hasil |
|---|---|
| Warna garis | piksel `(255, 255, 0)` — warna kuning ganda bawaan Flutter untuk `Text` tanpa `Material` |
| Jumlah piksel kuning, `update fimware.png` sebelum | 4.542 |
| Sembilan layar memakai `DesignCanvas` **tanpa** `Scaffold` | `dashboard`, `device_update_state`, `ganti_wifi`, `hapus_perangkat`, `manajemen_perangkat`, `update_firmware`, `onboarding`, `profil_hub`, `coming_soon` |
| `grep -rn 'yellow' lib` | 0 hasil → kode aplikasi tidak pernah menggambar kuning |

Pola garis: dua garis horizontal 1–2 px berjarak ~6 px **di bawah setiap
blok teks**, lebarnya persis selebar teks — bukan garis penuh layar. Itu
tanda tangan `Text` tanpa `Material`, bukan overflow (garis overflow berupa
pita kuning-hitam miring di tepi).

**Perbaikan (1 titik, 9 layar sekaligus)**
`lib/widgets/design_canvas.dart` — kanvas dibungkus
`Material(type: MaterialType.transparency)`. Tidak mengubah tata letak,
tidak mengubah warna, tidak mengubah posisi.

Sesudah perbaikan (screenshot ulang, layar yang sama):

| Layar | Kuning sebelum | Kuning sesudah |
|---|---|---|
| Update Firmware | 4.542 | **0** |
| Ganti Wi-Fi | 5.817 | **0** |
| Beranda (Kebun Mary-2) | 4.748 | **0** |

Bukti: `evidence/f1_yellow_before_after.png`, `f1_yellow_before_crop.png`,
`f1_yellow_after_crop.png`.

## 2. Bukti font: proyek tidak punya font aset sama sekali

- `pubspec.yaml`: blok `fonts:` **masih dikomentari** (baris 92–99).
- `grep -rn fontFamily lib` → 0 hasil.
- Tidak ada berkas `.ttf`/`.otf` di `mobile_app/assets`.

Konsekuensi: aplikasi merender **font bawaan platform (Roboto)**, bukan font
Figma. Ini alasan utama teks terlihat "aneh / beda" dibanding PNG.

Pengukuran judul "Panduan & Bantuan" (PNG vs aplikasi, dinormalkan ke
satuan desain 412 px):

| Metrik | PNG | Aplikasi |
|---|---|---|
| Lebar tinta | 170 px | 161 px (−5,3%) |
| Tinggi tinta | 13 px | 13,4 px (+3%) |

Selisih ~5% lebar pada tinggi hampir sama = metrik keluarga font berbeda,
bukan salah ukuran. **Font tidak bisa dinyatakan identik** sampai nama atau
berkas font Figma tersedia (`BLOCKED`).

## 3. Letter spacing: bukan masalah global

Dugaan awal "Material 3 menambahkan tracking global" **terbantah** oleh tes:

```
ThemeData(useMaterial3: true).textTheme.bodyMedium.letterSpacing == null
ThemeData(useMaterial3: true).textTheme.labelLarge.letterSpacing == null
```

`letterSpacing` null → engine memakai 0. Jadi tidak ada tracking warisan.
Yang ada hanya **33 nilai eksplisit** di 15 berkas (0,4–1,2 px), mis.
`onboarding_screen.dart` 1,2 px pada teks 9,5 px (≈12% tracking). Nilai-nilai
ini harus dibandingkan satu per satu dengan PNG pada FASE 3/4 — bukan
diseragamkan sekarang.

Perubahan tema yang sempat dibuat untuk hipotesis ini sudah **dibatalkan**
(`git checkout` pada `main.dart` dan `app_theme.dart`), karena terbukti
tidak mengubah apa pun.

## 4. Temuan tambahan: teks digambar ulang oleh Transform.scale

`DesignCanvas` memakai `Transform.scale(scale = lebar_layar / 412)`. Pada
lebar ≠ 412 dp, seluruh teks dirasterisasi pada ukuran 412 lalu diskalakan,
sehingga glyph terlihat kurang tajam (320 dp → 0,777; 600 dp → 1,25).
Di emulator ini skalanya 0,9985 sehingga hampir tidak terlihat.

Belum diubah pada FASE 1: mengganti mekanisme skala menyentuh 55 layar
sekaligus dan harus diuji ulang semuanya. Dicatat untuk FASE 2.

## 5. Ringkasan perubahan kode FASE 1

| Berkas | Perubahan |
|---|---|
| `lib/widgets/design_canvas.dart` | +5 baris: bungkus `Material(type: transparency)` |

Berkas lain: `main.dart` dan `theme/app_theme.dart` **dikembalikan** ke
kondisi HEAD (tidak ada perubahan bersih).

## 6. Pengujian

- `flutter analyze lib test` → 0 error, 0 warning.
- `flutter test` → **297 lulus**, 0 gagal (sama seperti sebelum FASE 1;
  perbaikan Material tidak mengubah satu pun ekspektasi tes).

## 7. Yang masih memblokir kesesuaian 100%

1. **Font Figma belum diketahui** — perlu nama keluarga + bobot, atau berkas
   `.ttf` untuk dimasukkan ke `pubspec.yaml`. Tanpa ini, tipografi tidak
   akan pernah identik.
2. **Semua screenshot lama (k1–k4) tidak sah sebagai bukti** karena memuat
   garis kuning. Matriks perlu diambil ulang setelah FASE 1.
3. Selisih ukuran/posisi per layar (mis. paragraf FAQ Panduan & Bantuan
   membungkus di kata berbeda dari PNG) → FASE 3/4.
