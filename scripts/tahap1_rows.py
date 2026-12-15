"""Susun tabel audit Tahap 1 (55 baris) dari metrik terukur.

Sumber: tahap1_diff.json (piksel), tahap1_textcompare.json (OCR), dan
tahap1_emu/*.png. Tidak menyatakan PASS dari "halaman sudah dibuat": PASS hanya
kalau teks cocok >=80% dengan selisih posisi <=5 px DAN layar punya builder.
"""
import glob
import json
import os
from collections import Counter

from PIL import Image

ROOT = "D:/SMART-HYDROPONIC"
DESIGN = "D:/SMARTHYDROPONIK/hydroponik_design/iot"
diff = {r["id"]: r for r in json.load(open(f"{ROOT}/visual_check/tahap1_diff.json", encoding="utf-8"))}
tc = {r["id"]: r for r in json.load(open(f"{ROOT}/visual_check/tahap1_textcompare.json", encoding="utf-8"))}
cat = json.load(open(f"{ROOT}/visual_check/tahap1_catalog_map.json", encoding="utf-8"))


def top(path, n=4):
    im = Image.open(path).convert("RGB").resize((103, 229), Image.LANCZOS)
    c = Counter(im.getdata())
    return c.most_common(n)


rows = []
for idx in sorted(cat):
    d = diff[idx]
    t = tc[idx]
    shot = glob.glob(f"{ROOT}/visual_check/tahap1_emu/{idx}_*.png")[0]
    a_top = top(shot)
    d_top = top(os.path.join(DESIGN, cat[idx]))
    a_bg, d_bg = a_top[0][0], d_top[0][0]
    shared = len({c for c, _ in a_top} & {c for c, _ in d_top})
    pct = round(100 * t["matched"] / t["design_lines"], 1) if t["design_lines"] else 0.0
    rows.append({
        "id": idx,
        "png": cat[idx],
        "match_pct": pct,
        "design_lines": t["design_lines"],
        "app_lines": t["app_lines"],
        "median_dy": t["median_dy"],
        "missing": t["missing"],
        "extra": t["extra"],
        "mae": d["mae"],
        "changed_pct": d["changed_pct"],
        "iou": d["ink_iou"],
        "app_bg": "#%02X%02X%02X" % a_bg,
        "design_bg": "#%02X%02X%02X" % d_bg,
        "palette_shared": shared,
        "pair": d["pair"],
        "shot": os.path.basename(shot),
    })

json.dump(rows, open(f"{ROOT}/visual_check/tahap1_rows.json", "w", encoding="utf-8"),
          ensure_ascii=False, indent=1)

for r in rows:
    print(f'{r["id"]} {r["png"][:33]:33} cocok {r["match_pct"]:5.1f}% dy={str(r["median_dy"]):>6} '
          f'bg {r["app_bg"]}/{r["design_bg"]} palet {r["palette_shared"]}/4 iou={r["iou"]:.2f} '
          f'beda={r["changed_pct"]:.1f}%')
