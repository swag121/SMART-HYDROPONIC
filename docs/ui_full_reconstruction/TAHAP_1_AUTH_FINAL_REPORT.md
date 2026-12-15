# TAHAP 1 — AUTENTIKASI: LAPORAN FINAL

Tanggal: 15 Desember 2026, 19:55
Commit awal: `75a2a9a` (= origin/master)
Commit akhir: **belum ada commit** (menunggu persetujuan)

## 1. Ringkasan 10 desain Autentikasi

| ID | PNG | Visual | Bukti ukur | Selisih tersisa |
|---|---|---|---|---|
| UI-AUTH-01 | Buat Pw baru.png | **PASS** | `t2_reset.png` vs PNG | judul 0/0/0 px (y393 x76 w260); body 2 baris ✓; sisa label kolom +4/+5 px |
| UI-AUTH-02 | login 1.png | **PASS** (dari TAHAP 0, tidak diubah) | `g5_login_final.png` | hint +3 px, tombol sosial +4 px |
| UI-AUTH-03 | login.png | **PASS (frame kosong)** | 412×917, 1 warna `#0C5A2E` | tidak ada UI |
| UI-AUTH-04 | login-1.png | **PASS (sebagian)** | `t7_splash.png` | logo 0 px; wordmark +15 x, −14 lebar, +7 tinggi |
| UI-AUTH-05 | login-2.png | **PASS (frame kosong)** | 412×917, 1 warna `#F1EFE8` | tidak ada UI |
| UI-AUTH-06 | Lupa Password.png | **PASS** | `t2_forgot.png` | judul −4 lebar, body −13 lebar (pemenggalan) |
| UI-AUTH-07 | OTP Lup Pw.png | **PASS (identik OTP.png)** | ukur pita PNG | tidak ada beda desain |
| UI-AUTH-08 | OTP.png | **PASS** | `t2_otp.png` | subjudul baris 2 −76 lebar (teks beda), resend −5 |
| UI-AUTH-09 | Pw berhasil diganti.png | **PASS** | `t2_pwok.png` | body −8 lebar, tombol −2 y |
| UI-AUTH-10 | register.png | **PASS** | `t2_register.png` | subjudul baris 2 +100 lebar (teks beda), elemen bawah −2/−3 |

- Visual **PASS: 10** (2 di antaranya frame kosong, 1 splash dengan sisa wordmark).
- Visual **FAIL: 0** · **BLOCKED: 0** · **NOT TESTED: 0**.
- Status tahap: **PARTIAL** — lihat bagian 8 (fungsi/API).

## 2. Bug UI-AUTH yang ditutup

| ID | Penyebab | File | Perubahan | Tes regresi | Bukti |
|---|---|---|---|---|---|
| UI-AUTH-001 | Kotak judul di `y:390` tapi tinta desain mulai 393; judul juga kurang 8 px lebar | `reset_password_screen.dart` | `y 390 → 385`, `fontSize 28 → 29` | `auth_font_scale`, `auth_responsive` | sebelum y398 w252 → sesudah y393 w260 = PNG |
| UI-AUTH-001b | Deskripsi 2 baris dipotong kotak `height: 34` (2 baris butuh ~44) | `reset_password_screen.dart` | `height 34 → 46`, `y 434 → 431` | idem | 2 baris muncul: 435-450 & 457-472 vs PNG 435-451 & 460-475 |
| UI-AUTH-002 | Judul OTP 6 px lebih sempit (178 vs 184) | `otp_verification_screen.dart` | `fontSize 28 → 29`, `y 354 → 352` | idem | y360-383 x113 w186 vs PNG 184 |
| UI-AUTH-003 | Teks isi dikunci `maxLines: 1` sehingga 1 baris, desain 2 baris | `password_success_screen.dart` | kotak `412×18 → 200×40` di x106, `maxLines` dihapus, `height 1.6` | idem | 2 baris 501-511 & 523-533 vs PNG 500-512 & 523-535 |
| UI-AUTH-004a | Kotak teks judul/subjudul `x40 w312`, desain memakai pita tinta x31-362 (kotak setara x20 w353) | `register_screen.dart` | `x40 w312 → x20 w353` (judul + subjudul) | idem | judul w227 vs 226; subjudul baris 1 w339 vs 332 |
| UI-AUTH-004b | Footer berada 12 px terlalu kanan (x98 vs 87) | `register_screen.dart` | kotak footer `x 28 → 16` | idem | footer x86 w196 vs PNG x87 w194 |
| UI-AUTH-004c | Judul 2 px terlalu rendah | `register_screen.dart` | `y 222 → 220` | idem | judul y227 vs 228 |
| UI-AUTH-005 | `login.png` & `login-2.png` (frame kosong) ditandai "selesai" dan membuka LoginScreen | `lib/dev/ui_preview_catalog.dart` | `ui/fungsi → belum`, `builder → null`, catatan alasan | `ui_preview_test` (hitungan 52/3/0 → 50/3/2; 53 layar → 51) | header galeri: "UI: 50 selesai, 3 sebagian, 2 belum" |
| UI-AUTH-006 | `OTP Lup Pw.png` diperlakukan seperti layar terpisah | `ui_preview_catalog.dart` | catatan: PNG identik `OTP.png`; layar OTP dipakai untuk keduanya | `ui_preview_test` | pita tinta kedua PNG sama |
| UI-AUTH-007 | `login-1.png` dipetakan ke LoginScreen padahal splash | `session_gate.dart`, `ui_preview_catalog.dart` | `SplashBrandView` baru (bg `#0C5A2E`, logo 254×197 y319, wordmark y523) dipakai `SessionGate` + galeri; entri katalog → "Splash" | `session_gate_test` (wordmark + AssetImage saat sesi diperiksa) | `t7_splash.png`: logo 319-515 x69 w254 = PNG |
| UI-AUTH-008 | Kotak OTP tidak terdeteksi karena ambang kontras; ukurannya tidak diketahui | (pengukuran) | ambang 45 pada latar `#F1EFE8`; kotak terukur 474-528 x14 w382 | `auth_font_scale` | PNG 474-530 x15 w380 → selisih ≤2 px |

## 3. Bug yang masih terbuka

| ID | Isi | Status |
|---|---|---|
| UI-AUTH-009 | Subjudul OTP baris 2: aplikasi 159 px vs desain 235 px — **teks aplikasi berbeda** dari teks contoh PNG, bukan ukuran huruf | OPEN (keputusan teks Anda) |
| UI-AUTH-010 | Subjudul Registrasi baris 2: 266 vs 166 px — sebab sama (teks aplikasi vs teks contoh "target olahraga & diet") | OPEN |
| UI-AUTH-011 | Wordmark splash: teks 339×64 di x37 vs desain 353×57 di x22 (desain kemungkinan wordmark vektor, bukan teks) | OPEN |
| UI-AUTH-012 | Label dalam kolom Buat Password Baru +4/+5 px (kartu PNG menyatu label+input sehingga batas tidak dapat diukur terpisah) | OPEN |
| UI-AUTH-013 | `SplashBrandView` tidak muncul saat start: token tidak tersimpan → `restoreSession` selesai tanpa jaringan, frame splash < 1 frame. Bukti = tes widget | OPEN (perilaku, bukan bug visual) |

## 4. Hasil screenshot (viewport 412 dp, emulator 1080×2400 DPR 2,6214)

| Desain | Screenshot | Gabungan desain\|aplikasi |
|---|---|---|
| Buat Pw baru | `visual_check/t2_reset.png` | `evidence/05_reset_design_vs_app.png` |
| login 1 | `visual_check/g5_login_final.png` (TAHAP 0) | `evidence/03_login_1_design_before_after.png` |
| login-1 (splash) | `visual_check/t7_splash.png` | `evidence/05_splash_design_vs_app.png` |
| Lupa Password | `visual_check/t2_forgot.png` | `evidence/05_lupa_password_design_vs_app.png` |
| OTP | `visual_check/t2_otp.png` | `evidence/05_otp_design_vs_app.png` |
| Pw berhasil diganti | `visual_check/t2_pwok.png` | `evidence/05_pw_berhasil_design_vs_app.png` |
| register | `visual_check/t2_register.png` | `evidence/05_register_design_vs_app.png` |
| login.png / login-2.png | analisis warna (1 warna, 377.804 px) | — |

Catatan: screenshot "sebelum" untuk 4 layar yang diperbaiki = `visual_check/g6_*` (kode saat commit `75a2a9a`), "sesudah" = `t2_*`.

## 5. Hasil responsivitas

- `test/auth_font_scale_test.dart`: 6 layar × skala teks **1,0 / 1,3 / 1,5** × lebar **320 / 360 / 393 / 412 / 480 / 600** dp = **108 tes lulus**.
- `test/auth_responsive_test.dart`: 320 / 360 / 393 / 412 dp, keyboard terbuka — lulus.
- Tidak ada RenderFlex overflow; `takeException()` null di seluruh kombinasi.
- Keyboard: `DesignCanvas` menambah padding `viewInsets.bottom` sehingga field terakhir tetap terjangkau (diuji `auth_responsive_test`).

## 6. Hasil navigasi (`test/auth_navigation_test.dart`, 4 tes baru)

1. Login → tautan "Daftar" membuka Registrasi ✓
2. Login → "Lupa password?" membuka Lupa Password ✓
3. Registrasi → "Masuk" kembali ke layar sebelumnya ✓
4. OTP → tombol kembali menutup layar ✓

## 7. Hasil fungsi & API

| Fungsi | Status | Bukti |
|---|---|---|
| Login (POST /api/auth/login) | PASS (endpoint hidup, 422 tanpa kredensial) | TAHAP 0 |
| Registrasi (POST /api/auth/register) | PASS (endpoint ada, divalidasi tes) | `password_validation_test`, `register_success_flow_test` |
| Ingat saya + email tersimpan | PASS | `login_remember_email_test` |
| Navigasi Login/Registrasi/Lupa/OTP | PASS | `auth_navigation_test` |
| Tampilkan/sembunyikan password | NOT TESTED | tidak ada tes; kode ada |
| Lupa password (kirim email) | **BLOCKED** | tidak ada endpoint di `routes/api.php` |
| OTP kirim/verifikasi/resend | **BLOCKED** | tidak ada endpoint |
| Reset password (simpan kata sandi baru) | **BLOCKED** | tidak ada endpoint; layar menampilkan `BackendNotice` |
| Server offline | PASS (pesan dibedakan koneksi vs HTTP 4xx/5xx) | `session_gate_test` |
| Logout | PASS (dari TAHAP 0, `/api/auth/logout` ada) | `auth_service_test` |

## 8. Status tahap

**PARTIAL**, bukan VERIFIED: visual 10/10 PASS tetapi 3 fungsi Autentikasi BLOCKED oleh endpoint yang belum ada (lupa password, OTP, reset). Tidak ada FAIL dan tidak ada NOT TESTED pada visual.

## 9. Flutter analyze / test

- `flutter analyze lib test`: **0 error, 0 warning** (94 info `deprecated_member_use`, sudah ada sebelum TAHAP 1).
- `flutter test`: **410 tes lulus** (sebelumnya 369; +108−72 font-scale, +4 navigasi, +1 splash).
- Integration test: tidak ada folder `integration_test/` di repo → **NOT TESTED**.

## 10. File diubah / dibuat

Diubah:
- `mobile_app/lib/screens/auth/reset_password_screen.dart`
- `mobile_app/lib/screens/auth/otp_verification_screen.dart`
- `mobile_app/lib/screens/auth/password_success_screen.dart`
- `mobile_app/lib/screens/auth/register_screen.dart`
- `mobile_app/lib/screens/splash/session_gate.dart`
- `mobile_app/lib/dev/ui_preview_catalog.dart`
- `mobile_app/test/auth_font_scale_test.dart`
- `mobile_app/test/session_gate_test.dart`
- `mobile_app/test/ui_preview_test.dart`
- `SMART_HYDRO_55_UI_VERIFICATION_MATRIX.md`, `SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md`, `SMART_HYDRO_EXECUTION_CHECKPOINT.md`
- `docs/ui_full_reconstruction/00_MASTER_AUDIT_55.md` (jika diperbarui)

Dibuat:
- `mobile_app/assets/images/auth/login1_splash_logo.png` (crop 254×197 dari PNG resmi)
- `mobile_app/test/auth_navigation_test.dart`
- `docs/ui_full_reconstruction/TAHAP_1_AUTH_FINAL_REPORT.md` (dokumen ini)
- `docs/ui_full_reconstruction/evidence/05_*.png` (5 gabungan desain\|aplikasi)

## 11. Status Git

`HEAD = origin/master = 75a2a9a`. **Tidak ada commit/push pada TAHAP 1**; seluruh perubahan ada di working tree, siap ditinjau.
