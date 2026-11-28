"""Recorta las hojas de iconos de tipos en un PNG por tipo.

Uso: python tools/crop_type_icons.py
Lee las dos hojas de assets/icons/source (9 iconos por fila, 2 filas, fondo
transparente) y escribe assets/icons/types/{light,dark}/<tipo>.png. Solo usa la
biblioteca estándar.
"""

import struct
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "assets" / "icons" / "source"
OUT = ROOT / "assets" / "icons" / "types"

# Hoja con el borde original (claro) y hoja con el contorno oscuro.
SHEETS = {
    "light": "pokemon_type_icons_free_to_use_by_audreyeyeyeye_df1j38p.png",
    "dark": "pokemon_type_icons_dark_outline_free_to_use_by_audreyeyeyeye_df1wvcp.png",
}

# Orden de los iconos en la hoja, de izquierda a derecha y de arriba abajo.
TYPES = [
    "normal", "grass", "fire", "water", "fighting",
    "electric", "flying", "bug", "poison",
    "ice", "rock", "ground", "steel", "psychic",
    "ghost", "dark", "fairy", "dragon",
]  # fmt: skip


def read_png(path):
    """Devuelve (ancho, alto, filas) de un PNG RGBA de 8 bits sin entrelazar."""
    data = path.read_bytes()
    pos, idat = 8, b""
    while pos < len(data):
        length, kind = struct.unpack(">I4s", data[pos : pos + 8])
        body = data[pos + 8 : pos + 8 + length]
        if kind == b"IHDR":
            width, height, depth, color, _, _, interlace = struct.unpack(
                ">IIBBBBB", body
            )
            if (depth, color, interlace) != (8, 6, 0):
                sys.exit(f"{path.name}: se esperaba un PNG RGBA de 8 bits")
        elif kind == b"IDAT":
            idat += body
        pos += 12 + length
    raw, bpp = zlib.decompress(idat), 4
    stride, rows, prev, p = width * bpp, [], bytearray(width * bpp), 0
    for _ in range(height):
        kind = raw[p]
        line = bytearray(raw[p + 1 : p + 1 + stride])
        p += 1 + stride
        for i in range(stride):
            a = line[i - bpp] if i >= bpp else 0
            b = prev[i]
            c = prev[i - bpp] if i >= bpp else 0
            if kind == 1:
                line[i] = (line[i] + a) & 255
            elif kind == 2:
                line[i] = (line[i] + b) & 255
            elif kind == 3:
                line[i] = (line[i] + ((a + b) >> 1)) & 255
            elif kind == 4:
                pa, pb, pc = abs(b - c), abs(a - c), abs(a + b - 2 * c)
                best = a if pa <= pb and pa <= pc else (b if pb <= pc else c)
                line[i] = (line[i] + best) & 255
        rows.append(line)
        prev = line
    return width, height, rows


def write_png(path, width, height, rows):
    """Escribe un PNG RGBA de 8 bits."""

    def chunk(kind, body):
        crc = zlib.crc32(kind + body) & 0xFFFFFFFF
        return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", crc)

    raw = b"".join(b"\x00" + bytes(row) for row in rows)
    path.write_bytes(
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0))
        + chunk(b"IDAT", zlib.compress(raw, 9))
        + chunk(b"IEND", b"")
    )


def runs(flags):
    """Tramos consecutivos de True como (inicio, fin)."""
    found, start = [], None
    for index, flag in enumerate(list(flags) + [False]):
        if flag and start is None:
            start = index
        elif not flag and start is not None:
            found.append((start, index))
            start = None
    return found


def crop_sheet(name, filename):
    width, height, rows = read_png(SOURCE / filename)

    def opaque(x, y):
        return rows[y][x * 4 + 3] > 10

    bands = runs(any(opaque(x, y) for x in range(width)) for y in range(height))
    icons = []
    for top, bottom in bands:
        columns = runs(
            any(opaque(x, y) for y in range(top, bottom)) for x in range(width)
        )
        icons += [(left, top, right, bottom) for left, right in columns]
    if len(icons) != len(TYPES):
        sys.exit(f"{filename}: se encontraron {len(icons)} iconos y se esperaban {len(TYPES)}")

    folder = OUT / name
    folder.mkdir(parents=True, exist_ok=True)
    for key, (left, top, right, bottom) in zip(TYPES, icons):
        crop = [rows[y][left * 4 : right * 4] for y in range(top, bottom)]
        write_png(folder / f"{key}.png", right - left, bottom - top, crop)
    print(f"{name}: {len(icons)} iconos en {folder.relative_to(ROOT)}")


if __name__ == "__main__":
    for sheet_name, sheet_file in SHEETS.items():
        crop_sheet(sheet_name, sheet_file)
