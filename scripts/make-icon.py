#!/usr/bin/env python3
"""Draws the app icon (from scripts/store-frames/icon.html), its DEV variant and the
launch-screen mark, so all three can be redrawn: `python3 scripts/make-icon.py`.

The mark is the detail screen's dial: a night arc from bedtime to the wake
time, lit from lavender through rose to dawn gold, ending in a star.
Needs Pillow (`pip3 install pillow`).
"""
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "App" / "Assets.xcassets"

INK = (4, 6, 19)            # nebulaVoid
DEEP = (11, 15, 41)         # nebulaDeep
INDIGO = (30, 27, 72)       # nebulaPlum
LAVENDER = (163, 153, 255)  # accentViolet
ROSE = (246, 141, 168)      # accentRose
AMBER = (251, 188, 117)     # accentAmber
GOLD = (254, 214, 157)      # accentPeach

# 24-hour dial, midnight at the top: 20:00 to 05:00.
START_DEG = 20 / 24 * 360
END_DEG = (5 / 24 * 360) + 360


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(len(a)))


def ramp(t):
    stops = [(0.0, LAVENDER), (0.45, ROSE), (0.78, AMBER), (1.0, GOLD)]
    for (t0, c0), (t1, c1) in zip(stops, stops[1:]):
        if t <= t1:
            return lerp(c0, c1, (t - t0) / (t1 - t0))
    return stops[-1][1]


def point(cx, cy, r, deg):
    a = math.radians(deg - 90)
    return cx + math.cos(a) * r, cy + math.sin(a) * r


def draw_arc(size, cx, cy, r, width, alpha_floor=0.25):
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    steps = 900
    for i in range(steps + 1):
        t = i / steps
        deg = START_DEG + (END_DEG - START_DEG) * t
        x, y = point(cx, cy, r, deg)
        a = round(255 * (alpha_floor + (1 - alpha_floor) * min(1, t * 1.6)))
        c = ramp(t)
        d.ellipse([x - width / 2, y - width / 2, x + width / 2, y + width / 2], fill=c + (a,))
    return layer


def draw_star(size, x, y, scale):
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    g = ImageDraw.Draw(glow)
    for rad, a in [(150, 70), (95, 120), (55, 200)]:
        rr = rad * scale
        g.ellipse([x - rr, y - rr, x + rr, y + rr], fill=GOLD + (a,))
    glow = glow.filter(ImageFilter.GaussianBlur(60 * scale))
    layer.alpha_composite(glow)

    d = ImageDraw.Draw(layer)
    core = 34 * scale
    d.ellipse([x - core, y - core, x + core, y + core], fill=(255, 250, 238, 255))
    # Four-point sparkle.
    arm, thick = 120 * scale, 9 * scale
    for dx, dy in [(1, 0), (0, 1)]:
        poly = [
            (x - dx * arm, y - dy * arm),
            (x + dy * thick, y + dx * thick),
            (x + dx * arm, y + dy * arm),
            (x - dy * thick, y - dx * thick),
        ]
        d.polygon(poly, fill=(255, 252, 245, 255))
    return layer


def icon():
    """The app icon is version 6 of scripts/store-frames/icon-polish.html, picked
    by Jakub on 2026-11-10, in the same look as the App Store frames. Rendered
    with headless Chrome. Flat on purpose: iOS adds its own Liquid Glass."""
    import subprocess, tempfile
    chrome = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    html = ROOT / "scripts" / "store-frames" / "icon-polish.html"
    with tempfile.TemporaryDirectory() as tmp:
        png = Path(tmp) / "icon.png"
        subprocess.run([chrome, "--headless=new", "--disable-gpu", "--hide-scrollbars",
                        "--force-device-scale-factor=1", "--virtual-time-budget=2000",
                        "--window-size=1024,1024", f"--screenshot={png}", f"file://{html}?v=6"],
                       check=True, capture_output=True)
        out = Image.open(png).convert("RGB")
    assert out.size == (1024, 1024), out.size
    out.save(ASSETS / "AppIcon.appiconset" / "AppIcon.png")
    dev_icon(out)


def dev_icon(icon):
    """The same icon with a DEV band, for Debug builds, so the dev app is
    never mistaken for the App Store one on the home screen."""
    img = icon.copy()
    d = ImageDraw.Draw(img)
    d.rectangle([0, 760, 1024, 1024], fill=(229, 57, 53))
    font = ImageFont.truetype("/System/Library/Fonts/SFNS.ttf", 190)
    font.set_variation_by_name("Bold")
    d.text((512, 892), "DEV", font=font, fill=(255, 255, 255), anchor="mm")
    folder = ASSETS / "AppIconDev.appiconset"
    folder.mkdir(exist_ok=True)
    img.save(folder / "AppIcon.png")
    (folder / "Contents.json").write_text((ASSETS / "AppIcon.appiconset" / "Contents.json").read_text())


def launch_mark():
    """The dial alone on transparent, for the launch screen's centre."""
    for scale in (2, 3):
        ss = 4
        pt = 132
        size = pt * scale * ss
        img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        cx = cy = size / 2
        r = size * 0.36
        u = size / 1024  # units relative to the icon's drawing

        track = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        td = ImageDraw.Draw(track)
        tw = max(1, round(9 * u))
        td.ellipse([cx - r, cy - r, cx + r, cy + r], outline=(255, 255, 255, 40), width=tw)
        img.alpha_composite(track)

        width = 46 * u
        img.alpha_composite(draw_arc(size, cx, cy, r, width * 1.8).filter(ImageFilter.GaussianBlur(24 * u)))
        img.alpha_composite(draw_arc(size, cx, cy, r, width))
        sx, sy = point(cx, cy, r, END_DEG)
        img.alpha_composite(draw_star(size, sx, sy, u * 0.8))

        name = "LaunchMark.png" if scale == 2 else "LaunchMark@3x.png"
        img.resize((pt * scale, pt * scale), Image.LANCZOS).save(ASSETS / "LaunchMark.imageset" / name)


if __name__ == "__main__":
    (ASSETS / "LaunchMark.imageset").mkdir(exist_ok=True)
    icon()
    launch_mark()
