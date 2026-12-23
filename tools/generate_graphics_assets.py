#!/usr/bin/env python3
"""Generates the in-repo textures for The Last Frequency.

The images are deterministic, tileable material fields converted to muted
colour albedo, roughness and tangent-space normal maps. Run from the project
root:

    python3 tools/generate_graphics_assets.py

Requires Pillow. No external artwork or downloaded assets are used.
"""
from __future__ import annotations

import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "textures"
SIZE = 512


def smoothstep(t: float) -> float:
    return t * t * (3.0 - 2.0 * t)


def value_noise(size: int, cells_x: int, cells_y: int, seed: int) -> list[list[float]]:
    """Periodic bilinear value noise with smooth interpolation."""
    rng = random.Random(seed)
    grid = [[rng.random() for _ in range(cells_x)] for _ in range(cells_y)]
    out = [[0.0] * size for _ in range(size)]
    for y in range(size):
        gy = y * cells_y / size
        y0 = int(gy) % cells_y
        y1 = (y0 + 1) % cells_y
        fy = smoothstep(gy - math.floor(gy))
        row0 = grid[y0]
        row1 = grid[y1]
        for x in range(size):
            gx = x * cells_x / size
            x0 = int(gx) % cells_x
            x1 = (x0 + 1) % cells_x
            fx = smoothstep(gx - math.floor(gx))
            top = row0[x0] + (row0[x1] - row0[x0]) * fx
            bottom = row1[x0] + (row1[x1] - row1[x0]) * fx
            out[y][x] = top + (bottom - top) * fy
    return out


def fbm(size: int, cells: int, octaves: int, seed: int, persistence: float = 0.5,
        cells_y: int | None = None) -> list[list[float]]:
    total = [[0.0] * size for _ in range(size)]
    amplitude = 1.0
    weight = 0.0
    for i in range(octaves):
        cx_i = cells * (1 << i)
        cy_i = cx_i if cells_y is None else cells_y * (1 << i)
        layer = value_noise(size, cx_i, cy_i, seed + i * 97)
        for y in range(size):
            row = total[y]
            src = layer[y]
            for x in range(size):
                row[x] += src[x] * amplitude
        weight += amplitude
        amplitude *= persistence
    inv = 1.0 / weight
    for y in range(size):
        row = total[y]
        for x in range(size):
            row[x] *= inv
    return total


def normalize(field: list[list[float]]) -> list[list[float]]:
    lo = min(min(row) for row in field)
    hi = max(max(row) for row in field)
    inv = 1.0 / (hi - lo) if hi > lo else 0.0
    return [[(v - lo) * inv for v in row] for row in field]


def remap(field: list[list[float]], lo: float, hi: float) -> list[list[float]]:
    return [[lo + (hi - lo) * v for v in row] for row in field]


def combine(a: list[list[float]], b: list[list[float]], wa: float, wb: float,
            size: int = SIZE) -> list[list[float]]:
    out = [[0.0] * size for _ in range(size)]
    for y in range(size):
        ra, rb, ro = a[y], b[y], out[y]
        for x in range(size):
            ro[x] = ra[x] * wa + rb[x] * wb
    return out


def clamp01(v: float) -> float:
    return 0.0 if v < 0.0 else 1.0 if v > 1.0 else v


def save_gray(path: Path, field: list[list[float]], lo: int = 0, hi: int = 255) -> None:
    size = len(field)
    buf = bytearray(size * size * 3)
    i = 0
    span = hi - lo
    for row in field:
        for v in row:
            g = lo + int(clamp01(v) * span + 0.5)
            buf[i] = g
            buf[i + 1] = g
            buf[i + 2] = g
            i += 3
    Image.frombytes("RGB", (size, size), bytes(buf)).save(path, optimize=True)


def save_color_field(path: Path, field: list[list[float]],
                     low: tuple[int, int, int], high: tuple[int, int, int]) -> None:
    size = len(field)
    buf = bytearray(size * size * 3)
    i = 0
    for row in field:
        for value in row:
            t = clamp01(value)
            for channel in range(3):
                buf[i + channel] = int(low[channel] + (high[channel] - low[channel]) * t + 0.5)
            i += 3
    Image.frombytes("RGB", (size, size), bytes(buf)).save(path, optimize=True)


def save_rgb(path: Path, size: int, pixels: list[int]) -> None:
    Image.frombytes("RGB", (size, size), bytes(pixels)).save(path, optimize=True)


def normal_map(height: list[list[float]], strength: float) -> list[list[float]]:
    size = len(height)
    out = [[0.0] * size for _ in range(size)]
    for y in range(size):
        ym = (y - 1) % size
        yp = (y + 1) % size
        for x in range(size):
            xm = (x - 1) % size
            xp = (x + 1) % size
            dx = (height[y][xp] - height[y][xm]) * strength
            dy = (height[yp][x] - height[ym][x]) * strength
            nx, ny, nz = -dx, -dy, 1.0
            inv = 1.0 / math.sqrt(nx * nx + ny * ny + nz * nz)
            out[y][x] = (nx * inv, ny * inv, nz * inv)
    return out


def save_normal(path: Path, height: list[list[float]], strength: float) -> None:
    size = len(height)
    normals = normal_map(height, strength)
    buf = bytearray(size * size * 3)
    i = 0
    for row in normals:
        for nx, ny, nz in row:
            buf[i] = int((nx * 0.5 + 0.5) * 255.0 + 0.5)
            buf[i + 1] = int((ny * 0.5 + 0.5) * 255.0 + 0.5)
            buf[i + 2] = int((nz * 0.5 + 0.5) * 255.0 + 0.5)
            i += 3
    Image.frombytes("RGB", (size, size), bytes(buf)).save(path, optimize=True)


def write_set(name: str, albedo: list[list[float]], rough: list[list[float]],
              height: list[list[float]], palette: tuple[tuple[int, int, int], tuple[int, int, int]],
              rough_lo: int, rough_hi: int, normal_strength: float) -> None:
    save_color_field(OUT / f"{name}_albedo.png", albedo, palette[0], palette[1])
    save_gray(OUT / f"{name}_roughness.png", rough, rough_lo, rough_hi)
    save_normal(OUT / f"{name}_normal.png", normalize(height), normal_strength)
    print(f"  {name}: albedo / roughness / normal")


def make_plaster(name: str, seed: int,
                 palette: tuple[tuple[int, int, int], tuple[int, int, int]],
                 rough_lo: int, rough_hi: int, normal_strength: float) -> None:
    broad = normalize(fbm(SIZE, 4, 4, seed))
    fine = normalize(fbm(SIZE, 32, 3, seed + 40, 0.6))
    height = combine(broad, fine, 0.55, 0.45)
    # Broad trowel marks and faint stains soften the uniform noise field.
    wear = normalize(fbm(SIZE, 3, 3, seed + 90))
    albedo = combine(height, wear, 0.82, 0.18)
    rough = combine(wear, fine, 0.8, 0.2)
    write_set(name, albedo, rough, height, palette, rough_lo, rough_hi, normal_strength)


def make_wood(name: str, seed: int, planks: int,
              palette: tuple[tuple[int, int, int], tuple[int, int, int]],
              rough_lo: int, rough_hi: int, normal_strength: float,
              seams: bool = True) -> None:
    grain_near = value_noise(SIZE, 4, 64, seed)
    grain_fine = value_noise(SIZE, 12, 160, seed + 13)
    broad = normalize(fbm(SIZE, 3, 3, seed + 31))
    height = [[0.0] * SIZE for _ in range(SIZE)]
    albedo = [[0.0] * SIZE for _ in range(SIZE)]
    rough = [[0.0] * SIZE for _ in range(SIZE)]
    worn = normalize(fbm(SIZE, 4, 3, seed + 71))
    # Deterministic per-board tone so neighbouring planks read as separate
    # pieces of timber instead of one continuous printed sheet.
    row_tones = [0.94 + 0.12 * math.sin((row + 1) * 2.399 + seed * 0.37)
                 for row in range(planks)]
    for y in range(SIZE):
        row = min(planks - 1, y * planks // SIZE)
        row_start = row * SIZE // planks
        row_end = (row + 1) * SIZE // planks
        local_y = y - row_start
        row_height = row_end - row_start
        tone_scale = row_tones[row]
        # Shift grain per plank so neighbouring boards do not line up.
        grain_row = (y + row * 37) % SIZE
        fine_row = (y + row * 53) % SIZE
        joint_offset = (row * 73 + seed * 11) % SIZE
        for x in range(SIZE):
            local_x = (x + joint_offset) % SIZE
            seam = 0.0
            if seams:
                if local_y < 2 or local_y >= row_height - 1:
                    seam = 1.0
                if local_x < 2 or local_x >= SIZE - 1:
                    seam = 1.0
            edge = 1.0
            if seams and not seam and (local_y < 5 or local_y >= row_height - 4):
                edge = 0.82
            g = grain_near[grain_row][x] * 0.68 + grain_fine[fine_row][x] * 0.32
            body = broad[y][x] * 0.22 + g * 0.78
            if seam:
                tone = 0.14
                h = 0.08
            else:
                tone = clamp01((body * 0.82 + 0.09) * edge * tone_scale)
                h = clamp01((body * 0.34 + edge * 0.55) * tone_scale)
            albedo[y][x] = tone
            height[y][x] = h
            # Worn walking lanes are smoother; seams and dry grain are rougher.
            r = 0.52 + (worn[y][x] - 0.5) * 0.46 + (0.5 - body) * 0.18
            if seam:
                r = 0.92
            elif edge < 1.0:
                r = min(1.0, r + 0.18)
            rough[y][x] = clamp01(r)
    write_set(name, albedo, rough, height, palette, rough_lo, rough_hi, normal_strength)


def make_ceiling_boards() -> None:
    """Eight continuous painted boards with recessed V joints and a narrow bead."""
    grain = value_noise(SIZE, 7, 170, 213)
    paint = fbm(SIZE, 5, 4, 214, cells_y=9)
    width = SIZE // 8
    albedo = [[0.0] * SIZE for _ in range(SIZE)]
    rough = [[0.0] * SIZE for _ in range(SIZE)]
    height = [[0.0] * SIZE for _ in range(SIZE)]
    for y in range(SIZE):
        board, row = divmod(y, width)
        edge = min(row, width - 1 - row)
        joint = 1.0 - smoothstep(min(1.0, edge / 3.5))
        bead = math.exp(-((row - 5.5) / 1.6) ** 2)
        tint = 0.038 * math.sin(board * 2.399)
        for x in range(SIZE):
            streak = grain[y][x] - 0.5
            wear = paint[y][x] - 0.5
            albedo[y][x] = 0.82 + tint + 0.15 * streak + 0.23 * wear - 0.69 * joint
            rough[y][x] = 0.38 - 0.28 * streak - 0.5 * wear + 0.55 * joint
            height[y][x] = 0.72 + 0.06 * streak + 0.13 * bead - 0.64 * joint
    write_set("ceiling_boards", albedo, rough, height,
              ((74, 63, 49), (245, 242, 230)), 137, 242, 2.4)


def make_metal(name: str, seed: int,
               palette: tuple[tuple[int, int, int], tuple[int, int, int]]) -> None:
    broad = normalize(fbm(SIZE, 3, 3, seed))
    brushed = value_noise(SIZE, 4, 96, seed + 7)
    speckle = value_noise(SIZE, 128, 128, seed + 19)
    albedo = combine(broad, brushed, 0.35, 0.65)
    rough = combine(broad, brushed, 0.55, 0.45)
    # A few scuffs and faint speckles break up specular highlights.
    for y in range(SIZE):
        for x in range(SIZE):
            s = speckle[y][x]
            if s > 0.88:
                rough[y][x] = clamp01(rough[y][x] + 0.25)
                albedo[y][x] = clamp01(albedo[y][x] - 0.12)
            elif s < 0.08:
                rough[y][x] = clamp01(rough[y][x] - 0.12)
    height = combine(brushed, broad, 0.7, 0.3)
    write_set(name, albedo, rough, height, palette, 78, 200, 1.4)


def make_fabric(name: str, seed: int,
                palette: tuple[tuple[int, int, int], tuple[int, int, int]]) -> None:
    noise = normalize(fbm(SIZE, 24, 3, seed, 0.65))
    broad = normalize(fbm(SIZE, 4, 3, seed + 41))
    albedo = [[0.0] * SIZE for _ in range(SIZE)]
    height = [[0.0] * SIZE for _ in range(SIZE)]
    rough = [[0.0] * SIZE for _ in range(SIZE)]
    for y in range(SIZE):
        for x in range(SIZE):
            # 16 px threads: a periodic weave plus fine fibre noise.
            warp = 0.5 + 0.5 * math.sin(x * math.tau / 16.0)
            weft = 0.5 + 0.5 * math.sin(y * math.tau / 16.0)
            weave = max(warp, weft) * (0.75 + 0.25 * (warp < weft))
            weave = 0.5 + (weave - 0.5) * 0.55
            height[y][x] = weave * 0.6 + noise[y][x] * 0.4
            albedo[y][x] = weave * 0.45 + noise[y][x] * 0.25 + broad[y][x] * 0.30
            rough[y][x] = 0.80 + (1.0 - broad[y][x]) * 0.12 + (noise[y][x] - 0.5) * 0.08
    write_set(name, albedo, rough, height, palette, 195, 250, 2.6)


def make_ground(name: str, seed: int) -> None:
    broad = normalize(fbm(SIZE, 5, 4, seed))
    fine = normalize(fbm(SIZE, 48, 3, seed + 19, 0.6))
    grass = normalize(fbm(SIZE, 22, 3, seed + 47, 0.55))
    height = combine(broad, fine, 0.72, 0.28)
    albedo = combine(height, grass, 0.78, 0.22)
    rough = combine(grass, broad, 0.72, 0.28)
    write_set(name, albedo, rough, height,
              ((27, 31, 23), (112, 99, 67)), 205, 250, 1.8)


def make_stone(name: str, seed: int) -> None:
    broad = normalize(fbm(SIZE, 7, 4, seed))
    grain = normalize(fbm(SIZE, 56, 3, seed + 23, 0.58))
    flecks = normalize(value_noise(SIZE, 128, 128, seed + 41))
    height = combine(broad, grain, 0.68, 0.32)
    albedo = combine(height, flecks, 0.88, 0.12)
    rough = combine(broad, flecks, 0.62, 0.38)
    write_set(name, albedo, rough, height,
              ((61, 59, 52), (158, 148, 126)), 190, 250, 1.35)


def make_shingles(name: str, seed: int) -> None:
    broad = normalize(fbm(SIZE, 4, 4, seed))
    fine = normalize(fbm(SIZE, 36, 3, seed + 31, 0.62))
    damp = normalize(fbm(SIZE, 3, 3, seed + 59))
    albedo = [[0.0] * SIZE for _ in range(SIZE)]
    rough = [[0.0] * SIZE for _ in range(SIZE)]
    height = [[0.0] * SIZE for _ in range(SIZE)]
    rows = 8
    row_h = SIZE // rows
    shingle_w = SIZE // 8
    for y in range(SIZE):
        row = y // row_h
        local_y = y % row_h
        row_offset = (row % 2) * (shingle_w // 2)
        for x in range(SIZE):
            local_x = (x + row_offset) % SIZE
            seam = local_y < 3 or local_x % shingle_w < 2
            edge = local_y < 7 or local_y >= row_h - 5
            grain = 0.48 * broad[y][x] + 0.37 * fine[y][x] + 0.15 * damp[y][x]
            if seam:
                albedo[y][x] = 0.12 + grain * 0.18
                height[y][x] = 0.12
                rough[y][x] = 0.96
            else:
                fade = 0.82 if edge else 1.0
                albedo[y][x] = clamp01((0.32 + grain * 0.62) * fade)
                height[y][x] = clamp01(0.52 + grain * 0.28 - (0.12 if edge else 0.0))
                rough[y][x] = clamp01(0.78 + damp[y][x] * 0.16 + fine[y][x] * 0.06)
    write_set(name, albedo, rough, height,
              ((27, 34, 43), (94, 101, 103)), 205, 250, 1.7)


def make_bark(name: str, seed: int) -> None:
    vertical = value_noise(SIZE, 5, 80, seed)
    fissures = normalize(fbm(SIZE, 12, 3, seed + 27, 0.58, cells_y=48))
    broad = normalize(fbm(SIZE, 4, 3, seed + 49))
    height = [[0.0] * SIZE for _ in range(SIZE)]
    albedo = [[0.0] * SIZE for _ in range(SIZE)]
    rough = [[0.0] * SIZE for _ in range(SIZE)]
    for y in range(SIZE):
        for x in range(SIZE):
            grain = 0.62 * vertical[y][x] + 0.24 * fissures[y][x] + 0.14 * broad[y][x]
            albedo[y][x] = clamp01(grain * (0.68 + 0.32 * fissures[y][x]))
            height[y][x] = clamp01(0.24 + grain * 0.76)
            rough[y][x] = clamp01(0.78 + (1.0 - fissures[y][x]) * 0.2)
    write_set(name, albedo, rough, height,
              ((35, 27, 21), (118, 86, 58)), 220, 255, 2.0)


def make_foliage(name: str, seed: int) -> None:
    broad = normalize(fbm(SIZE, 6, 4, seed))
    clusters = normalize(fbm(SIZE, 24, 3, seed + 29, 0.62))
    fine = normalize(value_noise(SIZE, 96, 96, seed + 61))
    height = combine(clusters, fine, 0.75, 0.25)
    albedo = combine(broad, clusters, 0.38, 0.62)
    rough = combine(clusters, fine, 0.7, 0.3)
    write_set(name, albedo, rough, height,
              ((18, 35, 27), (57, 82, 54)), 220, 255, 1.4)


def make_paper(name: str, seed: int) -> None:
    stains = normalize(fbm(SIZE, 4, 4, seed))
    fibers = normalize(fbm(SIZE, 40, 3, seed + 31, 0.58, cells_y=52))
    flecks = normalize(value_noise(SIZE, 112, 112, seed + 53))
    height = combine(stains, fibers, 0.28, 0.72)
    albedo = combine(stains, fibers, 0.66, 0.34)
    rough = combine(stains, flecks, 0.62, 0.38)
    write_set(name, albedo, rough, height,
              ((116, 98, 72), (211, 194, 157)), 225, 255, 0.55)


def make_wear_masks() -> None:
    """Small transparent decals leave the original tiling and normal maps intact."""
    size = 128
    rng = random.Random(1327)
    grain = normalize(fbm(size, 13, 4, 1327, .72))
    drips = normalize(fbm(size, 18, 3, 1329, .45, cells_y=3))
    moisture = Image.new("RGBA", (size, size))
    chips = Image.new("RGBA", (size, size))
    for y in range(size):
        for x in range(size):
            v = y / size
            edge = clamp01(min(x, size - 1 - x) / 16)
            depth = drips[y][x] * .75 + grain[y][x] * .25 - v
            opacity = int(140 * edge * smoothstep(clamp01(depth * 2)))
            moisture.putpixel((x, y), (59, 49, 31, opacity))
            if grain[y][x] > .60 + v * .28:
                chips.putpixel((x, y), (186, 141, 86, int(205 * edge * (1 - v))))
    scratches = Image.new("RGBA", (size, size))
    pen = ImageDraw.Draw(scratches)
    for _ in range(34):
        x, y = rng.randrange(25, 91), rng.randrange(25, 94)
        pen.line((x, y, x + rng.randrange(6, 32), y - rng.randrange(-5, 20)),
                 (197, 182, 152, rng.randrange(65, 205)))
    for name, mask in (("moisture", moisture), ("chips", chips), ("scratches", scratches)):
        mask.save(OUT / f"wear_{name}.png", optimize=True)


def make_flashlight_cookie() -> None:
    size = 256
    buf = bytearray(size * size * 3)
    i = 0
    for y in range(size):
        for x in range(size):
            u = (x + 0.5) / size * 2.0 - 1.0
            v = (y + 0.5) / size * 2.0 - 1.0
            r = math.sqrt(u * u + v * v)
            edge = 1.0
            if r > 0.74:
                edge = max(0.0, 1.0 - (r - 0.74) / 0.26)
                edge = edge * edge * (3.0 - 2.0 * edge)
            # A broad hotspot keeps the beam readable on nearby surfaces;
            # the halo and smooth edge prevent a hard circular cutoff.
            core = math.exp(-((r / 0.58) ** 2) * 1.7)
            halo = math.exp(-((r / 0.90) ** 2) * 1.65)
            value = (0.16 + 0.64 * core + 0.20 * halo) * edge
            value = clamp01(value)
            # Slightly cool-white flashlight, no coloured ring.
            buf[i] = int(clamp01(value * 0.96) * 255 + 0.5)
            buf[i + 1] = int(clamp01(value * 0.99) * 255 + 0.5)
            buf[i + 2] = int(value * 255 + 0.5)
            i += 3
    save_rgb(OUT / "flashlight_cookie.png", size, buf)
    print("  flashlight_cookie")


def make_night_backdrop() -> None:
    w, h = 1024, 512
    img = Image.new("RGB", (w, h))
    pix = img.load()
    rng = random.Random(2077)
    for y in range(h):
        t = y / (h - 1)
        # Deep navy zenith to a slightly lighter, hazier horizon.
        horizon = max(0.0, 1.0 - abs(t - 0.62) / 0.38)
        top = (7, 10, 21)
        bottom = (25, 34, 52)
        base = [top[c] + (bottom[c] - top[c]) * (t ** 1.5) for c in range(3)]
        for x in range(w):
            n = rng.random() * 2.0 - 1.0
            pix[x, y] = tuple(max(0, min(255, int(base[c] + n * 1.3))) for c in range(3))
    draw = ImageDraw.Draw(img)
    # Scattered stars only in the upper sky.
    for _ in range(190):
        sx = rng.randrange(w)
        sy = rng.randrange(0, int(h * 0.58))
        b = rng.randint(35, 170)
        if rng.random() < 0.15:
            b = rng.randint(180, 245)
        draw.point((sx, sy), fill=(b, b + 8, min(255, b + 28)))
    # Moon with a soft halo; deliberately placed off-centre.
    moon = Image.new("RGB", (w, h), (0, 0, 0))
    mdraw = ImageDraw.Draw(moon)
    mx, my = int(w * 0.69), int(h * 0.24)
    mdraw.ellipse((mx - 42, my - 42, mx + 42, my + 42), fill=(42, 58, 86))
    glow = moon.filter(ImageFilter.GaussianBlur(26))
    # Additive-ish blend for the moon halo and disk.
    ipix = img.load()
    gpix = glow.load()
    for y in range(h):
        for x in range(w):
            r, g, b = ipix[x, y]
            gr, gg, gb = gpix[x, y]
            ipix[x, y] = (min(255, r + gr), min(255, g + gg), min(255, b + gb))
    draw = ImageDraw.Draw(img)
    draw.ellipse((mx - 26, my - 26, mx + 26, my + 26), fill=(184, 199, 218))
    draw.ellipse((mx - 18, my - 20, mx + 22, my + 18), fill=(150, 170, 198))
    # Thin cloud streaks.
    clouds = Image.new("L", (w, h), 0)
    cdraw = ImageDraw.Draw(clouds)
    for i in range(11):
        cy = int(h * (0.30 + i * 0.027)) + rng.randint(-7, 7)
        x0 = rng.randint(-150, w - 220)
        cdraw.ellipse((x0, cy, x0 + rng.randint(280, 620), cy + 18), fill=rng.randint(12, 30))
    clouds = clouds.filter(ImageFilter.GaussianBlur(18))
    cl = clouds.load()
    cool = Image.new("RGB", (w, h), (100, 122, 158))
    img = Image.composite(cool, img, clouds.point(lambda p: min(255, p * 2)))
    # Layered skyline/hill silhouettes: far, mid, near.
    layers = [
        ([(0, h), (0, 346)] + [(x, 334 + int(18 * math.sin(x * 0.008 + 1.2)) + rng.randint(-8, 8)) for x in range(0, w + 64, 64)] + [(w, h)], (15, 21, 34)),
        ([(0, h), (0, 392)] + [(x, 376 + rng.randint(-24, 16)) for x in range(0, w + 96, 96)] + [(w, h)], (9, 14, 24)),
        ([(0, h), (0, 438), (w, 432), (w, h)], (4, 7, 13)),
    ]
    for points, colour in layers:
        draw = ImageDraw.Draw(img)
        draw.polygon(points, fill=colour)
    # A few distant, dim warm windows in the middle layer.
    draw = ImageDraw.Draw(img)
    for _ in range(26):
        wx = rng.randint(20, w - 20)
        wy = rng.randint(388, 438)
        if rng.random() < 0.55:
            draw.rectangle((wx, wy, wx + 2, wy + 3), fill=(122, 96, 58))
    # Roof ridges and a bare tree silhouette in the foreground for scale.
    draw.rectangle((735, 320, 752, 512), fill=(3, 5, 9))
    for angle, length in [(-0.85, 120), (-0.55, 100), (-0.25, 135), (0.10, 105), (0.42, 118), (0.72, 86)]:
        ex = 743 + int(math.sin(angle) * length)
        ey = 360 - int(math.cos(angle) * length * 0.75)
        mx2 = (743 + ex) // 2 + rng.randint(-12, 12)
        my2 = (360 + ey) // 2 + rng.randint(-10, 10)
        draw.line((743, 360, mx2, my2, ex, ey), fill=(3, 5, 9), width=5)
        draw.line((mx2, my2, mx2 + rng.randint(-30, 30), my2 - rng.randint(22, 48)), fill=(3, 5, 9), width=3)
    img.save(OUT / "night_backdrop.png", optimize=True)
    print("  night_backdrop")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    print(f"Generating textures in {OUT}")
    make_plaster("plaster_wall", 101, ((105, 101, 91), (202, 194, 174)), 172, 242, 1.8)
    make_plaster("plaster_ceiling", 211, ((112, 112, 105), (207, 204, 190)), 196, 250, 1.6)
    make_ceiling_boards()
    make_wood("floor_wood", 307, 24, ((65, 40, 25), (160, 111, 67)), 96, 234, 2.6)
    make_wood("furniture_wood", 409, 1, ((55, 34, 23), (151, 100, 58)), 110, 208, 1.6, seams=False)
    make_wood("outdoor_timber", 809, 1, ((43, 36, 28), (133, 112, 83)), 142, 245, 1.9, seams=False)
    make_metal("painted_metal", 503, ((59, 69, 70), (155, 164, 157)))
    make_metal("brass", 607, ((76, 51, 23), (184, 145, 75)))
    make_fabric("fabric", 601, ((54, 65, 56), (154, 156, 133)))
    make_ground("ground", 701)
    make_stone("stone", 809)
    make_shingles("roof_shingle", 907)
    make_bark("bark", 1009)
    make_foliage("foliage", 1103)
    make_paper("paper", 1201)
    make_wear_masks()
    make_flashlight_cookie()
    make_night_backdrop()
    print("Done.")


if __name__ == "__main__":
    main()
