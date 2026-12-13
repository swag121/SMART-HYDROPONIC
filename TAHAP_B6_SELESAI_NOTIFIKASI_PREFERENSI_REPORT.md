# TAHAP B6 SELESAI — DETAIL PERINGATAN, DIALOG POMPA, PENGATURAN NOTIFIKASI

Tanggal: 13 Desember 2026 · Commit acuan: `abb6b93`

## 1. Akar masalah Detail Peringatan (bukan widget test saja)

`mobile_app/lib/screens/notifications/notifikasi_screen.dart` — `_open()` ternyata
menampilkan `AlertDialog` generik dan **tidak pernah** menavigasi ke
`NotificationDetailScreen`. Itu sebabnya ketukan di emulator hanya diam.
Perbaikan: `Navigator.pushNamed(AppRoutes.notificationDetail,
arguments: {'id': n.id})`, status baca ditandai di layar detail (`markRead` pada
`initState`), daftar memuat ulang saat kembali.

Bukti emulator (`design_audit/`):
- `detail_peringatan_emu.png` — layar terbuka lewat alur normal
  (Profil → Notifikasi → ketuk kartu). Isi dari server: badge BAHAYA,
  "pH air terlalu rendah", "Terdeteksi 13 Dec 21.36 · ESP32-Kebun",
  NILAI TERDETEKSI 5.7 / "Di bawah batas", BATAS IDEAL "Rentang pH 6.0 - 7.0",
  Saran tindakan 2 langkah.
- Geometri vs `detail peringatan.png` (skala 412): hero card 154..283 vs 147..291,
  kartu data 344..440 vs 337..448, saran 501..596 vs 494..604, "Abaikan"
  725..756 vs 723..760 → selisih 3-4 px.

## 2. Dialog Pompa Mati

Alur: tab Kontrol → sakelar Pompa Air (aktif) → dimatikan → dialog muncul
sebelum perintah dikirim. Panel 328x211 (diukur di emulator: 859x554 px @2.62 →
0-2 px dari PNG).

Bukti kebenaran (log `php artisan serve`):
- `21:49:44 /api/devices/8/control` (menyalakan)
- tap **Batal** → tidak ada request berikutnya sampai `21:51:15`
- tap **Ya, Matikan** → `21:51:15 /api/devices/8/control` (satu request `pompa_off`)

Tes otomatis `test/pump_off_dialog_test.dart` (2 tes) memakai `_SpyApi` +
`_FakeTokenStore`; tidak menyentuh jaringan/perangkat:
Batal → `posts.length` tetap 1; konfirmasi → `posts.last` =
`/devices/9/control` body `{command: pompa_off}` token `token-uji`.

Status hardware: **belum terverifikasi** — relay ESP32 tidak melaporkan status;
UI hanya menyatakan "perintah dikirim".

## 3. Perangkat Notifikasi (Pengaturan Notifikasi)

Backend:
- migrasi `2026_12_13_200000_create_notification_preferences_table`
  (user_id unik + 4 sakelar + quiet_hours + quiet_start/end; default sensor aktif).
  **Tanpa** migrate:fresh, data pengguna tidak dihapus.
- `NotificationPreference` (default + cast boolean), `owned()` memakai
  `$request->user()->id` (kepemilikan dari token, bukan body).
- rute `GET/PUT /api/notification-preferences` di grup `auth:sanctum`.
- validasi: boolean, `date_format:H:i`, jam tenang mulai ≠ selesai (422).
- `tests/Feature/NotificationPreferenceTest.php` — 6 tes / 21 asersi (401 tanpa
  token, default, simpan-baca, jam sama ditolak, format divalidasi, isolasi antar
  pengguna).

Flutter:
- `models/notification_preference.dart`, `services/notification_preference_service.dart`,
  `screens/settings/notification_preference_screen.dart` (1:1 `perangkat notifikasi.png`:
  4 sakelar, jam tenang, tombol simpan).
- Pintu masuk nyata: Profil → Pengaturan → "Pengaturan Notifikasi" (bukan hanya
  UI Preview). Teks "Pengaturan belum tersedia" yang sudah usang diperbaiki.
- `test/notification_preference_test.dart` — 3 tes (muat dari server, ubah + simpan,
  galat → coba lagi).
- Emulator: `pengaturan_notifikasi_emu.png`, `_toggle.png`, `_simpan.png`;
  server mencatat `GET 22:04:11` lalu `PUT 22:04:50`, dan DB user 22 menjadi
  `tips=1` → simpan nyata.

## 4. Hasil pengujian

- `flutter analyze lib test`: 0 error, 0 warning.
- `flutter test`: **221 lulus** (dari 216; +2 dialog pompa, +3 preferensi).
- `php artisan test`: **107 lulus / 386 asersi** (dari 101; +6 preferensi).
- `flutter build apk --debug`: sukses, terpasang di emulator 1080x2400.

## 5. Status desain

| Status | Jumlah |
|---|---|
| Selesai | 34 |
| Sebagian | 7 |
| Belum | 14 |

Tiga desain naik ke Selesai dengan bukti di atas. **Status hardware terpisah:**
pompa/relay, firmware, dan Wi-Fi tetap belum terverifikasi perangkat nyata.

## 6. Sisa pekerjaan

`Analisis AI`, `detail perangkat bibit`, 3 layar `Pengaturan awal · *`,
5 layar Wi-Fi (`ganti wifi`, 3 state, `berhasil di ganti`), 4 layar
`Update Firmware · *`, plus 7 desain berstatus Sebagian.

## 7. Git

Perubahan tahap ini **belum di-commit** (menunggu persetujuan). Tidak ada
`reset --hard`, `clean`, `add -A`, atau force push. HEAD `abb6b93` = origin/master.
