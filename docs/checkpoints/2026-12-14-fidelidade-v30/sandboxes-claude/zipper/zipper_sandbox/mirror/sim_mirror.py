"""Espelho numérico (Python/numpy) dos módulos GDScript do sandbox.

Mesmas fórmulas, mesmos parâmetros e mesma ordem de operações de:
  scripts/core/torso_surface.gd   (superfície, pesos, deformação LBS por translação)
  scripts/core/panel_opening.gd   (perfil do zíper, remapeamento theta, avaliação do tecido)
  scripts/core/soft_mass_spring.gd(mola analítica de Juckett + limites)
  scripts/core/containment.gd     (cobertura -> contenção)
  scripts/core/clip_metrics.gd    (distância com sinal tecido -> malha do corpo)

Serve para medir os critérios do README sem o editor Godot. Uso:
  python3 sim_mirror.py            -> imprime e grava results.json
"""
import json, math, time
import numpy as np

# ---------------- parâmetros (iguais aos defaults dos .gd) ----------------
P = dict(
    n_theta=128, n_rows=48, height=0.50, a=0.150, b=0.110, taper=0.12,
    mass_theta=0.55, mass_y=0.33, mass_R=0.075, mass_H=0.055, weight_R_mul=1.15,
    offset=0.003, panel_cols=96, gap_max=1.25, gather_k=1.5, zip_soft=0.6,
    f_hz=1.75, zeta=0.18, contain_w_gain=1.5, contain_z_gain=0.4,
    compress_n=-0.008, compress_up=-0.004,
    lim_in_frac=0.45, lim_out=0.015, lim_tan=0.020,
    release_lo=0.35, release_hi=0.65, dt=1.0 / 60.0,
)

def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)

# ---------------- TorsoSurface ----------------
class Surface:
    def __init__(s, p):
        s.p = p
        N, R = p['n_theta'], p['n_rows']
        s.th = -math.pi + np.arange(N) * (2 * math.pi / N)
        s.y = np.linspace(0.0, p['height'], R)
        s.N, s.R = N, R
        sc = 1.0 - p['taper'] * (1.0 - s.y / p['height']) ** 2        # cintura mais estreita
        TH, Y = np.meshgrid(s.th, s.y)                                    # (R,N)
        SC = sc[:, None]
        x = p['a'] * SC * np.sin(TH); z = p['b'] * SC * np.cos(TH)
        nx = np.sin(TH) / p['a']; nz = np.cos(TH) / p['b']                # normal da elipse
        nl = np.sqrt(nx * nx + nz * nz); nx /= nl; nz /= nl
        base = np.stack([x, Y, z], -1)
        nbase = np.stack([nx, np.zeros_like(nx), nz], -1)
        s.rest = base.copy()
        s.w = np.zeros((2, R, N))
        s.mass_frames = []
        for k, sgn in enumerate((-1.0, 1.0)):
            thm = sgn * p['mass_theta']; ym = p['mass_y']
            scm = 1.0 - p['taper'] * (1.0 - ym / p['height']) ** 2
            dsdth = scm * math.hypot(p['a'] * math.cos(thm), p['b'] * math.sin(thm))
            dth = np.angle(np.exp(1j * (TH - thm)))
            r = np.sqrt((dth * dsdth) ** 2 + (Y - ym) ** 2)
            q = np.clip(1.0 - (r / p['mass_R']) ** 2, 0.0, 1.0)
            h = p['mass_H'] * q * q
            s.rest += nbase * h[..., None]
            qw = np.clip(1.0 - (r / (p['mass_R'] * p['weight_R_mul'])) ** 2, 0.0, 1.0)
            s.w[k] = qw * qw
            n = np.array([math.sin(thm) / p['a'], 0.0, math.cos(thm) / p['b']]); n /= np.linalg.norm(n)
            up = np.array([0.0, 1.0, 0.0]); lat = np.cross(up, n)
            s.mass_frames.append((n, up, lat, dsdth, thm))
        s.pos = s.rest.copy(); s.nrm = None
        s.deform(np.zeros(3), np.zeros(3))

    def deform(s, dL, dR):
        s.pos = s.rest + s.w[0][..., None] * dL + s.w[1][..., None] * dR
        Pt = (np.roll(s.pos, -1, 1) - np.roll(s.pos, 1, 1))
        Py = np.empty_like(s.pos)
        Py[1:-1] = s.pos[2:] - s.pos[:-2]; Py[0] = s.pos[1] - s.pos[0]; Py[-1] = s.pos[-1] - s.pos[-2]
        n = np.cross(Pt, Py); s.nrm = n / np.linalg.norm(n, axis=-1, keepdims=True)

# ---------------- PanelOpening ----------------
def opening_profile(p, y, prog, top_down):
    t = (p['height'] - y) / p['height'] if top_down else y / p['height']
    zf = prog * (1.0 + p['zip_soft'])
    return smoothstep(0.0, 1.0, (zf - t) / p['zip_soft'])           # o(y) in [0,1]

def panel_thetas(p, g):
    """theta' das colunas dos dois painéis numa linha com meia-abertura g (rad)."""
    M = p['panel_cols']; k = p['gather_k']
    u = np.linspace(0.0, 1.0, M + 1)          # 0 = costura traseira, 1 = borda frontal
    left = -math.pi + u * math.pi - g * u ** k
    right = -left
    return left, right                        # left[-1] = -g (borda), right[-1] = +g

def eval_on_row(surf, j, thp):
    f = (thp + math.pi) / (2 * math.pi / surf.N)
    i0 = np.floor(f).astype(int); fr = f - i0
    i0 %= surf.N; i1 = (i0 + 1) % surf.N
    P0, P1 = surf.pos[j, i0], surf.pos[j, i1]
    N0, N1 = surf.nrm[j, i0], surf.nrm[j, i1]
    pos = P0 + (P1 - P0) * fr[:, None]
    n = N0 + (N1 - N0) * fr[:, None]; n /= np.linalg.norm(n, axis=-1, keepdims=True)
    return pos, n

def cloth(surf, p, prog, top_down):
    rows = range(1, surf.R - 1)
    L, Rr, Lth, Rth, edge = [], [], [], [], []
    for j in rows:
        g = p['gap_max'] * opening_profile(p, surf.y[j], prog, top_down)
        lt, rt = panel_thetas(p, g)
        for th, out, outth in ((lt, L, Lth), (rt, Rr, Rth)):
            pos, n = eval_on_row(surf, j, th)
            out.append(pos + n * p['offset']); outth.append(th)
    return np.array(L), np.array(Rr), np.array(Lth), np.array(Rth)

# ---------------- Containment ----------------
def coverage(surf, p, prog, top_down, k):
    n, up, lat, dsdth, thm = surf.mass_frames[k]
    alpha = p['mass_R'] / dsdth
    num = den = 0.0
    for j in range(surf.R):
        dy = surf.y[j] - p['mass_y']
        if abs(dy) >= p['mass_R']:
            continue
        wy = 1.0 - (dy / p['mass_R']) ** 2
        g = p['gap_max'] * opening_profile(p, surf.y[j], prog, top_down)
        if thm < 0:   # massa esquerda; região coberta: theta < -g
            cov = np.clip((-g) - (thm - alpha), 0.0, 2 * alpha) / (2 * alpha)
        else:         # direita; coberta: theta > g
            cov = np.clip((thm + alpha) - g, 0.0, 2 * alpha) / (2 * alpha)
        num += wy * cov; den += wy
    return num / den

def containment(p, cov):
    released = 1.0 - cov
    return 1.0 - float(smoothstep(p['release_lo'], p['release_hi'], released))

# ---------------- SoftMassSpring ----------------
class Spring:
    def __init__(s, p, frame):
        s.p = p; s.n, s.up, s.lat = frame[0], frame[1], frame[2]
        s.d = np.zeros(3); s.v = np.zeros(3); s.clamped = 0

    def step(s, dt, c, a_torso):
        p = s.p
        w = 2 * math.pi * p['f_hz'] * (1.0 + p['contain_w_gain'] * c)
        z = min(p['zeta'] + p['contain_z_gain'] * c, 0.99)
        target = c * (s.n * p['compress_n'] + s.up * p['compress_up'])
        xeq = target - a_torso / (w * w)
        y = s.d - xeq
        wd = w * math.sqrt(1 - z * z); e = math.exp(-z * w * dt)
        co, si = math.cos(wd * dt), math.sin(wd * dt)
        yn = e * (y * (co + z * w / wd * si) + s.v * (si / wd))
        vn = e * (y * (-w * w / wd * si) + s.v * (co - z * w / wd * si))
        s.d = xeq + yn; s.v = vn
        # limites no referencial da massa
        H = p['mass_H']
        for axis, lo, hi in ((s.n, -p['lim_in_frac'] * H, p['lim_out']),
                             (s.up, -p['lim_tan'], p['lim_tan']),
                             (s.lat, -p['lim_tan'], p['lim_tan'])):
            comp = float(s.d @ axis)
            if comp < lo or comp > hi:
                cl = min(max(comp, lo), hi); s.d += axis * (cl - comp)
                vc = float(s.v @ axis)
                if (comp < lo and vc < 0) or (comp > hi and vc > 0):
                    s.v -= axis * vc
                s.clamped += 1

# ---------------- ClipMetrics ----------------
def closest_pt_tri(P, A, B, C):
    """Ericson, vetorizado. P,A,B,C: (...,3)."""
    ab, ac, ap = B - A, C - A, P - A
    d1 = (ab * ap).sum(-1); d2 = (ac * ap).sum(-1)
    bp = P - B; d3 = (ab * bp).sum(-1); d4 = (ac * bp).sum(-1)
    cp = P - C; d5 = (ab * cp).sum(-1); d6 = (ac * cp).sum(-1)
    va = d3 * d6 - d5 * d4; vb = d5 * d2 - d1 * d6; vc = d1 * d4 - d3 * d2
    den = va + vb + vc; den = np.where(np.abs(den) < 1e-20, 1e-20, den)
    v = vb / den; w = vc / den
    res = A + ab * v[..., None] + ac * w[..., None]
    # regiões
    m = (d1 <= 0) & (d2 <= 0); res = np.where(m[..., None], A, res)
    m = (d3 >= 0) & (d4 <= d3); res = np.where(m[..., None], B, res)
    m = (d6 >= 0) & (d5 <= d6); res = np.where(m[..., None], C, res)
    m = (vc <= 0) & (d1 >= 0) & (d3 <= 0)
    t = d1 / np.where(np.abs(d1 - d3) < 1e-20, 1e-20, d1 - d3)
    res = np.where(m[..., None], A + ab * t[..., None], res)
    m = (vb <= 0) & (d2 >= 0) & (d6 <= 0)
    t = d2 / np.where(np.abs(d2 - d6) < 1e-20, 1e-20, d2 - d6)
    res = np.where(m[..., None], A + ac * t[..., None], res)
    m = (va <= 0) & ((d4 - d3) >= 0) & ((d5 - d6) >= 0)
    t = (d4 - d3) / np.where(np.abs((d4 - d3) + (d5 - d6)) < 1e-20, 1e-20, (d4 - d3) + (d5 - d6))
    res = np.where(m[..., None], B + (C - B) * t[..., None], res)
    return res

def signed_dist(surf, pts, th, jrow):
    """pts (K,3) com theta aproximado th (K,) e linha jrow (K,). Testa 3 colunas x 2 faixas x 2 tri."""
    N = surf.N
    f = (th + math.pi) / (2 * math.pi / N); ic = np.floor(f).astype(int)
    best = np.full(len(pts), np.inf); sign = np.ones(len(pts))
    for dj in (-1, 0):
        j0 = np.clip(jrow + dj, 0, surf.R - 2)
        for di in (-1, 0, 1):
            i0 = (ic + di) % N; i1 = (i0 + 1) % N
            A = surf.pos[j0, i0]; B = surf.pos[j0, i1]; C = surf.pos[j0 + 1, i1]; D = surf.pos[j0 + 1, i0]
            for (T0, T1, T2) in ((A, B, C), (A, C, D)):
                q = closest_pt_tri(pts, T0, T1, T2)
                dvec = pts - q; dist = np.linalg.norm(dvec, axis=-1)
                fn = np.cross(T1 - T0, T2 - T0); fn /= np.linalg.norm(fn, axis=-1, keepdims=True)
                sg = np.sign((dvec * fn).sum(-1)); sg[sg == 0] = 1
                upd = dist < best; best[upd] = dist[upd]; sign[upd] = sg[upd]
    return best * sign

def measure_clip(surf, p, L, Rr, Lth, Rth):
    """Retorna (n_vertices_dentro, folga_min_mm, folga_min_borda_mm, n_amostras_tri_dentro, folga_min_tri_mm)."""
    rows = np.arange(1, surf.R - 1)
    inside = 0; mn = np.inf; mn_edge = np.inf; tri_in = 0; mn_tri = np.inf
    for panel, ths in ((L, Lth), (Rr, Rth)):
        Rn, C = panel.shape[0], panel.shape[1]
        jr = np.repeat(rows, C)
        sd = signed_dist(surf, panel.reshape(-1, 3), ths.reshape(-1), jr).reshape(Rn, C)
        inside += int((sd < 0).sum()); mn = min(mn, sd.min()); mn_edge = min(mn_edge, sd[:, -1].min())
        # centroides dos triângulos do tecido (interior das faces)
        c1 = (panel[:-1, :-1] + panel[:-1, 1:] + panel[1:, 1:]) / 3
        c2 = (panel[:-1, :-1] + panel[1:, 1:] + panel[1:, :-1]) / 3
        t1 = (ths[:-1, :-1] + ths[:-1, 1:] + ths[1:, 1:]) / 3
        t2 = (ths[:-1, :-1] + ths[1:, 1:] + ths[1:, :-1]) / 3
        jr2 = np.repeat(rows[:-1], C - 1) + 1
        for cc, tt in ((c1, t1), (c2, t2)):
            sd2 = signed_dist(surf, cc.reshape(-1, 3), tt.reshape(-1), jr2)
            tri_in += int((sd2 < 0).sum()); mn_tri = min(mn_tri, sd2.min())
    return inside, mn * 1000, mn_edge * 1000, tri_in, mn_tri * 1000

# ---------------- cenários ----------------
def run(scenario, top_down=True, clip_every=1):
    p = P; dt = p['dt']; surf = Surface(p)
    springs = [Spring(p, surf.mass_frames[0]), Spring(p, surf.mass_frames[1])]
    # começa fechado e assentado (contido)
    for _ in range(600):
        for k in range(2):
            springs[k].step(dt, containment(p, coverage(surf, p, 0.0, top_down, k)), np.zeros(3))
    T = scenario['T']; prog_f = scenario['prog']; acc_f = scenario.get('acc', lambda t: np.zeros(3))
    log = dict(t=[], prog=[], c=[], dn=[], clip_in=[], clip_min=[], edge_min=[], tri_in=[], tri_min=[], dstep=[])
    nsteps = int(round(T / dt)); prev = [s.d.copy() for s in springs]
    t_spring = t_cloth = 0.0
    for it in range(nsteps):
        t = it * dt; prog = prog_f(t); a = acc_f(t)
        t0 = time.perf_counter()
        cs = []
        for k in range(2):
            c = containment(p, coverage(surf, p, prog, top_down, k)); cs.append(c)
            springs[k].step(dt, c, a)
        surf.deform(springs[0].d, springs[1].d)
        t1 = time.perf_counter()
        L, Rr, Lth, Rth = cloth(surf, p, prog, top_down)
        t2 = time.perf_counter(); t_spring += t1 - t0; t_cloth += t2 - t1
        log['t'].append(t); log['prog'].append(prog); log['c'].append(cs[0])
        log['dn'].append([float(springs[k].d @ springs[k].n) for k in range(2)])
        log['dstep'].append(max(float(np.linalg.norm(springs[k].d - prev[k])) for k in range(2)))
        prev = [s.d.copy() for s in springs]
        if it % clip_every == 0:
            ci, cm, ce, ti, tm = measure_clip(surf, p, L, Rr, Lth, Rth)
            log['clip_in'].append(ci); log['clip_min'].append(cm); log['edge_min'].append(ce)
            log['tri_in'].append(ti); log['tri_min'].append(tm)
    log['clamped'] = [s.clamped for s in springs]
    log['py_ms_per_frame'] = 1000 * (t_spring + t_cloth) / nsteps
    return log

def jiggle_stats(t, x, t_from):
    t = np.array(t); x = np.array(x)
    m = t >= t_from; t, x = t[m], x[m]
    final = x[-1]
    y = x - final
    zc = [t[i] - y[i] * (t[i + 1] - t[i]) / (y[i + 1] - y[i]) for i in range(len(y) - 1) if y[i] * y[i + 1] < 0]
    freq = None
    if len(zc) >= 3:
        freq = 1.0 / (2 * np.mean(np.diff(zc[:6])))
    # overshoot = quanto passa do valor final no sentido do movimento (não conta o desvio inicial)
    over = float(np.max(y)) if x[0] < final else float(-np.min(y))
    over = max(over, 0.0)
    band = 0.0005
    out = np.where(np.abs(y) > band)[0]
    settle = float(t[out[-1]] - t_from) if len(out) else 0.0
    return freq, over * 1000, settle, len(zc)

def main():
    res = {}
    ramp = lambda t0, t1: (lambda t: float(np.clip((t - t0) / (t1 - t0), 0, 1)))
    def openclose(t):   # abre 0.5..2.1 s, segura, fecha 6.0..7.6 s
        if t < 6.0: return ramp(0.5, 2.1)(t)
        return 1.0 - ramp(6.0, 7.6)(t)
    for name, td in (('top_down', True), ('bottom_up', False)):
        lg = run(dict(T=10.0, prog=openclose), top_down=td)
        # liberação: primeiro instante em que c < 0.5
        c = np.array(lg['c']); tt = np.array(lg['t'])
        t_rel = float(tt[np.argmax(c < 0.5)])
        f, ov, st, nz = jiggle_stats(lg['t'], [d[0] for d in lg['dn']], t_rel)
        # recorte só da fase aberta (até 6 s) para jiggle
        tt_open = [x for x in lg['t'] if x < 6.0]
        f, ov, st, nz = jiggle_stats(tt_open, [d[0] for d, x in zip(lg['dn'], lg['t']) if x < 6.0], t_rel)
        dn0 = np.array([d[0] for d in lg['dn']])
        res[name] = dict(
            clip_vertices_inside_max=int(max(lg['clip_in'])),
            clip_tri_centroids_inside_max=int(max(lg['tri_in'])),
            min_clearance_mm=round(min(lg['clip_min']), 3),
            min_edge_clearance_mm=round(min(lg['edge_min']), 3),
            min_tri_centroid_clearance_mm=round(min(lg['tri_min']), 3),
            release_time_s=round(t_rel, 3),
            jiggle_freq_hz=round(f, 3) if f else None, zero_crossings=nz,
            overshoot_mm=round(ov, 2), settle_time_s_0p5mm=round(st, 2),
            max_mass_step_per_frame_mm=round(max(lg['dstep']) * 1000, 3),
            dn_contained_mm=round(float(dn0[0]) * 1000, 2), dn_final_closed_mm=round(float(dn0[-1]) * 1000, 2),
            clamp_events=lg['clamped'], python_ms_per_frame=round(lg['py_ms_per_frame'], 2),
        )
        print(name, json.dumps(res[name]))
    # contenção vs livre: pulso de aceleração do tronco (sobe 0.6 m/s em 50 ms) fechado e aberto
    pulse = lambda t: np.array([0.0, 12.0, 6.0]) if 1.0 <= t < 1.05 else np.zeros(3)
    for name, pr in (('impulse_closed', 0.0), ('impulse_open', 1.0)):
        lg = run(dict(T=4.0, prog=lambda t, pr=pr: pr, acc=pulse), top_down=True, clip_every=1)
        dn = np.array([d[0] for d in lg['dn']]); base = dn[int(0.9 / P['dt'])]
        tt = np.array(lg['t'])
        res[name] = dict(peak_dev_normal_mm=round(float(np.max(np.abs(dn - base))) * 1000, 2),
                         clip_vertices_inside_max=int(max(lg['clip_in'])),
                         min_clearance_mm=round(min(lg['clip_min']), 3),
                         clamp_events=lg['clamped'])
        if pr == 1.0:
            f, ov, st, nz = jiggle_stats(lg['t'], dn, 1.05)
            res[name].update(jiggle_freq_hz=round(f, 3), settle_time_s_0p5mm=round(st, 2))
        print(name, json.dumps(res[name]))
    # esfrega rápida do slider (reversibilidade sob abuso): onda triangular 3 Hz com amplitude total
    scrub = lambda t: float(abs(((t * 3.0) % 2.0) - 1.0)) if t < 4.0 else 0.0
    lg = run(dict(T=6.0, prog=scrub), top_down=True)
    dn = np.array([d[0] for d in lg['dn']])
    res['scrub_3hz'] = dict(clip_vertices_inside_max=int(max(lg['clip_in'])),
                            min_clearance_mm=round(min(lg['clip_min']), 3),
                            min_edge_clearance_mm=round(min(lg['edge_min']), 3),
                            final_vs_contained_mm=round(float(dn[-1] - dn[0]) * 1000, 3),
                            clamp_events=lg['clamped'])
    print('scrub_3hz', json.dumps(res['scrub_3hz']))
    # reversibilidade geométrica pura: tecido em p=0 após ciclo == tecido em p=0 inicial
    surf = Surface(P)
    a = cloth(surf, P, 0.0, True); _ = cloth(surf, P, 1.0, True); b = cloth(surf, P, 0.0, True)
    res['geom_reversibility_max_err_m'] = float(max(np.abs(a[0] - b[0]).max(), np.abs(a[1] - b[1]).max()))
    seam = float(np.abs(a[0][:, -1] - a[1][:, -1]).max())
    res['seam_gap_closed_m'] = seam
    print('geom', res['geom_reversibility_max_err_m'], 'seam', seam)
    res['params'] = P
    res['analytic'] = dict(damped_freq_hz=P['f_hz'] * math.sqrt(1 - P['zeta'] ** 2),
                           step_overshoot_ratio=math.exp(-math.pi * P['zeta'] / math.sqrt(1 - P['zeta'] ** 2)))
    with open('results.json', 'w') as fh:
        json.dump(res, fh, indent=2, default=float)

if __name__ == '__main__':
    main()
