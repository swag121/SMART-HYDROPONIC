# TAHAP UI — KELOMPOK 1 (BERANDA) — LAPORAN FINAL

Tanggal: 15 Desember 2026 · HEAD `e9fbd01` · Perubahan **belum di-commit**.
Desain acuan: `D:\SMARTHYDROPONIK\hydroponik_design\iot` (55 PNG, tidak diubah).

---

## 1. Cakupan

Enam desain Beranda: `Beranda · Kebun Mary.png`, `-1`, `-2`, `beranda 2.png`,
`beranda.png`, `kebun marry.png`. Metode: ukur PNG (piksel + OCR per kata),
bandingkan dengan kode, perbaiki selisih, uji widget, lalu uji nyata di emulator
`emulator-5554` lewat galeri **UI Preview (debug)** (layar Flutter asli, bukan gambar).

## 2. Selisih yang ditemukan dan diperbaiki

| PNG | Selisih sebelum | Perbaikan |
|---|---|---|
| `kebun marry.png` (terisi) | sapaan masih "Selamat datang" (desain "Selamat pagi, Mary"); tagline "Kebun kecil tumbuh bersama." belum ada; kartu perangkat menampilkan nama+IP (desain: "SmartHydro" / "Terhubung <kebun>" / "Siap menerima pengaturan") | `sapaanBeranda()` (pagi/siang/sore/malam + nama sesi), tagline y112, tiga baris kartu sesuai desain |
| `Beranda · Kebun Mary.png` (gagal sinkron) | tidak ada kartu putih (desain y227-626), tidak ada ilustrasi (150..261 x 271..382), chip kode tidak ada (desain kotak #F3F1EA y491-516), tombol 545 vs 539, catatan tidak berkotak krem (647-702), baris pH tambahan di y702 | kartu putih, ilustrasi hasil potong PNG, chip kode, tombol 539/49, kotak catatan krem + warna teks #7A4B05, baris pH dihapus (PNG tidak punya) |
| `Beranda · Kebun Mary-2.png` (tanpa internet) | tidak ada ilustrasi besar (desain 128..283 x 152..307) | ilustrasi hasil potong PNG pada kotak yang sama |
| `beranda 2.png` (memuat) | hanya judul + teks tengah; desain punya 7 blok skeleton + teks "Memuat data kebun," di y763 | 7 blok skeleton (`AppColors.skeleton`) pada pita terukur + teks y763 |
| `beranda.png` (kosong) | sudah sesuai (pita 1-3 px) | tidak diubah |

Ilustrasi diambil dari PNG resmi (`tools`: PIL crop) dan disimpan sebagai aset
`assets/images/dashboard/illus_no_internet.png` (155x155) dan
`illus_sync_failed.png` (112x112). Latar potongan sama dengan latar layar/kartu,
jadi menyatu tanpa edit warna. PNG sumber tidak diubah.

## 3. Perbaikan katalog UI Preview (bukan sekadar label)

- `Beranda · Kebun Mary.png` → builder baru `syncFailedDashboardPreview` (503 nyata).
  Sebelumnya memakai layar nyata sehingga selalu tampil keadaan kosong.
- `beranda 2.png` → `loadingDashboardPreview` (permintaan yang tidak selesai).
- `kebun marry.png` → `onlineDashboardPreview` + nama "Mary" (sebelumnya layar kosong).
- Status: UI **49 selesai / 6 sebagian / 0 belum** (naik 1: `kebun marry.png` saja).
  Fungsi tetap **30 / 25 / 0** — nilai sensor dan kontrol tetap butuh ESP32.

## 4. Penyelarasan data (tidak dipalsukan)

- Tube "Nutrisi": desain menampilkan `1.8 mS/cm`; backend menyimpan TDS dalam ppm.
  Label tetap nilai TDS nyata + `ppm`. Mengubah ke mS/cm berarti konversi/angka
  turunan, jadi tidak dilakukan; dicatat sebagai perbedaan data, bukan layout.
- "Level air": desain `78`; tidak ada sensor level di perangkat keras, jadi `--`.
- Greeting memakai jam perangkat: pada 09:30 tampil "Selamat pagi", saat uji 14:05
  tampil "Selamat siang" — perilaku benar, bukan selisih desain.

## 5. Bukti di emulator (layar Flutter asli)

| Keadaan | Screenshot | Hasil banding pita (aplikasi vs PNG) |
|---|---|---|
| kosong | `visual_check/k1_00_start.png` | 1-3 px (tombol 591-646 / 660-716 = desain) |
| memuat | `visual_check/k1_22_loading.png` | 7 blok = desain (82-101 … 688-745), teks 760-772 vs 763-770 |
| perangkat offline | `visual_check/k1_11_mary1.png` | 1-3 px (pita 196-293, 309-438, 455-546, 563-702) |
| tanpa internet | `visual_check/k1_52_mary2_final.png` | ilustrasi 152-306 x129-282 = desain 152-307 x128-283; tombol 428-478 = 428-477 |
| gagal sinkron | `visual_check/k1_53_syncfail_final.png` | kartu 227-626 = desain; judul 177-194 vs 178-194 |
| terisi | `visual_check/k1_23_terisi.png` | sapaan y?≈48, nama 71, tagline 110, kartu air 154-…, kartu perangkat 753/774/790 = 754/775/791 |

Catatan: pada "gagal sinkron" kotak catatan krem belum tampil di pratinjau karena
pratinjau tidak punya data tersimpan (syarat `punyaData`). Di pemakaian nyata
(refresh gagal setelah data ada) kotak itu muncul — belum terverifikasi mata.

## 6. Pengujian

- `flutter analyze lib test` → **89 info, 0 error, 0 warning** (semua info lama).
- `flutter test` → **275 lulus, 0 gagal** (dari 272; +3 tes Beranda).
- Tes baru: `sapaanBeranda()` 4 rentang waktu + tanpa nama; beranda terisi
  (sapaan, tagline, "SmartHydro"/"Terhubung Kebun Mary"/"Siap menerima pengaturan");
  keadaan memuat menampilkan "Memuat data kebun,".
- Tes yang disesuaikan karena perilaku memang berubah: teks kartu perangkat
  ("Terhubung" → "Terhubung <nama>") dan layar gagal-sinkron tidak lagi
  menampilkan angka sensor lama (sesuai PNG).
- Tidak ada overflow: dirender pada 320/360/412/600 px (tes lama tetap lulus).

## 7. Yang belum / kendala

1. Kotak catatan krem pada layar gagal-sinkron belum terlihat langsung di emulator.
2. Selisih vertikal sisa 1-3 px pada beberapa teks (skala kanvas 412→1080).
3. Katalog masih 6 desain "sebagian" (Perangkat 4, Wi-Fi 3, Firmware 2, Auth 0 — lihat matriks).
4. Status bar: kanvas aplikasi memuat status bar desain; perangkat emulator tetap
   menggambar status bar sistem di atasnya (perbedaan 1 baris piksel, disengaja).
5. Fungsi Beranda yang butuh perangkat nyata (nilai sensor, kontrol pompa/lampu)
   tetap "sebagian" dan **tidak** dinaikkan.

## 8. Berhenti di sini

Kelompok 1 selesai dan teruji; Kelompok 2 (Perangkat & Onboarding) belum disentuh.
Menunggu persetujuan sebelum commit dan sebelum lanjut Kelompok 2.
