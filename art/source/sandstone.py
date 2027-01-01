"""Generate a repeating, linear RGB stone detail map with Blender's bundled NumPy.

R holds cavity shading and grain. G and B encode the surface slope. The shader
samples all three at once. Run with Blender in background mode, no scene needed.
"""
from pathlib import Path

import bpy
import numpy as np


SIZE = 768
rng = np.random.default_rng(144)
y, x = np.indices((SIZE, SIZE), dtype=np.float32) / SIZE


def noise(nx, ny, u=x, v=y):
    """Periodic smooth value noise. All coordinates wrap around the tile."""
    grid = rng.uniform(-1, 1, (ny, nx))
    ix, iy = np.floor(u * nx).astype(int), np.floor(v * ny).astype(int)
    a, b = u * nx - ix, v * ny - iy
    a, b = a * a * (3 - 2 * a), b * b * (3 - 2 * b)
    row = grid[iy % ny, ix % nx] * (1 - a) + grid[iy % ny, (ix + 1) % nx] * a
    next_row = grid[(iy + 1) % ny, ix % nx] * (1 - a) + grid[(iy + 1) % ny, (ix + 1) % nx] * a
    return row * (1 - b) + next_row * b


def saturate(value):
    return np.clip(value, 0.0, 1.0)


# Warped bedding planes, pale mineral deposits, and scattered pores.
u = x + 0.037 * noise(6, 5) + 0.003 * noise(37, 37)
v = y + 0.018 * noise(3, 5) + 0.007 * noise(8, 7) + 0.001 * noise(44, 30)
layers = noise(6, 52, u, v) + 0.55 * noise(17, 135, x, v)
veins = saturate(1 - 9 * abs(noise(4, 21, u, v))) * saturate(noise(8, 8) + 0.15)
patina = noise(5, 5, u, v) + 0.62 * noise(12, 15, u, v) + 0.46 * noise(42, 47)
grain = noise(115, 137) + 0.74 * noise(262, 258)
sand = rng.uniform(-1, 1, (SIZE, SIZE))
pits = saturate((grain - 1.03 + 0.34 * sand) * 2.8)
flake = saturate((patina + 0.26 * grain + 0.19 * sand - 0.74) * 9)

# Sparse branching fissures in the stone. Irregular edges stay legible in mipmaps.
fault = noise(4, 3, u, v) + 0.13 * noise(23, 19, u, v) + 0.032 * noise(94, 91)
crack = saturate(1 - 22 * abs(fault)) * saturate(2.6 * noise(5, 4) - 0.15)
height = 0.18 * layers + 0.15 * grain + 0.11 * sand - 0.38 * flake - 0.9 * pits - 1.9 * crack
dx = np.roll(height, 1, 1) - np.roll(height, -1, 1)
dy = np.roll(height, 1, 0) - np.roll(height, -1, 0)
tone = (0.507 + 0.073 * patina + 0.041 * layers + 0.049 * grain + 0.053 * sand
        - 0.099 * flake + 0.085 * veins - 0.23 * pits - 0.39 * crack + 0.094 * (dy - dx))
pixels = np.stack((tone, 0.5 + dx * 0.26, 0.5 + dy * 0.26, np.ones_like(tone)), axis=-1)
image = bpy.data.images.new("Sandstone", width=SIZE, height=SIZE, alpha=False)
image.colorspace_settings.name = "Non-Color"
image.pixels.foreach_set(saturate(pixels).astype(np.float32).ravel())
image.filepath_raw = str(Path(__file__).resolve().parents[2] / "game/art/lighting/sandstone.png")
image.file_format = "PNG"
image.save()
