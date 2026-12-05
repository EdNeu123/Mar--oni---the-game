"""Render a ten-second study from the RGBA production layers, at 24 fps."""
from pathlib import Path
import json
import math
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageOps

project = Path(__file__).resolve().parents[1]
art = project / "custom" / "tomotsugu-2d"
delivery = project / "midia" / "piloto-tomotsugu"
delivery.mkdir(exist_ok=True, parents=True)
hero = Image.open(art / "tomotsugu.png").convert("RGBA")
hero.thumbnail((600, 600), Image.Resampling.LANCZOS)
flower = Image.open(art / "lirio.png").convert("RGBA")
flower = flower.crop(flower.getbbox())
flower.thumbnail((85, 85), Image.Resampling.LANCZOS)
width, height = hero.size
with (art / "pontos.json").open(encoding="utf-8-sig") as data:
    points = json.load(data)
eyes = np.array(points["eyes"]) * [width,height]
locks = np.array(points["braids"]) * [width,height,width,height]
fps = 24
duration = 10
rng = np.random.default_rng(29)
rain = [(rng.uniform(-40,1120),rng.uniform(-660,660),rng.uniform(115,315)) for _ in range(65)]

def displacement(x,y,time):
    offset = 0.
    for i,(x0,y0,x1,y1) in enumerate(locks):
        along = np.clip((y-y0)/(y1-y0),0.,1.)
        center = x0+(x1-x0)*along
        sway = math.sin(1.33*time+i*.8-along*.8)*2.7 + math.sin(time*.71)*1.2
        offset += math.exp(-((x-center)/(width*.055))**2)*along**1.2*sway
    return x+offset,y

def pose(time):
    grid=[]
    for y0 in range(0,height,30):
        for x0 in range(0,width,30):
            x1,y1=min(width,x0+30),min(height,y0+30)
            quad=sum((displacement(x,y,time) for x,y in ((x0,y0),(x0,y1),(x1,y1),(x1,y0))),())
            grid.append(((x0,y0,x1,y1),quad))
    result=hero.transform(hero.size,Image.Transform.MESH,grid,Image.Resampling.BILINEAR)
    glow=Image.new("RGBA",hero.size)
    pen=ImageDraw.Draw(glow)
    pulse=math.exp(-((time-3.15)/.57)**2)+.60*math.exp(-((time-7.36)/.40)**2)
    for i,(x,y) in enumerate(eyes):
        r=1.4+pulse*1.8
        pen.ellipse((x-r,y-r*.49,x+r,y+r*.49),fill=(181,235,253,int(225*pulse)))
        blink=math.exp(-((time-(4.79+i*.014))/.082)**2)
        if blink>.03:
            pen.ellipse((x-6,y-1.9,x+6,y+1.9),fill=(28,35,53,int(245*blink)))
    result.alpha_composite(glow.filter(ImageFilter.GaussianBlur(1.8)))
    result.alpha_composite(glow)
    return result

atlas = ImageOps.fit(Image.open(project/"custom"/"abertura-atlas-v2.jpg").convert("RGBA"),(1000,580))
atlas=Image.blend(atlas,Image.new("RGBA",atlas.size,(4,18,25,255)),.53)
def encoder(name,w,h,transparent):
    args=["ffmpeg","-hide_banner","-loglevel","error","-y","-f","rawvideo","-pix_fmt","rgba","-s",f"{w}x{h}","-r",str(fps),"-i","-"]
    if transparent: args+=["-c:v","libvpx-vp9","-pix_fmt","yuva420p","-crf","33","-b:v","0","-deadline","realtime","-cpu-used","6","-an"]
    else: args+=["-i",str(project/"custom"/"abertura-tema-v2.wav"),"-t",str(duration),"-af","afade=t=out:st=9.5:d=0.5","-c:v","libx264","-preset","veryfast","-crf","18","-pix_fmt","yuv420p","-c:a","aac","-movflags","+faststart"]
    return subprocess.Popen(args+[str(delivery/name)],stdin=subprocess.PIPE)
w,h=960,540
video=encoder("tomotsugu-cena.mp4",w,h,False)
layer=encoder("tomotsugu-animado-alpha.webm",width,height,True)
for index in range(duration*fps):
    t=index/fps
    figure=pose(t)
    layer.stdin.write(figure.tobytes())
    cx=round(15+10*math.sin(t*.32))
    scene=atlas.crop((cx,12,cx+w,12+h))
    fit=figure.copy()
    fit.thumbnail((690,510),Image.Resampling.LANCZOS)
    x=round(600-fit.width/2+4*math.sin(t*.55))
    y=round(535-fit.height+2*math.sin(t*1.3))
    shadow=Image.new("RGBA",fit.size,(5,7,18,190))
    shadow.putalpha(fit.getchannel("A").point(lambda n:int(n*.60)).filter(ImageFilter.GaussianBlur(7)))
    scene.alpha_composite(shadow,(x+15+round(3*math.sin(t)),y+6))
    scene.alpha_composite(fit,(x,y))
    streaks=Image.new("RGBA",scene.size)
    d=ImageDraw.Draw(streaks)
    for j,(rx,ry,speed) in enumerate(rain):
        dx=round((rx-21*t)%1000);dy=round((ry+speed*t)%640)-45
        d.line((dx,dy,dx-2,dy+6+j%9),fill=(192,217,240,24+j%46))
    scene.alpha_composite(streaks)
    for j,(start,scale) in enumerate([(1.2,.35),(4.4,.60),(6.7,.43)]):
        age=t-start
        if 0<age<3.1:
            blossom=flower.resize((max(1,int(flower.width*scale)),max(1,int(flower.height*scale))))
            blossom=blossom.rotate(-18+age*(12+j*5),Image.Resampling.BICUBIC,expand=True)
            scene.alpha_composite(blossom,(round(870-j*275-age*(56+j*12)),round(-30+age*115+j*45)))
    video.stdin.write(scene.tobytes())
for proc in (video,layer):
    proc.stdin.close()
    if proc.wait(): sys.exit("Falha na exportação")
