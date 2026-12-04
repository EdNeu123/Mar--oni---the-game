"""Small eyelid and corneal-highlight animation for Kojiro's frontal close-up."""
import math
import numpy as np
from PIL import Image


def animar_olhos(plate, t):
    # Tightening of the lids lands immediately before the reflection passes.
    t = round(t * 15) / 15
    squint = .64 * math.exp(-((t - .68) / .20) ** 2)
    glint = math.exp(-((t - 1.40) / .25) ** 2)
    if max(squint, glint) < .006:
        return plate
    result = plate.copy()
    for cx, cy, slope, delay in ((598, 353, .12, 0), (835, 355, -.10, .07)):
        width, height = 150, 74
        left, top = cx - width // 2, cy - height // 2
        patch = np.asarray(plate.crop((left, top, left + width, top + height)), np.float32)
        yy, xx = np.indices((height, width), dtype=np.float32)
        dx = xx - width / 2
        dy = yy - height / 2 - dx * slope
        influence = np.clip(1 - (dx / 67) ** 2, 0, 1) ** 2
        falloff = np.exp(-(np.abs(dy) / 16) ** 4)
        lookup = np.clip(yy + squint * dy * influence * falloff, 0, height - 1)
        row = lookup.astype(int)
        fraction = (lookup - row)[:, :, None]
        col = xx.astype(int)
        pixels = patch[row, col] * (1 - fraction) + patch[np.minimum(row + 1, height - 1), col] * fraction
        glint_x = dx + 2.5 - 3 * np.sin((t - 1.4) * 4)
        glint_y = yy - height / 2 + 3.6
        twinkle = math.exp(-((t - 1.40 - delay) / .21) ** 2)
        spot = np.exp(-((glint_x / 4.6) ** 2 + (glint_y / 3.8) ** 2))
        streak = np.exp(-((glint_x / 15) ** 2 + (glint_y / 1.0) ** 2))
        mix = (.70 * spot + .22 * streak)[:, :, None] * twinkle
        pixels += mix * (np.array([208, 241, 255], dtype=np.float32) - pixels)
        result.paste(Image.fromarray(np.clip(pixels, 0, 255).astype(np.uint8)), (left, top))
    return result
