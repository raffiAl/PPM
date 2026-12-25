#!/usr/bin/env python3
"""Merangkai frame hasil `flutter test tool/generate_visuals_test.dart`
menjadi GIF untuk README.

Pemakaian:
    python3 tool/assemble_gif.py
        (baca build/visuals/{manifest.txt,frame_*.png} → docs/recording.gif)
"""
from __future__ import annotations

import os
import sys

from PIL import Image

DIR_FRAME = sys.argv[1] if len(sys.argv) > 1 else "build/visuals"
OUTPUT = sys.argv[2] if len(sys.argv) > 2 else "docs/recording.gif"
LEBAR_GIF = 360  # px; tinggi mengikuti rasio 390:844


def main() -> None:
    manifest = os.path.join(DIR_FRAME, "manifest.txt")
    with open(manifest, encoding="utf-8") as f:
        baris = [l.strip() for l in f if l.strip()]

    frames = []
    for item in baris:
        nama, _, durasi = item.rpartition(" ")
        jalur = os.path.join(DIR_FRAME, nama)
        if not os.path.exists(jalur):
            continue
        im = Image.open(jalur).convert("RGB")
        tinggi = round(im.height * LEBAR_GIF / im.width)
        frames.append((im.resize((LEBAR_GIF, tinggi), Image.LANCZOS), int(durasi)))

    if len(frames) < 2:
        raise SystemExit("frame kurang dari 2 — jalankan generate_visuals_test dulu")

    os.makedirs(os.path.dirname(OUTPUT) or ".", exist_ok=True)
    durasi = [ms for _, ms in frames]
    frames[0][0].save(
        OUTPUT,
        save_all=True,
        append_images=[im for im, _ in frames[1:]],
        duration=durasi,
        loop=0,
        optimize=True,
    )
    total = sum(durasi) / 1000
    print(
        f"OK {OUTPUT}: {len(frames)} frame, {total:.1f} detik, "
        f"{os.path.getsize(OUTPUT) / 1e6:.2f} MB"
    )


if __name__ == "__main__":
    main()
