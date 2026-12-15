# TAHAP UI — KELOMPOK 4 (FIRMWARE) — LAPORAN FINAL

Tanggal: 15 Desember 2026 · HEAD `f948646` (Kelompok 3 sudah di-commit & di-push)
Perubahan Kelompok 4: **belum di-commit** (menunggu persetujuan).
PNG acuan tidak diubah.

---

## 1. Commit Kelompok 3 (Tahap A)

- Commit: **`f948646`** — `feat(ui): refine Wi-Fi setup and connection states`
  (7 berkas, 265 insertions / 28 deletions).
- Push: `f44f942..f948646 HEAD -> master`, tanpa force.
- Verifikasi: `git rev-parse HEAD` = `git ls-remote origin master` =
  `f94864634a4ef7a91116907222a3762d92e0efcd`. Tidak ada konflik, tidak ada
  perubahan asing yang ikut ter-stage.

## 2. Empat PNG Kelompok 4

| PNG | Status UI | Status fungsi |
|---|---|---|
| `update fimware.png` (form) | **selesai** (naik dari sebagian) | sebagian |
| `Update Firmware · Memperbarui.png` | selesai | sebagian (fixture) |
| `Update Firmware · Berhasil.png` | selesai | sebagian (fixture) |
| `Update Firmware · Gagal.png` | selesai | sebagian (fixture) |

## 3. Perbaikan `update fimware.png`

Diukur ulang dari PNG sebelum disunting (pita y + sampel warna):

| Elemen | Sebelum | Sesudah |
|---|---|---|
| Kartu perangkat | y130 h69 | y128 h73 (PNG 128-201) |
| Judul bagian | y224 | y225 |
| Paragraf | y252 | y268 (PNG 268-299) |
| Kartu info | y322 h198, nilai versi di kiri | y320 h202, nilai versi rata kanan (PNG 320-522) |
| Bagian "Sebelum memperbarui" | **tidak ada** | y544 + 3 baris syarat (y570/591/612) dengan ikon centang |
| Baterai | — | **"Baterai belum dilaporkan perangkat"** (bukan 86% karangan) |
| Kotak catatan krem | tidak ada (teks lepas di y884) | kotak `#F8EED8` y646 h61, teks `#A6844B` (warna diukur dari PNG: 248,238,216) |
| Tombol | "Perbarui sekarang", y830 gr abu | **"Update firmware"** y817 h47 (PNG 817-864) |
| Tautan bawah | tidak ada | "Kembali ke detail" y887, berfungsi menutup layar |

Nilai `v1.2.3` / `v1.2.4` pada PNG **tidak** ditampilkan: perangkat belum
melaporkan versi dan server belum punya endpoint OTA, jadi keduanya `--`.
Tombol tetap abu-abu (desain hijau) karena OTA belum bisa dijalankan — perbedaan
ini disengaja dan dicatat, bukan kelalaian.

## 4. Bukti emulator (emulator-5554, layar Flutter asli)

| Layar | Screenshot | Hasil banding pita |
|---|---|---|
| Update Firmware | `visual_check/k4_2_update_final.png` | kartu 320-521 vs 320-522; syarat 543-625 vs 544-628; kotak catatan piksel (248,238,216) = PNG; Kembali 894-907 vs 895-906 |
| Memperbarui | `visual_check/k4_1_memperbarui.png` | judul & langkah sesuai, selisih ≤7 px |
| Berhasil | `visual_check/k4_1_berhasil.png` | judul & kartu sesuai, selisih ≤7 px |
| Gagal | `visual_check/k4_1_gagal.png` | judul & kartu sesuai, selisih ≤7 px |

Semua dibuka lewat **Profil → UI Preview (debug) → Firmware**. Alur produksi
(`Detail Perangkat → Update firmware`) menuju layar form yang sama, tetapi tombol
di sana nonaktif sehingga tiga state OTA hanya bisa dibuka sebagai pratinjau.

Pengujian tombol: "Update firmware" ditekan → tidak ada exception, tetap di
layar, tidak ada klaim berhasil/progres. "Kembali ke detail" → layar tertutup.

## 5. Pengujian otomatis

- `flutter analyze lib test` → **0 error, 0 warning** (92 info lama).
- `flutter test` → **297 lulus, 0 gagal** (dari 288).
- Berkas baru `test/firmware_update_test.dart` (9 tes): struktur form lengkap,
  dua nilai versi `--` dan **tidak ada** `v1.2*`, baterai jujur, tombol tidak
  memicu OTA/exception, "Kembali ke detail" menutup layar, tiga state firmware
  memakai nilai jujur (fixture), dan tanpa overflow di 320/412/600 px.
- Tes lama `wifi_firmware_test.dart` disesuaikan hanya pada label tombol
  ("Perbarui sekarang" → "Update firmware") karena teks memang mengikuti PNG.

## 6. Status terbaru 55 desain

- UI: **52 selesai / 3 sebagian / 0 belum**.
- Fungsi: **30 selesai / 25 sebagian / 0 belum**.
- Tiga desain UI yang masih sebagian: `menejemen perangkat.png` (tabel gardens),
  `ganti wifi.png` dan `Pengaturan awal · Sambungkan Wi-Fi.png` (pemindaian SSID +
  endpoint provisioning).
- **Fungsi firmware sengaja tetap "sebagian"**: OTA nyata belum ada dan tidak
  boleh diuji tanpa perangkat.

## 7. Kendala backend/ESP32

1. Tidak ada endpoint firmware (`GET/POST /devices/{id}/firmware`) di Laravel.
2. Perangkat belum melaporkan versi terpasang, versi tersedia, daya baterai, atau
   progres unduhan.
3. Karena itu: versi & baterai `--`, tombol update nonaktif, dan state
   Memperbarui/Berhasil/Gagal hanya fixture pengujian — bukan hasil OTA.

## 8. Berkas Kelompok 4 (belum di-commit)

- `mobile_app/lib/screens/devices/update_firmware_screen.dart`
- `mobile_app/lib/dev/ui_preview_catalog.dart` (status & catatan firmware)
- `mobile_app/test/firmware_update_test.dart` (baru)
- `mobile_app/test/wifi_firmware_test.dart` (label tombol)
- `mobile_app/test/ui_preview_test.dart` (hitungan 52/3/0)
- `SMART_HYDRO_55_UI_VERIFICATION_MATRIX.md`, tracker, checkpoint
- `TAHAP_UI_FIRMWARE_FINAL_REPORT.md` (dokumen ini)

## 9. Berhenti di sini

Kelompok 4 selesai pada batas yang bisa dibuktikan tanpa perangkat/OTA.
Menunggu persetujuan sebelum commit; Kelompok 5 dan 6 tidak dikerjakan.
