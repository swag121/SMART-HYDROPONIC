"""Bangun baris tabel audit 55 desain untuk laporan Tahap 1."""
import json
import re

ROOT = "D:/SMART-HYDROPONIC"
rows = json.load(open(f"{ROOT}/visual_check/tahap1_rows.json", encoding="utf-8"))
src = open(f"{ROOT}/mobile_app/lib/dev/ui_preview_catalog.dart", encoding="utf-8").read()
titles = re.findall(r'png: \'[^\']+\', title: "([^"]+)"', src) or re.findall(r"title: '([^']+)'", src)
ROUTE = {
    "01": "/reset-password", "02": "/login", "04": "/splash", "06": "/forgot-password",
    "07": "/otp-verification", "08": "/otp-verification", "09": "/password-success",
    "10": "/register", "15": "/main (tab Beranda)", "45": "/register-success",
    "23": "dari daftar perangkat", "24": "/device-detail",
}

OVERRIDE = {
    "03": ("FRAME KOSONG", "PNG 412x921 hanya 1 warna #0C5A2E; katalog menampilkan dialog."),
    "05": ("FRAME KOSONG", "PNG 412x921 hanya 1 warna #F1EFE8; katalog menampilkan dialog."),
    "24": ("TIDAK BISA DIBUKA", "builder null di katalog -> dialog 'Belum diimplementasikan'; layar asli ada di rute /device-detail (butuh data perangkat)."),
    "55": ("TIDAK BISA DIBUKA", "tidak ada layar preview; bilah tab hanya hidup di MainScreen."),
    "38": ("GAGAL", "Permukaan transparan (alpha rata 1,6/255) -> tampil hitam; isi = state kosong, bukan desain peringatan."),
    "35": ("GAGAL", "Dua tombol 'Tambah Tanaman' tampil bersamaan (y601 dan y710) pada state kosong."),
    "54": ("SEBAGIAN", "Latar app #FFFFFF vs desain #F3F1EA; seluruh isi +16 px; palet hanya 1/4 warna sama."),
    "39": ("SEBAGIAN", "Teks cocok tetapi seluruh daftar +34 px dari desain."),
    "32": ("SEBAGIAN", "Overflow 58 px ke kanan pada 320 dp skala teks 1,3 (tes otomatis)."),
    "50": ("SEBAGIAN", "Tombol 'Kembali ke detail' y887-927 melewati tinggi kanvas 921 dan area gestur; tinta app sampai y913 vs desain 901."),
    "49": ("SEBAGIAN", "'Batal' y887-911 (tinta 904) berada di area navigasi gestur; belum ada jaringan dari provisioning."),
    "42": ("SEBAGIAN", "Teks dialog +344 px dari desain; dialog dirender di tengah, desain menaruhnya di y344."),
    "04": ("SESUAI", "Latar #0C5A2E, logo 254x197; wordmark 339 px vs 353 px (UI-AUTH-011)."),
    "03b": ("", ""),
}
DATA_STATE = {  # desain menampilkan data, preview tanpa data -> hanya state kosong
    "11": "Gagal sinkron: app menampilkan state galat, desain juga state galat -> cocok sebagian",
    "15": "Desain beranda terisi; preview menampilkan kerangka kosong (+99 px pada teks pertama)",
    "17": "22 baris desain vs 12 baris app: aktuator/nilai belum ada",
    "18": "22 baris desain vs 6 baris app: jadwal dari server belum ada",
    "20": "Desain 85 baris analisis; app 5 baris state 'belum ada hasil'",
    "22": "37 baris desain vs 12 baris app: riwayat dari server belum ada",
    "27": "Baris nama kebun tidak ada (tabel gardens belum ada di API)",
    "28": "Sama dengan 27, state setelah hapus",
    "30": "Langkah 'Kebun siap' menunggu perangkat nyata: CTA nonaktif",
    "31": "Daftar jaringan Wi-Fi kosong (provisioning belum ada)",
    "33": "Tab sensor & grafik: 15 baris desain tidak muncul tanpa data",
    "34": "17 baris desain vs 11 baris app: daftar tanaman kosong",
    "36": "Detail tanaman: 15 baris desain hilang, isi +24 px",
    "37": "Form tambah tanaman: isi +18 px, 16 baris tambahan",
    "40": "Daftar notifikasi kosong (server belum punya data)",
    "41": "Preferensi notifikasi: 21 baris desain tidak ada (sakelar dari server)",
    "45": "Layar sukses registrasi; hanya 4 baris desain, cocok pada elemen inti",
    "48": "State 'menghubungkan': teks cocok, indikator tanpa nilai nyata",
    "51": "State 'berhasil': teks cocok, versi firmware '--'",
    "53": "State 'memperbarui': teks cocok, progres tanpa nilai nyata",
}

print("| # | PNG | Layar / rute | Status visual | Bukti | Angka kunci |")
print("|---|---|---|---|---|---|")
for r in rows:
    i = r["id"]
    status, note = OVERRIDE.get(i, ("", ""))
    if not status:
        if r["match_pct"] >= 70 and (r["median_dy"] or 99) <= 4:
            status = "SESUAI"
        elif r["match_pct"] >= 40:
            status = "SEBAGIAN"
        elif r["match_pct"] > 0:
            status = "BUTUH DATA"
        else:
            status = "BUTUH DATA"
    catatan = DATA_STATE.get(i, "")
    dy = "—" if r["median_dy"] is None else f'{r["median_dy"]:.1f}'
    angka = (f'cocok {r["match_pct"]:.0f}% ({r["design_lines"]}/{r["app_lines"]} baris), '
             f'dy {dy} px, IoU tinta {r["iou"]:.2f}, beda piksel {r["changed_pct"]:.1f}%')
    pair = r["pair"].replace("\\", "/")
    print(f'| {int(i)} | {r["png"]} | {titles[int(i)-1] if int(i) <= len(titles) else ""} · {ROUTE.get(i, "push langsung")} | **{status}** | `{r["shot"]}`, `{pair}` | {angka}. {note or catatan} |')
