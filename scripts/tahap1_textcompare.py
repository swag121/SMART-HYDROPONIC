"""Bandingkan hasil OCR desain vs aplikasi per layar.

Keluaran: visual_check/tahap1_textcompare.json + ringkasan di stdout.
Cocokkan baris dengan kemiripan teks (difflib >= 0.72), lalu hitung selisih y.
"""
import json
import re
import unicodedata
from difflib import SequenceMatcher

ROOT = "D:/SMART-HYDROPONIC"
ocr = json.load(open(f"{ROOT}/visual_check/tahap1_ocr.json", encoding="utf-8"))
catalog = json.load(open(f"{ROOT}/visual_check/tahap1_catalog_map.json", encoding="utf-8"))


def norm(s):
    s = unicodedata.normalize("NFKD", s).lower()
    s = re.sub(r"[^a-z0-9 ]+", " ", s)
    return re.sub(r"\s+", " ", s).strip()


rows = []
for idx in sorted(catalog):
    d = ocr.get(f"design:{idx}", [])
    a = ocr.get(f"app:{idx}", [])
    dn = [(x["y"], norm(x["text"]), x["text"]) for x in d]
    an = [(x["y"], norm(x["text"]), x["text"]) for x in a]
    used = set()
    matched, missing, dy = [], [], []
    for y, t, raw in dn:
        best, score = None, 0.0
        for j, (ay, at, araw) in enumerate(an):
            if j in used or not at:
                continue
            r = SequenceMatcher(None, t, at).ratio()
            if r > score:
                best, score = j, r
        if best is not None and score >= 0.72:
            used.add(best)
            matched.append((raw, an[best][2], round(an[best][0] - y, 1)))
            dy.append(abs(an[best][0] - y))
        elif t:
            missing.append(raw)
    extra = [raw for j, (_, _, raw) in enumerate(an) if j not in used]
    dy_sorted = sorted(dy)
    rows.append({
        "id": idx,
        "png": catalog[idx],
        "design_lines": len(dn),
        "app_lines": len(an),
        "matched": len(matched),
        "missing": missing,
        "extra": extra,
        "median_dy": dy_sorted[len(dy_sorted) // 2] if dy_sorted else None,
        "max_dy": max(dy_sorted) if dy_sorted else None,
    })

json.dump(rows, open(f"{ROOT}/visual_check/tahap1_textcompare.json", "w", encoding="utf-8"),
          ensure_ascii=False, indent=1)

for r in rows:
    print(f'{r["id"]} {r["png"][:32]:32} baris {r["design_lines"]:>3}/{r["app_lines"]:<3} '
          f'cocok {r["matched"]:>3} dy={r["median_dy"]} max={r["max_dy"]} '
          f'hilang={len(r["missing"])} lebih={len(r["extra"])}')
