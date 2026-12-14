# TAHAP UI AUTH-1 — LAPORAN

Tanggal: 14 Desember 2026 · Proyek: `D:\SMART-HYDROPONIC` · Desain: `D:\SMARTHYDROPONIK\hydroponik_design\iot` (55 PNG)
HEAD saat laporan ditulis: `4c8da8c` (= origin/master) · Perubahan tahap ini di-commit sebagai commit Auth-1 (pesan: `feat(ui): refine authentication design and separate UI status`).
Batasan yang dipatuhi: tanpa `flutter build`, tanpa `flutter run`, tanpa firmware, tanpa perubahan database/MySQL, tanpa migrasi, tanpa hapus file, tanpa commit/push.

---

## 1. Metode audit 55 desain

1. Semua 55 PNG di-OCR ulang (Windows.Media.Ocr, 953 baris teks terbaca) — bukan membaca nama berkas saja.
2. Teks hasil OCR dicocokkan ke seluruh string di `mobile_app/lib` (`% kata cocok`). Ini indikator keberadaan teks, **bukan bukti layout**; rasio terendah: `register.png` 0,67; 4 varian login tidak menghasilkan baris OCR sehingga dinilai dari struktur kode + tangkapan layar arsip.
3. Setiap layar diperiksa elemennya di kode (judul, label field, CTA, state kosong/galat/offline, dialog) dan dibandingkan dengan daftar elemen PNG pada audit B11 yang sudah diukur (delta piksel per elemen).
4. Keterbatasan jujur: **pemeriksaan visual dengan mata tidak bisa saya lakukan di sesi ini** — layanan analisis gambar gagal koneksi. Karena itu status "UI selesai" berarti *semua elemen/teks PNG ada dan tidak ada state yang hilang*, bukan jaminan piksel identik. Verifikasi visual akhir tetap butuh sesi emulator.

---

## 2. Status UI dan status fungsi sekarang terpisah

Sebelumnya satu kolom "status" mencampur tampilan dan fungsi, sehingga 23 desain ikut turun karena ESP32 belum ada. Sekarang `PreviewEntry` punya dua kolom:

- `ui` = kesesuaian PNG + kelengkapan elemen + responsivitas (setiap layar berbuilder dirender 412×915 tanpa exception; layar yang punya tes ukuran juga diuji 320–600 px).
- `fungsi` = navigasi + backend + hardware.

| Ukuran | Hasil |
|---|---|
| UI selesai | **45** |
| UI sebagian | **8** |
| UI belum | **2** |
| Fungsi selesai | **30** |
| Fungsi sebagian | **25** |
| Fungsi belum | **0** |
| Total | **55** |

Konsekuensi yang penting: desain onboarding, Wi-Fi, firmware, dan detail sensor tetap **UI selesai** walau fungsinya menunggu perangkat. Sebaliknya `kebun marry`, `Beranda · Kebun Mary`, `menejemen perangkat`, `ganti wifi`, dan `update fimware` **tidak boleh** disebut selesai karena elemen/teks PNG belum ada — bukan karena hardware.

---

## 3. Daftar 55 desain (UI vs fungsi)

**Autentikasi**

| Berkas | UI | Fungsi |
|---|---|---|
| Buat Pw baru.png | selesai | sebagian |
| login 1.png | selesai | selesai |
| login.png | selesai | selesai |
| login-1.png | selesai | selesai |
| login-2.png | selesai | selesai |
| Lupa Password.png | selesai | sebagian |
| OTP Lup Pw.png | selesai | sebagian |
| OTP.png | selesai | sebagian |
| Pw berhasil diganti.png | selesai | selesai |
| register.png | selesai | selesai |

**Beranda**

| Berkas | UI | Fungsi |
|---|---|---|
| Beranda · Kebun Mary.png | sebagian | selesai |
| Beranda · Kebun Mary-1.png | belum | sebagian |
| Beranda · Kebun Mary-2.png | belum | sebagian |
| beranda 2.png | selesai | selesai |
| beranda.png | selesai | selesai |
| kebun marry.png | sebagian | sebagian |

**Kontrol**

| Berkas | UI | Fungsi |
|---|---|---|
| kontrol perangkat.png | selesai | sebagian |

**Jadwal**

| Berkas | UI | Fungsi |
|---|---|---|
| jadwal perangkat.png | selesai | selesai |
| tambah jadwal.png | selesai | selesai |

**Statistik**

| Berkas | UI | Fungsi |
|---|---|---|
| Analisis AI · Kebun Mary.png | selesai | sebagian |
| laporan panen.png | selesai | selesai |
| riwayat aktifitas.png | selesai | selesai |

**Perangkat**

| Berkas | UI | Fungsi |
|---|---|---|
| detail perangkat bibit.png | sebagian | sebagian |
| detail perangkat.png | selesai | sebagian |
| ganti nama perangkat.png | selesai | selesai |
| hapus perangkat.png | selesai | selesai |
| menejemen perangkat.png | sebagian | selesai |
| menejemen perangkat-1.png | sebagian | selesai |
| Pengaturan awal · Hubungkan perangkat.png | selesai | sebagian |
| Pengaturan awal · Kebun siap.png | selesai | sebagian |
| Pengaturan awal · Sambungkan Wi-Fi.png | sebagian | sebagian |
| pengaturan sensor.png | selesai | selesai |

**Sensor**

| Berkas | UI | Fungsi |
|---|---|---|
| detail sensor.png | selesai | sebagian |

**Kebun**

| Berkas | UI | Fungsi |
|---|---|---|
| kebun saya 1.png | selesai | selesai |
| kebun saya 2.png | selesai | selesai |

**Tanaman**

| Berkas | UI | Fungsi |
|---|---|---|
| smarthydro_detail_tanaman 1.png | selesai | selesai |
| smarthydro_tambah_tanaman 1.png | selesai | selesai |

**Notifikasi**

| Berkas | UI | Fungsi |
|---|---|---|
| detail peringatan.png | selesai | selesai |
| notifikasi peringatan.png | selesai | selesai |
| notifikasi.png | selesai | selesai |
| perangkat notifikasi.png | selesai | selesai |
| peringatan mati pompa iar.png | selesai | sebagian |

**Profil**

| Berkas | UI | Fungsi |
|---|---|---|
| edit foto profile.png | selesai | sebagian |
| ubah pw keamanan akun.png | selesai | selesai |

**Wi-Fi**

| Berkas | UI | Fungsi |
|---|---|---|
| berhasil di ganti.png | selesai | selesai |
| Ganti Wi-Fi · Berhasil.png | selesai | sebagian |
| Ganti Wi-Fi · Gagal.png | selesai | sebagian |
| Ganti Wi-Fi · Menghubungkan.png | selesai | sebagian |
| ganti wifi.png | sebagian | sebagian |

**Firmware**

| Berkas | UI | Fungsi |
|---|---|---|
| update fimware.png | sebagian | sebagian |
| Update Firmware · Berhasil.png | selesai | sebagian |
| Update Firmware · Gagal.png | selesai | sebagian |
| Update Firmware · Memperbarui.png | selesai | sebagian |

**Bantuan**

| Berkas | UI | Fungsi |
|---|---|---|
| panduan & bantuan.png | selesai | selesai |

**Navigasi**

| Berkas | UI | Fungsi |
|---|---|---|
| Bottom navigation.png | selesai | selesai |

---

## 4. Yang masih menahan status UI (10 berkas)

| Berkas | UI | Bukti selisih | Perbaikan yang dibutuhkan |
|---|---|---|---|
| `Beranda · Kebun Mary.png` | sebagian | layar hanya "Gagal menyinkronkan data" + "Coba Lagi"; PNG juga punya "Kode: SYNC-504", "Hubungi Bantuan", "Menampilkan data tersimpan", "Terakhir sinkron hari ini, 14:20" | tambah 4 elemen state gagal sinkron |
| `Beranda · Kebun Mary-1.png` | belum | PNG: banner "Perangkat offline", "Terputus sejak 14:20. Data yang tampil belum diperbarui.", "Periksa Koneksi", Level air 78%, catatan kontrol | bangun state offline (nilai sensor tetap andalkan data nyata / "--") |
| `Beranda · Kebun Mary-2.png` | belum | PNG: "Tidak ada koneksi internet", 3 langkah pemulihan, "Coba Lagi", "Menunggu koneksi...", status Offline | bangun layar tanpa-internet |
| `kebun marry.png` | sebagian | PNG: "Selamat pagi, Mary", tagline "Kebun kecil tumbuh bersama", Nutrisi **1.8 mS/cm**, Level air **78**, "Terhubung Rumah Mary", "Siap menerima pengaturan"; layar: "Selamat datang", ppm, Level air `--` | samakan greeting/tagline/satuan; nilai sensor tidak dipalsukan |
| `detail perangkat bibit.png` | sebagian | tidak ada builder; varian 4,1% dari detail perangkat (state offline + nama bibit) | tambah state "bibit"/offline pada layar induk |
| `menejemen perangkat.png`, `-1` | sebagian | PNG punya baris judul "Kebun Mary" di atas daftar; layar tidak (tabel `gardens` belum ada) | tambah header kebun (butuh sumber nama kebun) |
| `Pengaturan awal · Sambungkan Wi-Fi.png` | sebagian | PNG menampilkan 3 baris jaringan + "Pindai ulang"; layar hanya "Daftar jaringan belum tersedia" | render daftar jaringan (boleh state kosong yang jujur, tanpa SSID karangan) |
| `ganti wifi.png` | sebagian | PNG: daftar jaringan, tombol "Sambungkan ke Wi-Fi"; layar: placeholder + tombol "Hubungkan" | paritas CTA + kerangka daftar |
| `update fimware.png` | sebagian | PNG: tombol "Update firmware"; layar: "Perbarui sekarang" | ganti label CTA |

Prioritas Anda (Login, Registrasi, Beranda offline, Beranda tanpa internet, Beranda gagal sinkron) sudah terpotong dua: Login selesai di tahap ini; sisanya masuk tahap berikutnya.

---

## 5. Yang dikerjakan di Auth-1

| Berkas | Perubahan |
|---|---|
| `lib/screens/auth/login_screen.dart` | hint kolom sandi `'Kata Sandi'` → `'Password'` sesuai `login 1.png` |
| `lib/dev/ui_preview_catalog.dart` | `status` diganti `ui` + `fungsi`; 55 entri diberi dua status |
| `lib/screens/preview/ui_preview_gallery_screen.dart` | ringkasan dua baris ("UI: … / Fungsi: …") + dua chip status per baris |
| `test/ui_preview_test.dart` | assert baru 45/8/2 dan 30/25/0, assert pemisahan status, hitungan builder 50 |
| `test/login_remember_email_test.dart` | tes label "Email" & "Password" ada, "Email atau nomor HP" tidak dipakai |
| `test/auth_responsive_test.dart` | tes regresi subjudul registrasi SmartHydro (dan tidak ada copy fitness) |

Keputusan yang diambil sadar:
- **"Email" tidak diubah** menjadi "Email atau nomor HP": backend hanya memverifikasi email. Menampilkan nomor HP akan menjanjikan yang tidak ada.
- **Subjudul registrasi ditambahkan** (keputusan Anda): "Daftar sekarang untuk mulai memantau dan mengelola sistem hidroponik Anda." di band y255-299, 13,5 px, warna `authSubtitle`, 2 baris terpusat — mengikuti posisi glif PNG tanpa mengubah layout lain. Status `register.png` naik ke **selesai**.
- Tidak ada perubahan backend auth, tidak ada data sensor/AI palsu.

---

## 6. Hasil pengujian (dijalankan setelah perubahan)

| Perintah | Hasil |
|---|---|
| `flutter analyze lib test` | **88 info, 0 error, 0 warning** (seluruh info = deprecation `material.dart` yang sudah ada sebelumnya) |
| `flutter test` | **257 lulus** (254 sebelumnya + 2 tes status + 1 tes subjudul registrasi), 0 gagal |
| `flutter build apk` / `flutter run` | **tidak dijalankan** (dilarang) |

---

## 7. Tracker diperbarui

`SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md`:
- Ringkasan sekarang memisahkan **UI 45/8/2** dan **fungsi 30/25/0** (bukan lagi 42/13/0 campur).
- Ditambah tabel "Yang masih menahan status UI (10 berkas)".
- Catatan bahwa kolom status di "Peta 55" = status fungsi, bukan status UI.
- Header: HEAD `4c8da8c`, B12 sudah di-commit; Auth-1 belum.

`SMART_HYDRO_EXECUTION_CHECKPOINT.md`: catatan singkat audit Auth-1 di bagian atas (riwayat lama tidak diubah).

---

## 8. Yang belum dikerjakan / menunggu keputusan

1. ~~Subjudul registrasi~~ — selesai (teks diputuskan, tes regresi ditambahkan).
2. **Beranda offline & tanpa internet** (2 state belum) dan **gagal sinkron** (4 elemen) — prioritas berikutnya, butuh keputusan sumber kebenaran "offline": status perangkat dari server (nyata) dan bukan timer lokal.
3. **Daftar jaringan Wi-Fi/onboarding** — boleh dirender sebagai kerangka kosong tanpa SSID karangan; perlu persetujuan gaya.
4. **Header kebun di Manajemen Perangkat** — butuh tabel `gardens`; itu backend, jadi tahan dulu.
5. **Label CTA firmware** ("Update firmware" vs "Perbarui sekarang") — cukup ganti teks, tunggu instruksi.
6. Verifikasi visual akhir di emulator (belum boleh dijalankan).
7. Commit: **belum**, menunggu persetujuan Anda.

---

## 9. Usulan tahap berikutnya: UI Beranda-1

- Halaman: Beranda (state offline + state tanpa internet) dan state gagal sinkron.
- PNG acuan: `Beranda · Kebun Mary-1.png`, `-2.png`, `Beranda · Kebun Mary.png`.
- File: `lib/screens/dashboard/dashboard_screen.dart` (+ string), `test/screen_states_test.dart`.
- Kriteria selesai: elemen OCR PNG ada semua (kecuali nilai sensor yang tetap `--` / data nyata), 4 ukuran tanpa overflow, tes lama tetap hijau.
- Risiko: deteksi offline harus dari `device.status` server; menebak lewat timer lokal akan menampilkan status palsu.
