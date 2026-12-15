"""Bandingkan screenshot emulator Tahap 1 dengan 55 PNG resmi.

Menghasilkan:
- visual_check/evidence/tahap1_pairs/NN_design_vs_app.png (desain | aplikasi)
- visual_check/tahap1_diff.json (metrik per desain)

Metrik: MAE (rata-rata selisih 0-255), IoU tinta (ambang 20), dan persentase
piksel yang berbeda > 24. Angka ini penunjuk kasar, bukan penilai PASS/FAIL.
"""
import glob
import json
import os

from PIL import Image, ImageChops

DESIGN = "D:/SMARTHYDROPONIK/hydroponik_design/iot"
SHOTS = "D:/SMART-HYDROPONIC/visual_check/tahap1_emu"
OUT = "D:/SMART-HYDROPONIC/visual_check/evidence/tahap1_pairs"
os.makedirs(OUT, exist_ok=True)

W, H = 412, 917


def ink(im):
    g = im.convert("L").point(lambda v: 255 if v < 215 else 0)
    return g


rows = []
set_design = {os.path.basename(p): p for p in glob.glob(DESIGN + "/*.png")}
for shot in sorted(glob.glob(SHOTS + "/*.png")):
    base = os.path.basename(shot)
    idx = base[:2]
    app = Image.open(shot).convert("RGB").resize((W, H), Image.LANCZOS)
    # cari PNG desain lewat nama entri katalog (dicocokkan di bawah)
    rows.append((idx, base, app))

catalog = json.load(open("D:/SMART-HYDROPONIC/visual_check/tahap1_catalog_map.json", encoding="utf-8"))
result = []
for idx, base, app in rows:
    png = catalog[idx]
    design = Image.open(os.path.join(DESIGN, png)).convert("RGB").resize((W, H), Image.LANCZOS)
    diff = ImageChops.difference(design, app)
    px = list(diff.getdata())
    mae = sum(sum(p) / 3 for p in px) / len(px)
    changed = sum(1 for p in px if max(p) > 24) / len(px)
    a, b = ink(design), ink(app)
    inter = sum(1 for x, y in zip(a.getdata(), b.getdata()) if x and y)
    union = sum(1 for x, y in zip(a.getdata(), b.getdata()) if x or y)
    pair = Image.new("RGB", (W * 2 + 12, H), (255, 255, 255))
    pair.paste(design, (0, 0))
    pair.paste(app, (W + 12, 0))
    out = os.path.join(OUT, base)
    pair.save(out)
    result.append({
        "id": idx, "png": png, "shot": base,
        "mae": round(mae, 2),
        "changed_pct": round(changed * 100, 2),
        "ink_iou": round(inter / union, 3) if union else 0.0,
        "pair": out.replace("D:/SMART-HYDROPONIC/", ""),
    })

json.dump(result, open("D:/SMART-HYDROPONIC/visual_check/tahap1_diff.json", "w", encoding="utf-8"),
          ensure_ascii=False, indent=1)

for r in sorted(result, key=lambda r: r["changed_pct"]):
    print(f'{r["id"]} {r["png"][:34]:34} mae={r["mae"]:6.2f} beda={r["changed_pct"]:6.2f}% iou={r["ink_iou"]:.3f}')
