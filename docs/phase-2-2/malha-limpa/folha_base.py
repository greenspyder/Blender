#!/usr/bin/env python3
"""Folha base: Blender Eevee | atual ce3b786 | limpa v0 (jogo e forma).
Uso: folha_base.py <dir_limpa_jogo> <dir_limpa_forma> <saida.png>
Dirs contêm base_<vista>.png. Vistas: posterior perfil tresquartos frontal zpost.
"""
import sys, os
from PIL import Image, ImageDraw

VIEWS = ["posterior", "perfil", "tresquartos", "frontal", "zpost"]
BLENDER = os.path.expanduser("~/workspace/scratch/prova-v1-hibana-2026-12-15/blender_jogo")
ATUAL = os.path.expanduser("~/workspace/scratch/nadegas7-integracao-2026-12-15/depois_jogo")

def main():
    limpa_jogo, limpa_forma, out = sys.argv[1], sys.argv[2], sys.argv[3]
    cols = [("Blender Eevee f2 sem roupa\n(luz!=jogo, bracos abertos)", BLENDER),
            ("atual ce3b786 jogo\n(com corretivos)", ATUAL),
            ("LIMPA v0 jogo\n(sem corretivos)", limpa_jogo),
            ("LIMPA v0 forma\n(sem cabelo, luz volume)", limpa_forma)]
    W, H, LAB = 640, 800, 44
    sheet = Image.new("RGB", (W * len(cols), (H + LAB) * len(VIEWS)), (30, 30, 30))
    d = ImageDraw.Draw(sheet)
    for r, view in enumerate(VIEWS):
        for c, (label, folder) in enumerate(cols):
            p = os.path.join(folder, f"base_{view}.png")
            x, y = c * W, r * (H + LAB)
            if os.path.exists(p):
                sheet.paste(Image.open(p).convert("RGB").resize((W, H)), (x, y + LAB))
            else:
                d.text((x + 20, y + LAB + 380), f"SEM RENDER\n{p}", fill=(255, 80, 80))
            d.text((x + 8, y + 4), f"base {view} | {label}", fill=(255, 255, 0))
    sheet.save(out)
    print("folha", out, sheet.size)

if __name__ == "__main__":
    main()
