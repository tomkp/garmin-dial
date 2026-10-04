"""Draws the face's two bitmaps into resources/drawables:

- checker.png, the always-on face's mask: a checkerboard of black and clear
  pixels, a pixel bigger than the screen each way, so it covers the screen
  drawn a pixel to the left or not. See DialFaceView.drawAlwaysOn.
- launcher_icon.png, the face in miniature.

Run it with `python3 scripts/drawables.py` (it needs Pillow and numpy).
"""
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SCREEN = 390
INK, GREY, SIGNAL, HEART = (242, 240, 234), (138, 141, 147), (255, 194, 26), (255, 69, 58)


def checker():
    size = SCREEN + 2
    rows, columns = np.indices((size, size))
    alpha = np.where((rows + columns) % 2 == 0, 255, 0).astype(np.uint8)
    pixels = np.zeros((size, size, 4), dtype=np.uint8)
    pixels[..., 3] = alpha
    Image.fromarray(pixels, "RGBA").save(ROOT / "resources/drawables/checker.png")


def icon():
    size, scale = 54, 8
    big = size * scale
    image = Image.new("RGB", (big, big), (0, 0, 0))
    draw = ImageDraw.Draw(image)
    c = big / 2

    def bar(angle, start, end, width, colour):
        s, k = math.sin(angle), math.cos(angle)
        draw.line([(c + start * s, c - start * k), (c + end * s, c - end * k)], fill=colour, width=int(width))

    for hour in range(12):
        bar(hour * math.pi / 6, 20 * scale, 26 * scale, 2.5 * scale, INK)
    bar(math.radians(300), -2 * scale, 12 * scale, 3 * scale, INK)  # 10 o'clock
    bar(math.radians(60), -2 * scale, 18 * scale, 2.2 * scale, INK)  # 10 past
    bar(math.radians(200), -5 * scale, 21 * scale, 1 * scale, SIGNAL)
    draw.ellipse((c - 2 * scale, c - 2 * scale, c + 2 * scale, c + 2 * scale), fill=SIGNAL)
    image.resize((size, size), Image.LANCZOS).save(ROOT / "resources/drawables/launcher_icon.png")


checker()
icon()
print("Drew resources/drawables/checker.png and launcher_icon.png")
