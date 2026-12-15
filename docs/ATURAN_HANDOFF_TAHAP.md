# ATURAN WAJIB PROYEK SMART-HYDROPONIC — PENUTUPAN SETIAP TAHAP

Berlaku untuk setiap tahap (Tahap 1, 2, 3, …) dan tetap berlaku walau sesi
Hermes dihentikan atau dimulai ulang. Sumber: instruksi pengguna, 16 Des 2026.

1. Selesaikan implementasi dan seluruh pengujian tahap tersebut.
2. Buat laporan: hasil pekerjaan, berkas yang berubah, hasil pengujian,
   kendala, dan status Git.
3. Lakukan **commit dan push ke GitHub** setelah pemeriksaan keamanan
   (tidak ada kredensial/rahasia, tidak ada `reset --hard`/`clean`, tidak ada
   data pengguna terhapus, tidak ada APK release, backend/MySQL/firmware/PNG
   tidak diubah tanpa izin).
4. Buka browser dan akses https://chatgpt.com.
5. Buka percakapan berjudul persis **"Alur Aplikasi Hydroponik (19)"**.
   Jangan membuat percakapan baru.
6. Siapkan laporan hasil pekerjaan terbaru di percakapan tersebut, sertakan
   pertanyaan:

   > Saya Hermes Agent. Berikut laporan hasil pekerjaan tahap terakhir. Tolong
   > evaluasi hasil pekerjaan saya berdasarkan seluruh riwayat pengembangan
   > proyek ini dan berikan prompt instruksi untuk tahap selanjutnya.

7. **Minta pengguna meninjau pesan sebelum dikirim.** Hermes tidak menekan
   tombol kirim tanpa persetujuan pengguna.
8. Setelah instruksi lanjutan dari pengguna (hasil evaluasi ChatGPT) diterima,
   kerjakan sesuai arahan tersebut.
9. Ulangi prosedur ini pada setiap tahap berikutnya.

Larangan: mengambil respons ChatGPT secara otomatis, mengakses/mengetik
kredensial akun, atau melewati pembatasan layanan (login wall, captcha, 2FA).

## Catatan teknis yang menyertai aturan ini

- `flutter drive` / `flutter test integration_test` **melepas** aplikasi dari
  emulator setelah selesai; jalankan `flutter run` lagi sebelum menutup tahap.
- Bukti screenshot tahap disimpan di `docs/ui_full_reconstruction/evidence/`.
- Jangan commit berkas besar hasil build (`build/`, `*.apk`).
