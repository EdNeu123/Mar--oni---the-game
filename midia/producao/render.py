from dataclasses import dataclass
from pathlib import Path
import argparse
import math
import subprocess

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

from animacao import animar

HERE = Path(__file__).resolve().parent
OUT = HERE.parent
SOURCE = OUT / "abertura-anime-meme-v2.mp4"
SHEET = Path("C:/Users/duduz/AppData/Local/Temp/codex-clipboard-df5f1cff-91c1-418e-9342-5632c3783594.png")
FONT = Path("C:/Windows/Fonts")
WIDTH, HEIGHT, FPS, FRAMES = 1920, 1080, 30, 658
SIZE = WIDTH, HEIGHT
CODA = 629

@dataclass(frozen=True)
class Shot:
    key: str
    frame: int
    english: tuple = ()
    inscription: tuple = ()
    side: str = ""
    eyes: tuple = (.5, .42)
    position: tuple = (.5, .42)
    zoom: tuple = (1.0, 1.0)
    gaze: str = ""


SHOTS = (
    Shot("grupo", 0),
    Shot("tomotsugu", 123, ("THE DROWNED GENERAL", "OF THE SPIDER LILIES"),
         (46, 395, 122, 525), "left", (.66, .39), (.67, .43), (1.69, 1.94), "Olhar para baixo"),
    Shot("yasumasa", 207, ("THE BLOATED ONI", "OF THE DROWNING MARSH"),
         (58, 105, 135, 238), "left", (.46, .30), (.62, .38), (1.44, 1.63), "Olhar para a esquerda"),
    Shot("hirotsune", 292, ("THE WRAITH", "OF CRASHING WAVES"),
         (1546, 80, 1620, 213), "right", (.55, .32), (.40, .39), (1.51, 1.67), "Olhar para a direita"),
    Shot("kanetomo", 376, ("THE GILDED ASURA", "OF AUTUMN LEAVES"),
         (1544, 365, 1620, 505), "right", (.50, .26), (.42, .36), (1.74, 1.94), "Olhar para cima"),
    Shot("kiyochika", 460, ("THE SILENT RAKSHASA", "OF THE FALLING WATER"),
         (65, 676, 125, 810), "left", (.61, .35), (.66, .39), (1.63, 1.48), "Olhar em diagonal para baixo"),
    Shot("kojiro", 545, ("THE CRIMSON SOVEREIGN", "OF THE SACRED LIGHT"),
         (1538, 654, 1623, 807), "right", (.38, .33), (.40, .40), (1.48, 1.78), "Olhar para a câmera"),
    Shot("grupo", CODA),
)

PALETTE = np.array([
    (0, 1, 5, 18), (16, 3, 16, 46), (40, 8, 37, 85),
    (66, 15, 62, 125), (98, 34, 92, 161), (128, 55, 122, 190),
    (160, 82, 151, 216), (190, 109, 178, 237), (218, 143, 204, 249),
    (242, 177, 224, 255), (255, 208, 237, 255)
], dtype=float)


def ease(value):
    value = min(1.0, max(0.0, value))
    return value * value * (3 - 2 * value)


def color_grade(raw):
    luma = ImageOps.grayscale(raw)
    probe = np.asarray(luma.resize((480, 270), Image.Resampling.BOX))
    knees = np.percentile(probe, [1, 12, 34, 52, 73, 90, 98, 99.8])
    values, kept = np.unique(knees, return_index=True)
    levels = np.array([3, 20, 71, 128, 169, 212, 240, 251])[kept]
    mapped = np.interp(np.arange(256), values, levels, left=1, right=255)
    channels = [np.interp(mapped, PALETTE[:, 0], PALETTE[:, k]).round().astype("uint8").tolist()
                for k in (1, 2, 3)]
    return Image.merge("RGB", tuple(luma.point(curve) for curve in channels))


def plate_for(key):
    with Image.open(HERE / f"{key}.png") as source:
        return color_grade(ImageOps.fit(source.convert("RGB"), SIZE, Image.Resampling.LANCZOS))


def title_for(shot):
    w, h = 550, 460
    layer = Image.new("RGBA", (w, h))
    with Image.open(SHEET) as art:
        brush = np.array(art.crop(shot.inscription).convert("L"), dtype=float)
    cutoff = 82 if shot.key == "kiyochika" else 67
    mask = Image.fromarray(np.clip((brush - cutoff) * 10, 0, 255).astype("uint8"))
    mask = mask.filter(ImageFilter.MedianFilter(3))
    mask = mask.crop(mask.getbbox())
    g_height = 235 if shot.key == "kojiro" else 195
    mask = mask.resize((round(mask.width * g_height / mask.height), g_height), Image.Resampling.LANCZOS)
    ink = Image.new("RGBA", mask.size, "#d6ecff")
    ink.putalpha(mask)
    layer.alpha_composite(ink, ((w - ink.width) // 2, 247 - g_height))
    draw = ImageDraw.Draw(layer)
    name_font = ImageFont.truetype(str(FONT / "georgia.ttf"), 56)
    title_font = ImageFont.truetype(str(FONT / "times.ttf"), 31)

    def centered(text, y, font, tracking, color):
        advances = [font.getlength(char) for char in text]
        x = (w - sum(advances) - tracking * (len(text) - 1)) / 2
        for char, advance in zip(text, advances):
            draw.text((x, y), char, font=font, anchor="lt", fill=color,
                      stroke_width=1, stroke_fill="#0a2445")
            x += advance + tracking

    centered(shot.key.upper(), 276, name_font, 4.6, "#e2f2ff")
    draw.line((w // 2 - 65, 339, w // 2 + 65, 339), fill="#789ec2")
    for k, text in enumerate(shot.english):
        centered(text, 358 + k * 37, title_font, 1.45, "#d3eaff")
    return layer


def edge_mask(side):
    y, x = np.mgrid[0:1:270j, 0:1:480j]
    dx, dy = x * 2 - 1, y * 2 - 1
    amount = 19 * np.maximum(0, dx**2 + dy**2 - .55)
    if side:
        edge = x if side == "left" else 1 - x
        weight = np.clip((.38 - edge) / .25, 0, 1)
        amount += 142 * weight * (.30 + .70 * np.exp(-((y - .52) / .34) ** 2))
        type_shadow = np.exp(-((edge - .155) / .16) ** 4 - ((y - .515) / .22) ** 4)
        amount += 83 * type_shadow
    return Image.fromarray(np.clip(amount, 0, 222).astype("uint8")).resize(SIZE, Image.Resampling.BILINEAR)


def position(shot, progress):
    if shot.key == "grupo":
        if shot.frame == CODA:
            zoom = 1.042 - .042 * ease(progress)
            return zoom, (1 - 1 / zoom) * .52, (1 - 1 / zoom) * .48
        # A lateral track into the gathering opens the frame to the figures at screen right.
        entry = ease((progress - .095) / .19)
        zoom = 1.0 + entry * (.32 - .035 * progress)
        left = entry * (.003 + .183 * (.80 * progress + .20 * ease(progress)))
        top = (1 - 1 / zoom) * (.40 + .10 * progress)
        return zoom, left, top
    travel = progress * .55 + ease(progress) * .45
    zoom = shot.zoom[0] + (shot.zoom[1] - shot.zoom[0]) * travel
    limit = 1 - 1 / zoom
    left = np.clip(shot.eyes[0] - shot.position[0] / zoom, 0.0, limit)
    top = np.clip(shot.eyes[1] - shot.position[1] / zoom, 0.0, limit)
    return zoom, left, top


class Montage:
    def __init__(self):
        self.plates = {key: plate_for(key) for key in dict.fromkeys(s.key for s in SHOTS)}
        self.titles = {s.key: title_for(s) for s in SHOTS if s.side}
        self.masks = {side: edge_mask(side) for side in ("left", "right", "")}
        self.ink = Image.new("RGB", SIZE, "#020d21")
        self.light = Image.new("RGB", SIZE, "#a8d9ff")
        ys, xs = np.mgrid[0:1:270j, 0:1:480j]
        sky = np.exp(-((xs - .60) / .55) ** 2 - ((ys + .06) / .56) ** 2)
        self.skylight = Image.fromarray((255 * sky).astype("uint8")).resize(SIZE, Image.Resampling.BILINEAR)
        rng = np.random.default_rng(761)
        self.drops = rng.uniform(size=(92, 5))

    def atmosphere(self, image, shot, local):
        draw = ImageDraw.Draw(image, "RGBA")
        raining = shot.key in ("grupo", "tomotsugu", "yasumasa", "hirotsune")
        coda = shot.frame == CODA
        for i, (rx, ry, depth, phase, opacity) in enumerate(self.drops):
            if not raining and i >= 34:
                continue
            travel = local / FPS
            x = (rx * WIDTH + travel * (-145 if raining else 55) * (.6 + depth)) % WIDTH
            y = (ry * HEIGHT + travel * (670 if raining else -46) * (.55 + depth)) % HEIGHT
            alpha = int((14 + 43 * opacity) * (.72 + .28 * math.sin(phase * 6.28 + travel * 2.3)))
            if coda:
                alpha = min(93, round(1.55 * alpha))
            if raining:
                span = 7 + 31 * depth
                draw.line((x, y, x - .22 * span, y + span),
                          fill=(174, 214, 255, alpha), width=1 + (i % 9 == 0))
            else:
                radius = .7 + 1.5 * depth
                draw.ellipse((x-radius, y-radius, x+radius, y+radius), fill=(176, 217, 251, alpha))

    def still(self, index, frame):
        shot = SHOTS[index]
        end = SHOTS[index + 1].frame if index + 1 < len(SHOTS) else FRAMES
        local = max(0, frame - shot.frame)
        p = min(1.0, local / max(1, end - shot.frame - 1))
        zoom, left, top = position(shot, p)
        plate = animar(self.plates[shot.key], shot.key, local / FPS)
        if shot.key == "kojiro":
            from olhos import animar_olhos
            plate = animar_olhos(plate, local / FPS)
        image = plate.transform(SIZE, Image.Transform.AFFINE,
                                (1/zoom, 0, left * WIDTH, 0, 1/zoom, top * HEIGHT),
                                Image.Resampling.BICUBIC)
        if shot.key == "grupo":
            crest = 2 if shot.frame == CODA else 13
            strength = .52 * math.exp(-((local - crest) / 5.2) ** 2)
            if strength > .008:
                rim = ImageOps.grayscale(image).point(lambda value: min(255, round(max(0, value - 40) * 1.8 * strength)))
                rim = Image.composite(rim, Image.new("L", SIZE), self.skylight)
                image = Image.composite(self.light, image, rim)
        self.atmosphere(image, shot, local)
        image = Image.composite(self.ink, image, self.masks[shot.side])
        if shot.side:
            card = self.titles[shot.key]
            fade = min(ease((local + 1) / 7), ease((end - frame) / 5))
            x = 35 if shot.side == "left" else WIDTH - card.width - 35
            alpha = card.getchannel("A")
            if fade < 1:
                alpha = alpha.point(lambda value: round(value * fade))
            image.paste(card, (x, 285 + round((1 - fade) * 8)), alpha)
        if index and local < 5:
            strength = .19 if shot.frame == CODA else .095
            image = Image.blend(image, self.light, strength * math.exp(-local / 1.7))
        if index == 0 and local < 8:
            image = Image.blend(self.ink, image, ease((local + 1) / 8))
        if frame > FRAMES - 9:
            image = Image.blend(image, self.ink, ease((frame - FRAMES + 9) / 8))
        return image


def contact(montage):
    canvas = Image.new("RGB", (1600, 1355), "#061425")
    draw = ImageDraw.Draw(canvas)
    serif = ImageFont.truetype(str(FONT / "georgia.ttf"), 49)
    name = ImageFont.truetype(str(FONT / "segoeuib.ttf"), 23)
    body = ImageFont.truetype(str(FONT / "segoeui.ttf"), 19)
    small = ImageFont.truetype(str(FONT / "consola.ttf"), 17)
    draw.text((38, 26), "Abertura em anime", font=serif, fill="#ddebff")
    draw.text((1560, 59), "21,94 S   /   16:9", anchor="ra", font=small, fill="#abc9e8")
    draw.line((38, 96, 1562, 96), fill="#264562")
    for index, frame, x, label in [(0, 52, 38, "Abertura"), (7, 646, 812, "Plano final")]:
        still = montage.still(index, frame)
        canvas.paste(still.resize((748, 421), Image.Resampling.LANCZOS), (x, 118))
        draw.text((x, 547), label, font=name, fill="#ddebff")
    for n, s in enumerate(SHOTS[1:7], 1):
        x = 38 + (n-1) % 3 * 516
        y = 608 + (n-1) // 3 * 360
        still = montage.still(n, s.frame + 39)
        canvas.paste(still.resize((493, 277), Image.Resampling.LANCZOS), (x, y))
        draw.text((x, y + 284), s.key.title(), font=name, fill="#ddebff")
        draw.text((x + 493, y + 289), f"{s.frame/FPS:.2f} s".replace(".", ","),
                  anchor="ra", font=small, fill="#9cbbd8")
        draw.text((x, y + 320), s.gaze, font=body, fill="#abc9e8")
    canvas.save(OUT / "preview-anime-v3.jpg", quality=93, subsampling=0)


def render(montage):
    target = OUT / "abertura-anime-meme-v3.mp4"
    command = [
        "ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24",
        "-s:v", f"{WIDTH}x{HEIGHT}", "-r", str(FPS), "-i", "-", "-i", str(SOURCE),
        "-map", "0:v:0", "-map", "1:a:0", "-vf", "scale=out_color_matrix=bt709",
        "-c:v", "libx264", "-preset", "fast", "-crf", "18", "-pix_fmt", "yuv420p",
        "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709",
        "-c:a", "copy", "-movflags", "+faststart", str(target)
    ]
    with subprocess.Popen(command, stdin=subprocess.PIPE) as encoder:
        idx = 0
        preceding = None
        result = None
        for frame in range(FRAMES):
            if idx + 1 < len(SHOTS) and frame == SHOTS[idx + 1].frame:
                idx += 1
                preceding = result if idx in (3, 5) else None
            result = montage.still(idx, frame)
            if preceding is not None:
                fraction = (frame - SHOTS[idx].frame + 1) / 5
                if fraction < 1:
                    result = Image.blend(preceding, result, ease(fraction))
                else:
                    preceding = None
            encoder.stdin.write(result.tobytes())
        encoder.stdin.close()
        code = encoder.wait()
    if code:
        raise SystemExit(code)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("mode", choices=["preview", "video"])
    args = parser.parse_args()
    production = Montage()
    if args.mode == "preview":
        contact(production)
    else:
        render(production)

