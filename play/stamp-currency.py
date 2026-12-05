"""Chroma-key magenta and stamp exact values onto coin/note art."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

IMG = Path(__file__).resolve().parents[1] / "art" / "source-images"
OUT = Path(__file__).resolve().parents[1] / "godot" / "assets" / "ui"
FONT = Path(r"C:\Windows\Fonts\arialbd.ttf")

JOBS = [
    (IMG / "33.jpg", OUT / "coin_1.png", "1", "coin"),
    (IMG / "32.jpg", OUT / "coin_2.png", "2", "coin"),
    (IMG / "30.jpg", OUT / "coin_5.png", "5", "coin"),
    (IMG / "31.jpg", OUT / "note_10.png", "10", "note"),
    (IMG / "34.jpg", OUT / "note_20.png", "20", "note"),
    (IMG / "35.jpg", OUT / "note_50.png", "50", "note"),
]


def key_magenta(im: Image.Image) -> Image.Image:
    src = im.convert("RGBA")
    pix = src.load()
    w, h = src.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = pix[x, y]
            if r > 190 and b > 170 and g < 90 and (r - g) > 80:
                pix[x, y] = (r, g, b, 0)
    return src


def stamp(im: Image.Image, text: str, kind: str) -> Image.Image:
    w, h = im.size
    size = int(h * (0.22 if kind == "coin" else 0.34))
    font = ImageFont.truetype(str(FONT), size)
    layer = Image.new("RGBA", im.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    bbox = draw.textbbox((0, 0), text, font=font)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    if kind == "coin":
        x = (w - tw) / 2 - bbox[0]
        y = h * 0.70 - th / 2 - bbox[1]
        fill = (255, 248, 220, 255)
    else:
        x = w * 0.34 - tw / 2 - bbox[0]
        y = (h - th) / 2 - bbox[1]
        fill = (255, 255, 255, 255)
    outline = (20, 24, 40, 255)
    for dx, dy in ((-4, 0), (4, 0), (0, -4), (0, 4), (-3, -3), (3, 3), (-3, 3), (3, -3)):
        draw.text((x + dx, y + dy), text, font=font, fill=outline)
    draw.text((x, y), text, font=font, fill=fill)
    return Image.alpha_composite(im, layer)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for src, dest, text, kind in JOBS:
        im = key_magenta(Image.open(src))
        alpha = im.split()[-1]
        bbox = alpha.getbbox()
        if bbox:
            pad = 16
            l = max(0, bbox[0] - pad)
            t = max(0, bbox[1] - pad)
            r = min(im.width, bbox[2] + pad)
            b = min(im.height, bbox[3] + pad)
            im = im.crop((l, t, r, b))
        im = stamp(im, text, kind)
        im.save(dest, "PNG")
        print(dest.name, im.size)


if __name__ == "__main__":
    main()
