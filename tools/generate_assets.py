"""Gera logo, banner, prints e GIF demonstrativo do ARA 312.

Uso:  python tools/generate_assets.py
Requer Pillow (apenas para gerar os assets; o agente em si não precisa dele).
"""

from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"
ASSETS.mkdir(exist_ok=True)

BG = (23, 18, 51)
CARD = (36, 26, 77)
LINE = (79, 70, 168)
TEXT = (241, 239, 255)
MUTED = (199, 194, 245)
INDIGO = (99, 102, 241)
VIOLET = (139, 92, 246)
MAGENTA = (236, 72, 153)
GOLD = (251, 191, 36)
GREEN = (74, 222, 128)

FONT_DIR = Path("/usr/share/fonts/truetype/dejavu")


def font(size: int, bold: bool = False, mono: bool = False) -> ImageFont.FreeTypeFont:
    name = ("DejaVuSansMono" if mono else "DejaVuSans") + ("-Bold" if bold else "") + ".ttf"
    return ImageFont.truetype(str(FONT_DIR / name), size)


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def gradient(size, stops=(INDIGO, VIOLET, MAGENTA)) -> Image.Image:
    width, height = size
    img = Image.new("RGB", size)
    px = img.load()
    for y in range(height):
        for x in range(width):
            t = (x / max(width - 1, 1) + y / max(height - 1, 1)) / 2
            if t < 0.5:
                px[x, y] = lerp(stops[0], stops[1], t * 2)
            else:
                px[x, y] = lerp(stops[1], stops[2], (t - 0.5) * 2)
    return img


def rounded_gradient(size, radius) -> Image.Image:
    base = gradient(size).convert("RGBA")
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius, fill=255)
    base.putalpha(mask)
    return base


def glow_background(size) -> Image.Image:
    img = Image.new("RGB", size, BG)
    glow = Image.new("RGB", size, (0, 0, 0))
    draw = ImageDraw.Draw(glow)
    draw.ellipse([-220, -260, 620, 420], fill=(60, 50, 180))
    draw.ellipse([size[0] - 560, -240, size[0] + 240, 420], fill=(150, 40, 110))
    glow = glow.filter(ImageFilter.GaussianBlur(120))
    return Image.blend(img, Image.blend(img, glow, 0.85), 0.9)


def draw_logo(size: int = 1024) -> Image.Image:
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    tile = rounded_gradient((size, size), int(size * 0.23))
    img.alpha_composite(tile)
    draw = ImageDraw.Draw(img)
    white = (255, 255, 255, 255)
    # "n!" em branco, com a base em dourado
    f = font(int(size * 0.42), bold=True)
    draw.text((size / 2, size * 0.44), "n!", font=f, fill=white, anchor="mm")
    draw.line([(size*0.30, size*0.70), (size*0.70, size*0.70)], fill=(251, 191, 36, 255), width=max(5, size//70))
    f2 = font(int(size * 0.115), bold=True)
    draw.text((size / 2, size * 0.865), "ARA 312", font=f2, fill=white, anchor="mm")
    return img


def save_logo() -> None:
    draw_logo(1024).save(ASSETS / "logo.png")
    (ASSETS / "logo.svg").write_text(
        """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="#6366f1"/><stop offset=".55" stop-color="#8b5cf6"/>
    <stop offset="1" stop-color="#ec4899"/></linearGradient></defs>
  <rect width="1024" height="1024" rx="235" fill="url(#g)"/>
  <text x="512" y="620" text-anchor="middle" font-family="Arial,sans-serif" font-size="420" font-weight="bold" fill="#ffffff">n!</text>
  <rect x="307" y="700" width="410" height="26" fill="#fbbf24"/>
  <text x="512" y="905" text-anchor="middle" font-family="Arial,sans-serif" font-size="118" font-weight="bold" fill="#ffffff">ARA 312</text>
</svg>
""",
        encoding="utf-8",
    )


def save_banner() -> None:
    img = glow_background((1600, 520))
    draw = ImageDraw.Draw(img)
    img.paste(draw_logo(340), (90, 90), draw_logo(340))
    draw.text((500, 118), "ARA 312", font=font(104, bold=True), fill=TEXT)
    draw.text((504, 246), "Um agente com uma função específica:", font=font(38), fill=MUTED)
    draw.text((504, 300), "combinatória e probabilidade em Ada, passo a passo.", font=font(31, bold=True), fill=INDIGO)
    chips = ["fatorial · n!", "binomial", "aniversário", "dados · cartas", "Bayes"]
    x = 504
    for chip in chips:
        w = draw.textlength(chip, font=font(26, bold=True)) + 42
        draw.rounded_rectangle([x, 392, x + w, 452], 30, outline=LINE, width=2, fill=CARD)
        draw.text((x + w / 2, 422), chip, font=font(26, bold=True), fill=TEXT, anchor="mm")
        x += w + 16
    img.save(ASSETS / "banner.png")


def browser_frame(title: str) -> tuple[Image.Image, ImageDraw.ImageDraw]:
    img = glow_background((1400, 900))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle([60, 50, 1340, 850], 28, fill=(27, 20, 64), outline=LINE, width=2)
    for i, color in enumerate([(255, 95, 86), (255, 189, 46), (39, 201, 63)]):
        draw.ellipse([92 + i * 34, 82, 112 + i * 34, 102], fill=color)
    draw.rounded_rectangle([220, 74, 820, 110], 18, fill=CARD)
    draw.text((244, 92), title, font=font(20, mono=True), fill=MUTED, anchor="lm")
    return img, draw


def save_screenshot_web() -> None:
    img, draw = browser_frame("127.0.0.1:3120")
    logo = draw_logo(92)
    img.paste(logo, (130, 160), logo)
    draw.text((130, 286), "ARA 312", font=font(64, bold=True), fill=TEXT)
    draw.text((132, 366), "Combinatória e probabilidade em Ada, passo a passo.", font=font(28), fill=MUTED)
    draw.rounded_rectangle([130, 430, 1270, 790], 26, fill=CARD, outline=LINE, width=2)
    draw.rounded_rectangle([165, 465, 1010, 535], 18, fill=(27, 20, 64), outline=INDIGO, width=2)
    draw.text((190, 500), "combinação de 10 tomados 3 a 3", font=font(30, mono=True), fill=TEXT, anchor="lm")
    draw.rounded_rectangle([1030, 465, 1235, 535], 18, fill=INDIGO)
    draw.text((1132, 500), "Resolver", font=font(28, bold=True), fill=(27, 20, 64), anchor="mm")
    draw.text((165, 575), "COMBINAÇÃO", font=font(21, bold=True), fill=MAGENTA)
    draw.text((165, 612), "120", font=font(54, bold=True), fill=TEXT)
    draw.text((165, 692), "1. A ordem não importa: C(n, k) = n! / (k! (n - k)!).", font=font(27), fill=MUTED)
    draw.text((165, 734), "2. C(10, 3) = 120.", font=font(27), fill=MUTED)
    img.save(ASSETS / "screenshot-web.png")


def save_screenshot_cli() -> None:
    img, draw = browser_frame("terminal — ara312")
    lines = [
        ("$ ara312 \"binomial n=10 p=0,5 P(X=5)\"", INDIGO, True),
        ("", TEXT, False),
        ("ARA 312 · Binomial — P(X = k)", TEXT, True),
        ("  Entrada  : n = 10, p = 0,5, k = 5", MUTED, False),
        ("  Resultado: 0,24609375", GOLD, True),
        ("  Passo a passo:", MUTED, False),
        ("    1. P(X = k) = C(n, k) p^k (1 - p)^(n - k).", MUTED, False),
        ("    2. C(10, 5) = 252.", MUTED, False),
        ("    3. P(X = 5) = 0,24609375.", MUTED, False),
        ("  LaTeX    : P(X = 5) = 0,24609375", MAGENTA, False),
        ("", TEXT, False),
        ("$ ara312 \"aniversário com 23 pessoas\"", INDIGO, True),
        ("  Resultado: 0,5072972343", GOLD, True),
    ]
    y = 175
    for text, color, bold in lines:
        draw.text((120, y), text, font=font(30, bold=bold, mono=True), fill=color)
        y += 48
    img.save(ASSETS / "screenshot-cli.png")


def save_screenshot_graph() -> None:
    """Distribuição binomial n=10, p=0,5: P(X=k) para k = 0..10."""
    img = glow_background((1400, 900))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle([60, 50, 1340, 850], 28, fill=(27, 20, 64), outline=LINE, width=2)
    draw.text((120, 100), "Binomial n=10, p=0,5   ·   P(X = 5) = 0,24609375",
              font=font(38, bold=True), fill=TEXT)
    left, top, right, bottom = 150, 190, 1250, 770
    for i in range(11):
        x = left + i * (right - left) / 10
        y = top + i * (bottom - top) / 10
        draw.line([x, top, x, bottom], fill=(79, 70, 168), width=1)
        draw.line([left, y, right, y], fill=(79, 70, 168), width=1)
    # P(X=k) = C(10,k) / 1024
    probs = [math.comb(10, k) / 1024 for k in range(11)]
    max_p = max(probs)
    bw = 68
    for k, p in enumerate(probs):
        x0 = left + 55 + k * (right - left - 110) / 10 - bw // 2
        y0 = bottom - p / max_p * (bottom - top - 120)
        color = MAGENTA if k == 5 else INDIGO
        draw.rounded_rectangle([x0, y0, x0 + bw, bottom], 12, fill=color + (220,))
        draw.text((x0 + bw / 2, y0 - 34), f"{p:.3f}".replace(".", ","),
                  font=font(26, bold=True), fill=TEXT, anchor="mm")
        draw.text((x0 + bw / 2, bottom + 34), str(k), font=font(28), fill=MUTED, anchor="mm")
    draw.rounded_rectangle([170, 215, 560, 315], 18, fill=CARD, outline=LINE)
    draw.rectangle([200, 240, 255, 262], fill=INDIGO)
    draw.text((270, 251), "P(X = k)", font=font(27, bold=True), fill=TEXT, anchor="lm")
    draw.rectangle([200, 280, 255, 302], fill=MAGENTA)
    draw.text((270, 291), "moda: k = 5", font=font(27, bold=True), fill=TEXT, anchor="lm")
    img.save(ASSETS / "screenshot-stats.png")


def save_demo_gif() -> None:
    prompt = "combinação de 10 tomados 3 a 3"
    frames: list[Image.Image] = []
    total = 42
    for frame_no in range(total):
        img = glow_background((960, 540))
        draw = ImageDraw.Draw(img)
        logo = draw_logo(72)
        img.paste(logo, (56, 44), logo)
        draw.text((148, 58), "ARA 312", font=font(42, bold=True), fill=TEXT)
        draw.text((150, 108), "combinatória e probabilidade", font=font(21), fill=MUTED)
        draw.rounded_rectangle([56, 168, 904, 486], 24, fill=CARD, outline=LINE, width=2)
        draw.rounded_rectangle([86, 198, 744, 262], 16, fill=(27, 20, 64), outline=INDIGO, width=2)
        typed = prompt[: max(0, int(len(prompt) * min(frame_no, 20) / 20))]
        cursor = "▌" if frame_no < 22 and frame_no % 2 == 0 else ""
        draw.text((108, 230), typed + cursor, font=font(25, mono=True), fill=TEXT, anchor="lm")
        draw.rounded_rectangle([762, 198, 874, 262], 16, fill=INDIGO)
        draw.text((818, 230), "Resolver", font=font(22, bold=True), fill=(27, 20, 64), anchor="mm")
        if frame_no >= 24:
            draw.text((86, 292), "COMBINAÇÃO", font=font(18, bold=True), fill=MAGENTA)
        if frame_no >= 27:
            draw.text((86, 330), "120", font=font(44, bold=True), fill=GOLD)
        if frame_no >= 31:
            draw.text((86, 404), "C(10, 3) = 10! / (3! · 7!) = 120", font=font(24), fill=MUTED)
        if frame_no >= 35:
            draw.text((86, 442), "A ordem não importa.", font=font(24), fill=MUTED)
        frames.append(img)
    frames[0].save(
        ASSETS / "demo.gif", save_all=True, append_images=frames[1:],
        duration=95, loop=0, optimize=True,
    )


if __name__ == "__main__":
    save_logo()
    save_banner()
    save_screenshot_web()
    save_screenshot_cli()
    save_screenshot_graph()
    save_demo_gif()
    print(f"Assets gerados em {ASSETS}")
