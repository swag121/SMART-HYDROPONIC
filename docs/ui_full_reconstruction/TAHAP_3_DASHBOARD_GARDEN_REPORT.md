# TAHAP 3 — RESPONSIVITAS + REKONSTRUKSI BERANDA & KEBUN

Tanggal: 16 Desember 2026, 07:10
HEAD: `30ddcba` (Tahap 1–2). Perubahan Tahap 3 **belum di-commit** (permintaan eksplisit §J).
Tes: `flutter test` **417 lulus** · `flutter analyze` **0 error / 0 warning / 95 info**

## 1. Responsivitas — eksperimen reflow pada satu layar (Registrasi)

Dasar masalah: kanvas absolut (`DesignAt` + `Transform.scale`) tidak bisa mengalir, jadi
(a) di 320 dp seluruh teks mengecil 22%, (b) pada skala teks 1,5× teks tumbuh tetapi kotak
tetap, sehingga deskripsi menabrak input.

Eksperimen: `register_screen.dart` diubah dari kanvas absolut menjadi **Column dalam
`SingleChildScrollView`** dengan jarak antar-blok diambil dari geometri PNG:

| Blok | y desain | y hasil (412 dp) |
|---|---|---|
| Maskot | 32–204 | 32–204 |
| Judul "Selamat Bergabung" | 220 | 220 |
| Subjudul 2 baris | 255 | 256 |
| Label Nama Lengkap | 347 | **347** |
| Kotak Nama Lengkap | 368 | **368** |
| Label Email / kotak | 431 / 452 | **431 / 452** |
| Label Kata Sandi / kotak | 517 / 538 | **517 / 538** |
| Label Ulangi / kotak | 595 / 618 | **595 / 618** |
| Tombol Daftar (h60) | 716 | 716 |
| Footer "Sudah punya akun? Masuk" | 802 (tinta 811) | 810 (tinta) |

Lebar kotak tetap 336 px (padding kiri 28, kanan 48) seperti PNG; `ConstrainedBox(maxWidth: 412)`
membuat layar 320 dp **tidak lagi mengecilkan huruf** — isi mengalir dan dapat digulir, huruf
tetap 17/25 px sesuai desain. Footer diganti `TextButton` (bukan `GestureDetector`) supaya
area ketuknya sah dan lolos hit-test.

Hasil pengujian: Registrasi tanpa overflow pada 320/360/393/412/600 dp × skala 1,0/1,3/1,5
(tes `auth_precision_test.dart`, 60 kombinasi). Deskripsi tidak lagi bertabrakan dengan input
karena posisinya mengikuti arus, bukan koordinat tetap.

**Batas yang saya pertahankan:** 54 layar lain masih memakai kanvas absolut. Reflow hanya
diterapkan pada layar yang terbukti bermasalah (Registrasi), sesuai §B "jangan mengubah
seluruh 55 layar sekaligus".

## 2. Regresi Autentikasi yang ditutup

| ID | Masalah | Perbaikan terukur |
|---|---|---|
| UI-AUTH-011 | Wordmark splash 339 px (desain 352) | `fontSize 62 → 65,1` → **351,7 px**; tinta y 543,2 (desain 541). Sisa: x 30,1 vs desain 23 (7,5 px ke kanan karena desain tidak center sempurna) |
| UI-AUTH-021 | "Ingat saya" & "Lupa password?" −6 px | y 551 → **557** → tinta **557,0** (desain 557) |
| UI-AUTH-023 | Subjudul Registrasi +11 px | jarak judul→subjudul 9 → 0, blok berikutnya 34 → 43 → tinta 261,3/285,3 (desain 259/283) |
| — | Registrasi: label/kotak/footer | y persis desain (tabel §1), footer 810 vs 811 |

Lupa Password (06) dan Password Berhasil (09): setelah audit ulang, semua baris teks sudah
≤4,5 px dari desain; "kecocokan rendah" pada metrik lama berasal dari **ilustrasi dan nilai
contoh** (ikon "Q.", alamat email, angka OTP) yang memang tidak boleh dipalsukan.

## 3. Beranda — audit keadaan (tanpa angka palsu)

Berkas: `lib/screens/dashboard/dashboard_screen.dart` (+ `sensor_service.dart`).

- Semua nilai (pH, nutrisi/TDS, suhu, level air) dibaca dari `GET /sensors/latest`
  (`_latest?.ph`, `_latest?.waterTemp`, …) dan ditampilkan `"--"` bila `null`
  (`_fmt(...)` + `AppColors.inkMuted`), teks "Belum ada data sensor" untuk kartu kosong.
- Status perangkat dari `device.isOnline`; bila offline → `_offlineState()` dengan label
  "Perangkat offline" dan "Terakhir --", bukan angka.
- Tidak ada satu pun angka sensor hardcode (grep literal angka di `dashboard/` = kosong).
- Keadaan yang terverifikasi di emulator: **error/sync-gagal** dan **kosong**. Pada capture
  ini backend menjawab `HTTP-503` untuk permintaan data perangkat, jadi aplikasi menampilkan
  "Gagal menyinkronkan data · Kode: HTTP-503 · Coba Lagi / Hubungi Bantuan" — itu keadaan
  jujur, bukan kegagalan UI. Keadaan **terisi** (desain `Beranda · Kebun Mary.png`) belum
  bisa dibandingkan → **BLOCKED: butuh data perangkat/sensor nyata**.

## 4. Kebun — audit

Berkas: `kebun_saya_screen.dart`, `detail_tanaman_screen.dart`, `tambah_tanaman_screen.dart`.

- Satu CTA "Tambah Tanaman" (perbaikan Tahap 1 tetap berlaku: tombol bawah hanya bila
  daftar tidak kosong). Capture `kebun saya 2` (kosong): 8/10 baris cocok, dy rata **1,3 px**.
- Filter 3 pil (`Semua`, `Siap Panen`, `Perlu Perhatian`) dan pencarian bekerja pada baris
  hasil `PlantService.list(status: 'aktif')`; tanpa data → 0 tanaman, tetap kosong.
- Tambah Tanaman: 15/22 baris cocok, dy rata 3,7 px; estimasi panen dihitung, tidak ada
  tanaman contoh yang dibuat.
- Detail Tanaman tanpa argumen menampilkan "Belum ada tanaman / Tanaman belum dipilih"
  (bukan angka palsu). Keadaan terisi **BLOCKED** (tidak ada tanaman di DB).

## 5. Bukti screenshot

`docs/ui_full_reconstruction/evidence/tahap3/` (kiri = sebelum, kanan = sesudah pada `banding_*`):

| Berkas | Isi |
|---|---|
| `banding_10_register.png` | Registrasi kanvas absolut → reflow; subjudul naik 11 px, semua label/kotak tetap |
| `banding_02_login_1.png` | "Ingat saya" & "Lupa password?" naik 6 px |
| `banding_04_login_1.png` | Wordmark 339 → 351,7 px |
| `banding_35_kebun_saya_2.png` | Kebun kosong (kontrol: tidak berubah, dy 1,3 px) |
| `sesudah_11_beranda_kebun_mary.png` | Beranda keadaan galat sinkron (HTTP-503) — bukti tidak ada angka palsu |
| `sesudah_34_kebun_saya_1.png`, `sesudah_36_...detail_tanaman`, `sesudah_37_...tambah_tanaman` | keadaan tanpa data |
| `app_final.png` | aplikasi setelah dipasang ulang, tanpa FATAL |

## 6. Hasil pengujian

| Perintah | Hasil |
|---|---|
| `flutter analyze lib test` | 0 error, 0 warning, 95 info (`deprecated_member_use`) |
| `flutter test` | **417 lulus**, 0 gagal |
| Matriks responsif galeri (51 layar × 5 lebar × 3 skala) | 765/765 |
| Auth 4 layar × 5 lebar × 3 skala | 60/60 (termasuk Registrasi reflow) |
| Emulator | 8 layar dibuka via galeri (02, 04, 10, 11, 34, 35, 36, 37), tiap layar 1 pop kembali |
| Aplikasi | `pm path` ada, `MainActivity` fokus, 0 FATAL / 0 `E/flutter` |

Penyesuaian tes (bukan pelemahan): dua tes lama mengasumsikan Registrasi memakai
`DesignCanvas` (kini reflow) dan memakai `MaterialApp` tanpa `AppTheme` (footer terdorong
keluar layar karena font fallback). Keduanya diubah agar menguji hal yang sama dengan
susunan baru, dan tetap gagal bila ada overflow.

## 7. Bug yang masih terbuka

| ID | Layar | Sisa |
|---|---|---|
| UI-SCALE-002 | 54 layar non-Registrasi | kanvas absolut: di 320 dp turun-skala 0,777; teks 1,5× bisa menabrak karena kotak tetap |
| UI-AUTH-020 | Registrasi | hint di kotak kosong menduplikasi label (desain menampilkan nilai terisi) |
| UI-AUTH-022 | Splash | wordmark x 30,1 vs desain 23 (7,5 px) |
| UI-AUTH-019 | Buat Password Baru | deskripsi 3 baris pada skala 1,5× (kanvas absolut, belum direflow) |
| UI-DATA-001 | 11, 34, 36 | keadaan terisi belum bisa dibandingkan: `HTTP-503` dari backend, tidak ada perangkat/tanaman |
| UI-DEV-004 / UI-NAV-002 | 24, 55 | entri galeri tanpa layar |
| UI-NOTIF-007 / 008 | 39, 42 | daftar +34 px, dialog +344 px |
| API-001 | auth | endpoint OTP/reset/OTA/provisioning belum ada |

## 8. Status fungsi (jujur)

| Fungsi | Status |
|---|---|
| Login, Registrasi, sesi (Sanctum) | berjalan nyata ke backend |
| Beranda memuat perangkat + sensor | kode berjalan, tetapi backend menjawab **HTTP-503** → tampil keadaan galat |
| Kebun list/filter/cari | kode berjalan; 0 tanaman karena data tidak tersedia |
| Tambah Tanaman (POST) | berjalan bila backend sehat; tidak dijalankan (akan mengubah data) |
| Detail Tanaman | butuh tanaman nyata |
| Lupa password / OTP / reset | UI-only (endpoint belum ada) |
| Kontrol pompa | `POST /devices/{id}/control` → 202, hanya masuk antrean; ESP32 belum terintegrasi |

Tidak ada permintaan yang mengubah data nyata selama Tahap 3.

## 9. Status Git

- HEAD tetap `30ddcba`; **belum ada commit/push** untuk Tahap 3 (sesuai §J).
- Berkas Tahap 3 yang berubah: `lib/screens/auth/register_screen.dart` (reflow),
  `lib/screens/splash/session_gate.dart` (wordmark 65,1), `lib/screens/auth/login_screen.dart`
  (y 557), `test/auth_precision_test.dart`, `test/auth_responsive_test.dart`,
  `test/auth_navigation_test.dart`, laporan ini, 3 dokumen pelacak, `evidence/tahap3/`.
- Tidak ada `reset --hard`, `git clean`, force push, atau perubahan backend/MySQL/firmware/PNG.

## 10. Rencana Tahap 4

1. Reflow bertahap layar yang masih bermasalah pada 320 dp & skala 1,5× (prioritas:
   Buat Password Baru → OTP → Lupa Password), memakai pola Registrasi.
2. Beranda & Kebun terisi: butuh backend sehat + data uji; selidiki HTTP-503
   (tanpa mengubah MySQL/Laravel) atau minta izin menyalakan Laragon.
3. Sisa presisi: notifikasi (+34 px), dialog pompa (+344 px), hint/label Registrasi.
4. Beri layar untuk entri 24 (Detail Perangkat) dan 55 (bilah tab).
