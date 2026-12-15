"""Okładka strony na itch.io (630x500): pas tła menu (niebo, góry, gród z ogniem) z logo Watry, powiększony 2x
piksel w piksel (bez rozmycia). Użycie: python tools/itch_cover.py [plik] (domyślnie docs/itch/okladka.png)"""
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CROP = (22, 240, 337, 490)  # 315x250 z tła 360x800 -> x2 = 630x500
LOGO_Y = 12


def main() -> None:
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "docs", "itch", "okladka.png")
    bg = Image.open(os.path.join(ROOT, "assets", "menu", "background.png")).convert("RGBA")
    logo = Image.open(os.path.join(ROOT, "assets", "menu", "logo.png")).convert("RGBA")
    cover = bg.crop(CROP)
    cover.alpha_composite(logo, ((cover.width - logo.width) // 2, LOGO_Y))
    cover = cover.resize((cover.width * 2, cover.height * 2), Image.NEAREST).convert("RGB")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    cover.save(out)
    print(out, cover.size)


if __name__ == "__main__":
    main()
