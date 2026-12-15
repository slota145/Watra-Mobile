#!/usr/bin/env python3
"""Grafiki grodu Ostoi (baza w grze): budynki i drobiazgi z Watry (assets/village/), ziemia z placem i ścieżkami
oraz palisada z pali - wszystko do assets/hub/. Układ (co gdzie stoi i czego postać nie przejdzie) zapisuje do
assets/hub/layout.json, które czyta ProtoHub (scripts/proto/proto_hub.gd).

Współrzędne jak w grze: (0, 0) to środek bazy, y w dół; pozycja rzeczy = środek jej podstawy (sortowanie po Y).
Miejsca postaci i Watry (WATRA, SMITH, ...) muszą się zgadzać z arena.gd (WATRA_POS, SMITH_POS, ...).

Użycie: python tools/hub_art.py [ścieżka do klonu Watry, domyślnie ../Watra albo /home/user/slota145/watra]
"""
import json
import math
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "hub")
WATRA_DIRS = [os.path.join(ROOT, "..", "Watra"), "/home/user/slota145/watra"]

# --- układ (zgodny z arena.gd) ---
WATRA = (0, -60)
SMITH = (-190, -20)
SHOP = (190, -30)
MARKET = (215, 205)
STASH = (-170, 185)
RUNE = (0, -205)
DEEP_WATRA = (245, -235)
DUMMIES = [(-215, 335), (-120, 320), (-165, 395)]
HERO_START = (0, 40)
# palisada: zaokrąglony prostokąt (superelipsa) - środek, półosie, „kanciastość”; brama na dole
WALL_CENTER = (0, 5)
WALL_RADII = (335, 440)
WALL_ROUND = 6.0
GATE_HALF = 62
# ziemia: obraz od GROUND_POS, rozmiar GROUND_SIZE (z zapasem za palisadą)
GROUND_POS = (-480, -600)
GROUND_SIZE = (960, 1220)
EDGE_COLOR = (28, 41, 26)  # = arena.EDGE_COLOR

# budynki: plik(i) z Watry, środek podstawy, ile pikseli od dołu obrazka do podstawy, głębokość zabudowy (px w górę)
BUILDINGS = [
    ("smithy", ["smithy_floor.png", "smithy_roof.png"], (-225, -70), 6, 70),
    ("shop", ["shop_floor.png", "shop_roof.png"], (225, -85), 4, 60),
    ("sage_hut", ["sage_hut_floor.png", "sage_hut_roof.png"], (0, -250), 4, 70),
    ("warehouse", ["warehouse_floor.png", "warehouse_roof.png"], (-215, 145), 4, 70),
    ("cottage_0", ["cottage_0.png"], (-268, -300), 8, 30),
    ("cottage_1", ["cottage_1.png"], (268, -330), 8, 30),
    ("cottage_2", ["cottage_0.png"], (-275, 330), 8, 30),
]
# drobiazgi: plik, (klatka, liczba klatek) albo None, pozycja, promień przeszkody (0 - przechodni)
PROPS = [
    ("well.png", None, (95, 85), 12),
    ("notice_board.png", None, (88, -150), 14),
    ("bunting.png", None, (-88, -150), 0),
    ("torch_stand.png", None, (-115, -120), 7), ("torch_stand.png", None, (115, -120), 7),
    ("torch_stand.png", None, (-40, 300), 7), ("torch_stand.png", None, (40, 300), 7),
    ("banner.png", None, (-45, 425), 0), ("banner.png", None, (45, 425), 0),
    ("covered_wagon.png", None, (115, 385), 18), ("horse.png", (0, 2), (165, 395), 14),
    ("water_trough.png", None, (205, 405), 10),
    ("deco_signpost.png", None, (32, 130), 5),
    ("stall_bread.png", None, (160, 170), 16), ("stall_veg.png", None, (275, 172), 16),
    ("deco_market_stall.png", None, (285, 250), 16),
    ("deco_chickens.png", None, (-262, 245), 0),
    ("wood_pile.png", (2, 3), (-300, -150), 16),
    ("deco_beehive.png", None, (-300, -215), 8), ("deco_beehive.png", None, (-275, -205), 8),
    ("deco_flower_bed.png", None, (300, 20), 0),
    ("barrel.png", None, (-150, -45), 6), ("crate.png", None, (-140, -30), 6),
    ("grain_sacks.png", None, (-150, 160), 8), ("sack.png", None, (-275, 175), 6),
    ("deco_rain_barrel.png", None, (300, -75), 7),
    ("hay_pile.png", None, (-230, 395), 10), ("deco_wheelbarrow.png", None, (-290, 400), 9),
    ("deco_lamp_post.png", None, (150, 75), 5),
    ("bench.png", None, (-95, 30), 8),
]
# ziemia: plac (elipsa) i ścieżki (od, do, szerokość)
PLAZA = ((-150, -165), (150, 95))
PATHS = [
    ((0, 90), (0, 470), 46),
    ((-120, -40), (-225, -40), 36), ((120, -40), (225, -55), 36),
    ((-90, 60), (-200, 175), 34), ((90, 60), (205, 195), 34),
    ((0, -170), (0, -250), 40),
    ((-120, -110), (-268, -300), 22), ((130, -120), (245, -235), 24), ((245, -235), (268, -330), 18),
    ((-30, 330), (-165, 360), 26),
]
WALL_DIRT = 16  # pas ubitej ziemi pod palisadą (px po obu stronach)


def watra_dir():
    if len(sys.argv) > 1:
        return sys.argv[1]
    for d in WATRA_DIRS:
        if os.path.isdir(os.path.join(d, "assets", "village")):
            return d
    sys.exit("Nie znalazłem klonu Watry (assets/village) - podaj ścieżkę jako argument.")


def main():
    random.seed(7)
    village = os.path.join(watra_dir(), "assets", "village")
    os.makedirs(OUT, exist_ok=True)

    def load(name):
        return Image.open(os.path.join(village, name)).convert("RGBA")

    layout = {"ground": {"file": "ground.png", "pos": GROUND_POS}, "sprites": [], "blocks": []}

    def add(file, pos, im, base_gap=0):
        # węzeł w punkcie podstawy, obrazek nad nim (offset = lewy górny róg względem węzła)
        layout["sprites"].append({"file": file, "pos": list(pos),
                                  "offset": [-(im.width // 2), -(im.height - base_gap)]})

    # --- budynki ---
    for name, files, pos, gap, depth in BUILDINGS:
        im = load(files[0])
        for f in files[1:]:
            im.alpha_composite(load(f))
        im = im.crop(im.getbbox())
        im.save(os.path.join(OUT, name + ".png"))
        add(name + ".png", pos, im, gap)
        # zabudowa: rzędy kółek od podstawy w górę (postać nie wchodzi w ścianę ani za dom)
        half = im.width / 2 - 8
        y = pos[1] - 8
        while y > pos[1] - depth:
            x = pos[0] - half
            while x <= pos[0] + half + 0.1:
                layout["blocks"].append([round(x), round(y), 16])
                x += 18
            y -= 14

    # --- drobiazgi ---
    used = {}
    for file, frame, pos, block in PROPS:
        im = load(file)
        out_name = file
        if frame is not None:
            i, n = frame
            w = im.width // n
            im = im.crop((i * w, 0, (i + 1) * w, im.height))
            out_name = file.replace(".png", "_%d.png" % i)
        box = im.getbbox()
        im = im.crop((box[0], box[1], box[2], im.height))  # bez pustych brzegów, dół zostaje (cień)
        if out_name not in used:
            im.save(os.path.join(OUT, out_name))
            used[out_name] = True
        add(out_name, pos, im)
        if block > 0:
            layout["blocks"].append([pos[0], pos[1] - 3, block])

    # --- palisada ---
    stakes_sheet = load("palisade_stake.png")
    sw = stakes_sheet.width // 9
    stakes = [stakes_sheet.crop((i * sw, 0, (i + 1) * sw, stakes_sheet.height)) for i in range(9)]
    weights = [5, 4, 0.4, 0.4, 2, 2, 0.4, 1, 1]  # jak Settlement.STAKE_WEIGHTS w Watrze
    tower = load("palisade_tower.png")
    tower = tower.crop((0, 0, tower.width // 2, tower.height))  # arkusz ma dwie wersje wieży - pierwsza
    gate = load("gate_arch.png")

    def wall_point(t):
        c, s = math.cos(t), math.sin(t)
        e = 2.0 / WALL_ROUND
        return (WALL_CENTER[0] + WALL_RADII[0] * math.copysign(abs(c) ** e, c),
                WALL_CENTER[1] + WALL_RADII[1] * math.copysign(abs(s) ** e, s))

    # pale co 6 px w poziomie / 3,5 px w pionie (na bokach widać je jeden za drugim - jak w Watrze)
    points = []
    t = 0.0
    last = wall_point(0.0)
    points.append(last)
    while t < 2 * math.pi:
        t += 0.00001  # drobno: przy osiach superelipsa „skacze” (inaczej dziury w środku boków)
        p = wall_point(t)
        dx, dy = (p[0] - last[0]) / 6.0, (p[1] - last[1]) / 3.5
        if dx * dx + dy * dy >= 1.0:
            points.append(p)
            last = p
    tower_spots = [wall_point(a) for a in (-math.pi * 0.75, -math.pi * 0.25, math.pi * 0.25, math.pi * 0.75)]
    gate_y = WALL_CENTER[1] + WALL_RADII[1]
    bands = {"wall_top": [], "wall_bottom_l": [], "wall_bottom_r": [], "wall_left": [], "wall_right": []}
    for p in points:
        if p[1] > 0 and abs(p[0]) < GATE_HALF:
            continue  # brama
        if any(math.hypot(p[0] - tx, (p[1] - ty) * 1.6) < 22 for tx, ty in tower_spots):
            continue  # pod wieżą
        if p[1] < WALL_CENTER[1] - WALL_RADII[1] * 0.82:
            band = "wall_top"
        elif p[1] > WALL_CENTER[1] + WALL_RADII[1] * 0.82:
            band = "wall_bottom_l" if p[0] < 0 else "wall_bottom_r"
        else:
            band = "wall_left" if p[0] < 0 else "wall_right"
        bands[band].append(p)
    for band, pts in bands.items():
        pts.sort(key=lambda p: p[1])  # dalsze (wyżej) najpierw
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        x0, x1 = int(min(xs)) - sw, int(max(xs)) + sw
        y0, y1 = int(min(ys)) - stakes_sheet.height - 2, int(max(ys)) + 2
        im = Image.new("RGBA", (x1 - x0, y1 - y0))
        for p in pts:
            s = random.choices(stakes, weights)[0]
            im.alpha_composite(s, (int(round(p[0] - sw / 2 - x0)), int(round(p[1] - s.height - y0))))
        im.save(os.path.join(OUT, band + ".png"))
        # górny i dolne pasy sortują się po swojej linii; boki - po górze (postać zawsze przed nimi)
        anchor_y = int(round(sum(ys) / len(ys))) if band.startswith(("wall_top", "wall_bottom")) else y0
        layout["sprites"].append({"file": band + ".png", "pos": [0, anchor_y], "offset": [x0, y0 - anchor_y]})
    tower.save(os.path.join(OUT, "tower.png"))
    for tx, ty in tower_spots:
        add("tower.png", (round(tx), round(ty) + 6), tower)
        layout["blocks"].append([round(tx), round(ty), 22])
    gate.save(os.path.join(OUT, "gate.png"))
    add("gate.png", (0, round(gate_y) + 4), gate)
    for gx in (-58, 58):
        layout["blocks"].append([gx, round(gate_y), 12])

    # --- ziemia: trawa, plac i ścieżki z postrzępionym brzegiem, pas ziemi pod palisadą, ciemniej za murem ---
    W, H = GROUND_SIZE
    ox, oy = -GROUND_POS[0], -GROUND_POS[1]
    grass = Image.open(os.path.join(ROOT, "assets", "watra", "grass.png")).convert("RGBA")
    road = Image.open(os.path.join(watra_dir(), "assets", "forest", "ground", "road.png")).convert("RGBA")

    def tiled(tile):
        im = Image.new("RGBA", (W, H))
        for y in range(0, H, tile.height):
            for x in range(0, W, tile.width):
                im.alpha_composite(tile, (x, y))
        return im

    ground = tiled(grass)

    def P(x, y):
        return (x + ox, y + oy)

    mask = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(mask)
    d.ellipse([P(*PLAZA[0]), P(*PLAZA[1])], fill=255)
    for a, b, w in PATHS:
        d.line([P(*a), P(*b)], fill=255, width=w)
        for end in (a, b):
            d.ellipse([P(end[0] - w / 2, end[1] - w / 2), P(end[0] + w / 2, end[1] + w / 2)], fill=255)
    wall_poly = [P(*wall_point(i / 400 * 2 * math.pi)) for i in range(400)]
    d.line(wall_poly + [wall_poly[0]], fill=200, width=WALL_DIRT * 2)
    for _ in range(900):  # postrzępiony brzeg
        x, y = random.randrange(W), random.randrange(H)
        if mask.getpixel((x, y)) > 0:
            r = random.randint(3, 7)
            d.ellipse([x - r, y - r, x + r, y + r], fill=mask.getpixel((x, y)))
    mask = mask.filter(ImageFilter.GaussianBlur(4))
    ground.paste(tiled(road), (0, 0), mask)
    # za palisadą: trawa ciemnieje i przechodzi w kolor brzegu (arena.EDGE_COLOR)
    inside = Image.new("L", (W, H), 0)
    ImageDraw.Draw(inside).polygon(wall_poly, fill=255)
    inside = inside.filter(ImageFilter.GaussianBlur(10))
    shade = Image.new("RGBA", (W, H), EDGE_COLOR + (0,))
    outside = Image.eval(inside, lambda v: int((255 - v) * 0.45))
    shade.putalpha(outside)
    ground.alpha_composite(shade)
    edge = Image.new("L", (W, H), 0)
    ed = ImageDraw.Draw(edge)
    for i in range(60):
        ed.rectangle([i, i, W - 1 - i, H - 1 - i], outline=int(255 * (1 - i / 60)))
    edge_layer = Image.new("RGBA", (W, H), EDGE_COLOR + (255,))
    edge_layer.putalpha(edge)
    ground.alpha_composite(edge_layer)
    ground.convert("RGB").save(os.path.join(OUT, "ground.png"))

    layout["sprites"].sort(key=lambda s: s["pos"][1])
    layout["bounds"] = [WALL_CENTER[0] - WALL_RADII[0] + 22, WALL_CENTER[1] - WALL_RADII[1] + 28,
                        (WALL_RADII[0] - 22) * 2, WALL_RADII[1] * 2 - 28 - 18]
    with open(os.path.join(OUT, "layout.json"), "w", encoding="utf-8") as f:
        json.dump(layout, f, indent=1)
    print("Gotowe: %d grafik, %d przeszkód -> %s" % (len(layout["sprites"]), len(layout["blocks"]), OUT))


if __name__ == "__main__":
    main()
