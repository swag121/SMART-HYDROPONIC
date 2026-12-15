# 04 — REKONSTRUKSI UI AUTENTIKASI (lanjutan FASE 2)

Tanggal: 15 Desember 2026 · Emulator `emulator-5554` (1080×2400, DPR 2,6214)

## 1. PNG yang dikerjakan

| PNG | Layar | Status |
|---|---|---|
| `register.png` | `register_screen.dart` | **SEBAGIAN SELESAI** (tipografi sudah, verifikasi emulator: judul/subjudul/label/field ±3 px) |
| `Lupa Password.png` | `forgot_password_screen.dart` | **SELESAI** (semua baris ±2 px) |
| `OTP.png` | `otp_verification_screen.dart` | **SEBAGIAN SELESAI** (judul 28 px sudah tepat; subjudul ditambahkan; kotak OTP belum terbaca di bbox) |
| `Buat Pw baru.png` | `reset_password_screen.dart` | **SEBAGIAN SELESAI** (judul +5 px, body ±2 px) |
| `Pw berhasil diganti.png` | `password_success_screen.dart` | **SEBAGIAN SELESAI** (judul ±1 px, body 1 baris vs 2 baris di PNG) |
| `OTP Lup Pw.png` | layar OTP yang sama | **BELUM DIVERIFIKASI** (PNG isinya identik dengan `OTP.png`; tidak dibuat layar terpisah) |
| `berhasil di ganti.png` | `register_success_screen.dart` | **BELUM DIKERJAKAN** |
| `login-1.png` | splash | **BELUM DIKERJAKAN** (hanya wordmark + latar hijau) |
| `login.png`, `login-2.png` | — | frame kosong, tidak ada UI (lihat laporan 03) |

## 2. File Dart yang diubah

- `lib/screens/auth/register_screen.dart` — subjudul 13,5 → **17**; label 12 → **17**; footer 12 → **16** (+ tracking 0,6 pada "Masuk").
- `lib/screens/auth/forgot_password_screen.dart` — body 13 → **14**; hint kolom **18** (tinta PNG 165 px).
- `lib/screens/auth/otp_verification_screen.dart` — judul 20 → **28**; subjudul baru (y401, 14 px, 260 lebar → 2 baris); "kirim ulang" 12 → **16**.
- `lib/screens/auth/reset_password_screen.dart` — judul 20 → **28**; body 13 → **15**.
- `lib/screens/auth/password_success_screen.dart` — judul 21 → **26**; body 12 → **14**.
- `lib/widgets/auth_design.dart` — `designInputDecoration` dapat parameter `hintSize` (default 14).
- `test/auth_font_scale_test.dart` (baru) — 72 tes: 6 layar × 4 lebar × skala teks 1,0/1,3/1,5.

## 3. Perbedaan sebelum perbaikan (dari kode, sebelum patch)

| Layar | Sebelum | Ukuran PNG (tinta) |
|---|---|---|
| Registrasi | subjudul 13,5, label 12, footer 12 | 17 / 17 / 16 |
| Lupa Password | body 13, hint 14 | 14 / 18 |
| OTP | judul 20, tanpa subjudul, resend 12 | 28 / 14 / 16 |
| Buat Password Baru | judul 20, body 13 | 28 / 15 |
| Password Diubah | judul 21, body 12 | 26 / 14 |

## 4. Hasil pengukuran sesudah perbaikan (bbox tinta, px desain)

`Lupa Password.png` (app vs PNG, selisih y / x / lebar):

| Elemen | App | PNG | Selisih |
|---|---|---|---|
| Tombol kembali | y42-85 x18 w45 | y43-86 x18 w44 | 1 / 0 / 1 |
| Ilustrasi | y92-335 x90 w202 | y92-335 x91 w201 | 0 / 1 / 1 |
| Judul | y385-410 x102 w208 | y385-415 x99 w212 | 0 / 3 / 4 |
| Body 1 | y428-442 x52 w307 | y426-441 x46 w320 | 2 / 6 / 13 |
| Label kolom | y515-528 x41 w171 | y516-533 x36 w165 | 1 / 5 / 6 |
| Kolom input | y581-627 x30 w350 | y582-627 x31 w349 | 1 / 1 / 1 |

`register.png`: judul y230 vs 228 (2), label1 y350 vs 351 (1, x sama), label sandi y519 vs 521 (2),
field #2 y473 vs 470 (3, isi kolom kosong di pratinjau), tombol y715 vs 717 (2, lebar 337 vs 335), footer y807 vs 810 (3).
`Buat Pw baru.png`: judul y398 vs 393 (+5, ukuran sudah 28 → posisi kotak 5 px terlalu bawah), body y438 vs 436 (2), tombol y647 vs 648 (1).
`Pw berhasil diganti.png`: ilustrasi identik (0), judul y462 vs 461 (1), body 1 baris (PNG 2 baris: "…sukses / diubah."), tombol y557 vs 559 (2).
`OTP.png`: judul y362 vs 360 (2) lebar 178 vs 184 → masih 6 px lebih sempit; subjudul 2 baris setelah dipersempit ke 260; baris kotak OTP (PNG y494-509) **tidak terdeteksi** pada screenshot (kontras kotak di bawah ambang 60) → **belum terverifikasi**.

Bukti gabungan desain|aplikasi: `docs/ui_full_reconstruction/evidence/04_*_design_vs_app.png`.
Screenshot mentah: `visual_check/g6_register.png`, `g6_forgot.png`, `g6_otp.png`, `g6_reset.png`, `g6_pwok.png`.

## 5. Catatan tentang teks desain

`register.png` memuat kalimat contoh "Kami siap membantu menyelesaikan target olahraga & diet Anda" dan
`Buat Pw baru.png` memuat teks Inggris ("Your new password must be unique…", "New Password").
Itu sisa template di file Figma, bukan konteks hidroponik. Ukuran/posisi huruf tetap diikuti
hasil ukur PNG; teksnya tetap memakai kalimat aplikasi. Ini penyimpangan yang disengaja dan dicatat.

## 6. Pengujian

- `flutter analyze lib test`: **0 error, 0 warning**.
- `flutter test`: **297 lulus** (sebelum tambahan) lalu **369 lulus** setelah `auth_font_scale_test.dart`
  (72 tes baru: 6 layar × 320/360/412/600 dp × skala teks 1,0/1,3/1,5 — tidak ada overflow).
- `auth_responsive_test` (320/360/393/412 dp) lulus.

## 7. Status koneksi server (READ-ONLY, tidak ada perubahan)

| Pemeriksaan | Hasil |
|---|---|
| Laravel `:8000` | LISTENING (PID 12972), `POST /api/auth/login` tanpa kredensial → **422** (validasi; endpoint hidup) |
| `GET /api/auth/me` tanpa token | **401** (benar) |
| MySQL `:3306` | LISTENING (PID 22572) |
| `ApiConfig.baseUrl` | `http://10.0.2.2:8000/api` (default emulator → host) — benar untuk emulator |

Kesimpulan: pesan "Tidak dapat terhubung ke server" pada screenshot lama **bukan** karena baseUrl
salah atau endpoint mati; server sekarang hidup dan endpoint menjawab. Kemungkinan penyebab saat itu:
proses `php artisan serve` belum jalan. Tidak ada perubahan backend/database/kredensial yang dilakukan.
Login end-to-end tetap **belum diuji ulang** (tidak ada kredensial yang dipakai pada sesi ini).

## 8. Kendala yang tersisa

- MCP Figma masih diblokir paket Starter → seluruh ukuran huruf berasal dari pengukuran tinta PNG,
  bukan angka Figma. Bobot huruf kadang ambigu (500 vs 600).
- Kotak OTP tidak terdeteksi pada bbox screenshot (kontras rendah) → perlu pemeriksaan piksel
  terpisah pada iterasi berikutnya.
- `register_success_screen.dart`, `login-1.png` (splash), `OTP Lup Pw.png` belum dikerjakan.

## 9. Status Git

Belum ada commit untuk kelompok ini. Perubahan: 5 file layar auth + 1 widget + 1 tes baru +
5 bukti PNG + dokumen ini + matriks/tracker/checkpoint.
