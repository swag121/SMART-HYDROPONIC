# TAHAP B8 — DETAIL PERANGKAT BIBIT & TIGA DESAIN PENGATURAN AWAL

Tanggal: 13 Des 2026 · HEAD = origin/master = `703b442` (B7 sudah di-push)

## 1. Commit yang diminta (B7 + B7.1)

| Commit | Isi |
|---|---|
| `5cfb8f4` | `fix(api): log network errors in debug mode` — 1 berkas (`api_client.dart`) |
| `703b442` | `feat(device): implement Wi-Fi and firmware UI` — 9 berkas |

- Push `78cc41f..703b442` tanpa force; `git rev-parse HEAD origin/master` keduanya
  `703b442aa6f3090e2c0efe958db84bf0569021a3`.
- Pemeriksaan sebelum commit: 10 berkas, diff 77+/17-, tanpa `.env`/token/kredensial
  (satu-satunya kecocokan kata "password" adalah judul desain di tracker).
- Uji sebelum commit: `flutter analyze` 0 error/0 warning (72 info gaya yang sudah
  ada), `flutter test` 223 lulus, `flutter build apk --debug` sukses.

## 2. Perangkat uji yang sempat dipindahkan

- Bukti: `device 9` dan `user 23 verif.wifi@example.com` dibuat pada detik yang
  sama (`2026-12-13 14:26:00`) melalui token akun itu; bukan perangkat pengguna.
- Tindakan: dikembalikan ke pemilik semula (user 23). Setelah itu aplikasi yang
  sedang login (user 3) memang tidak melihat perangkat, dan itu ditampilkan apa
  adanya ("Belum ada perangkat").

## 3. B8 — yang dikerjakan

### 3.1 Tiga desain Pengaturan Awal (`lib/screens/onboarding/onboarding_screen.dart`)

Satu layar, tiga langkah sesuai PNG resmi:

| Langkah | Isi nyata | Yang dinonaktifkan (jujur) |
|---|---|---|
| 1. Hubungkan perangkat | sapaan memakai nama akun dari `GET /auth/me` ("Halo, muhammad!"), 3 langkah "Sebelum mulai", tombol lanjut benar-benar pindah ke langkah 2 | "Nanti saja" hanya menutup layar |
| 2. Sambungkan Wi-Fi | judul, deskripsi, kartu "Jaringan tersedia", kolom kata sandi | daftar jaringan, "Pindai ulang", kolom sandi, tombol "Sambungkan" — pemindaian dilakukan perangkat dan endpoint provisioning belum ada |
| 3. Kebun siap | tata letak & kartu perangkat | menampilkan "Menunggu perangkat terhubung" dan "Belum terhubung ke jaringan"; "Berhasil terhubung" + SSID hanya muncul bila `connectedSsid` benar-benar ada |

Masuk ke alur aplikasi: **Manajemen Perangkat → + Tambah Perangkat** (sebelumnya
membuka placeholder "Fitur belum tersedia"); rute `/onboarding/device` juga
diarahkan ke layar ini.

### 3.2 Detail Perangkat Bibit — varian duplikat, tidak dibuat ulang

Diukur, bukan dikira: `detail perangkat bibit.png` vs `detail perangkat.png`
hanya berbeda **4,1%** piksel (kartu 130/305/498 vs 128/303/496 — selisih ≤2 px).
Isi yang berbeda hanya teks contoh (Rumah Mary, 24%, v1.2.3) dan badge "Offline",
yang di layar nyata sudah ditampilkan sebagai "Belum dilaporkan" / status server.
Tidak ada data fase tanam di backend, jadi tidak dibuat layar kedua yang identik
(tracker sendiri menandainya "varian/duplikat"). Status: **Sebagian**.

## 4. Tangkapan emulator

| Berkas | Layar | Cara dibuka |
|---|---|---|
| `design_audit/onb1_emu.png` | Pengaturan awal 1/3 | Profil → Manajemen Perangkat → + Tambah Perangkat |
| `design_audit/onb2_emu.png` | Pengaturan awal 2/3 | tombol "Hubungkan perangkat" di langkah 1 |
| `design_audit/onb3_emu.png` | Pengaturan awal 3/3 | UI Preview (langkah 3 hanya tercapai setelah koneksi nyata) |
| `design_audit/onb1_emu_small.png`, dst. | versi 540x1200 untuk OCR |

## 5. Pengukuran terhadap PNG (kanvas 412x921)

| Layar | Desain | Emulator | Selisih |
|---|---|---|---|
| Pengaturan awal 1/3 (kartu "Sebelum mulai") | 532–712 | 537–714 | 5 px / 2 px |
| Pengaturan awal 2/3 (kartu jaringan) | 366–549 | 369–551 | 2–3 px |
| Pengaturan awal 3/3 | kolom isian 541–590 | 540–591 | 1 px |

Beda piksel keseluruhan: 20,0% / 19,9% / 24,8% — berasal dari ilustrasi pengganti
(kotak + ikon, karena belum ada aset ilustrasi resmi), isi jujur tanpa SSID
karangan, dan antialiasing pada skala 2,62x. **Tidak diklaim 1:1.**

## 6. Pengujian

- `flutter analyze lib test`: 0 error, 0 warning.
- `flutter test`: **226 lulus** (223 sebelumnya + 3 tes onboarding).
  - langkah 1 memakai nama akun dan bisa pindah ke langkah 2;
  - langkah 2 tidak menampilkan "Rumah Mary"/"SmartHome";
  - langkah 3 tidak mengaku berhasil tanpa `connectedSsid`.
- `flutter build apk --debug`: sukses, terpasang di emulator 1080x2400.
- Backend tidak berubah → `php artisan test` tidak dijalankan.

## 7. Status UI Preview

`34 selesai / 12 sebagian / 9 belum` (sebelumnya 34/9/12). Tiga entri onboarding
kini punya builder nyata dan `writeAction: false`; tidak ada POST/PUT dari galeri
(`ApiClient._blockInPreview`).

## 8. Status Git

Belum di-commit (menunggu persetujuan). Perubahan B8 di working tree:
`lib/screens/onboarding/onboarding_screen.dart` (baru),
`test/onboarding_test.dart` (baru), `lib/screens/devices/manajemen_perangkat_screen.dart`,
`lib/routes/app_routes.dart`, `lib/dev/ui_preview_catalog.dart`, `test/ui_preview_test.dart`,
tracker, checkpoint, laporan ini.

## 9. Risiko & batasan tersisa

- Ilustrasi pada ketiga desain memakai kotak + ikon Material, bukan aset Figma
  (aset ilustrasi tidak ada di repo/desain ekspor).
- Langkah 2 dan 3 belum bisa dipakai sungguhan sampai `POST /devices/{id}/wifi`
  ada dan ESP32 melaporkan pemindaian jaringan.
- Langkah 3 di emulator dibuka lewat UI Preview; jalur nyatanya baru ada setelah
  provisioning selesai.
- Koreksi laporan B7.1: PNG state `Ganti Wi-Fi · Menghubungkan/Berhasil/Gagal` dan
  `Update Firmware · Memperbarui/Berhasil/Gagal` **ternyata ada** di folder desain
  (sebelumnya saya sebut tidak ada — salah, karena pencarian memakai "wifi" tanpa
  tanda hubung). State itu belum diimplementasikan.
