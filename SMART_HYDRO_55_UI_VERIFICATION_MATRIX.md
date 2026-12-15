# SMART HYDRO — MATRIKS VERIFIKASI 55 DESAIN UI

Diperbarui: 15 Desember 2026 · HEAD `e9fbd01` · perubahan belum di-commit.

Kolom: PNG → halaman Flutter → cara membuka → status UI → status fungsi → status uji emulator → bukti screenshot → hasil banding visual → bug → kendala.
Status uji: PASS / FAIL / BLOCKED / NOT TESTED. Kelompok 1 (Beranda) dan Kelompok 2 (10 desain Perangkat & Onboarding) sudah diuji di emulator; 43 desain lain belum.

| # | PNG | Halaman Flutter | Cara membuka | UI | Fungsi | Uji | Bukti | Banding visual | Bug | Kendala |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Buat Pw baru.png | Buat Password Baru | Profil → UI Preview (debug) → Autentikasi → Buat Password Baru | selesai | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 2 | login 1.png | Login (varian 1) | Profil → UI Preview (debug) → Autentikasi → Login (varian 1) | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 3 | login.png | Login | Profil → UI Preview (debug) → Autentikasi → Login | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 4 | login-1.png | Login (varian 2) | Profil → UI Preview (debug) → Autentikasi → Login (varian 2) | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 5 | login-2.png | Login (varian 3) | Profil → UI Preview (debug) → Autentikasi → Login (varian 3) | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 6 | Lupa Password.png | Lupa Password | Profil → UI Preview (debug) → Autentikasi → Lupa Password | selesai | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 7 | OTP Lup Pw.png | OTP Lupa Password | Profil → UI Preview (debug) → Autentikasi → OTP Lupa Password | selesai | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 8 | OTP.png | Verifikasi OTP | Profil → UI Preview (debug) → Autentikasi → Verifikasi OTP | selesai | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 9 | Pw berhasil diganti.png | Password Berhasil Diganti | Profil → UI Preview (debug) → Autentikasi → Password Berhasil Diganti | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 10 | register.png | Registrasi | Profil → UI Preview (debug) → Autentikasi → Registrasi | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 11 | Beranda · Kebun Mary.png | Beranda Kebun Mary | Profil → UI Preview (debug) → Beranda → Beranda Kebun Mary | selesai | selesai | PASS | k1_53_syncfail_final.png | kartu 227-626 & judul 177-194 = desain 178-194; catatan krem tidak tampil (tanpa data) | - | kotak catatan krem belum terlihat di pratinjau |
| 12 | Beranda · Kebun Mary-1.png | Beranda Kebun Mary 1 | Profil → UI Preview (debug) → Beranda → Beranda Kebun Mary 1 | selesai | sebagian | PASS | k1_11_mary1.png | seluruh pita y dalam 1-3 px desain | - | - |
| 13 | Beranda · Kebun Mary-2.png | Beranda Kebun Mary 2 | Profil → UI Preview (debug) → Beranda → Beranda Kebun Mary 2 | selesai | sebagian | PASS | k1_52_mary2_final.png | ilustrasi & tombol = desain (lihat laporan) | - | - |
| 14 | beranda 2.png | Beranda (varian 2) | Profil → UI Preview (debug) → Beranda → Beranda (varian 2) | selesai | selesai | PASS | k1_22_loading.png | 7 blok skeleton & teks y761 vs 763 | - | - |
| 15 | beranda.png | Beranda | Profil → UI Preview (debug) → Beranda → Beranda | selesai | selesai | PASS | k1_00_start.png | pita 1-3 px; tombol 591-646/660-716 = desain | - | - |
| 16 | kebun marry.png | Beranda Kebun (terisi) | Profil → UI Preview (debug) → Beranda → Beranda Kebun (terisi) | selesai | sebagian | PASS | k1_23_terisi.png | sapaan/tagline/kartu perangkat = desain; nilai sensor kosong | - | satuan ppm & level air -- (sensor nyata) |
| 17 | kontrol perangkat.png | Kontrol Perangkat | Profil → UI Preview (debug) → Kontrol → Kontrol Perangkat | selesai | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 18 | jadwal perangkat.png | Jadwal Perangkat | Profil → UI Preview (debug) → Jadwal → Jadwal Perangkat | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 19 | tambah jadwal.png | Tambah Jadwal | Profil → UI Preview (debug) → Jadwal → Tambah Jadwal | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 20 | Analisis AI · Kebun Mary.png | Analisis AI | Profil → UI Preview (debug) → Statistik → Analisis AI | selesai | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 21 | laporan panen.png | Laporan Panen | Profil → UI Preview (debug) → Statistik → Laporan Panen | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 22 | riwayat aktifitas.png | Riwayat Aktivitas | Profil → UI Preview (debug) → Statistik → Riwayat Aktivitas | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 23 | detail perangkat bibit.png | Detail Perangkat Bibit | Profil → UI Preview (debug) → Perangkat → Detail Perangkat Bibit | selesai | sebagian | PASS | k2_83_bibit_final.png | kartu 128-286 & 303-440 = desain; catatan 688-714 vs 688-716 | varian offline belum dibedakan; baris Wi-Fi/firmware tetap bisa dibuka saat offline -> diperbaiki: chip status pindah ke x92, sublabel "Perangkat harus online", catatan 2 baris, tombol hapus 3 px | SSID/RSSI/baterai/firmware belum dilaporkan backend
| 24 | detail perangkat.png | Detail Perangkat | Profil → UI Preview (debug) → Perangkat → Detail Perangkat | selesai | sebagian | PASS | k2_11_detail.png | kartu & baris = desain (selisih 1-3 px) | - | nilai jaringan/sinyal/baterai/firmware "Belum dilaporkan"
| 25 | ganti nama perangkat.png | Ganti Nama Perangkat | Profil → UI Preview (debug) → Perangkat → Ganti Nama Perangkat | selesai | selesai | PASS | k2_7_gantinama? (lihat k2_00) | layar penuh; PUT /devices/{id} nyata | - | -
| 26 | hapus perangkat.png | Hapus Perangkat | Profil → UI Preview (debug) → Perangkat → Hapus Perangkat | selesai | selesai | PASS | k2_7_hapus.png | struktur kartu 380-453 & 470-629 cocok | - | DELETE nyata; konfirmasi ganda
| 27 | menejemen perangkat.png | Manajemen Perangkat | Profil → UI Preview (debug) → Perangkat → Manajemen Perangkat | sebagian | selesai | PASS | k2_31_manajemen.png | kartu 299-458 & 476-635 = desain 299-458/475-634; tombol 817 = desain | baris nama kebun hilang -> diperbaiki: kartu: nama/ID/chip/status sebaris; IP pindah kanan-bawah | nama kebun butuh tabel gardens (backend)
| 28 | menejemen perangkat-1.png | Manajemen Perangkat (varian) | Profil → UI Preview (debug) → Perangkat → Manajemen Perangkat (varian) | selesai | selesai | PASS | k2_81_varian_final.png | 1 kartu 299-458; catatan 485-511 vs 475-532 | - | -
| 29 | Pengaturan awal · Hubungkan perangkat.png | Onboarding: Hubungkan Perangkat | Profil → UI Preview (debug) → Perangkat → Onboarding: Hubungkan Perangkat | selesai | sebagian | PASS | k2_7_hubungkan.png | ilustrasi 153-325 vs 153-324; teks 1-7 px | - | sapaan dari akun nyata
| 30 | Pengaturan awal · Kebun siap.png | Onboarding: Kebun Siap | Profil → UI Preview (debug) → Perangkat → Onboarding: Kebun Siap | selesai | sebagian | PASS | k2_7_kebunsiap.png | ilustrasi 153-325 = desain; teks 1-7 px | - | SSID nyata belum ada -> CTA nonaktif
| 31 | Pengaturan awal · Sambungkan Wi-Fi.png | Onboarding: Sambungkan Wi-Fi | Profil → UI Preview (debug) → Perangkat → Onboarding: Sambungkan Wi-Fi | sebagian | sebagian | PASS | k2_41_wifi.png | judul 101-117, hero, kartu 354-560 = desain 354-561 | daftar jaringan tidak ada (butuh provisioning) -> diperbaiki: judul halaman, kartu 207 px, tip 2,4 GHz, label sandi | pemindaian Wi-Fi perangkat + endpoint provisioning belum ada
| 32 | pengaturan sensor.png | Pengaturan Sensor | Profil → UI Preview (debug) → Perangkat → Pengaturan Sensor | selesai | selesai | PASS | k2_7_sensor.png | tiga kartu 160-301/314-455/468-609 = desain | - | PUT /devices/{id}/sensor-settings nyata
| 33 | detail sensor.png | Detail Sensor | Profil → UI Preview (debug) → Sensor → Detail Sensor | selesai | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 34 | kebun saya 1.png | Kebun Saya (isi) | Profil → UI Preview (debug) → Kebun → Kebun Saya (isi) | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 35 | kebun saya 2.png | Kebun Saya (kosong) | Profil → UI Preview (debug) → Kebun → Kebun Saya (kosong) | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 36 | smarthydro_detail_tanaman 1.png | Detail Tanaman | Profil → UI Preview (debug) → Tanaman → Detail Tanaman | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 37 | smarthydro_tambah_tanaman 1.png | Tambah Tanaman | Profil → UI Preview (debug) → Tanaman → Tambah Tanaman | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 38 | detail peringatan.png | Detail Peringatan | Profil → UI Preview (debug) → Notifikasi → Detail Peringatan | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 39 | notifikasi peringatan.png | Notifikasi Peringatan | Profil → UI Preview (debug) → Notifikasi → Notifikasi Peringatan | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 40 | notifikasi.png | Notifikasi | Profil → UI Preview (debug) → Notifikasi → Notifikasi | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 41 | perangkat notifikasi.png | Perangkat Notifikasi | Profil → UI Preview (debug) → Notifikasi → Perangkat Notifikasi | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 42 | peringatan mati pompa iar.png | Peringatan Pompa Mati | Profil → UI Preview (debug) → Notifikasi → Peringatan Pompa Mati | selesai | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 43 | edit foto profile.png | Edit Profil | Profil → UI Preview (debug) → Profil → Edit Profil | selesai | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 44 | ubah pw keamanan akun.png | Ubah Password Keamanan Akun | Profil → UI Preview (debug) → Profil → Ubah Password Keamanan Akun | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 45 | berhasil di ganti.png | Berhasil Diganti | Profil → UI Preview (debug) → Wi-Fi → Berhasil Diganti | selesai | selesai | PASS | - (sudah commit e9fbd01) | layar sukses registrasi; nama PNG menyesatkan | - | nama berkas PNG = "Akun berhasil di buat"
| 46 | Ganti Wi-Fi · Berhasil.png | Ganti Wi-Fi: Berhasil | Profil → UI Preview (debug) → Wi-Fi → Ganti Wi-Fi: Berhasil | selesai | sebagian | PASS | k3_1_berhasil.png | kartu 222-421 vs 222-427; kartu 448-567 vs 448-568 | - | fixture; bukan hasil koneksi ESP32 nyata
| 47 | Ganti Wi-Fi · Gagal.png | Ganti Wi-Fi: Gagal | Profil → UI Preview (debug) → Wi-Fi → Ganti Wi-Fi: Gagal | selesai | sebagian | PASS | k3_1_gagal.png | kartu 222-421 vs 222-427; kartu 448-573 vs 448-580 | - | fixture; bukan kegagalan perangkat nyata
| 48 | Ganti Wi-Fi · Menghubungkan.png | Ganti Wi-Fi: Menghubungkan | Profil → UI Preview (debug) → Wi-Fi → Ganti Wi-Fi: Menghubungkan | selesai | sebagian | PASS | k3_1_menghubungkan.png | kartu 222-473 vs 222-474; kartu 495-608 vs 495-615 | - | state progres; hanya dipakai setelah provisioning nyata
| 49 | ganti wifi.png | Ganti Wi-Fi | Profil → UI Preview (debug) → Wi-Fi → Ganti Wi-Fi | sebagian | sebagian | PASS | k3_11_gantiwifi_final.png | kartu 128-200 vs 128-201; kolom sandi 608-656 vs 608-657; Batal 894-907 vs 895-906 | field sandi tak terlihat, tombol "Hubungkan" tanpa label PNG, tidak ada Batal -> diperbaiki: field putih bergaris, label "Sambungkan ke Wi-Fi", Batal ditambah | daftar SSID kosong; tombol abu-abu sampai endpoint provisioning ada
| 50 | update fimware.png | Update Firmware | Profil → UI Preview (debug) → Firmware → Update Firmware | sebagian | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 51 | Update Firmware · Berhasil.png | Firmware: Berhasil | Profil → UI Preview (debug) → Firmware → Firmware: Berhasil | selesai | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 52 | Update Firmware · Gagal.png | Firmware: Gagal | Profil → UI Preview (debug) → Firmware → Firmware: Gagal | selesai | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 53 | Update Firmware · Memperbarui.png | Firmware: Memperbarui | Profil → UI Preview (debug) → Firmware → Firmware: Memperbarui | selesai | sebagian | NOT TESTED | - | - | - | belum diuji di emulator |
| 54 | panduan & bantuan.png | Panduan dan Bantuan | Profil → UI Preview (debug) → Bantuan → Panduan dan Bantuan | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
| 55 | Bottom navigation.png | Navigasi 5 tab | Profil → UI Preview (debug) → Navigasi → Navigasi 5 tab | selesai | selesai | NOT TESTED | - | - | - | belum diuji di emulator |
