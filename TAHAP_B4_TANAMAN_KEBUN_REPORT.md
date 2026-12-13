# TAHAP B4 — PENJAGA UI PREVIEW, TANAMAN & KEBUN

Proyek: `D:\SMART-HYDROPONIC` · Flutter: `D:\SMART-HYDROPONIC\mobile_app`
Desain acuan: `D:\SMARTHYDROPONIK\hydroponik_design\iot` (390 px untuk empat
berkas tahap ini) · Tanggal: 13 Desember 2026
Commit dasar: `723ba05` · **Belum ada commit baru.**

---

## 1. TUGAS PERTAMA — MENGAMANKAN UI PREVIEW

### Yang diubah

| Berkas | Perubahan |
|---|---|
| `lib/config/preview_mode.dart` (baru) | Penghitung sesi pratinjau (`PreviewMode.enter/exit/isActive`) |
| `lib/services/api_client.dart` | `_blockInPreview()` dipanggil di awal `post/put/delete`; kelas `PreviewWriteBlocked extends ApiException` |
| `lib/screens/preview/ui_preview_gallery_screen.dart` | `StatefulWidget`; `PreviewMode.enter()` di `initState`, `exit()` di `dispose`; dialog konfirmasi tulis **dihapus**, diganti penjagaan nyata + penjelasan di banner |

### Mengapa bukan sekadar dialog

`ApiClient.post`, `.put`, dan `.delete` memanggil

```dart
void _blockInPreview(String method, String path) {
  if (PreviewMode.isActive) throw PreviewWriteBlocked(method, path);
}
```

sebelum `try` dan sebelum `Uri.parse`, jadi tidak ada satu pun request yang
dibentuk. Galatnya turunan `ApiException`, sehingga layar yang sudah menangani
galat API menampilkan pesan blokir apa adanya, bukan "tidak dapat terhubung".

### Bukti

Tes `test/preview_security_test.dart` (7 lulus), semuanya dengan `MockClient`
yang mencatat request:

| Tes | Hasil |
|---|---|
| POST `/devices/{id}/control`, PUT `/schedules/{id}`, DELETE `/devices/{id}` saat pratinjau | ketiganya `PreviewWriteBlocked`, **daftar request kosong** |
| Pesan blokir | "Mode pratinjau: aksi tulis diblokir (POST /schedules)", bukan galat jaringan |
| GET saat pratinjau | tetap berjalan (1 request tercatat) |
| Setelah `exit()`, POST | kembali normal (1 request tercatat) |
| Dua galeri bersamaan | penghitung tidak pulih terlalu awal |
| Galeri dibuka/ditutup (widget test) | `isActive` true lalu false |
| Layar yang dibuka dari galeri | POST tetap diblokir, request kosong |

Bukti di emulator (bukan hanya tes):

- Di dalam pratinjau, tombol **Simpan Tanaman** menampilkan
  `Mode pratinjau: aksi tulis diblokir (POST /plants)`
  (`design_audit/b4_05_preview_block.png`).
- Di luar pratinjau, tombol yang sama benar-benar mengirim request dan server
  menjawab `404`:
  `Penyimpanan tanaman belum aktif: endpoint POST /plants belum tersedia di
  backend. Data tidak tersimpan.` (`design_audit/b4_07_simpan_nonsim.png`).

Bedanya membuktikan penjagaan hanya aktif di pratinjau dan perilaku aplikasi
normal tidak berubah. Tidak ada perubahan backend untuk ini.

---

## 2. TUGAS KEDUA — TANAMAN DAN KEBUN

### Berkas dibuat

| Berkas | Isi |
|---|---|
| `lib/screens/garden/kebun_saya_screen.dart` | `kebun saya 1.png` + `kebun saya 2.png`: judul, kolom cari, 3 pil filter, kartu tanaman, keadaan kosong, tombol Tambah |
| `lib/screens/garden/tambah_tanaman_screen.dart` | `smarthydro_tambah_tanaman 1.png`: banner, 3 kartu jenis, 4 field, panel estimasi panen, tombol Simpan |
| `lib/screens/garden/detail_tanaman_screen.dart` | `smarthydro_detail_tanaman 1.png`: hero, progres 3 tahap, tabel nutrisi, catatan, riwayat, tombol Tandai Panen |
| `lib/models/plant.dart` | Model `Plant` + turunan `ageInDays`, `daysToHarvest`, `harvestDate` |
| `lib/services/plant_service.dart` | `list()`, `create()`, `markHarvested()` (endpoint belum ada) |
| `lib/utils/format_tanggal.dart` | Tanggal Indonesia ("30 November 2026", "Jan 2027") |
| `assets/images/garden/` | 7 potongan 1:1 dari PNG: `empty_garden.png` 210x210, 3 ikon daun 39x32, 3 thumbnail 117x141 |

### Berkas diubah

| Berkas | Perubahan |
|---|---|
| `lib/widgets/design_canvas.dart` | parameter `width` (default 412); ekspor kebun/tanaman 390 px |
| `lib/widgets/design_kit.dart` | 7 token terukur dari ekspor 390 px (`bgGarden` #F5F5EF, `inkDeep`, `muted`, `paleText`, `hintFaint`, `panelSoft`, `selectedSoft`) |
| `lib/screens/dashboard/dashboard_screen.dart` | **Tambah Tanaman Manual** kini membuka `TambahTanamanScreen` (sebelumnya `_notYetAvailable`) |
| `pubspec.yaml` | `- assets/images/garden/` |

### Geometri terukur (desain → aplikasi, satuan px desain)

Tambah Tanaman (`b4_06`):

| Elemen | PNG | Aplikasi |
|---|---|---|
| Field nama | 366..406 | 366,2..406,6 |
| Field tanggal / lubang | 444..487 | 444,2..487,5 |
| Field posisi rak | 524..566 | 524,0..566,6 |
| Tombol Simpan | 699..747 | 699,0..746,8 |
| Pita bawah | 829..843 | 829,1..843,6 |

Kebun Saya (`b4_03`):

| Elemen | PNG | Aplikasi |
|---|---|---|
| Kolom cari | 102..142 | 101,8..142,6 |
| Pil filter | 157..189 | 157,1..189,6 |
| Ilustrasi kosong | 285..494 | 285..494 (aset 210x210 di x90 y285) |
| Tombol Tambah | 601..646 | 600,9..646,8 |

Detail Tanaman (`b4_04`):

| Elemen | PNG | Aplikasi |
|---|---|---|
| Kartu progres | 258..357 | 257,8..357,5 |
| Kartu nutrisi | 401..539 | 400,8..539,5 |
| Kartu catatan | 582..647 | 582,1..647,5 |
| Kartu riwayat | 686..757 | 686,1..721,9 |
| Tombol Tandai Panen | 775..817 | 774,9..817,6 |

Semua dalam ±1 px terhadap PNG. Diukur dari tangkapan layar dengan pembagi
1080/390 = 2,769.

### Data: apa yang nyata dan apa yang belum

- **Nyata:** pH, TDS, dan suhu air di Detail Tanaman dibaca dari
  `/sensor-readings` (endpoint yang sudah ada). Bila tidak ada pembacaan,
  sel menulis `Belum dilaporkan`; bila ada, `6,2` / `850 ppm` / `29,0 °C`
  dengan penanda `Diperbarui 09:15`. Rentang `5,5 - 6,5`, `800 - 1.200`,
  `20 - 28 °C` adalah target agronomis dari desain, bukan data.
- **Belum:** daftar tanaman, simpan tanaman, panen, dan riwayat perawatan.
  `GET /plants` dan `POST /plants` belum ada. Server menjawab 404 dan layar
  mengatakannya dengan jujur; tidak ada tanaman contoh, tidak ada angka karangan.
- Estimasi panen dihitung dari konstanta jenis (Selada 35, Kangkung 30,
  Pakcoy 30 hari) dan ditandai `*Estimasi` seperti PNG.

### Kontrak API

`docs/API_CONTRACT_PLANTS.md` — tabel `plants` (+ `plant_care_logs` opsional),
8 endpoint, aturan validasi, contoh JSON, pemetaan per layar, rencana 5 langkah
migrasi, dan 3 keputusan yang belum diambil. **Migrasi belum dibuat dan belum
dijalankan.**

---

## 3. TUGAS KETIGA — SINKRONISASI GALERI & TRACKER

| Desain | Sebelum | Sesudah | Alasan |
|---|---|---|---|
| `kebun saya 2.png` (kosong) | Belum | **Selesai** | Layar dibuka sebagai widget asli; keadaan kosong sesuai PNG |
| `kebun saya 1.png` (isi) | Belum | **Sebagian** | Kartu & filter selesai, isinya butuh tabel `plants` |
| `smarthydro_tambah_tanaman 1.png` | Belum | **Sebagian** | Form lengkap; Simpan butuh `POST /plants` |
| `smarthydro_detail_tanaman 1.png` | Belum | **Sebagian** | Layout + nutrisi nyata; identitas tanaman butuh tabel `plants` |

Galeri: **25 selesai / 7 sebagian / 23 belum** (sebelumnya 24/4/27). Keempat
entri kini punya `builder` yang membuka widget sebenarnya; tidak ada lagi
dialog "Belum diimplementasikan" untuk Tanaman/Kebun.

Status tidak dinaikkan demi jumlah: dua layar yang hanya bisa tampil benar
setelah tabel `plants` ada tetap ditandai Sebagian, meski halamannya dapat
dibuka.

Tracker induk diperbarui: tabel ringkasan, 4 baris desain (rute, status,
screenshot, catatan), bagian kebutuhan backend, dan riwayat tahap B4.

---

## 4. PENGUJIAN

| Uji | Hasil |
|---|---|
| `flutter analyze lib test` | **0 error, 0 warning** (58 info deprecation lama) |
| `flutter test` | **199 lulus, 0 gagal** (7 tes keamanan + 8 tes tanaman/kebun + 10 tes galeri) |
| `flutter build apk --debug` | sukses |
| Emulator 1080x2400 @420 | 6 tangkapan layar (lihat bawah) |
| Responsif (tes) | 320x568, 390x844, 412x915, 600x960 untuk 3 layar baru, tanpa overflow |

### Tangkapan layar (`D:\SMART-HYDROPONIC\design_audit\`)

| Berkas | Isi |
|---|---|
| `b4_00_beranda.png` | Beranda setelah galeri ditutup |
| `b4_06_dari_beranda.png` | **Tambah Tanaman Manual** dari Beranda membuka form |
| `b4_03_kebun_kosong.png` | Kebun Saya keadaan kosong + catatan endpoint belum ada |
| `b4_04_detail_tanaman.png` | Detail Tanaman tanpa data tanaman, nutrisi `Belum ada pembacaan` |
| `b4_05_preview_block.png` | Simpan di pratinjau: "aksi tulis diblokir (POST /plants)" |
| `b4_07_simpan_nonsim.png` | Simpan di luar pratinjau: 404 dari server |

Catatan: `b4_01_tambah_tanaman.png` tidak dipakai karena terambil saat papan
ketik masih terbuka; penggantinya `b4_06`.

---

## 5. KEBUTUHAN API

| Kebutuhan | Status |
|---|---|
| `GET /plants` | belum ada → Kebun Saya menampilkan keadaan kosong + catatan |
| `POST /plants` | belum ada → Simpan menampilkan 404 apa adanya |
| `POST /plants/{id}/harvest` | belum ada → Tandai Panen melaporkan endpoint belum tersedia |
| `GET /plants/{id}/care-logs` | belum ada → kartu riwayat menyatakan belum tersimpan |
| `GET /sensor-readings` | **sudah ada** dan dipakai tabel nutrisi |

Rancangan lengkap: `docs/API_CONTRACT_PLANTS.md`.

---

## 6. STATUS GIT

- HEAD `723ba05`, sama dengan `origin/master`. **Tidak ada commit atau push**
  pada tahap ini.
- Tidak ada `git reset --hard`, `clean`, `add .`, atau `push --force`.
- `SensorSetting.php` dan migrasinya tidak disentuh. Tidak ada branch/worktree
  lain yang diubah. Tidak ada perubahan backend.

### Berkas yang akan di-commit (menunggu persetujuan)

Baru:
1. `mobile_app/lib/config/preview_mode.dart`
2. `mobile_app/lib/models/plant.dart`
3. `mobile_app/lib/services/plant_service.dart`
4. `mobile_app/lib/utils/format_tanggal.dart`
5. `mobile_app/lib/screens/garden/kebun_saya_screen.dart`
6. `mobile_app/lib/screens/garden/tambah_tanaman_screen.dart`
7. `mobile_app/lib/screens/garden/detail_tanaman_screen.dart`
8. `mobile_app/assets/images/garden/` (7 PNG)
9. `mobile_app/test/preview_security_test.dart`
10. `mobile_app/test/garden_screens_test.dart`
11. `docs/API_CONTRACT_PLANTS.md`
12. (dari tahap sebelumnya, belum di-commit) `mobile_app/lib/dev/ui_preview_catalog.dart`, `mobile_app/lib/screens/preview/ui_preview_gallery_screen.dart`, `mobile_app/test/ui_preview_test.dart`

Diubah:
13. `mobile_app/lib/services/api_client.dart`
14. `mobile_app/lib/widgets/design_canvas.dart`
15. `mobile_app/lib/widgets/design_kit.dart`
16. `mobile_app/lib/screens/dashboard/dashboard_screen.dart`
17. `mobile_app/lib/screens/settings/profil_hub_screen.dart`
18. `mobile_app/pubspec.yaml`
19. `SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md`

Usulan dua commit terpisah:
- `feat(dev): UI preview gallery + penjagaan tulis di lapisan API (debug only)`
- `feat(garden): Kebun Saya, Tambah Tanaman, Detail Tanaman dari desain resmi`

### Data uji

Untuk tangkapan layar dibuat **satu akun verifikasi sementara**
(`verifikasi.b4@smarthydro.local`), lalu dihapus bersama tokennya. Keadaan akhir:

```
USERS=3  DEVICES=0  SCHEDULES=0  READINGS=0  NOTIFS=0
```

Skrip sementara `backend/tmp_b4_*.php` sudah dihapus. Data aplikasi di emulator
di-`pm clear` agar token akun yang sudah dihapus tidak tertinggal.

---

## 7. DESAIN YANG MASIH BELUM SELESAI (23)

`Analisis AI`, `detail sensor`, `riwayat aktifitas`, `detail perangkat bibit`,
`pengaturan sensor`, 3 layar Pengaturan awal, 5 layar Wi-Fi
(ganti wifi, menghubungkan, berhasil, gagal, berhasil di ganti), 4 layar
Firmware (update, memperbarui, berhasil, gagal), perangkat notifikasi,
detail peringatan, peringatan mati pompa iar, edit foto profil, ubah password
keamanan akun, panduan & bantuan.

Sebagian (7): `laporan panen`, `menejemen perangkat-1`, `ganti nama perangkat`,
`hapus perangkat`, `kebun saya 1`, `tambah tanaman`, `detail tanaman`.

---

## 8. RISIKO YANG TERSISA

1. **Penjagaan pratinjau hanya menutup jalur `ApiClient`.** Bila nanti ada
   service yang memakai `http` langsung tanpa `ApiClient`, jalur itu lolos.
   Saat ini seluruh service memakai `ApiClient` (dicek dengan
   `grep "http\." lib/services`).
2. `PreviewMode` adalah status statis proses; galeri yang ditutup akan
   memulihkannya, tetapi proses yang mati saat galeri terbuka tidak menyimpan
   status apa pun (tidak berbahaya, hanya tidak persisten).
3. Hero Detail Tanaman memakai gradien hijau terukur, **bukan foto** yang ada
   di PNG: foto itu menyatu dengan teks yang tercetak di atasnya, sehingga
   dipotongnya akan menggandakan teks. Ini beda visual terbesar pada layar itu.
4. Font desain tidak tersedia; lebar glyph berbeda ±5-10 % (tinggi dan posisi
   baris tetap cocok).
5. Pita putih bawah Kebun Saya (y829..897) terpotong 27 px di layar 914 dp
   karena kanvas 898 px digulir; tidak memengaruhi elemen lain.
6. Simpan tanaman, panen, dan riwayat belum bisa diuji end-to-end sampai
   migrasi `plants` disetujui.
7. Estimasi hari panen per jenis adalah konstanta klien dan perlu keputusan
   produk (lihat `docs/API_CONTRACT_PLANTS.md` §6).
8. Salah ketik pada PNG ("informasi tenaman") dibetulkan menjadi "tanaman";
   dicatat di sini agar bukan perubahan senyap.
