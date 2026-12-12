#!/usr/bin/env python3
"""Generate the Indonux terminal banner from branding/icon.png.

Outputs (written to the directory given by --out):
  banner.ansi   colored banner (emblem + wordmark), for terminals
  banner.txt    plain ASCII/Unicode banner without colors
  emblem.txt    emblem only, plain

Usage: scripts/gen-banner.py --icon branding/icon.png --out branding/ascii
"""
import argparse
import os

import numpy as np
from PIL import Image

RED = "\033[38;5;196m"
DARK = "\033[38;5;88m"
DIM = "\033[38;5;52m"
RESET = "\033[0m"

# 5x7 pixel font for the wordmark, rendered with half blocks (square pixels).
FONT = {
    "I": ["#####", "  #  ", "  #  ", "  #  ", "  #  ", "  #  ", "#####"],
    "N": ["#   #", "##  #", "##  #", "# # #", "#  ##", "#  ##", "#   #"],
    "D": ["#### ", "#   #", "#   #", "#   #", "#   #", "#   #", "#### "],
    "O": [" ### ", "#   #", "#   #", "#   #", "#   #", "#   #", " ### "],
    "U": ["#   #", "#   #", "#   #", "#   #", "#   #", "#   #", " ### "],
    "X": ["#   #", "#   #", " # # ", "  #  ", " # # ", "#   #", "#   #"],
}


def emblem_rows(icon_path, cols=40):
    """Return a list of rows; each cell is (char, tone) with tone in {None,'hi','lo'}."""
    img = Image.open(icon_path).convert("RGBA")
    # Terminal cells are about twice as tall as wide, so each text row covers 2 pixel rows.
    px_w = cols
    px_h = cols  # square icon
    img = img.resize((px_w * 4, px_h * 4), Image.LANCZOS)
    a = np.asarray(img).astype(float)
    alpha = a[..., 3] / 255.0
    # "bright" = saturated red, "faded" = light pink parts of the icon
    sat = (a[..., 0] - a[..., 1]) / 255.0
    bright = alpha * (sat > 0.8)
    faded = alpha * ((sat > 0.05) & (sat <= 0.8))

    def block(arr, y0, y1, x0, x1):
        return arr[y0:y1, x0:x1].mean()

    rows = []
    cell_h = 8  # 2 text rows per 4-sample band => each half block is 4 samples tall
    for ty in range(0, px_h * 4, cell_h):
        row = []
        for tx in range(0, px_w * 4, 4):
            tops = (block(bright, ty, ty + 4, tx, tx + 4), block(faded, ty, ty + 4, tx, tx + 4))
            bots = (block(bright, ty + 4, ty + 8, tx, tx + 4), block(faded, ty + 4, ty + 8, tx, tx + 4))

            def state(v):
                if v[0] > 0.40:
                    return "hi"
                if v[1] > 0.25:
                    return "lo"
                if v[0] > 0.06:
                    return "ring"
                return None

            t, b = state(tops), state(bots)
            row.append((t, b))
        rows.append(row)
    return rows


def render_emblem(rows, color):
    out = []
    for row in rows:
        line = ""
        for t, b in row:
            if t is None and b is None:
                line += " "
                continue
            if t == "ring" or b == "ring":
                other = b if t == "ring" else t
                if other in (None, "ring"):
                    ch = "\u00b7"
                    line += (DARK + ch + RESET) if color else ch
                    continue
                t, b = (t if t != "ring" else None), (b if b != "ring" else None)
                if t is None and b is None:
                    line += " "
                    continue
            if t == b:
                ch = "█"
                tone = t
            elif t is None:
                ch, tone = "▄", b
            elif b is None:
                ch, tone = "▀", t
            else:
                # different tones: bright wins, drawn as full block of the stronger tone
                ch, tone = "█", "hi" if "hi" in (t, b) else "lo"
            if tone == "lo":
                ch = "░" if ch == "█" else ch
            if color:
                line += (RED if tone == "hi" else DIM) + ch + RESET
            else:
                line += ch
        out.append(line.rstrip() if not color else line)
    return out


def render_word(text, color):
    rows = [[] for _ in range(7)]
    for i, ch in enumerate(text):
        g = FONT[ch]
        for r in range(7):
            rows[r].append(g[r] + ("  " if i < len(text) - 1 else ""))
    px = ["".join(parts) for parts in rows]
    px.append(" " * len(px[0]))  # pad to an even number of pixel rows
    lines = []
    for r in range(0, len(px), 2):
        line = ""
        for top, bot in zip(px[r], px[r + 1]):
            t, b = top == "#", bot == "#"
            line += "\u2588" if t and b else "\u2580" if t else "\u2584" if b else " "
        lines.append((RED + line + RESET) if color else line.rstrip())
    return lines


def combine(emblem, word, color):
    # vertically center the wordmark next to the emblem
    tag = "Arch-based \u00b7 Open Source \u00b7 Secure by default"
    url = "github.com/arraynothere/Indonux-OS"
    word = word + [""] + [(DARK + tag + RESET) if color else tag, (DARK + url + RESET) if color else url]
    pad_top = max((len(emblem) - len(word)) // 2, 0)
    width = max(len(strip(e)) for e in emblem)
    out = []
    for i, e in enumerate(emblem):
        pad = " " * (width - len(strip(e)) + 3)
        w = word[i - pad_top] if 0 <= i - pad_top < len(word) else ""
        out.append(e + pad + w)
    return out


def strip(s):
    import re
    return re.sub(r"\033\[[0-9;]*m", "", s)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--icon", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--cols", type=int, default=30)
    args = ap.parse_args()

    os.makedirs(args.out, exist_ok=True)
    rows = emblem_rows(args.icon, args.cols)

    for color, name in ((True, "banner.ansi"), (False, "banner.txt")):
        emb = render_emblem(rows, color)
        word = render_word("INDONUX", color)
        banner = combine(emb, word, color)
        with open(os.path.join(args.out, name), "w", encoding="utf-8") as f:
            f.write("\n".join(banner) + "\n")

    with open(os.path.join(args.out, "emblem.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(render_emblem(rows, False)) + "\n")
    with open(os.path.join(args.out, "emblem.ansi"), "w", encoding="utf-8") as f:
        f.write("\n".join(render_emblem(rows, True)) + "\n")


if __name__ == "__main__":
    main()
