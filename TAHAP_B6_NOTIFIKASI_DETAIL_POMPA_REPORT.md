# TAHAP B6 — DETAIL PERINGATAN & DIALOG POMPA MATI

Tanggal: 13 Desember 2026 · Desain: `detail peringatan.png` (412x921),
`peringatan mati pompa iar.png` (328x211)

## Hasil

| Desain | Status | Bukti |
|---|---|---|
| detail peringatan.png | Sebagian | UI 1:1 + data nyata; tangkapan emulator layar detail belum tercapai |
| peringatan mati pompa iar.png | Sebagian | panel dialog diukur (328x211) & dipasang di tab Kontrol; belum ditangkap di emulator |
| perangkat notifikasi.png | Belum | butuh preferensi notifikasi + jam tenang di backend |

## Yang dikerjakan

- `mobile_app/lib/widgets/pump_off_dialog.dart` (baru): `PumpOffDialogPanel`
  (328x211, Batal #F0F3EF, Ya Matikan #D65E50, judul #203D31) +
  `showPumpOffDialog()` + `PumpOffDialogPreview` untuk galeri.
- `kontrol_tab_screen.dart`: `_ubahPompa()` — mematikan pompa wajib lewat dialog,
  menyalakan langsung mengirim `pompa_on`.
- `notification_detail_screen.dart` ditulis ulang 1:1 dari PNG: hero card
  (badge BAHAYA/INFORMASI, judul, pesan, meta "Terdeteksi ... · perangkat"),
  kartu Data sensor (NILAI TERDETEKSI vs BATAS IDEAL), Saran tindakan 2 langkah,
  Aksi cepat (Matikan pompa / Buka Kontrol), Abaikan, catatan kaki.
- `app_notification.dart`: parse `device_id` dan `alert_key` (sensor + arah dari
  kunci, mis. `ph.low`).
- Data nyata: `GET /notifications/{id}` + `GET /devices` +
  `GET /sensor-readings` + `GET /devices/{id}/sensor-settings`. Tanpa data → "--".
  Membuka layar menandai dibaca (`POST /notifications/{id}/read`).

## Pengujian

- `flutter analyze lib test`: 0 error, 0 warning.
- `flutter test`: 216 lulus (termasuk `notification_screens_test.dart` yang
  disesuaikan: markRead, "--" tanpa data, tanpa badge BAHAYA bila status tak diketahui).
- `flutter build apk --debug`: sukses, terpasang di emulator.
- Emulator: login akun uji, daftar notifikasi menampilkan "pH air terlalu rendah"
  (`design_audit/peringatan_02_list.png`), beranda menampilkan pH 5.7 / 785 ppm /
  27.0 °C dari pembacaan nyata (`design_audit/peringatan_00_login.png`).

## Belum selesai / kendala

- Ketuk baris daftar notifikasi di emulator tidak membuka layar detail
  (masih di daftar setelah ketuk) — penyebab belum ditemukan; karena itu status
  tetap Sebagian, bukan Selesai.
- `perangkat notifikasi.png` (Pengaturan Notifikasi: 4 sakelar + jam tenang)
  belum dibuat; perlu tabel preferensi notifikasi di backend.
