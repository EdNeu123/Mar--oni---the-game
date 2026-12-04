"""Localized mesh motion for the cel portraits used in the opening."""
from functools import lru_cache
import math

import numpy as np
from PIL import Image


# Each ellipse describes one set of strands or a section of shoulder cloth.
# Center and radii use plate coordinates. Amplitudes are pixels at 1080p.
# The last two numbers set oscillation rate and phase.
_REGIONS = {
    "tomotsugu": (
        (.515, .74, .078, .32, 6.0, 2.1, .53, .1),
        (.785, .72, .074, .31, 5.0, 2.0, .53, .6),
        (.648, .82, .44, .26, .6, 5.9, .37, 1.1),
    ),
    "yasumasa": (
        (.777, .22, .24, .25, 6.8, -4.7, .55, .4),
        (.81, .76, .31, .30, 2.9, 8.3, .41, .9),
        (.49, .83, .21, .22, -1.1, 5.4, .41, .7),
    ),
    "hirotsune": (
        (.205, .39, .33, .38, -15.0, -9.5, .66, -.5),
        (.154, .64, .28, .21, -9.0, 6.4, .73, .6),
        (.551, .84, .115, .22, 7.8, -2.8, .58, .1),
    ),
    "kanetomo": (
        (.174, .37, .29, .33, -13.2, -9.4, .61, .7),
        (.53, .66, .09, .24, 8.3, 3.1, .62, .2),
        (.33, .84, .31, .19, 1.1, 4.0, .35, -.5),
    ),
    "kiyochika": (
        (.216, .31, .32, .36, -13.1, 7.2, .52, .31),
        (.356, .53, .205, .17, -7.9, -5.4, .51, -.37),
        (.607, .83, .138, .25, 9.8, 3.5, .56, .8),
    ),
    "kojiro": (
        (.187, .55, .17, .30, -8.7, -5.5, .50, .2),
        (.554, .70, .143, .31, 9.5, 4.2, .57, .8),
        (.40, .88, .30, .19, .7, 4.8, .32, .3),
    ),
}

_FACES = {
    "tomotsugu": (.65, .37, .135, .25),
    "yasumasa": (.47, .37, .18, .29),
    "hirotsune": (.52, .345, .14, .24),
    "kanetomo": (.47, .34, .14, .21),
    "kiyochika": (.59, .39, .15, .32),
    "kojiro": (.39, .35, .14, .28),
}


def _smoothstep(values):
    t = np.clip(values, 0, 1)
    return t * t * (3 - 2 * t)


@lru_cache(maxsize=12)
def _geometry(key, width, height):
    regions = _REGIONS[key]
    # Enclose all active material and pin the crop boundary. This also avoids
    # resampling the face or empty title space outside the affected rectangle.
    x0 = max(0, math.floor(min(x - rx for x, y, rx, ry, *_ in regions) * width) - 4)
    x1 = min(width, math.ceil(max(x + rx for x, y, rx, ry, *_ in regions) * width) + 4)
    y0 = max(0, math.floor(min(y - ry for x, y, rx, ry, *_ in regions) * height) - 4)
    y1 = min(height, math.ceil(max(y + ry for x, y, rx, ry, *_ in regions) * height) + 4)
    w, h = x1 - x0, y1 - y0

    xs = np.rint(np.linspace(0, w, math.ceil(w / 48) + 1)).astype(int)
    ys = np.rint(np.linspace(0, h, math.ceil(h / 48) + 1)).astype(int)
    u, v = np.meshgrid(xs, ys)
    xn, yn = (u + x0) / width, (v + y0) / height
    pin = _smoothstep(np.minimum(np.minimum(u, w-u), np.minimum(v, h-v)) / 48)
    fx, fy, frx, fry = _FACES[key]
    distance = ((xn - fx) / frx) ** 2 + ((yn - fy) / fry) ** 2
    pin *= _smoothstep((distance - .8) / .4)
    active = np.zeros(pin.shape)
    waves = []
    for cx, cy, rx, ry, dx, dy, rate, phase in regions:
        rel_x, rel_y = (xn - cx) / rx, (yn - cy) / ry
        weight = _smoothstep(1 - rel_x*rel_x - rel_y*rel_y) * pin
        active = np.maximum(active, weight)
        # Phase lag from root to tip gives a travelling wave along the strands.
        lag = phase + .88 * rel_y - .59 * rel_x
        waves.append((weight * dx, weight * dy, rate * math.tau, lag))

    bounds = [(int(left), int(top), int(right), int(bottom))
              for top, bottom in zip(ys, ys[1:]) for left, right in zip(xs, xs[1:])]
    alpha = np.rint(np.clip(active * 28, 0, 1) * 255).astype(np.uint8)
    mask = Image.fromarray(alpha).resize((w, h), Image.Resampling.BILINEAR)
    return (x0, y0, x1, y1), bounds, u, v, waves, mask


def animar(plate, key, t):
    """Return a portrait with localized hair, cloth, and breathing motion.

    Source plates are untreated by the camera. The ensemble holds its drawn
    poses so the camera can traverse all six faces with stable silhouettes.
    """
    if key not in _REGIONS:
        return plate

    box, bounds, u, v, waves, mask = _geometry(key, *plate.size)
    time = math.floor(max(t, 0) * 15 + 1e-7) / 15
    sx, sy = u.astype(float), v.astype(float)
    for dx, dy, omega, lag in waves:
        wave = np.sin(omega * time + lag)
        sx += dx * wave
        sy += dy * wave

    # Pillow expects each source quad in upper-left, lower-left, lower-right,
    # upper-right order. Neighboring cells share identical boundary vertices.
    quads = np.stack((sx[:-1, :-1], sy[:-1, :-1], sx[1:, :-1], sy[1:, :-1],
                      sx[1:, 1:], sy[1:, 1:], sx[:-1, 1:], sy[:-1, 1:]), axis=-1)
    mesh = list(zip(bounds, quads.reshape(-1, 8).tolist()))
    region = plate.crop(box)
    warped = region.transform(region.size, Image.Transform.MESH, mesh, Image.Resampling.BILINEAR)
    result = plate.copy()
    result.paste(warped, box[:2], mask)
    return result
