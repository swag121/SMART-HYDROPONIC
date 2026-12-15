# 03 — KELOMPOK 5: LOGIN & SPLASH (FASE 2)

Tanggal: 15 Desember 2026 · Emulator `emulator-5554` (1080×2400, DPR 2,6214)

## Ringkasan jujur

| PNG | Status |
|---|---|
| `login 1.png` (form login) | **SELESAI DAN TERVERIFIKASI** (deviasi ≤4 px) |
| `login.png` | frame kosong (1 warna `#0C5A2E`) — tidak ada UI untuk direkonstruksi |
| `login-2.png` | frame kosong (1 warna `#F1EFE8`) — tidak ada UI untuk direkonstruksi |
| `login-1.png` (splash) | **BELUM DIKERJAKAN** — baru diukur |
| `register.png` | **BELUM DIKERJAKAN** — sudah diukur, masuk kelompok berikut |

## Sumber angka

- **Dari Figma**: hanya nama/geometri frame lewat `visual_check/figma_spec.json`
  (mis. kotak teks judul login `50:1000` di x20 lebar 353; grup `57:57`).
- **Dari PNG (pengukuran tinta)**: SEMUA ukuran huruf. MCP Figma diblokir paket
  Starter (`get_design_context` → "You've reached the Figma MCP tool call limit
  on the Starter plan"), jadi tidak ada satu pun font-size yang diklaim dari
  Figma. Metode: bbox tinta per baris di PNG, lalu cocokkan lebar tinta dengan
  metrik `Urbanist-{400,500,600,700}.ttf`.
- **Perkiraan**: bobot huruf saat dua bobot memberi lebar hampir sama
  (judul 500 vs 600 selisih 5 px), dan `letterSpacing 2,8` pada kata "Daftar"
  yang hanya bisa disimpulkan dari lebar 72 px.

## `login 1.png` — sebelum vs sesudah

Temuan akar masalah (bukan cuma ukuran):
1. `FittedBox(scaleDown)` di kotak tinggi 33 mengecilkan judul sampai **0,79×**
   (lebar tinta 234 px, padahal desain 261) → judul dihapus dari FittedBox.
2. Font Roboto-era: judul 29,5 / subjudul 16,5 / hint "Email" / caption 12 /
   "atau" 20,5 / label sosial 18. Semua diganti ukuran hasil ukur PNG:
   judul **26**, subjudul **16**, hint **16** + teks "Email atau nomor HP",
   "Ingat saya" **18**, "Lupa password?" **15**, "Masuk" **18**, "atau" **18**,
   label Google/Apple **20**, footer **19**.
3. `Checkbox` Material diganti kotak kustom 29×28 (material asli 18 px).
4. Kartu input: tinggi 60/62 → **61**, radius 9 → **12**, garis 2 px → **1 px**,
   padding kiri 16 → **28** (tinta hint PNG di x70).
5. Tombol: 42/600/326×58 radius 14 → **43/601/326×57 radius 18**.

## Verifikasi emulator (bbox tinta, satuan px desain)

| Elemen | Aplikasi | PNG | Selisih |
|---|---|---|---|
| Maskot | y56-301 x100-315 | y57-301 x100-314 | ≤1 |
| Judul | y318-360 x67-326 w260 | y320-360 x66-326 w261 | 2 / 1 / 1 |
| Hint email | y403-414 | y403-414 | **0** |
| Hint password | y485-498 | y486-497 | 1 |
| Baris centang | y545-572 x43-370 | y545-578 x40-367 | 0 / 3 |
| Tombol Masuk | y600-657 x43-368 | y601-657 x43-368 | 1 / **0** |
| "atau" + garis | y686-698 x46-365 | y686-700 x46-365 | 2 / **0** |
| Google/Apple | y735-758 x72-335 | y736-760 x68-335 | 1 / 4 |
| Footer | y812-831 x75-318 | y813-832 x75-321 | 1 / 0 |

Bukti: `visual_check/g5_login_before.png`, `g5_login_final.png`,
`docs/ui_full_reconstruction/evidence/03_login_1_design_before_after.png`
(desain | sebelum | sesudah).

Sisa perbedaan: hint x73 vs 70 (+3), tombol sosial x72 vs 68 (+4), dan baris
status bar sistem (y5-18) yang tidak ada di PNG. Tidak diklaim identik 100%.

## Pengujian

- `flutter analyze lib test`: **0 error, 0 warning** (94 info lama).
- `flutter test`: **297 lulus**, 0 gagal.
- Tes diubah (bukan disembunyikan): `login_remember_email_test.dart` kini
  memeriksa placeholder sesuai PNG ("Email atau nomor HP") dan membaca kotak
  "Ingat saya" kustom lewat `ValueKey('login_remember_box')` karena
  `Checkbox` Material sudah diganti kotak 29×28.

## Fungsi yang diuji manual

Login tidak menjalankan request tulis di galeri UI Preview (`PreviewMode`),
jadi yang diuji: navigasi ke Lupa Password, tautan Daftar, tombol Google/Apple
(menampilkan pemberitahuan "belum tersedia"), toggle "Ingat saya" (menyimpan
email), dan validasi kosong. **Login sungguhan ke Laravel tidak diuji ulang**
di kelompok ini karena kredensial tidak dipakai lagi dan tidak ada token baru.

## Kendala nyata

- MCP Figma diblokir (batas paket) → ukuran huruf dari PNG, bukan Figma.
- `vision_analyze` tetap tidak bisa dipakai; verifikasi memakai bbox tinta +
  OCR Windows (`tools/ocr_winrt.ps1`).
- Dua dari 55 PNG memang frame kosong; status PASS lamanya dikoreksi.
