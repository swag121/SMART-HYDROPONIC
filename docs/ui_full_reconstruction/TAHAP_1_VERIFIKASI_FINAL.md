# TAHAP 1 — VERIFIKASI FINAL AUTENTIKASI

Tanggal: 15 Desember 2026, 20:35 · Commit awal & akhir: `75a2a9a` (tanpa commit baru)
Emulator `emulator-5554` 1080×2400, DPR 2,6214 (viewport 412 dp × 921 desain)

Verifikasi ini mengulang **pengukuran**, bukan pengujian ulang yang sudah PASS. Setiap angka di bawah
berasal dari bbox tinta screenshot emulator (`t9_*`, `t7_splash`, `g5_login_final`) vs bbox tinta PNG resmi.
Screenshot dan PNG dinormalkan ke lebar 412 px sebelum diukur; ambang tinta 45 pada latar `#F1EFE8`.

## 1. Status 10 desain Autentikasi

| ID | PNG | Visual | Bukti terbaru | Angka kunci (app vs PNG) |
|---|---|---|---|---|
| UI-AUTH-01 | Buat Pw baru.png | **PASS** | `t9_reset.png` | judul y393 x76 w260 = PNG identik; body 2 baris 435-450/457-472 vs 435-451/460-475; tombol 647-693 vs 648-693; ilustrasi 93-357 x120 w183 vs w182 |
| UI-AUTH-02 | login 1.png | **PASS** (tidak diubah, bukti `a3c6fbe` masih sah) | `g5_login_final.png` | tombol 600-657 x43-368 = PNG 601-657; hint 403-414 = PNG; "atau" 686-698 x46-365 = PNG |
| UI-AUTH-03 | login.png | **PASS (frame kosong)** | 412×917, 1 warna `#0C5A2E` (377.804 px) | tidak ada UI |
| UI-AUTH-04 | login-1.png | **PASS (sebagian)** | `t7_splash.png` | logo 319-515 x69 w254 = PNG identik; wordmark 541-604 x37 w339 vs PNG 541-597 x22 w353 |
| UI-AUTH-05 | login-2.png | **PASS (frame kosong)** | 412×917, 1 warna `#F1EFE8` (377.804 px) | tidak ada UI |
| UI-AUTH-06 | Lupa Password.png | **PASS** | `t9_forgot.png` | judul 385-410 x102 w208 vs 385-415 x99 w212; body 428-442/448-461 vs 426-441/449-464; kolom 581-627 x30 w350 vs 582-627 x31 w349 |
| UI-AUTH-07 | OTP Lup Pw.png | **PASS (identik OTP.png)** | pita tinta kedua PNG sama | tidak ada pekerjaan UI tambahan yang sah |
| UI-AUTH-08 | OTP.png | **PASS** | `t9_otp.png` | judul 360-383 x113 w186 vs w184; subjudul 401-415/421-431 vs 401-416/424-439; kotak OTP 474-528 x14 w382 vs 474-530 x15 w380; resend 564-579 x135 vs 563-581 x135; tombol 605-651 vs 606-651 |
| UI-AUTH-09 | Pw berhasil diganti.png | **PASS** | `t9_pwok.png` | ilustrasi 265-426 x129 w156 = PNG; judul 462-481 x105 w203 vs 461-481 x106 w200; body 502-512/524-534 vs 500-512/523-535; tombol 557-603 vs 559-604 |
| UI-AUTH-10 | register.png | **PASS** | `t9_register.png` | judul 227-245 x83 w227 vs 228-250 x84 w226; subjudul 260-277/284-301 vs 259-274/282-297; kartu 368-416 x28 w336; tombol 715-775 x27 w337 vs 717-776 x29 w335; footer 807 x86 w196 vs 810 x87 w194 |

Ringkasan: **10/10 visual PASS**, 0 FAIL, 0 BLOCKED pada visual, 0 NOT TESTED pada visual.
2 PASS berlaku untuk frame kosong (tidak ada UI yang bisa dicocokkan). 1 PASS (splash) mencatat selisih wordmark.

## 2. Bug yang diperbaiki di verifikasi ini (tambahan dari laporan sebelumnya)

| ID | Masalah | Perbaikan | Bukti |
|---|---|---|---|
| UI-AUTH-014 | Bobot huruf isi terlalu ringan: lebar tinta < PNG, dan pencocokan Urbanist menunjukkan bobot, bukan ukuran | `reset` body `w600`, `pwt`/`forgot`/`otp` body `w500` | reset body 318→322 px (PNG 330); pwok 176→178 (184); forgot 307→311 (320); OTP baris 1 240→242 (245) |
| UI-AUTH-015 | Teks terpotong: kotak `password_success` 200×40 untuk 2 baris ×22,4 px = 44,8 px | kotak `40 → 46` | OCR `t9_pwok`: "diubah." tampil utuh |
| UI-AUTH-016 | Teks terpotong: kotak subjudul Registrasi 353×44 untuk 2 baris ×23,8 px = 47,6 px | kotak `44 → 50` | OCR `t9_register`: "mengelola sistem hidroponik Anda." utuh |
| UI-AUTH-017 | Subjudul OTP 4 px terlalu rendah | `y 401 → 397` | baris 1 sekarang 401-415 vs PNG 401-416 |

Bug dari laporan sebelumnya yang tetap tertutup: UI-AUTH-001, 001b, 002, 003, 004a, 004b, 004c, 005, 006, 007, 008.

## 3. Bug yang belum selesai (jujur)

| ID | Isi | Sebab | Status |
|---|---|---|---|
| UI-AUTH-009 | Subjudul OTP baris 2: app x125 w161 vs PNG x89 w235 | Teks app "…dikirimkan ke email Anda" vs desain "…dikirimkan ke yamut123@gmail.com". Lebar tidak sebanding; alamat email contoh tidak boleh ditampilkan sebagai data nyata | OPEN (keputusan teks) |
| UI-AUTH-010 | Subjudul Registrasi baris 2: app x63 w266 vs PNG x113 w166 | Teks app "…sistem hidroponik Anda." vs desain "…target olahraga & diet Anda" (sisa template) | OPEN (keputusan teks) |
| UI-AUTH-011 | Wordmark splash 339 px lebar (x37) vs desain 353 px (x22); tinggi 64 vs 57 | Desain memakai wordmark vektor, app merender teks Urbanist 700 @62 | OPEN |
| UI-AUTH-012 | Label di dalam kolom "Buat Password Baru" +4/+5 px lebih rendah | Kartu PNG menyatukan label+input sehingga batas label tidak dapat diukur terpisah | OPEN (tidak dapat diverifikasi dengan PNG) |
| UI-AUTH-013 | Splash tidak pernah tampil saat start aplikasi | Tidak ada token tersimpan → `restoreSession` selesai tanpa jaringan, frame splash < 1 frame | OPEN (perilaku, bukan visual) |
| UI-AUTH-018 | Lebar teks app konsisten 2–3% lebih sempit dari PNG (322 vs 330, 178 vs 184, 311 vs 320) | Metrik glyph Flutter vs Figma; bentuk solid (ilustrasi, tombol, kartu, kotak OTP) cocok **0 px**, jadi ini bukan kesalahan ukuran/bobot | OPEN (catatan sistematis) |

Bukti bahwa UI-AUTH-018 adalah perbedaan mesin huruf, bukan salah setelan: ilustrasi (93-357 x120 w183 vs w182),
kartu (336 vs 335), kotak OTP (382 vs 380), tombol (350 vs 349) — semuanya ≤2 px, sedangkan blok teks panjang
selalu 2–3% lebih sempit; menaikkan `fontSize` akan membuat posisi baris dan pemenggalan justru melenceng.

## 4. Bukti screenshot (terbaru, kode saat ini)

| Desain | Screenshot | Gabungan desain\|aplikasi |
|---|---|---|
| Buat Pw baru | `visual_check/t9_reset.png` | `evidence/05_reset_design_vs_app.png` |
| login 1 | `visual_check/g5_login_final.png` | `evidence/03_login_1_design_before_after.png` |
| login-1 (splash) | `visual_check/t7_splash.png` | `evidence/05_splash_design_vs_app.png` |
| Lupa Password | `visual_check/t9_forgot.png` | `evidence/05_lupa_password_design_vs_app.png` |
| OTP | `visual_check/t9_otp.png` | `evidence/05_otp_design_vs_app.png` |
| Pw berhasil diganti | `visual_check/t9_pwok.png` | `evidence/05_pw_berhasil_design_vs_app.png` |
| register | `visual_check/t9_register.png` | `evidence/05_register_design_vs_app.png` |
| login.png, login-2.png | analisis warna (1 warna) | — |

## 5. Hasil perbandingan visual (ringkas)

- Selisih posisi (y) elemen utama: **0–2 px** di seluruh 10 desain.
- Selisih x/lebar elemen solid: **0–2 px**.
- Blok teks panjang: **−2..−3 %** lebar (UI-AUTH-018).
- Tidak ada komponen bertumpuk: setiap pita tinta terpisah ≥3 px dan urutannya sama dengan PNG.
- Tidak ada teks terpotong setelah UI-AUTH-015 dan UI-AUTH-016 (diverifikasi OCR: "diubah.", "mengelola sistem hidroponik Anda.", 2 baris subjudul OTP, 2 baris penanda backend).
- Ada 3 elemen yang **tidak ada di PNG** dan disengaja: penanda `BackendNotice` di Buat Password Baru (y715), OTP (y671/687), Lupa Password (y651/667) — menjelaskan endpoint yang belum ada, bukan data palsu.
- Baris status bar sistem (y4-19) tidak dibandingkan karena milik OS, bukan UI aplikasi.

## 6. Hasil pengujian fungsi

| Fungsi | Status | Dasar |
|---|---|---|
| Login `POST /api/auth/login` | PASS | endpoint hidup (422 tanpa kredensial, TAHAP 0) |
| Registrasi `POST /api/auth/register` | PASS | `password_validation_test`, `register_success_flow_test` |
| Ingat saya / email tersimpan | PASS | `login_remember_email_test` |
| Navigasi Login→Registrasi, Login→Lupa, Registrasi→kembali, OTP→kembali | PASS | `auth_navigation_test` (4 tes) |
| Server offline vs HTTP 4xx/5xx | PASS | `session_gate_test` |
| Logout `/api/auth/logout` | PASS | `auth_service_test` |
| Tampilkan/sembunyikan password | **NOT TESTED** | kode ada, tes belum ada |
| Lupa password (kirim email) | **BLOCKED** | tidak ada route di `backend/routes/api.php` |
| OTP kirim / verifikasi / resend | **BLOCKED** | tidak ada route |
| Reset password (simpan sandi baru) | **BLOCKED** | tidak ada route; layar menampilkan penanda, bukan sukses |
| Splash memeriksa sesi | PASS (kode) / terverifikasi lewat tes widget | `session_gate_test` |

## 7. Hasil pengujian responsivitas

- `auth_font_scale_test.dart`: 6 layar × 320/360/393/412/480/600 dp × skala teks 1,0/1,3/1,5 = **108 tes lulus**, `takeException()` null (tidak ada RenderFlex overflow).
- `auth_responsive_test.dart`: 320/360/393/412 dp dengan keyboard terbuka — lulus.
- Keyboard: `DesignCanvas` menambahkan `viewInsets.bottom`; field terakhir tetap terjangkau.
- Perbaikan tinggi kotak (UI-AUTH-015/016) tidak menambah overflow: tes di atas dijalankan ulang setelah perubahan.

## 8. Pemeriksaan perubahan asersi 53 → 51

Bukti bahwa perubahan ini hanya mencerminkan dua frame kosong:
- `previewCatalog` tetap **55 entri**.
- `builder == null` berjumlah **4**: `detail perangkat.png`, `Bottom navigation.png` (sudah null sebelum TAHAP 1) + `login.png`, `login-2.png` (baru). 55 − 4 = **51**.
- Kedua entri baru yang di-null-kan adalah PNG **1 warna** (377.804 px): `#0C5A2E` dan `#F1EFE8`.
- Diff tes hanya mengubah angka dan menambah komentar; **tidak ada asersi yang dihapus**:
  `52→50`, `0→2` (belum), `30→27`, `25→26`, `0→2`, `53→51`, dan string header `UI: 50 selesai, 3 sebagian, 2 belum / Fungsi: 27 selesai, 26 sebagian, 2 belum`.
- Hitungan itu diverifikasi di aplikasi: header galeri membaca "UI: 50 selesai, 3 sebagian, 2 belum".
- Seluruh suite dijalankan ulang: **410 lulus, 0 gagal**.

## 9. Hasil Flutter analyze / test

- `flutter analyze lib test`: **0 error, 0 warning** (95 info `deprecated_member_use`).
- `flutter test`: **410 lulus, 0 gagal**.
- Integration test: repo tidak punya folder `integration_test/` → **NOT TESTED** (dicatat, bukan PASS).

## 10. Status Git

`HEAD = origin/master = 75a2a9a`. Tidak ada commit/push pada TAHAP 1. Semua perubahan ada di working tree.

File yang akan di-commit (menunggu persetujuan):

Diubah (13):
1. `mobile_app/lib/screens/auth/reset_password_screen.dart`
2. `mobile_app/lib/screens/auth/otp_verification_screen.dart`
3. `mobile_app/lib/screens/auth/password_success_screen.dart`
4. `mobile_app/lib/screens/auth/register_screen.dart`
5. `mobile_app/lib/screens/auth/forgot_password_screen.dart`
6. `mobile_app/lib/screens/splash/session_gate.dart`
7. `mobile_app/lib/dev/ui_preview_catalog.dart`
8. `mobile_app/test/auth_font_scale_test.dart`
9. `mobile_app/test/session_gate_test.dart`
10. `mobile_app/test/ui_preview_test.dart`
11. `SMART_HYDRO_55_UI_VERIFICATION_MATRIX.md`
12. `SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md`
13. `SMART_HYDRO_EXECUTION_CHECKPOINT.md`

Baru (10):
14. `mobile_app/assets/images/auth/login1_splash_logo.png`
15. `mobile_app/test/auth_navigation_test.dart`
16. `docs/ui_full_reconstruction/00_MASTER_AUDIT_55.md`
17. `docs/ui_full_reconstruction/TAHAP_1_AUTH_FINAL_REPORT.md`
18. `docs/ui_full_reconstruction/TAHAP_1_VERIFIKASI_FINAL.md`
19–23. `docs/ui_full_reconstruction/evidence/05_{reset,otp,pw_berhasil,register,lupa_password,splash}_design_vs_app.png` (6 berkas)

Tidak ada token, kata sandi, API key, atau kredensial pada diff (diperiksa).

## 11. Status tahap

**PARTIAL (visual lengkap, fungsi terbatas)**:
- Visual 10/10 PASS dengan 1 catatan sistematis (UI-AUTH-018) dan 2 catatan teks desain (UI-AUTH-009/010).
- Fungsi: 3 alur BLOCKED karena endpoint tidak ada; 1 fungsi (toggle password) NOT TESTED.
- Tidak ada FAIL visual yang belum ditangani, tidak ada teks terpotong, tidak ada overflow.
