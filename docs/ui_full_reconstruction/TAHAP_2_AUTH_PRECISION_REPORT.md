# TAHAP 2 — REKONSTRUKSI PRESISI UI AUTENTIKASI

Tanggal: 16 Desember 2026, 06:20 · HEAD sebelum commit: `75a2a9a`
Emulator: `emulator-5554` (Android 17/API 37, 1080×2400 @420 dpi = 411×915 dp)
Regresi: `flutter test` **417 lulus** · `flutter analyze` **0 error, 0 warning** (95 info)

## 1. Keputusan responsif (UI-SCALE-001) — pendekatan B

`DesignCanvas` sebelumnya `scale = min(lebarPerangkat / lebarFrame, 1.25)`.
Frame 390 px pada perangkat 412 dp dinaikkan **1,056×** → semua huruf membesar
5,6% dan semua y bergeser +16…+33 px.

Sekarang: `scale = min(lebarPerangkat / lebarFrame, 1.0)` — **tidak pernah
memperbesar**; margin menyamping dibiarkan selebar selisih frame (Center).
Turun-skala di layar sempit tetap seperti sebelumnya.

### Eksperimen pada satu layar representatif (panduan, frame 390×844)

| Elemen | PNG desain | Sebelum (skala 1,056) | Sesudah (batas 1,0) |
|---|---|---|---|
| Judul | y 65 | y 66 | **63** |
| Kolom cari | y 121 | y 126 | **119** |
| Pil topik | y 175 | y 186 | **176** |
| "ARTIKEL PILIHAN" | y 235 | y 247 | **235** |

Selisih terhadap desain turun dari **+5…+12 px** menjadi **−2…+1 px**, dan
ukuran huruf kembali seukuran desain (tidak lagi 5,6% lebih besar).
Layar frame 412 px (seluruh Autentikasi) tidak terpengaruh: sebelum = sesudah
(contoh: judul Login tetap y 318,5 vs desain 320).

Karena hasilnya lebih dekat ke PNG dan tidak ada regresi (417 tes lulus,
screenshot login identik), batas 1,0 dipakai untuk **semua** frame.

## 2. Halaman Autentikasi yang diperiksa (10 PNG)

| # | PNG | Berkas Dart | Status setelah Tahap 2 |
|---|---|---|---|
| 2 | `login 1.png` | `login_screen.dart` | Teks cocok 92%, dy −0,7…−1,5 px. Sisa: "Ingat saya"/"Lupa password?" −5,8 px |
| 4 | `login-1.png` (splash) | `session_gate.dart` | Latar `#0C5A2E`, logo 254×197; wordmark 339 vs 353 px (UI-AUTH-011, belum diubah: ukuran huruf besar = perubahan visual) |
| 6 | `Lupa Password.png` | `forgot_password_screen.dart` | Teks cocok 75%, dy ≤4,5 px |
| 7 | `OTP Lup Pw.png` | `otp_verification_screen.dart` | Kotak OTP & tombol sesuai; email pada subjudul diganti "email Anda" (data akun tidak palsu). 40% "cocok" karena digit contoh & alamat email memang tidak ada |
| 8 | `OTP.png` | `otp_verification_screen.dart` | Sama dengan #7; kotak 52×56, jeda 14, y474 (desain 53×57, jeda 13, y474) |
| 9 | `Pw berhasil diganti.png` | `password_success_screen.dart` | Teks cocok 80%, dy ≤1,4 px |
| 10 | `register.png` | `register_screen.dart` | Label/field/button/footer kini sejajar desain (lihat §3) |
| 1 | `Buat Pw baru.png` | `reset_password_screen.dart` | Deskripsi 2 baris (±0,2 dan −2,2 px), tidak terpotong |
| 3, 5 | `login.png`, `login-2.png` | — | Frame kosong 1 warna (bukan UI) |

Catatan isi desain yang keliru: subjudul `register.png` di Figma berbunyi
"Kami siap membantu menyelesaikan target olahraga & diet Anda" — sisa aplikasi
kebugaran, tidak relevan untuk hidroponik. Aplikasi memakai "Daftar sekarang
untuk mulai memantau dan mengelola sistem hidroponik Anda." Perbedaan ini
disengaja dan **tidak** diubah ke teks desain; kalau Anda ingin persis PNG,
bilang saja (1 baris konstanta).

## 3. Perbaikan pada Registrasi

| Masalah yang Anda laporkan | Temuan | Tindakan |
|---|---|---|
| Label bertabrakan dengan input | Label di y 347/431/517/595 dan kotak di 368/452/538/618 → jarak 21 px, **tidak** bertabrakan. Yang terlihat "bertabrakan" adalah *hint* di dalam kotak kosong yang teksnya sama dengan label ("Nama Lengkap" muncul dua kali: label + placeholder) | Footer dipindah 802→805 (teks 808,4→811,4 px; desain 811). Dua teks kembar itu konsekuensi state kosong — desain menampilkan nilai terisi, bukan hint |
| Tinggi tiap field | 50 px (desain 50) | dipertahankan; dikunci oleh tes |
| Jarak antar-field | 84/86/80 px (label→kotak 21 px) | dipertahankan; dikunci oleh tes |
| Posisi tombol Daftar | y716 h60, teks 738,9 vs desain 738 | sesuai |
| Footer Masuk | 808,4 vs desain 811 | **+3 px** → 811,4 |
| Keyboard menutupi input | `DesignCanvas` sudah memberi padding `viewInsets.bottom` (Tahap 1); tes lama menggeser kanvas saat keyboard 300 px | diuji ulang: lulus |

## 4. Perbaikan pada Buat Password Baru

Deskripsi "Your new password must be unique from those previously used."
memang dua baris dan **tidak** memakai `maxLines` (tidak dipotong). Yang saya
perbaiki adalah penguncian perilaku itu:

- tes baru memastikan `maxLines == null`, `overflow != ellipsis`, dan tinggi
  render > 30 px (bukti dua baris);
- tinggi kotak 46 px cukup untuk 15×1,45×2 = 43,5 px.

Risiko yang tersisa: pada skala teks 1,5× teks jadi 3 baris (≈65 px) dan bisa
menimpa kotak input di y510. Itu batas pendekatan kanvas absolut, bukan bug
satu layar; tercatat sebagai UI-AUTH-019.

## 5. Perbaikan pada OTP

- Enam kotak: 52×56 px, jeda 14 (PNG: 53×57, jeda 13) → selisih ≤1 px.
- Posisi y474 sesuai PNG.
- Countdown "kirim ulang (00.30)" ada di y565 (PNG 563).
- Tombol "Verifikasi" y622,9 (PNG 622).
- Navigasi kembali: `DBack` + tombol kembali sistem (audit 55/55 pop=1).
- OTP **tidak** diklaim terkirim: tidak ada endpoint kirim/verifikasi di
  Laravel; aplikasi menampilkan `BackendNotice` sejak awal.

## 6. DText (komponen bersama)

`DText` tetap membatasi 1 baris + ellipsis secara bawaan (mengubah default akan
menyentuh ~300 pemakaian). Yang ditambahkan:

- tes regresi yang mengunci perilaku: bawaan `maxLines: 1` + ellipsis, dan
  `maxLines: 2` dihormati;
- audit pemakaian `maxLines: 1` di layar Autentikasi: hanya `login_screen.dart`
  (baris judul) dan `register_success_screen.dart` (2 label 1 baris) — semuanya
  teks satu baris di desain, jadi tidak diubah;
- deskripsi multi-baris memakai `Text` biasa / `DText` dengan `maxLines` eksplisit.

## 7. Bukti screenshot

`docs/ui_full_reconstruction/evidence/tahap2/`
`sebelum_*` (build Tahap 1) · `sesudah_*` (build sekarang) · `banding_*`
(kiri sebelum, kanan sesudah, sama-sama dinormalkan ke 412×917):

| Berkas | Layar | Yang terlihat |
|---|---|---|
| `banding_10_register.png` | Registrasi | footer naik 3 px |
| `banding_08_otp.png` | OTP | kotak & tombol tetap, teks email generik |
| `banding_02_login_1.png` | Login | identik (kontrol regresi) |
| `banding_54_panduan_bantuan.png` | Panduan (frame 390) | seluruh isi naik 16–21 px, huruf tidak lagi membesar |
| `banding_35_kebun_saya_2.png` | Kebun kosong (frame 390) | isi naik ~5 px |

## 8. Pengujian

| Perintah | Hasil |
|---|---|
| `flutter analyze lib test` | 0 error, 0 warning, **95 info** (`deprecated_member_use` `package:flutter/material.dart`, termasuk 1 dari tes baru) |
| `flutter test` | **417 lulus** (411 sebelumnya + 6 tes baru `auth_precision_test.dart`) |
| `flutter drive` (emulator) | 5 layar: Login, OTP, Registrasi, Kebun kosong, Panduan — dibuka, screenshot, 1 pop masing-masing |
| Matriks responsif | 51 layar × 5 lebar × 3 skala = 765 kombinasi: lulus |
| Auth: 4 layar × 5 lebar × 3 skala | 60 kombinasi: lulus (tes baru) |

Tes baru (`test/auth_precision_test.dart`):
1. label Registrasi tidak menembus kotak input (y & tinggi kotak dikunci);
2. subjudul Registrasi dua baris tidak terpotong;
3. deskripsi Buat Password Baru dua baris, tanpa `maxLines`;
4. enam kotak OTP 52 px + jeda 66 px, `maxLength` 6, tombol ada;
5. `DText`: bawaan 1 baris/ellipsis, `maxLines` dihormati;
6. Autentikasi 5 lebar × 3 skala teks tanpa overflow.

## 9. Fungsi (jujur, tanpa keberhasilan palsu)

| Fungsi | Status |
|---|---|
| Login | Berjalan sungguhan ke `POST /api/auth/login` (Sanctum); salah sandi → pesan galat server |
| Registrasi | Berjalan ke `POST /api/auth/register` |
| Logout / sesi | Berjalan (`/auth/me`, `/auth/logout`) |
| Lupa password | **UI-only**: tidak ada endpoint; aplikasi memberi catatan "Belum tersedia di server" |
| Kirim ulang OTP / verifikasi OTP | **UI-only** (tidak ada endpoint) |
| Reset password | **UI-only** (tidak ada endpoint) |
| Login Google/Apple | **UI-only** (belum ada OAuth) |

Tidak ada permintaan tulis ke data pengguna selama pengujian; backend, MySQL,
dan firmware tidak diubah.

## 10. Bug yang tersisa

| ID | Layar | Sisa masalah | Dampak |
|---|---|---|---|
| UI-AUTH-011 | splash | Wordmark 339 vs 353 px (huruf 14 px terlalu sempit) | kosmetik, butuh perubahan ukuran huruf (visual) |
| UI-AUTH-019 | Buat Password Baru | skala teks 1,5× → deskripsi 3 baris menimpa input | hanya di aksesibilitas ekstrem |
| UI-AUTH-020 | Registrasi | hint di kotak kosong menduplikasi label (desain menampilkan nilai) | kosmetik; usul: samakan hint dengan warna lebih pudar atau kosongkan |
| UI-AUTH-021 | Login | "Ingat saya" & "Lupa password?" −6 px | kosmetik |
| UI-AUTH-016…018 | OTP/registrasi | subjudul/alamat email generik vs PNG | disengaja (data akun tidak palsu) |
| UI-SCALE-002 | seluruh layar non-412 | di 320 dp turun-skala 0,777 (huruf 22% lebih kecil) | perlu reflow responsif, bukan skala — keputusan Tahap 3 |

## 11. Status Git

- Branch `master`, commit Tahap 1+2 dibuat dengan pesan
  `feat(ui): tahap 1-2 - fondasi tema/tes + presisi autentikasi & skala frame`,
  lalu di-push ke `origin/master`.
- Isi commit: `mobile_app/lib`, `mobile_app/test`, `integration_test`,
  `test_driver`, `pubspec.*`, 5 skrip `scripts/tahap1_*.py`, laporan
  `docs/ui_full_reconstruction/*`, bukti `docs/.../evidence/tahap1_2`,
  `evidence/tahap2`, dokumen pelacak, `docs/ATURAN_HANDOFF_TAHAP.md`.
- Tidak di-commit: folder build, `backup/`, `consolidation/`, laporan lama di
  root yang bukan hasil tahap ini (masih untracked, tidak dihapus).
- Tidak ada `reset --hard`, `git clean`, atau penghapusan berkas.

## 12. Rencana Tahap 3 (usulan)

1. Reflow responsif untuk 320–360 dp (UI-SCALE-002): kanvas absolut diganti
   susunan kolom yang mengalir, mulai dari satu layar (Registrasi).
2. Sisa presisi auth: wordmark splash (011), jarak "Ingat saya" (021),
   hint/label Registrasi (020).
3. Notifikasi & sensor: +34 px (39), dialog pompa (42), tab detail sensor.
4. Isi data uji nyata agar 8 layar BUTUH DATA bisa dibandingkan.
5. Migrasi `package:flutter/material.dart` → `material_ui` (95 info → 0).
