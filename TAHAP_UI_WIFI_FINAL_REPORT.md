# TAHAP UI — KELOMPOK 3 (WI-FI) — LAPORAN FINAL

Tanggal: 15 Desember 2026 · HEAD `f44f942` (Kelompok 2 sudah di-commit & di-push)
Perubahan Kelompok 3: **belum di-commit** (menunggu persetujuan).
PNG acuan tidak diubah.

---

## 1. Commit Kelompok 2 (Tahap A)

- Commit: **`f44f942`** — `feat(ui): refine device management and onboarding screens`
  (12 berkas, 432 insertions / 64 deletions).
- Push: `ea9acf9..f44f942 HEAD -> master`, tanpa force.
- Verifikasi: `git rev-parse HEAD` = `git ls-remote origin master` =
  `f44f9420354baa5a54532c09683eeee5ab39b5f9`. Tidak ada konflik.
- Yang tidak di-stage: `backup/`, `consolidation/`, `design_audit/`, `startup_run*.log`,
  `tahap3.9.8_*`, `tools/compare_screen.py`, seluruh `visual_check/*.png`.

## 2. Lima PNG Kelompok 3

| PNG | Isi sebenarnya | Status UI | Status fungsi |
|---|---|---|---|
| `berhasil di ganti.png` | layar sukses **registrasi** ("Akun berhasil di buat"), bukan Wi-Fi | selesai (sudah) | selesai |
| `Ganti Wi-Fi · Berhasil.png` | state sukses ganti Wi-Fi | selesai | sebagian (fixture) |
| `Ganti Wi-Fi · Gagal.png` | state gagal | selesai | sebagian (fixture) |
| `Ganti Wi-Fi · Menghubungkan.png` | state progres | selesai | sebagian (fixture) |
| `ganti wifi.png` | form ganti Wi-Fi | **diperbaiki** | sebagian (butuh provisioning) |

Catatan penting: nama berkas `berhasil di ganti.png` menyesatkan — isinya layar
sukses registrasi, dan sudah punya layar + rute (`/register-success`) sejak
tahap Auth. Tidak ada pekerjaan Wi-Fi yang tersembunyi di berkas itu.

## 3. Perbaikan `ganti wifi.png`

Diukur ulang dari PNG (pita y) sebelum disunting:

| Elemen | Sebelum | Sesudah |
|---|---|---|
| Kartu perangkat | y130 h69 | y128 h73 (PNG 128-201) |
| Judul bagian | y224 | y225 |
| Paragraf | y252 | y269 (2 baris, PNG 268-302) |
| "Jaringan saat ini" | teks lepas, tanpa kartu, nilai `--` | kartu hijau muda y320 h61 + ikon, label y330, nilai y348 |
| Kartu daftar jaringan | y400 h166 | y398 h170 (PNG 398-568) |
| Kolom kata sandi | **tidak ada** | label y590, kolom putih bergaris y608 h49 (PNG 608-657), catatan y678 |
| Label tombol | "Hubungkan" | **"Sambungkan ke Wi-Fi"** (PNG), tombol y817 h47 |
| Batal | **tidak ada** | ditambahkan y887, bisa menutup layar |

Kolom sandi sengaja **nonaktif** dengan teks "Pilih jaringan dulu": tidak ada
jaringan yang bisa dipilih, jadi tidak ada SSID yang dikarang dan tidak ada
validasi sandi palsu yang dijalankan. Validasi panjang sandi baru relevan setelah
provisioning ada.

## 4. Bukti emulator (emulator-5554, layar Flutter asli)

| Layar | Screenshot | Hasil banding pita |
|---|---|---|
| Ganti Wi-Fi (form) | `visual_check/k3_11_gantiwifi_final.png` | kartu 128-200 vs 128-201; daftar 398-567 vs 398-568; sandi 608-656 vs 608-657; Batal 894-907 vs 895-906 |
| Berhasil | `visual_check/k3_1_berhasil.png` | kartu 222-421 vs 222-427; 448-567 vs 448-568 |
| Gagal | `visual_check/k3_1_gagal.png` | kartu 222-421 vs 222-427; 448-573 vs 448-580 |
| Menghubungkan | `visual_check/k3_1_menghubungkan.png` | kartu 222-473 vs 222-474; 495-608 vs 495-615 |

Semua dibuka lewat **Profil → UI Preview (debug) → Wi-Fi**. Alur produksi
(`Detail Perangkat → Ganti Wi-Fi`) juga menuju layar yang sama; pratinjau dipakai
karena tidak ada perangkat fisik untuk memicu alur nyata.

Tombol: "Sambungkan ke Wi-Fi" ditekan → tidak ada exception, tetap di layar,
tidak ada klaim berhasil. "Batal" → kembali ke layar sebelumnya.

## 5. Pengujian otomatis

- `flutter analyze lib test` → **0 error, 0 warning** (92 info lama).
- `flutter test` → **288 lulus, 0 gagal** (dari 282).
- Berkas baru `test/wifi_ganti_test.dart` (6 tes): seluruh bagian form tampil,
  tidak ada SSID karangan (`Rumah Mary`/`SmartHome` tidak muncul), tombol sambung
  nonaktif tanpa exception, Batal kembali, dan tanpa overflow di 320/412/600 px.
- State berhasil/gagal/menghubungkan memakai fixture terisolasi
  (`DeviceUpdateStateScreen`), **bukan** hasil koneksi ESP32.

## 6. Status terbaru 55 desain

- UI: **51 selesai / 4 sebagian / 0 belum** (tidak berubah; `ganti wifi.png`
  tetap "sebagian" karena daftar SSID belum bisa dirender).
- Fungsi: **30 selesai / 25 sebagian / 0 belum**.
- Sisa "sebagian": `menejemen perangkat.png` (nama kebun/tabel gardens),
  `ganti wifi.png` + `Pengaturan awal · Sambungkan Wi-Fi.png` (pemindaian Wi-Fi
  perangkat + endpoint provisioning), `update fimware.png` (versi firmware belum
  dilaporkan).

## 7. Kendala integrasi ESP32

1. `GET /devices/{id}/wifi` (pindai) dan `POST /devices/{id}/wifi` (provisioning)
   belum ada di backend; firmware juga belum melaporkan SSID aktif.
2. Tanpa itu, daftar jaringan tidak bisa nyata: layar menampilkan empty state,
   tombol sambung abu-abu, dan state sukses/gagal hanya fixture.
3. Tidak ada klaim "Wi-Fi tersambung" di mana pun; SSID perangkat ditulis
   "SSID belum dilaporkan perangkat".

## 8. Berkas yang diubah (Kelompok 3, belum di-commit)

- `mobile_app/lib/screens/devices/ganti_wifi_screen.dart` (tata letak + kolom sandi + Batal)
- `mobile_app/lib/dev/ui_preview_catalog.dart` (catatan katalog Wi-Fi)
- `mobile_app/test/wifi_ganti_test.dart` (baru)
- `SMART_HYDRO_55_UI_VERIFICATION_MATRIX.md`
- `SMART_HYDRO_MASTER_IMPLEMENTATION_TRACKER.md`
- `SMART_HYDRO_EXECUTION_CHECKPOINT.md`
- `TAHAP_UI_WIFI_FINAL_REPORT.md` (dokumen ini)

## 9. Berhenti di sini

Kelompok 3 selesai pada batas yang bisa dibuktikan tanpa perangkat/endpoint.
Menunggu persetujuan sebelum commit dan sebelum Kelompok 4 (Firmware).
