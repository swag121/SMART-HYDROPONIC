# TAHAP B7.1 — LAYAR PUTIH EMULATOR & VERIFIKASI WI-FI/FIRMWARE

Tanggal: 13 Des 2026 · HEAD: `78cc41f` (origin/master sama)

## 1. Penyebab layar putih (berdasarkan bukti)

Bukan bug alur aplikasi. Bukti yang dikumpulkan:

| Bukti | Perintah | Hasil |
|---|---|---|
| Fokus jendela | `adb shell dumpsys window \| grep mCurrentFocus` | `mCurrentFocus=null`, `mFocusedApp=…NexusLauncherActivity` |
| Proses aplikasi | `adb shell ps -A \| grep mobile_app` | proses ada, tetapi tidak ada jendela berfokus |
| Layar | screenshot | putih penuh, hanya jam status bar |
| Ketukan | `uiautomator dump` | tidak ada perubahan state; ketukan tidak dikirim |
| Aplikasi lain | `am start -a android.settings.SETTINGS` | Settings tampil normal (1.955 warna) → emulator sehat |
| Pemulihan | `am start -n com.example.mobile_app/.MainActivity` | `mCurrentFocus=Window{…MainActivity}`, layar langsung tampil |

Jadi sesudah `pm clear` + sapuan ketukan bertubi-tubi, WindowManager emulator
tertinggal pada kondisi tanpa fokus: frame terakhir kosong dan seluruh input
dibuang. Setelah fokus dipulihkan (`am start`), aplikasi render normal —
Beranda, Profil, Manajemen Perangkat, Detail Perangkat semua jalan.

Penyebab kedua yang ikut menyamarkan diagnosis: `ApiClient` menelan semua
exception jaringan menjadi pesan "Tidak dapat terhubung ke server" **tanpa log**,
sehingga kegagalan nyata tidak pernah terlihat di logcat.

## 2. File yang diperbaiki

- `mobile_app/lib/services/api_client.dart` — setiap `catch (_)` (GET/POST/PUT/
  DELETE) sekarang `debugPrint('API ${uri.path} gagal: $error')` sebelum
  melempar `ApiException`; import `package:flutter/foundation.dart`.
  Pesan ke pengguna tidak berubah (tidak membocorkan detail teknis).
- `mobile_app/lib/screens/devices/ganti_wifi_screen.dart` — kartu "Jaringan
  tersedia" dipindah ke y400..566 (sesuai PNG), label SSID di y336/352/374, dan
  nomor perangkat diformat 6 digit (`D. SH-000009`) seperti `D. SH-001826`
  pada desain.
- `mobile_app/lib/screens/devices/update_firmware_screen.dart` — format nomor
  perangkat sama.
- `mobile_app/test/b71_render_test.dart` — **dihapus** (percobaan render PNG di
  test; digantikan tangkapan emulator nyata).

## 3. Langkah reproduksi layar putih

1. `adb shell pm clear com.example.mobile_app`
2. `flutter build apk --debug && adb install -r …`
3. Sapu ketukan cepat (email → password → Masuk) tanpa jeda cukup.
4. `adb shell dumpsys window | grep mCurrentFocus` → `null`; layar putih.
5. Pulihkan: `adb shell am start -n com.example.mobile_app/.MainActivity`.

## 4. Screenshot

| Berkas | Isi |
|---|---|
| `design_audit/b71_03_app.png` | layar login tampil normal setelah fokus pulih |
| `design_audit/b71_10.png` | Manajemen Perangkat (1 perangkat, 1 offline) |
| `design_audit/b71_11.png` | Detail Perangkat |
| `design_audit/wifi_emu2.png` | **Ganti Wi-Fi** lewat alur nyata |
| `design_audit/firmware_emu2.png` | **Update Firmware** lewat alur nyata |

## 5. Perbandingan dengan PNG (diukur, bukan klaim)

Keduanya diukur pada kanvas 412x921 (tangkapan 1080 px diskalakan).

| Layar | Kartu desain | Kartu emulator | Selisih |
|---|---|---|---|
| ganti wifi.png | (130–199), (400–566) | (132–198), (403–568) | 2–3 px |
| update fimware.png | (130–199), (322–520) | (132–198), (325–521) | 2–3 px |

Beda piksel keseluruhan: Wi-Fi **21,4%**, Firmware **14,0%**. Sisa perbedaan
berasal dari isi yang sengaja jujur (tidak ada SSID/versi karangan) dan
antialiasing teks pada skala 2,62x. **Tidak ada klaim 1:1.**

## 6. Hasil pengujian

- `flutter analyze lib test`: 0 error, 0 warning.
- `flutter test`: **223 lulus** (termasuk 2 tes Wi-Fi/Firmware).
- `flutter build apk --debug`: sukses, terpasang di emulator 1080x2400.
- Backend tidak berubah → `php artisan test` tidak dijalankan ulang.

## 7. UI Preview

`ganti wifi.png` dan `update fimware.png` terdaftar dengan builder nyata
(`GantiWifiScreen`/`UpdateFirmwareScreen` + `_previewDevice` id 0 → "D. SH-—"),
status **Sebagian**, dan keduanya tidak melakukan POST/PUT
(`writeAction: false`; `ApiClient._blockInPreview` juga menolak tulis).

## 8. Status Git

Belum di-commit (menunggu persetujuan). Perubahan B7 + B7.1 ada di working tree:
`api_client.dart`, `detail_perangkat_screen.dart`, `ganti_wifi_screen.dart`,
`update_firmware_screen.dart`, `ui_preview_catalog.dart`, `ui_preview_test.dart`,
`wifi_firmware_test.dart`, tracker, checkpoint, laporan ini.

## 9. Risiko tersisa

- Emulator bisa kembali ke kondisi tanpa fokus bila disapu ketukan cepat;
  pemulihannya `am start` (bukan bug aplikasi).
- Perangkat uji di DB dipindahkan kepemilikannya ke akun uji yang sedang login
  (user 3) agar alur Detail → Wi-Fi/Firmware bisa diverifikasi. Data pengguna
  tidak dihapus; perangkat ini perangkat uji, bukan perangkat fisik nyata.
- Status verifikasi: **UI selesai, API belum, hardware belum** — provisioning
  Wi-Fi dan OTA tetap belum ada, jadi tombol pada kedua layar dinonaktifkan.
