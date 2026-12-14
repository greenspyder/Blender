#!/usr/bin/env python3
"""Simulação de referência: porta 1:1 dos scripts GDScript (scripts/core/*, sim.gd, scenario.gd, metrics.gd).

NÃO é o motor Godot. Serve para medir o desenho quando não há Godot disponível e para
comparar com o bench do Godot (tools/compare_runs.py). Floats aqui são 64 bits; Vector2 do
Godot é 32 bits — diferenças pequenas na cadeia são esperadas.

Uso: python3 tools/reference_sim.py [--out results]
"""
import argparse, csv, json, math, os, time

LN2 = 0.6931471805599453
TAU = 2.0 * math.pi


# ---------- Vector2 mínimo ----------
class V:
    __slots__ = ("x", "y")
    def __init__(s, x=0.0, y=0.0): s.x = float(x); s.y = float(y)
    def __add__(s, o): return V(s.x + o.x, s.y + o.y)
    def __sub__(s, o): return V(s.x - o.x, s.y - o.y)
    def __mul__(s, k): return V(s.x * k, s.y * k)
    def __truediv__(s, k): return V(s.x / k, s.y / k)
    def length(s): return math.sqrt(s.x * s.x + s.y * s.y)
    def length_squared(s): return s.x * s.x + s.y * s.y
    def normalized(s):
        l = s.length()
        return V(s.x / l, s.y / l) if l > 0 else V()
    def lerp(s, o, t): return V(s.x + (o.x - s.x) * t, s.y + (o.y - s.y) * t)
    def rotated(s, a):
        c, n = math.cos(a), math.sin(a)
        return V(s.x * c - s.y * n, s.x * n + s.y * c)
    def copy(s): return V(s.x, s.y)


def clamp(x, a, b): return a if x < a else (b if x > b else x)
def fposmod(x, m):
    r = math.fmod(x, m)
    return r + m if r < 0 else r


# ---------- core ----------
class SpringF:
    def __init__(s, x0=0.0): s.x = x0; s.v = 0.0
    def step(s, goal, hl, dt):
        y = 2.0 * LN2 / max(hl, 0.00001)
        j0 = s.x - goal; j1 = s.v + j0 * y; e = math.exp(-y * dt)
        s.x = e * (j0 + j1 * dt) + goal
        s.v = e * (s.v - j1 * y * dt)


class SpringV2:
    def __init__(s, x0): s.x = x0.copy(); s.v = V()
    def step(s, goal, hl, dt):
        y = 2.0 * LN2 / max(hl, 0.00001)
        j0 = s.x - goal; j1 = s.v + j0 * y; e = math.exp(-y * dt)
        s.x = (j0 + j1 * dt) * e + goal
        s.v = (s.v - j1 * (y * dt)) * e


class OneEuro2D:
    def __init__(s, mc=1.0, beta=0.05, dc=1.0):
        s.mc, s.beta, s.dc = mc, beta, dc
        s.x_hat = V(); s.dx_hat = V(); s.init = False
    @staticmethod
    def smoothing(cutoff, dt):
        tau = 1.0 / (TAU * cutoff)
        return 1.0 / (1.0 + tau / dt)
    def reset(s, x): s.x_hat = x.copy(); s.dx_hat = V(); s.init = True
    def filter(s, x, dt):
        if not s.init:
            s.reset(x); return s.x_hat
        dx = (x - s.x_hat) / dt
        s.dx_hat = s.dx_hat.lerp(dx, s.smoothing(s.dc, dt))
        cutoff = s.mc + s.beta * s.dx_hat.length()
        s.x_hat = s.x_hat.lerp(x, s.smoothing(cutoff, dt))
        return s.x_hat


class TierSchmitt:
    def __init__(s, up, down): s.up, s.down, s.tier, s.switches = list(up), list(down), 0, 0
    def update(s, sp):
        old = s.tier
        while s.tier < len(s.up) and sp > s.up[s.tier]: s.tier += 1
        while s.tier > 0 and sp < s.down[s.tier - 1]: s.tier -= 1
        if s.tier != old: s.switches += 1
        return s.tier


class ValueRange:
    def __init__(s, id_, lo, val, hi):
        s.id = id_; s.held = False
        s.hl_auto, s.hl_manual, s.hl_blend = 0.4, 0.06, 0.08
        s.clamp_events = 0
        s.set_envelope(lo, val, hi)
        s.out = SpringF(s.value); s.manual_w = SpringF(0.0)
    def set_envelope(s, lo, val, hi):
        s.lo = min(lo, hi); s.hi = max(lo, hi); s.value = clamp(val, s.lo, s.hi)
    def auto_target(s, d):
        dd = clamp(d, -1.0, 1.0)
        return s.value + dd * (s.hi - s.value) if dd >= 0 else s.value + dd * (s.value - s.lo)
    def step(s, d, dt):
        s.manual_w.step(1.0 if s.held else 0.0, s.hl_blend, dt)
        w = clamp(s.manual_w.x, 0.0, 1.0)
        goal = s.auto_target(d) + (s.value - s.auto_target(d)) * w
        hl = s.hl_auto + (s.hl_manual - s.hl_auto) * w
        s.out.step(goal, hl, dt)
        if s.out.x < s.lo or s.out.x > s.hi:
            s.out.x = clamp(s.out.x, s.lo, s.hi); s.out.v = 0.0; s.clamp_events += 1
        return s.out.x


class Chain:
    def __init__(s, root, n, seg, d):
        s.n, s.seg, s.base_dir, s.radius = n, seg, d.normalized(), 11.0
        s.pts = [root + s.base_dir * (seg * i) for i in range(n + 1)]
        s.prev = [p.copy() for p in s.pts]
    def step(s, root, dt, angles, firm, gravity, other):
        pts, prev, n = s.pts, s.prev, s.n
        pts[0] = root.copy(); prev[0] = root.copy()
        g = gravity * (dt * dt)
        for i in range(1, n + 1):
            vel = (pts[i] - prev[i]) * 0.985
            prev[i] = pts[i]
            pts[i] = pts[i] + vel + g
        k = 1.0 - math.exp(-firm * dt)
        parent = s.base_dir
        for i in range(1, n + 1):
            d = parent.rotated(angles[i - 1])
            desired = pts[i - 1] + d * s.seg
            pts[i] = pts[i].lerp(desired, k)
            link = pts[i] - pts[i - 1]
            parent = link.normalized() if link.length_squared() > 1e-12 else d
        for _ in range(4):
            for i in range(1, n + 1):
                dv = pts[i] - pts[i - 1]; l = dv.length()
                if l < 1e-6: continue
                corr = dv * (1.0 - s.seg / l)
                if i == 1:
                    pts[i] = pts[i] - corr
                else:
                    pts[i - 1] = pts[i - 1] + corr * 0.5
                    pts[i] = pts[i] - corr * 0.5
        if other is not None:
            rr = s.radius + other.radius
            for i in range(1, n + 1):
                for j in range(other.n + 1):
                    q = other.pts[j]; dv = pts[i] - q; dist = dv.length()
                    if rr > dist > 1e-6:
                        pts[i] = q + dv / dist * rr
    def tip(s): return s.pts[s.n]


class XorShift:
    def __init__(s, seed=2463534242): s.s = seed & 0xFFFFFFFF
    def next_u32(s):
        x = s.s
        x ^= (x << 13) & 0xFFFFFFFF; x ^= x >> 17; x ^= (x << 5) & 0xFFFFFFFF
        s.s = x; return x
    def next_f(s): return s.next_u32() / 4294967296.0
    def range_f(s, a, b): return a + (b - a) * s.next_f()


# ---------- sim ----------
HL_ALPHA, HL_POS, SPEED_TAU = 0.12, 0.04, 0.25
TIER_UP, TIER_DOWN, TIER_NAIVE = [140.0, 360.0], [100.0, 300.0], [120.0, 330.0]
TIER_D = [-0.7, 0.0, 0.8]
BREATH_AMP, BREATH_HZ, D_HL = 0.15, 0.23, 0.5
GRAVITY = V(0, 400)
A_START, B_START = V(400, 260), V(640, 260)
CHAIN_N, CHAIN_SEG, A_FIRMNESS, A_CURL, WAVE_K = 6, 26.0, 10.0, 0.08, 0.9


class Sim:
    def __init__(s, naive=False, dt=1.0 / 60.0, config=2):
        s.naive, s.dt, s.time, s.config = naive, dt, 0.0, config
        s.pf_prev = V()
        s.a, s.b = SpringV2(A_START), SpringV2(B_START)
        s.alpha = SpringF(0.0); s.alpha_cmd = 0.0; s.alpha_eff = 0.0
        s.euro = OneEuro2D(1.0 if config == 1 else 0.5, 0.05, 1.0)
        s.dragging = False
        s.p0 = V(); s.p0_clean = V(); s.r0 = V()
        s.r_target = B_START - A_START; s.r_target_clean = s.r_target.copy(); s.err_clean = 0.0
        s.speed = 0.0
        s.schmitt = TierSchmitt(TIER_UP, TIER_DOWN); s.schmitt_naive = TierSchmitt(TIER_NAIVE, TIER_NAIVE)
        s.d_spring = SpringF(TIER_D[0]); s.breath_phase = 0.0; s.rhythm_phase = 0.0
        s.params = {"freq": ValueRange("freq", 0.4, 1.0, 2.2), "amp": ValueRange("amp", 0.10, 0.35, 0.70),
                    "firm": ValueRange("firm", 4.0, 12.0, 30.0)}
        s.f_out, s.amp_out, s.firm_out, s.env_violations_tick = 1.0, 0.35, 12.0, 0
        s.chain_a = Chain(A_START, CHAIN_N, CHAIN_SEG, V(0, 1))
        s.chain_b = Chain(B_START, CHAIN_N, CHAIN_SEG, V(0, 1))

    def step(s, inp):
        dt = s.dt
        ptr, ptr_clean = inp["pointer"], inp["pointer_clean"]
        if inp["grab"]:
            s.euro.reset(ptr); s.pf_prev = ptr.copy(); s.p0 = ptr.copy(); s.p0_clean = ptr_clean.copy()
            s.r0 = s.b.x - s.a.x; s.r_target = s.r0.copy(); s.r_target_clean = s.r0.copy()
        s.dragging = inp["dragging"]
        raw_speed = 0.0
        if s.dragging:
            pf = s.euro.filter(ptr, dt)
            raw_speed = s.euro.dx_hat.length() if s.config == 1 else (pf - s.pf_prev).length() / dt
            s.pf_prev = pf.copy()
            s.r_target = s.r0 + ((ptr - s.p0) if s.naive else (pf - s.p0))
            s.r_target_clean = s.r0 + (ptr_clean - s.p0_clean)
        s.speed += (raw_speed - s.speed) * (1.0 - math.exp(-dt / SPEED_TAU))
        tier = s.schmitt.update(s.speed); s.schmitt_naive.update(s.speed)
        breath = BREATH_AMP * math.sin(s.breath_phase)
        s.breath_phase = fposmod(s.breath_phase + TAU * BREATH_HZ * dt, TAU)
        s.d_spring.step(TIER_D[tier] + breath, D_HL, dt)
        s.f_out = s.params["freq"].step(s.d_spring.x, dt)
        s.amp_out = s.params["amp"].step(s.d_spring.x, dt)
        s.firm_out = s.params["firm"].step(s.d_spring.x, dt)
        s.env_violations_tick = sum(1 for p in s.params.values() if p.out.x < p.lo - 1e-9 or p.out.x > p.hi + 1e-9)
        s.rhythm_phase = fposmod(s.rhythm_phase + TAU * s.f_out * dt, TAU)
        s.alpha_cmd = inp["alpha_cmd"]
        e = s.r_target - (s.b.x - s.a.x)
        if s.naive:
            s.alpha.x = s.alpha_cmd; s.alpha_eff = s.alpha_cmd
            s.a.x = s.a.x - e * (1.0 - s.alpha_eff); s.b.x = s.b.x + e * s.alpha_eff
        else:
            s.alpha.step(s.alpha_cmd, HL_ALPHA, dt); s.alpha_eff = clamp(s.alpha.x, 0.0, 1.0)
            ga = s.a.x - e * (1.0 - s.alpha_eff); gb = s.b.x + e * s.alpha_eff
            s.a.step(ga, HL_POS, dt); s.b.step(gb, HL_POS, dt)
        s.err_clean = (s.r_target_clean - (s.b.x - s.a.x)).length()
        ang_a = [A_CURL] * CHAIN_N
        ang_b = [s.amp_out * math.sin(s.rhythm_phase - WAVE_K * i) for i in range(CHAIN_N)]
        s.chain_a.step(s.a.x, dt, ang_a, A_FIRMNESS, GRAVITY, s.chain_b)
        s.chain_b.step(s.b.x, dt, ang_b, s.firm_out, GRAVITY, s.chain_a)
        s.time += dt


# ---------- scenario ----------
TICKS, RADIUS, NOISE, START = 3600, 60.0, 1.2, V(640, 260)


class Scenario:
    def __init__(s, dt=1.0 / 60.0):
        s.dt, s.rng, s.ang, s.seg_speed, s.seg_ticks = dt, XorShift(2463534242), 0.0, 120.0, 0
    def _speed(s, t):
        if t < 720: return 110.0
        if t < 1320: return 420.0
        if t < 1440: return 110.0
        if t < 2040:
            if s.seg_ticks <= 0:
                s.seg_speed = s.rng.range_f(95.0, 145.0); s.seg_ticks = 15
            s.seg_ticks -= 1
            return s.seg_speed
        if t < 2760: return 0.0
        if t < 3000: return 420.0
        return 110.0
    @staticmethod
    def dragging_at(t): return t < 2400 or (2760 <= t < 3540)
    @staticmethod
    def alpha_at(t):
        if t < 600: return 0.0
        if t < 1320: return 1.0
        if t < 3000: return 0.5
        return 0.0
    def next_input(s, t):
        spd = s._speed(t)
        center = START - V(RADIUS, 0)
        clean = center + V(math.cos(s.ang), math.sin(s.ang)) * RADIUS
        s.ang += spd / RADIUS * s.dt
        nx = s.rng.range_f(-NOISE, NOISE); ny = s.rng.range_f(-NOISE, NOISE)
        return {"dragging": s.dragging_at(t), "grab": t == 0 or t == 2760, "pointer": clean + V(nx, ny),
                "pointer_clean": clean, "alpha_cmd": s.alpha_at(t)}
    def apply_envelopes(s, t, sim):
        lo, val, hi = 0.4, 1.0, 2.2
        if t >= 2400: val = 1.0 + (1.6 - 1.0) * min((t - 2400) / 30.0, 1.0)
        if t >= 2760:
            f = min((t - 2760) / 120.0, 1.0)
            lo = 0.4 + (0.8 - 0.4) * f; hi = 2.2 + (1.0 - 2.2) * f
        p = sim.params["freq"]; p.set_envelope(lo, val, hi); p.held = 2400 <= t < 2580


# ---------- metrics (espelho de metrics.gd) ----------
COLS = ["t", "dragging", "alpha", "ax", "ay", "bx", "by", "rtx", "rty", "err", "tier", "tier_naive", "speed",
        "freq", "freq_lo", "freq_hi", "freq_value", "amp", "firm", "tipx", "tipy", "viol", "cpu_us"]


def record(rec, sim, cpu):
    tip = sim.chain_b.tip(); pf = sim.params["freq"]
    row = [sim.time, 1.0 if sim.dragging else 0.0, sim.alpha_eff, sim.a.x.x, sim.a.x.y, sim.b.x.x, sim.b.x.y,
           sim.r_target_clean.x, sim.r_target_clean.y, sim.err_clean, float(sim.schmitt.tier),
           float(sim.schmitt_naive.tier), sim.speed, sim.f_out, pf.lo, pf.hi, pf.value, sim.amp_out,
           sim.firm_out, tip.x, tip.y, float(sim.env_violations_tick), cpu]
    for c, v in zip(COLS, row): rec[c].append(v)


def _rms(xs): return math.sqrt(sum(x * x for x in xs) / len(xs)) if xs else 0.0
def _pct(xs, q):
    c = sorted(xs); return c[int(round(q * (len(c) - 1)))] if c else 0.0


def _max_dv(rec, dt, i0, i1):
    m = 0.0
    for kx, ky in (("ax", "ay"), ("bx", "by")):
        xs, ys = rec[kx], rec[ky]
        for i in range(max(i0, 2), i1):
            dvx = ((xs[i] - xs[i - 1]) - (xs[i - 1] - xs[i - 2])) / dt
            dvy = ((ys[i] - ys[i - 1]) - (ys[i - 1] - ys[i - 2])) / dt
            m = max(m, math.hypot(dvx, dvy))
    return m


def _jerks(rec, dt):
    out = []; dt3 = dt ** 3
    for kx, ky in (("ax", "ay"), ("bx", "by")):
        xs, ys = rec[kx], rec[ky]
        for i in range(3, len(xs)):
            jx = (xs[i] - 3 * xs[i - 1] + 3 * xs[i - 2] - xs[i - 3]) / dt3
            jy = (ys[i] - 3 * ys[i - 1] + 3 * ys[i - 2] - ys[i - 3]) / dt3
            out.append(math.hypot(jx, jy))
    return out


def _switches(t, i0, i1): return sum(1 for i in range(i0 + 1, i1) if t[i] != t[i - 1])


def _ttime(al, start, target, dt):
    for i in range(start, len(al)):
        if abs(al[i] - target) <= 0.02: return (i - start + 1) * dt
    return -1.0


def _c(v, th, ok): return {"value": v, "threshold": th, "pass": ok}


def compute_metrics(rec, recn, dt, has_cpu):
    n = len(rec["t"]); drag = rec["dragging"]
    errs, tsp = [], []
    for i in range(n):
        if not (drag[i] > 0.5 and not (2040 <= i < 2400)): continue
        errs.append(rec["err"][i])
        if i > 0 and drag[i - 1] > 0.5:
            tsp.append(math.hypot((rec["rtx"][i] - rec["rtx"][i - 1]) / dt, (rec["rty"][i] - rec["rty"][i - 1]) / dt))
    err_rms, ts_rms = _rms(errs), _rms(tsp); lag = err_rms / max(ts_rms, 1e-9)
    hold_max = max(rec["err"][2070:2400])
    tt = _ttime(rec["alpha"], 600, 1.0, dt); tt2 = _ttime(rec["alpha"], 3000, 0.0, dt)
    pre, post = _max_dv(rec, dt, 540, 600), _max_dv(rec, dt, 600, 660)
    pren, postn = _max_dv(recn, dt, 540, 600), _max_dv(recn, dt, 600, 660)
    j, jn = _jerks(rec, dt), _jerks(recn, dt)
    jr = _rms(j) / max(_rms(jn), 1e-9)
    sw, swn = _switches(rec["tier"], 1440, 2040), _switches(rec["tier_naive"], 1440, 2040)
    settle = -1.0
    for i in range(2430, 2580):
        if abs(rec["freq"][i] - 1.6) <= 0.02 * (rec["freq_hi"][i] - rec["freq_lo"][i]):
            settle = (i - 2430 + 1) * dt; break
    rel = max(abs(rec["freq"][i] - rec["freq"][i - 1]) / max(rec["freq_hi"][i] - rec["freq_lo"][i], 1e-9)
              for i in range(2580, 2760))
    viol = sum(1 for v in rec["viol"] if v > 0)
    seg = rec["freq"][720:1320]; util = (max(seg) - min(seg)) / (2.2 - 0.4)
    cpu_mean = sum(rec["cpu_us"]) / n if has_cpu else None
    cpu_p99 = _pct(rec["cpu_us"], 0.99) if has_cpu else None
    crit = {
        "C1_lag_s": _c(lag, 0.10, lag <= 0.10),
        "C2_hold_err_max_px": _c(hold_max, 1.0, hold_max <= 1.0),
        "C3_alpha_transition_s": _c(tt, 0.60, 0 <= tt <= 0.60),
        "C4_pose_jump_dv_ratio": _c(post / max(pre, 1e-9), 2.0, post / max(pre, 1e-9) <= 2.0),
        "C5_jerk_ratio_vs_naive": _c(jr, 0.25, jr <= 0.25),
        "C6_tier_switches": _c(sw, 2, sw <= 2),
        "C7_manual_settle_s": _c(settle, 0.30, 0 <= settle <= 0.30),
        "C8_release_step_frac": _c(rel, 0.02, rel <= 0.02),
        "C9_envelope_violations": _c(viol, 0, viol == 0),
        "C10_cpu_us_mean_p99": _c([cpu_mean, cpu_p99], [250, 1000], cpu_mean <= 250 and cpu_p99 <= 1000)
        if has_cpu else _c(None, [250, 1000], None),
    }
    return {"ticks": n, "sim_seconds": n * dt, "rel_err_rms_px": err_rms, "target_speed_rms_px_s": ts_rms,
            "lag_equiv_s": lag, "hold_err_max_px": hold_max, "alpha_transition_0to1_s": tt,
            "alpha_transition_05to0_s": tt2, "dv_max_pre_px_s": pre, "dv_max_post_px_s": post,
            "dv_ratio": post / max(pre, 1e-9), "naive_dv_ratio": postn / max(pren, 1e-9),
            "naive_dv_max_post_px_s": postn, "jerk_rms_px_s3": _rms(j), "jerk_p99_px_s3": _pct(j, 0.99),
            "naive_jerk_rms_px_s3": _rms(jn), "naive_jerk_p99_px_s3": _pct(jn, 0.99), "jerk_ratio": jr,
            "tier_switches_hysteresis": sw, "tier_switches_single_threshold": swn, "manual_settle_s": settle,
            "release_max_step_frac": rel, "envelope_violation_ticks": viol,
            "freq_envelope_utilization_fast_phase": util, "cpu_us_mean": cpu_mean, "cpu_us_p99": cpu_p99,
            "criteria": crit}


def run(naive, dt, config):
    sim, sc = Sim(naive, dt, config), Scenario(dt)
    rec = {c: [] for c in COLS}
    for t in range(TICKS):
        inp = sc.next_input(t); sc.apply_envelopes(t, sim); sim.step(inp); record(rec, sim, 0.0)
    return rec


def write_csv(path, rec):
    with open(path, "w", newline="") as f:
        w = csv.writer(f); w.writerow(COLS)
        for i in range(len(rec["t"])): w.writerow([f"{rec[c][i]:.6g}" for c in COLS])


def main():
    ap = argparse.ArgumentParser(); ap.add_argument("--out", default="results")
    ap.add_argument("--config", type=int, default=2); ap.add_argument("--prefix", default="ref_"); a = ap.parse_args()
    os.makedirs(a.out, exist_ok=True); dt = 1.0 / 60.0
    t0 = time.perf_counter(); rec = run(False, dt, a.config); t1 = time.perf_counter(); recn = run(True, dt, a.config)
    m = compute_metrics(rec, recn, dt, has_cpu=False)
    m["source"] = "tools/reference_sim.py (modelo Python dos mesmos algoritmos; NÃO é o motor Godot)"
    m["python_wall_s_smooth_run"] = t1 - t0; m["config"] = a.config
    with open(os.path.join(a.out, a.prefix + "metrics.json"), "w") as f: json.dump(m, f, indent=2, ensure_ascii=False)
    write_csv(os.path.join(a.out, a.prefix + "ticks_smooth.csv"), rec)
    write_csv(os.path.join(a.out, a.prefix + "ticks_naive.csv"), recn)
    for k, v in m["criteria"].items():
        print(f"{k:28s} value={v['value']!s:>28.28s}  thr={v['threshold']!s:>12s}  pass={v['pass']}")


if __name__ == "__main__":
    main()
