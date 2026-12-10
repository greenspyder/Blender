"""V2 — mede o ritmo (Hz) dos atos do V30 com sinais mais limpos.

V1 falhou: o tip_y saturava (a peça sai do crop) e a área branca era
ruidosa. V2 usa:
- ato 2/4: faixa-x estreita em torno da peça + crop até o fim do
  quadro; sinal = comprimento visível da peça (max_y - min_y dos
  pixels brancos) e ponta (max_y).
- ato 3 (oral): centroide y dos pixels azuis dos olhos (região do
  rosto) — o balanço da cabeça, direto.
- período por autocorrelação (robusto a ruído), não por picos.
Quadros reduzidos para 640x360 (4x mais rápido).
"""
import os
import numpy as np
from PIL import Image

BASE = os.path.expanduser(
    "~/workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main"
)
W, H = 640, 360  # após redução (metade de 1280x720)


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
    """Pixels azuis/ciano dos olhos (R baixo, G alto, B alto)."""
    r = arr[:, :, 0].astype(int)
    g = arr[:, :, 1].astype(int)
    b = arr[:, :, 2].astype(int)
    return (b > 170) & (g > 110) & (r < 160) & ((b - r) > 50)


def piece_len_and_tip(files, x0, x1, y0, y1):
    """Comprimento visível da peça e y da ponta, por quadro."""
    lens, tips = [], []
    for f in files:
        im = np.asarray(Image.open(f).convert("RGB").resize((W, H)))
        crop = im[y0:y1, x0:x1]
        m = whitish(crop)
        ys = np.where(m.any(axis=1))[0]
        if len(ys):
            lens.append(float(ys.max() - ys.min()))
            tips.append(float(ys.max()))
        else:
            lens.append(np.nan)
            tips.append(np.nan)
    return np.array(lens), np.array(tips)


def eye_centroid_y(files, x0, x1, y0, y1):
    """Centroide y dos pixels azuis (olhos) na região do rosto."""
    sig = []
    for f in files:
        im = np.asarray(Image.open(f).convert("RGB").resize((W, H)))
        crop = im[y0:y1, x0:x1]
        m = blue_eyes(crop)
        ys, _ = np.where(m)
        sig.append(float(ys.mean()) if len(ys) else np.nan)
    return np.array(sig)


def autocorr_period(sig, fps, lo=3, hi=24):
    """Período dominante por autocorrelação. Retorna (período_s, Hz)."""
    s = sig.copy()
    nans = np.isnan(s)
    if nans.any():
        idx = np.arange(len(s))
        s[nans] = np.interp(idx[nans], idx[~nans], s[~nans])
    s = s - s.mean()
    # suaviza leve (média móvel 3) para tirar o ruído de 12 fps
    sm = np.convolve(s, np.ones(3) / 3.0, mode="same")
    ac = np.correlate(sm, sm, mode="full")[len(sm) - 1:]
    ac = ac / ac[0] if ac[0] != 0 else ac
    # primeiro pico local depois de lo
    best_lag, best_val = None, -1e9
    for lag in range(lo, min(hi, len(ac) - 1)):
        if ac[lag] >= ac[lag - 1] and ac[lag] >= ac[lag + 1]:
            if ac[lag] > best_val:
                best_val, best_lag = ac[lag], lag
    if best_lag is None:
        return None, None, ac
    return best_lag / fps, fps / best_lag, ac


def report(name, sig, fps, t0, unit):
    per, hz, ac = autocorr_period(sig, fps)
    print(f"== {name} ==")
    print(f"  quadros: {len(sig)} @ {fps} fps, janela {t0:.1f}-{t0 + len(sig)/fps:.1f} s")
    print(f"  sinal ({unit}): min={np.nanmin(sig):.1f} max={np.nanmax(sig):.1f} média={np.nanmean(sig):.1f}")
    if per:
        print(f"  autocorrelação: período {per:.3f} s -> {hz:.2f} Hz (lag {per*fps:.1f} quadros)")
    else:
        print("  autocorrelação: sem pico claro")
    # conta picos no sinal suavizado como checagem
    s = sig.copy()
    nans = np.isnan(s)
    if nans.any():
        idx = np.arange(len(s))
        s[nans] = np.interp(idx[nans], idx[~nans], s[~nans])
    sm = np.convolve(s, np.ones(3) / 3.0, mode="same")
    peaks = [i for i in range(1, len(sm) - 1)
             if sm[i] >= sm[i - 1] and sm[i] > sm[i + 1]]
    print(f"  picos (quadro): {peaks}")
    if len(peaks) >= 2:
        pt = np.diff([t0 + p / fps for p in peaks])
        print(f"  períodos entre picos (s): {[round(p, 2) for p in pt]}")
    print()


if __name__ == "__main__":
    # Ato 2 — peça à direita (x 1280 -> 640: metade). Faixa estreita.
    f2 = load_frames("dense_act2")
    l2, t2 = piece_len_and_tip(f2, 350, 540, 120, 360)
    report("ATO 2 — comprimento da peça", l2, 8.0, 20.0, "px(360p)")
    report("ATO 2 — ponta y", t2, 8.0, 20.0, "px(360p)")

    # Ato 4 — peça vertical no centro.
    f4 = load_frames("dense_act4")
    l4, t4 = piece_len_and_tip(f4, 280, 380, 60, 360)
    report("ATO 4 — comprimento da peça", l4, 8.0, 65.0, "px(360p)")
    report("ATO 4 — ponta y", t4, 8.0, 65.0, "px(360p)")

    # Ato 3 — oral: centroide y dos olhos (cabeça).
    fo = load_frames("dense_oral")
    eo = eye_centroid_y(fo, 170, 430, 20, 200)
    report("ATO 3 — olhos (centroide y)", eo, 8.0, 45.0, "px(360p)")
