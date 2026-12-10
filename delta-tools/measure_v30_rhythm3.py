"""V3 — ritmo do V30 a 12 fps (nativo da animação) e 320x180 (rápido).

V2 a 8 fps sofria aliasing (a animação é 12 fps). V3 amostra a 12 fps
e mede por autocorrelação + contagem de picos no sinal suavizado.
- ato 4: comprimento visível da peça (faixa-x estreita, centro).
- ato 3 (oral): centroide y dos olhos.
"""
import os
import numpy as np
from PIL import Image

BASE = os.path.expanduser(
    "~/workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main"
)
W, H = 320, 180


def load_frames(subdir):
    d = os.path.join(BASE, subdir)
    files = sorted(f for f in os.listdir(d) if f.endswith(".png"))
    return [os.path.join(d, f) for f in files]


def whitish(arr):
    r = arr[:, :, 0].astype(int)
    g = arr[:, :, 1].astype(int)
    b = arr[:, :, 2].astype(int)
    mx = np.maximum(np.maximum(r, g), b)
    mn = np.minimum(np.minimum(r, g), b)
    return (r > 195) & (g > 180) & (b > 160) & ((mx - mn) < 55)


def blue_eyes(arr):
    r = arr[:, :, 0].astype(int)
    g = arr[:, :, 1].astype(int)
    b = arr[:, :, 2].astype(int)
    return (b > 170) & (g > 110) & (r < 160) & ((b - r) > 50)


def piece_len(files, x0, x1, y0, y1):
    sig = []
    for f in files:
        im = np.asarray(Image.open(f).convert("RGB").resize((W, H)))
        m = whitish(im[y0:y1, x0:x1])
        ys = np.where(m.any(axis=1))[0]
        sig.append(float(ys.max() - ys.min()) if len(ys) else np.nan)
    return np.array(sig)


def eye_y(files, x0, x1, y0, y1):
    sig = []
    for f in files:
        im = np.asarray(Image.open(f).convert("RGB").resize((W, H)))
        m = blue_eyes(im[y0:y1, x0:x1])
        ys, _ = np.where(m)
        sig.append(float(ys.mean()) if len(ys) else np.nan)
    return np.array(sig)


def analyze(name, sig, fps, t0):
    s = sig.copy()
    nans = np.isnan(s)
    if nans.any():
        idx = np.arange(len(s))
        s[nans] = np.interp(idx[nans], idx[~nans], s[~nans])
    s = s - s.mean()
    sm = np.convolve(s, np.ones(3) / 3.0, mode="same")
    ac = np.correlate(sm, sm, mode="full")[len(sm) - 1:]
    ac = ac / ac[0]
    # picos da autocorrelação entre 0.4 s e 2.5 s
    lo, hi = int(0.4 * fps), int(2.5 * fps)
    cands = []
    for lag in range(lo, min(hi, len(ac) - 1)):
        if ac[lag] >= ac[lag - 1] and ac[lag] >= ac[lag + 1]:
            cands.append((lag, ac[lag]))
    cands.sort(key=lambda t: -t[1])
    print(f"== {name} ==")
    print(f"  quadros: {len(sig)} @ {fps} fps, {t0:.1f}-{t0 + len(sig)/fps:.1f} s; sinal min={np.nanmin(sig):.1f} max={np.nanmax(sig):.1f}")
    print(f"  autocorrelação (lag, valor): {[(l, round(v, 3)) for l, v in cands[:4]]}")
    if cands:
        lag = cands[0][0]
        print(f"  período dominante: {lag/fps:.3f} s -> {fps/lag:.2f} Hz")
    peaks = [i for i in range(1, len(sm) - 1) if sm[i] >= sm[i - 1] and sm[i] > sm[i + 1]]
    # filtra picos fracos: só os > 30% do máximo
    thr = 0.3 * sm.max()
    peaks = [i for i in peaks if sm[i] > thr]
    print(f"  picos (quadro): {peaks}")
    if len(peaks) >= 2:
        pt = np.diff([t0 + p / fps for p in peaks])
        print(f"  períodos entre picos (s): {[round(p, 2) for p in pt]}  média {pt.mean():.3f} s -> {1/pt.mean():.2f} Hz")
    print()


if __name__ == "__main__":
    f4 = load_frames("dense12_act4")
    analyze("ATO 4 (12fps) — comprimento da peça", piece_len(f4, 140, 190, 30, 180), 12.0, 65.0)
    fo = load_frames("dense12_oral")
    analyze("ATO 3 (12fps) — olhos centroide y", eye_y(fo, 85, 215, 10, 100), 12.0, 45.0)
