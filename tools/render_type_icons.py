"""Convierte los SVG de los tipos en un PNG por tipo.

Uso: python tools/render_type_icons.py   (requiere Pillow)
Lee assets/icons/source/<tipo>.svg (silueta blanca de «Pokémon Type SVG Icons»,
de duiker101) y escribe assets/icons/types/{light,dark}/<tipo>.png: un círculo
del color del tipo con la silueta encima y un aro claro (para fondos oscuros) u
oscuro (para etiquetas y fondos claros).
"""

import re
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "assets" / "icons" / "source"
OUT = ROOT / "assets" / "icons" / "types"

# Colores del style.css del mismo repositorio.
COLORS = {
    "normal": "#A0A29F", "grass": "#5FBD58", "fire": "#FBA54C",
    "water": "#539DDF", "fighting": "#D3425F", "electric": "#F2D94E",
    "flying": "#A1BBEC", "bug": "#92BC2C", "poison": "#B763CF",
    "ice": "#75D0C1", "rock": "#C9BB8A", "ground": "#DA7C4D",
    "steel": "#5695A3", "psychic": "#FA8581", "ghost": "#5F6DBC",
    "dark": "#595761", "fairy": "#EE90E6", "dragon": "#0C69C8",
}  # fmt: skip

RINGS = {"light": "#F2F2F4", "dark": "#2B2B33"}

SIZE = 144
SCALE = 4  # supermuestreo para suavizar los bordes
RING = 7
GLYPH = 0.6  # parte del diámetro que ocupa la silueta, como en el original
CURVE_STEPS = 32


def subpaths(d):
    """Polígonos de un atributo d con los comandos M, L, H, V, C, S y Z."""
    tokens = re.findall(r"[A-Za-z]|-?(?:\d*\.\d+|\d+)(?:e-?\d+)?", d)
    found, points = [], []
    x = y = 0.0
    start = (0.0, 0.0)
    control = None  # segundo punto de control de la última curva
    command, i = "", 0

    def take(count):
        nonlocal i
        values = [float(v) for v in tokens[i : i + count]]
        i += count
        return values

    while i < len(tokens):
        if tokens[i].isalpha():
            command = tokens[i]
            i += 1
        kind = command.upper()
        ox, oy = (x, y) if command.islower() else (0.0, 0.0)
        if kind == "Z":
            found.append(points)
            points = []
            x, y = start
            control = None
            continue
        if kind == "M":
            if points:
                found.append(points)
            a, b = take(2)
            x, y = start = (ox + a, oy + b)
            points = [start]
            command = "l" if command.islower() else "L"
            control = None
            continue
        if not points:
            points = [(x, y)]
        if kind in "LHV":
            if kind == "L":
                a, b = take(2)
                x, y = ox + a, oy + b
            elif kind == "H":
                x = ox + take(1)[0]
            else:
                y = oy + take(1)[0]
            points.append((x, y))
            control = None
        elif kind in "CS":
            if kind == "C":
                a, b, c, d2, e, f = take(6)
                first = (ox + a, oy + b)
            else:
                c, d2, e, f = take(4)
                first = (2 * x - control[0], 2 * y - control[1]) if control else (x, y)
            second, end = (ox + c, oy + d2), (ox + e, oy + f)
            for step in range(1, CURVE_STEPS + 1):
                t = step / CURVE_STEPS
                u = 1 - t
                points.append(
                    tuple(
                        u**3 * p0 + 3 * u * u * t * p1 + 3 * u * t * t * p2 + t**3 * p3
                        for p0, p1, p2, p3 in zip((x, y), first, second, end)
                    )
                )
            x, y = end
            control = second
        else:
            sys.exit(f"comando de trazado no admitido: {command}")
    if points:
        found.append(points)
    return found


def glyph_mask(svg, side):
    """Silueta del SVG en una máscara de side × side (regla par-impar)."""
    width = float(re.search(r'viewBox="0 0 (\d+(?:\.\d+)?)', svg).group(1))
    mask = Image.new("1", (side, side))
    for d in re.findall(r'\sd="([^"]+)"', svg):
        path = Image.new("1", (side, side))
        for points in subpaths(d):
            layer = Image.new("1", (side, side))
            ImageDraw.Draw(layer).polygon(
                [(px * side / width, py * side / width) for px, py in points], fill=1
            )
            path = ImageChops.logical_xor(path, layer)
        mask = ImageChops.logical_or(mask, path)
    return mask.convert("L")


def render(key, ring):
    side = SIZE * SCALE
    icon = Image.new("RGBA", (side, side))
    ImageDraw.Draw(icon).ellipse(
        (0, 0, side - 1, side - 1), fill=COLORS[key], outline=ring, width=RING * SCALE
    )
    svg = (SOURCE / f"{key}.svg").read_text(encoding="utf-8")
    glyph = round(side * GLYPH)
    offset = (side - glyph) // 2
    icon.paste("#FFFFFF", (offset, offset), glyph_mask(svg, glyph))
    return icon.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


if __name__ == "__main__":
    for variant, ring in RINGS.items():
        folder = OUT / variant
        folder.mkdir(parents=True, exist_ok=True)
        for key in COLORS:
            render(key, ring).save(folder / f"{key}.png", optimize=True)
        print(f"{variant}: {len(COLORS)} iconos en {folder.relative_to(ROOT)}")
