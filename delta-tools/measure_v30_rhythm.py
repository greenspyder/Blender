"""Mede o ritmo (Hz) dos atos do V30 por tracking de pixels da peça.

Uso: python3 measure_v30_rhythm.py
Lê os frames densos em reference_frames/hibana_code_arct_main/dense_*
e, para cada ato, extrai um sinal 1-D por quadro (posição da ponta da
peça ou área visível da peça) e conta os picos (máximos locais) para
estimar o período e a frequência do ciclo.

A peça é branca/creme (R,G,B altos, baixa saturação); a pele é marrom
e o fundo é laranja/tijolo, então um teste de "brancura" isola a peça.
"""
import os
import numpy as np
from PIL import Image

BASE = os.path.expanduser(
    "~/workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main"
)


def load_frames(subdir):
    d = os.path.join(BASE, subdir)
    files = sorted(f for f in os.listdir(d) if f.endswith(".png"))
    return [os.path.join(d, f) for f in files]


def whitish(arr):
    """Máscara de pixels brancos/creme (a peça). arr: HxWx3 uint8."""
    r = arr[:, :, 0].astype(int)
    g = arr[:, :, 1].astype(int)
    b = arr[:, :, 2].astype(int)
    mx = np.maximum(np.maximum(r, g), b)
    mn = np.minimum(np.minimum(r, g), b)
    return (r > 195) & (g > 180) & (b > 160) & ((mx - mn) < 55)


def tip_y_signal(files, x0, x1, y0, y1):
    """Posição y da ponta da peça (maior y com pixel branco) por quadro."""
    sig = []
    for f in files:
        im = np.asarray(Image.open(f).convert("RGB"))
        crop = im[y0:y1, x0:x1]
        m = whitish(crop)
        ys = np.where(m.any(axis=1))[0]
        sig.append(float(ys.max()) if len(ys) else np.nan)
    return np.array(sig)


def white_area_signal(files, x0, x1, y0, y1):
    """Área branca (nº de pixels da peça) por quadro."""
    sig = []
    for f in files:
        im = np.asarray(Image.open(f).convert("RGB"))
        crop = im[y0:y1, x0:x1]
        sig.append(float(whitish(crop).sum()))
    return np.array(sig)


def find_peaks(sig, min_dist=3):
    """Máximos locais com separação mínima (em quadros). Retorna índices."""
    s = sig.copy()
    # interpola NaN
    nans = np.isnan(s)
    if nans.any():
        idx = np.arange(len(s))
        s[nans] = np.interp(idx[nans], idx[~nans], s[~nans])
    # suaviza (média móvel de 3)
    sm = np.convolve(s, np.ones(3) / 3.0, mode="same")
    sm[0] = s[0]
    sm[-1] = s[-1]
    peaks = []
    last = -min_dist - 1
    for i in range(1, len(sm) - 1):
        if sm[i] >= sm[i - 1] and sm[i] >= sm[i + 1] and (i - last) >= min_dist:
            # desempata platôs: só aceita se for maior que o vizinho esquerdo
            if sm[i] > sm[i - 1] or (sm[i] == sm[i - 1] and not peaks):
                peaks.append(i)
                last = i
    return peaks, sm


def report(name, files, sig, fps, t0):
    peaks, sm = find_peaks(sig)
    print(f"== {name} ==")
    print(f"  quadros: {len(files)} @ {fps} fps, janela {t0:.1f}-{t0 + len(files)/fps:.1f} s")
    print(f"  sinal: min={np.nanmin(sig):.1f} max={np.nanmax(sig):.1f} média={np.nanmean(sig):.1f}")
    print(f"  picos (índice do quadro): {peaks}")
    if len(peaks) >= 2:
        pt = [t0 + p / fps for p in peaks]
        print(f"  picos (tempo s): {[round(t, 3) for t in pt]}")
        periods = np.diff(pt)
        print(f"  períodos (s): {[round(p, 3) for p in periods]}")
        print(f"  período médio: {periods.mean():.3f} s -> {1.0/periods.mean():.2f} Hz")
        print(f"  ciclos na janela: {len(peaks) - 1} completos ({len(peaks)} picos)")
    else:
        print("  poucos picos para medir período")
    print()


if __name__ == "__main__":
    # Ato 2 — vaginal por trás, ângulo lateral (t=20-30 s @ 8 fps).
    # Peça à direita do quadro, abaixo da roupa branca (y>250).
    f2 = load_frames("dense_act2")
    s2 = tip_y_signal(f2, 700, 1080, 250, 700)
    report("ATO 2 (vaginal lateral)", f2, s2, 8.0, 20.0)

    # Ato 4 — vaginal por trás, close (t=65-75 s @ 8 fps).
    # Peça vertical no centro, ponta é o maior y branco.
    f4 = load_frames("dense_act4")
    s4 = tip_y_signal(f4, 500, 820, 150, 700)
    report("ATO 4 (vaginal close)", f4, s4, 8.0, 65.0)

    # Ato 3 — oral (t=45-55 s @ 8 fps).
    # Peça na boca, centro do quadro; área branca visível oscila
    # (peça "fora" = mais branco visível; peça "dentro" = menos).
    fo = load_frames("dense_oral")
    so = white_area_signal(fo, 480, 820, 250, 700)
    report("ATO 3 (oral, área branca)", fo, so, 8.0, 45.0)
    # E a ponta (maior y branco) como segundo sinal.
    so2 = tip_y_signal(fo, 480, 820, 250, 700)
    report("ATO 3 (oral, ponta y)", fo, so2, 8.0, 45.0)
