"""OCR 55 PNG desain + 55 screenshot emulator, simpan ke JSON.

Memakai tools/ocr_winrt.ps1 (Windows.Media.Ocr), satu proses per gambar karena
nama berkas memuat karakter non-ASCII yang membuat pencocokan per batch gagal.
Koordinat y/x piksel gambar asli; screenshot emulator (1080 px) dibagi 2,6214
agar bersatuan desain 412 px.
"""
import glob
import json
import os
import re
import subprocess

ROOT = "D:/SMART-HYDROPONIC"
DESIGN = "D:/SMARTHYDROPONIK/hydroponik_design/iot"
SHOTS = f"{ROOT}/visual_check/tahap1_emu"
PS = f"{ROOT}/tools/ocr_winrt.ps1"
OUT = f"{ROOT}/visual_check/tahap1_ocr.json"

catalog = json.load(open(f"{ROOT}/visual_check/tahap1_catalog_map.json", encoding="utf-8"))
LINE = re.compile(r"^  \[y=(?P<y>[\d.]+)(?:\s+[\d.]+)* x=(?P<x>[\d.]+).*?\] (?P<text>.*)$")

result = {}


def ocr(path, scale):
    out = subprocess.run(
        ["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", PS, path],
        capture_output=True, text=True, encoding="utf-8", errors="replace").stdout
    lines = []
    for line in out.splitlines():
        m = LINE.match(line)
        if m:
            lines.append({
                "y": round(float(m.group("y")) / scale, 1),
                "x": round(float(m.group("x")) / scale, 1),
                "text": m.group("text").strip(),
            })
    return lines


for idx in sorted(catalog):
    shot = glob.glob(f"{SHOTS}/{idx}_*.png")
    if shot:
        result[f"app:{idx}"] = ocr(shot[0].replace("/", "\\"), 1080 / 412)
    result[f"design:{idx}"] = ocr(os.path.join(DESIGN, catalog[idx]).replace("/", "\\"), 1.0)
    print(idx, len(result.get(f"app:{idx}", [])), len(result[f"design:{idx}"]), flush=True)

json.dump(result, open(OUT, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("gambar ter-OCR:", len(result), "| total baris:", sum(len(v) for v in result.values()))
