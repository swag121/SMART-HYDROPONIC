#!/usr/bin/env python3
"""Alat verifikasi visual desain resmi SMART HYDROPONIC.

Dua perintah:
  capture : ambil screenshot dari emulator/perangkat lewat adb.
  compare : gabungkan screenshot + PNG desain berdampingan, hitung metrik
            kasar, simpan satu file PNG untuk pemeriksaan manual.

Contoh:
  python tools/visual_compare.py capture --out emu_login.png
  python tools/visual_compare.py compare \
      --design "D:/SMARTHYDROPONIK/hydroponik_design/iot/login 1.png" \
      --screen emu_login.png --out banding_login.png

Catatan penting: angka yang dicetak hanya indikator kasar (warna & ukuran).
Kesesuaian layout/tipografi WAJIB diperiksa mata manusia pada file
perbandingan. Alat ini tidak pernah menyatakan "cocok".
"""
import argparse
import os
import subprocess
import sys

from PIL import Image, ImageDraw, ImageFont

ADB = os.environ.get("ADB", "adb")
DESIGN_W = 412  # lebar frame desain Figma yang dipakai sebagai acuan


def fail(msg):
    print(f"GAGAL: {msg}")
    sys.exit(1)


def capture(out):
    try:
        raw = subprocess.run([ADB, "exec-out", "screencap", "-p"],
                             capture_output=True, check=True).stdout
    except FileNotFoundError:
        fail("adb tidak ditemukan. Tambahkan platform-tools ke PATH atau set env ADB.")
    except subprocess.CalledProcessError as e:
        fail(f"adb gagal: {e.stderr.decode('utf-8', 'ignore')[:200]}")
    if not raw.startswith(b"\x89PNG"):
        fail("adb tidak mengembalikan PNG")
    with open(out, "wb") as f:
        f.write(raw)
    im = Image.open(out)
    print(f"screenshot: {out} ({im.width}x{im.height}, {len(raw)} byte)")
    return out


def hist(im, bins=8):
    im = im.convert("RGB").resize((100, 220), Image.Resampling.BILINEAR)
    counts = {}
    for c in im.getdata():
        k = (c[0] * bins // 256, c[1] * bins // 256, c[2] * bins // 256)
        counts[k] = counts.get(k, 0) + 1
    total = sum(counts.values())
    return {k: v / total for k, v in counts.items()}


def hist_distance(a, b):
    return sum(abs(a.get(k, 0.0) - b.get(k, 0.0)) for k in set(a) | set(b))


def mad(a, b):
    """Mean absolute difference pada grayscale ukuran sama (0..255)."""
    a = a.convert("L").resize((200, 440), Image.Resampling.BILINEAR)
    b = b.convert("L").resize((200, 440), Image.Resampling.BILINEAR)
    pa, pb = list(a.getdata()), list(b.getdata())
    return sum(abs(x - y) for x, y in zip(pa, pb)) / len(pa)


def compare(design_path, screen_path, out):
    for p in (design_path, screen_path):
        if not os.path.exists(p):
            fail(f"file tidak ada: {p}")
    d = Image.open(design_path).convert("RGB")
    s = Image.open(screen_path).convert("RGB")

    h = round(DESIGN_W * max(d.height / d.width, s.height / s.width))
    d_scaled = d.resize((DESIGN_W, round(DESIGN_W * d.height / d.width)), Image.Resampling.LANCZOS)
    s_scaled = s.resize((DESIGN_W, round(DESIGN_W * s.height / s.width)), Image.Resampling.LANCZOS)
    h = max(d_scaled.height, s_scaled.height) + 28

    sheet = Image.new("RGB", (DESIGN_W * 2 + 12, h), "#dddddd")
    draw = ImageDraw.Draw(sheet)
    sheet.paste(d_scaled, (0, 28))
    sheet.paste(s_scaled, (DESIGN_W + 12, 28))
    font = ImageFont.load_default()
    draw.text((4, 8), f"DESAIN: {os.path.basename(design_path)}", fill="black", font=font)
    draw.text((DESIGN_W + 16, 8), f"APLIKASI: {os.path.basename(screen_path)}", fill="black", font=font)
    sheet.save(out)

    print(f"desain    : {os.path.basename(design_path)} {d.width}x{d.height}")
    print(f"aplikasi  : {os.path.basename(screen_path)} {s.width}x{s.height}")
    print(f"jarak histogram  : {hist_distance(hist(d), hist(s)):.3f}  (0 = susunan warna identik, 2 = paling beda)")
    print(f"selisih abu-abu  : {mad(d, s):.1f} / 255  (kasar, bagian atas & bawah tidak sejajar)")
    print(f"file perbandingan: {out}")
    print("Metrik ini BUKAN bukti kesesuaian layout. Periksa gambarnya.")


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)

    c = sub.add_parser("capture", help="ambil screenshot lewat adb")
    c.add_argument("--out", default="screen.png")

    v = sub.add_parser("compare", help="bandingkan desain vs screenshot")
    v.add_argument("--design", required=True)
    v.add_argument("--screen", required=True)
    v.add_argument("--out", default="compare.png")

    args = ap.parse_args()
    if args.cmd == "capture":
        capture(args.out)
    else:
        compare(args.design, args.screen, args.out)


if __name__ == "__main__":
    main()
