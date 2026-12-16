#!/usr/bin/env python3
"""Montagem harness malha limpa.
base: colunas Blender Eevee (prova-v1 blender_jogo/base_*.png) | jogo | forma,
linhas = vistas. Varias poses: linhas poses, colunas vistas, jogo sobre forma.
Uso: folha.py <rotulo> <poses_csv>"""
import sys, os
from PIL import Image, ImageDraw

H = os.path.dirname(os.path.abspath(__file__))
BLENDER = os.path.expanduser("~/workspace/scratch/prova-v1-hibana-2026-12-15/blender_jogo")
VIEWS = ["posterior", "perfil", "tresquartos", "frontal", "zpost"]
rotulo, poses = sys.argv[1], sys.argv[2].split(",")
CW, CH, LAB = 320, 400, 22

def cell(path, label):
    im = Image.new("RGB", (CW, CH + LAB), (30, 30, 30))
    if path and os.path.exists(path):
        src = Image.open(path).convert("RGB"); src.thumbnail((CW, CH))
        im.paste(src, ((CW - src.width) // 2, LAB))
    else:
        ImageDraw.Draw(im).text((10, LAB + 180), "SEM RENDER", fill=(255, 120, 120))
    ImageDraw.Draw(im).text((6, 5), label, fill=(255, 255, 120))
    return im

if poses == ["base"]:
    cols = [("Blender Eevee base f2 (prova)", lambda v: f"{BLENDER}/base_{v}.png"),
            (f"jogo {rotulo}", lambda v: f"{H}/folha_{rotulo}_jogo/base_{v}.png"),
            (f"forma {rotulo}", lambda v: f"{H}/folha_{rotulo}_forma/base_{v}.png")]
    sheet = Image.new("RGB", (CW * 3, (CH + LAB) * len(VIEWS)), (0, 0, 0))
    for r, v in enumerate(VIEWS):
        for c, (name, fn) in enumerate(cols):
            sheet.paste(cell(fn(v), f"{v} | {name}"), (c * CW, r * (CH + LAB)))
    out = f"{H}/folha_{rotulo}_base_blender-jogo-forma.png"
else:
    rows = [(p, var) for p in poses for var in ("jogo", "forma")]
    sheet = Image.new("RGB", (CW * len(VIEWS), (CH + LAB) * len(rows)), (0, 0, 0))
    for r, (p, var) in enumerate(rows):
        for c, v in enumerate(VIEWS):
            sheet.paste(cell(f"{H}/folha_{rotulo}_{var}/{p}_{v}.png", f"{p} {var} {v}"),
                        (c * CW, r * (CH + LAB)))
    out = f"{H}/folha_{rotulo}_poses.png"
sheet.save(out)
print("folha:", out, sheet.size)
