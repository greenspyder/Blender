#!/usr/bin/env python3
"""Corpo Redondo — agente medida 4: pixel central da fenda, antes/depois do piso.

Prova visual numerica independente (instrumento proprio): nos renders
base/ride/cum traseiros, a fracao de pixels EXATAMENTE da cor do fundo
(17,17,22) na faixa central vertical da imagem. Antes do piso o centro da
fenda e fundo (buraco); depois do piso e pele.

Faixa central: colunas 45-55% da largura, linhas 15-85% da altura.
Uso: python3 check_pixel4.py
"""
import os

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
BEFORE = os.path.join(HERE, "../corpo-redondo-measure4/measure4-out/renders")
AFTER = os.path.join(HERE, "measure5-out/renders")
BG = (17, 17, 22)
FILES = ["base_rear_off", "base_rearclose_off", "base_rear_on",
         "base_rearclose_on", "ride_rear_off", "cum_rear_off"]


def strip_bg_frac(path):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    x0, x1 = int(w * 0.45), int(w * 0.55)
    y0, y1 = int(h * 0.15), int(h * 0.85)
    px = im.load()
    tot = 0
    bg = 0
    for y in range(y0, y1):
        for x in range(x0, x1):
            tot += 1
            if px[x, y] == BG:
                bg += 1
    cx, cy = w // 2, h // 2
    return 100.0 * bg / tot, px[cx, cy], (w, h)


def main():
    print("%-22s %10s %10s %s" % ("render", "antes %", "depois %", "pixel centro (antes -> depois)"))
    for f in FILES:
        b = os.path.join(BEFORE, f + ".png")
        a = os.path.join(AFTER, f + ".png")
        if not os.path.exists(b):
            print("%-22s sem antes" % f)
            continue
        if not os.path.exists(a):
            print("%-22s sem depois (render nao gerado?)" % f)
            continue
        fb, cb, sb = strip_bg_frac(b)
        fa, ca, sa = strip_bg_frac(a)
        print("%-22s %10.1f %10.1f  %s -> %s  (%dx%d)" % (f, fb, fa, cb, ca, sa[0], sa[1]))


if __name__ == "__main__":
    main()
