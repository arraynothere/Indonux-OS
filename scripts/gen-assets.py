#!/usr/bin/env python3
"""Build the visual assets of Indonux from branding/icon.png.

Writes into overlay/ and archiso/ so that the files ship with the ISO:
  wallpapers   overlay/usr/share/backgrounds/indonux/
  app icons    overlay/usr/share/icons/hicolor/<size>/apps/indonux.png
  boot splash  archiso/syslinux/splash.png, archiso/grub/splash.png

Usage: scripts/gen-assets.py [--root .]
"""
import argparse
import os

import numpy as np
from PIL import Image, ImageFilter

BG_EDGE = np.array([5, 0, 0], dtype=float)
BG_CORE = np.array([58, 4, 8], dtype=float)
RED = (236, 22, 44)
DIM_RED = (96, 10, 16)

FONT = {
    "I": ["#####", "  #  ", "  #  ", "  #  ", "  #  ", "  #  ", "#####"],
    "N": ["#   #", "##  #", "##  #", "# # #", "#  ##", "#  ##", "#   #"],
    "D": ["#### ", "#   #", "#   #", "#   #", "#   #", "#   #", "#### "],
    "O": [" ### ", "#   #", "#   #", "#   #", "#   #", "#   #", " ### "],
    "U": ["#   #", "#   #", "#   #", "#   #", "#   #", "#   #", " ### "],
    "X": ["#   #", "#   #", " # # ", "  #  ", " # # ", "#   #", "#   #"],
}


def gradient(w, h, cx=0.5, cy=0.5):
    ys, xs = np.mgrid[0:h, 0:w]
    d = np.sqrt(((xs / w - cx) * (w / h)) ** 2 + (ys / h - cy) ** 2)
    t = np.clip(1.0 - d / 0.95, 0, 1) ** 1.6
    img = BG_EDGE[None, None, :] * (1 - t[..., None]) + BG_CORE[None, None, :] * t[..., None]
    return img


def recolor_icon(icon, size):
    """Re-tint the icon for dark backgrounds: keep the red, dim the pale parts."""
    icon = icon.resize((size, size), Image.LANCZOS)
    a = np.asarray(icon).astype(float)
    alpha = a[..., 3] / 255.0
    sat = (a[..., 0] - a[..., 1]) / 255.0
    strong = np.clip((sat - 0.5) / 0.4, 0, 1)
    out = np.zeros_like(a)
    for c in range(3):
        out[..., c] = RED[c] * strong + DIM_RED[c] * (1 - strong)
    out[..., 3] = alpha * 255
    return Image.fromarray(out.astype(np.uint8), "RGBA"), (alpha * strong)


def compose(w, h, icon, emblem_frac=0.52, cy=0.46, wordmark=True, dim=1.0):
    base = Image.fromarray(gradient(w, h).astype(np.uint8), "RGB").convert("RGBA")
    inner = int(h * emblem_frac)
    size = int(inner * 1.4)  # transparent margin so the glow is not clipped
    pad = (size - inner) // 2
    padded = Image.new("RGBA", (inner, inner), (0, 0, 0, 0))
    padded.alpha_composite(icon.resize((inner, inner), Image.LANCZOS))
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.alpha_composite(padded, (pad, pad))
    tinted, glow_mask = recolor_icon(canvas, size)
    # soft glow behind the bright parts
    glow = Image.fromarray((glow_mask * 255).astype(np.uint8), "L").filter(
        ImageFilter.GaussianBlur(size * 0.04)
    )
    glow_layer = Image.new("RGBA", (size, size), (200, 10, 25, 0))
    glow_layer.putalpha(glow.point(lambda v: int(v * 0.55 * dim)))
    x = (w - size) // 2
    y = int(h * cy - size / 2)
    base.alpha_composite(glow_layer, (x, y))
    y_word_anchor = y + pad + inner
    if dim != 1.0:
        tinted.putalpha(tinted.getchannel("A").point(lambda v: int(v * dim)))
    base.alpha_composite(tinted, (x, y))

    if wordmark:
        cell = max(int(h * 0.011), 3)
        word = "INDONUX"
        gap = 2
        total_w = len(word) * 5 * cell + (len(word) - 1) * gap * cell
        px0 = (w - total_w) // 2
        py0 = y_word_anchor + int(h * 0.07)
        layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        pix = layer.load()
        cx = px0
        for ch in word:
            for r, row in enumerate(FONT[ch]):
                for c, v in enumerate(row):
                    if v == "#":
                        for dy in range(cell):
                            for dx in range(cell):
                                pix[cx + c * cell + dx, py0 + r * cell + dy] = RED + (int(255 * dim),)
            cx += (5 + gap) * cell
        base.alpha_composite(layer)
    return base.convert("RGB")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=".")
    args = ap.parse_args()
    root = args.root
    icon = Image.open(os.path.join(root, "branding/icon.png")).convert("RGBA")

    wp_dir = os.path.join(root, "overlay/usr/share/backgrounds/indonux")
    os.makedirs(wp_dir, exist_ok=True)
    compose(1920, 1080, icon).save(os.path.join(wp_dir, "indonux-default-1920x1080.png"), optimize=True)
    compose(3840, 2160, icon).save(os.path.join(wp_dir, "indonux-default-3840x2160.png"), optimize=True)
    compose(1920, 1080, icon, emblem_frac=0.9, cy=0.5, wordmark=False, dim=0.28).save(
        os.path.join(wp_dir, "indonux-emblem-1920x1080.png"), optimize=True
    )
    # plain dark wallpaper without any logo
    Image.fromarray(gradient(1920, 1080).astype(np.uint8), "RGB").save(
        os.path.join(wp_dir, "indonux-dark-1920x1080.png"), optimize=True
    )

    for s in (16, 22, 24, 32, 48, 64, 128, 256, 512):
        d = os.path.join(root, f"overlay/usr/share/icons/hicolor/{s}x{s}/apps")
        os.makedirs(d, exist_ok=True)
        icon.resize((s, s), Image.LANCZOS).save(os.path.join(d, "indonux.png"), optimize=True)
    pix = os.path.join(root, "overlay/usr/share/pixmaps")
    os.makedirs(pix, exist_ok=True)
    icon.resize((256, 256), Image.LANCZOS).save(os.path.join(pix, "indonux.png"), optimize=True)
    icon.resize((256, 256), Image.LANCZOS).save(os.path.join(pix, "distributor-logo-indonux.png"), optimize=True)

    compose(640, 480, icon, emblem_frac=0.42, cy=0.38, wordmark=True, dim=1.0).save(
        os.path.join(root, "archiso/syslinux/splash.png"), optimize=True
    )
    compose(1920, 1080, icon, emblem_frac=0.30, cy=0.22, wordmark=False, dim=0.9).save(
        os.path.join(root, "archiso/grub/splash.png"), optimize=True
    )
    print("assets written")


if __name__ == "__main__":
    main()
