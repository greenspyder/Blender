"""Reference model (Python/numpy) of the Godot sandbox.

Mirrors, step by step, the GDScript modules:
  spring_solver.gd  -> SpringPoint.step()
  jiggle_limits.gd  -> apply_limits()
  rig / skinning    -> bone poses + linear blend skinning (what the GPU does)
  cloth_layer.gd    -> shell offset + loose frill (Verlet + PBD + proxy colliders)
  test_runner.gd    -> the 5 scripted tests and the metrics

Used to tune parameters and to produce the numbers in the README, because the
build machine has no Godot binary. The in-engine runner prints the same metrics.
"""
import json, math, sys, time
import numpy as np

PHYS_HZ = 60
SUBSTEPS = 4
G = np.array([0.0, -9.81, 0.0])

# ---------------------------------------------------------------- math utils
def rot_y(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])

def xf(B, o):
    return (np.asarray(B, float), np.asarray(o, float))

def mul(a, b):
    return (a[0] @ b[0], a[0] @ b[1] + a[1])

def inv(a):
    Bi = np.linalg.inv(a[0])
    return (Bi, -Bi @ a[1])

def apply(a, p):
    return a[0] @ p + a[1]

def lerp_xf(a, b, t):
    # position lerp + rotation slerp (rotation-only bases here)
    from scipy.spatial.transform import Rotation as R, Slerp
    r = R.from_matrix(np.stack([a[0], b[0]]))
    s = Slerp([0, 1], r)(t).as_matrix()
    return (s, a[1] * (1 - t) + b[1] * t)

def shortest_arc(u, v):
    """Rotation matrix turning unit u onto unit v."""
    c = float(np.dot(u, v))
    ax = np.cross(u, v)
    s = np.linalg.norm(ax)
    if s < 1e-9:
        return np.eye(3)
    ax /= s
    ang = math.atan2(s, c)
    K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]])
    return np.eye(3) + math.sin(ang) * K + (1 - math.cos(ang)) * K @ K

def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3 - 2 * t)

# ---------------------------------------------------------------- rig
BONES = ["Root", "Pelvis", "Spine", "Chest",
         "JiggleChest.L", "JiggleChest.R", "JigglePelvis.L", "JigglePelvis.R"]
PARENT = [-1, 0, 1, 2, 3, 3, 1, 1]
I3 = np.eye(3)
REST = [
    xf(I3, [0, 0, 0]),
    xf(I3, [0, 0.95, 0]),
    xf(I3, [0, 0.12, 0]),
    xf(I3, [0, 0.23, 0]),
    xf(I3, [0.085, -0.03, 0.10]),
    xf(I3, [-0.085, -0.03, 0.10]),
    xf(rot_y(math.pi), [0.095, -0.03, -0.11]),
    xf(rot_y(math.pi), [-0.095, -0.03, -0.11]),
]
JIGGLE = [4, 5, 6, 7]
# mass shape: (rx, ry, rz, c)  c = centre offset along bone +Z
SHAPE = {4: (0.075, 0.07, 0.065, 0.035), 5: (0.075, 0.07, 0.065, 0.035),
         6: (0.085, 0.08, 0.065, 0.030), 7: (0.085, 0.08, 0.065, 0.030)}

def global_rest(i):
    t = REST[i]
    p = PARENT[i]
    while p >= 0:
        t = mul(REST[p], t)
        p = PARENT[p]
    return t

def globals_from_poses(poses):
    g = [None] * len(BONES)
    for i in range(len(BONES)):
        g[i] = poses[i] if PARENT[i] < 0 else mul(g[PARENT[i]], poses[i])
    return g

# ---------------------------------------------------------------- params
DEFAULT = dict(
    mass=0.5,                       # kg
    stiffness=0.5 * (2 * math.pi * 1.75) ** 2,  # N/m  -> fn = 1.75 Hz
    damping_ratio=0.18,             # zeta (tangential and axial)
    axial_mult=3.0,                 # along-bone stiffness multiplier
    gravity_scale=1.0,              # with rest-pose compensation
    max_disp=0.035,                 # m, sphere around rest tip
    cone_deg=32.0,                  # max swing from rest axis
    len_min=0.85, len_max=1.15,     # tip distance / rest length
    cloth_thickness=0.003,
    swing_rotation=0.4,             # 1 = pure swing about the pivot, 0 = pure shear/translation
)

# ---------------------------------------------------------------- solver
class SpringPoint:
    """Mirror of spring_solver.gd (world-space tip, semi-implicit Euler)."""
    def __init__(self, rest_len, params):
        self.L = rest_len
        self.p = None
        self.v = np.zeros(3)
        self.prm = params
        self.limit_hit = False

    def reset(self, anchor):
        self.p = apply(anchor, np.array([0, 0, self.L]))
        self.v = np.zeros(3)
        self.comp_local = None

    def step(self, A, A_prev, h, bind_basis):
        P = self.prm
        m, k = P["mass"], P["stiffness"]
        ka = k * P["axial_mult"]
        z = P["damping_ratio"]
        c, ca = 2 * z * math.sqrt(k * m), 2 * z * math.sqrt(ka * m)
        tip_rest = np.array([0, 0, self.L])
        target = apply(A, tip_rest)
        target_prev = apply(A_prev, tip_rest)
        vt = (target - target_prev) / h
        axis = A[0][:, 2] / np.linalg.norm(A[0][:, 2])
        rel = self.p - target
        vrel = self.v - vt
        ra = np.dot(rel, axis) * axis
        va = np.dot(vrel, axis) * axis
        F = -k * (rel - ra) - ka * ra - c * (vrel - va) - ca * va
        # gravity, compensated so that the authored (bind) pose is equilibrium
        g = P["gravity_scale"] * m * G
        comp_local = -(bind_basis.T @ g)
        F += g + A[0] @ comp_local
        self.v = self.v + F / m * h
        self.p = self.p + self.v * h
        self.apply_limits(A, vt)

    def apply_limits(self, A, vt):
        """Mirror of jiggle_limits.gd."""
        P = self.prm
        Ai = inv(A)
        pl = apply(Ai, self.p)
        pc = pl.copy()
        tip_rest = np.array([0, 0, self.L])
        d = pc - tip_rest
        dn = np.linalg.norm(d)
        if dn > P["max_disp"]:
            pc = tip_rest + d / dn * P["max_disp"]
        ln = np.linalg.norm(pc)
        dirv = pc / ln
        cos_max = math.cos(math.radians(P["cone_deg"]))
        if dirv[2] < cos_max:
            lat = np.array([dirv[0], dirv[1], 0.0])
            ln_lat = np.linalg.norm(lat)
            lat = lat / ln_lat if ln_lat > 1e-9 else np.array([1.0, 0, 0])
            s = math.sin(math.radians(P["cone_deg"]))
            dirv = lat * s + np.array([0, 0, cos_max])
        ln = min(max(ln, P["len_min"] * self.L), P["len_max"] * self.L)
        pc = dirv * ln
        self.limit_hit = False
        if np.linalg.norm(pc - pl) > 1e-9:
            self.limit_hit = True
            n_local = (pl - pc) / np.linalg.norm(pl - pc)
            self.p = apply(A, pc)
            n = A[0] @ n_local
            vrel = self.v - vt
            vn = np.dot(vrel, n)
            if vn > 0:
                self.v = self.v - vn * n

    def pose(self, A):
        """Local bone pose delta (R * S) for the jiggle bone."""
        pl = apply(inv(A), self.p)
        ln = np.linalg.norm(pl)
        Rfull = shortest_arc(np.array([0, 0, 1.0]), pl / ln)
        from scipy.spatial.transform import Rotation as Ro
        R = Ro.from_rotvec(Ro.from_matrix(Rfull).as_rotvec() * self.prm["swing_rotation"]).as_matrix()
        s = ln / self.L
        S = np.diag([1 / math.sqrt(s), 1 / math.sqrt(s), s])
        o = pl - R @ S @ np.array([0, 0, self.L])   # translation so the tip lands on pl
        return R @ S, o

# ---------------------------------------------------------------- meshes
RINGS, SEGS = 16, 24
SHELL_RINGS = 11      # cloth shell covers rings 0..11 (down to torso plane)
BAND_RINGS = 3
FRILL_RING = 8        # equator
FRILL_SEGS = [16, 17, 18, 19, 20]  # around phi = -90 deg (bottom); phi = 2pi*j/SEGS
FRILL_N, FRILL_SEG_LEN = 4, 0.014

def ellipsoid_grid(shape, offset=0.0):
    rx, ry, rz, c = shape
    P, N = [], []
    for i in range(RINGS + 1):
        th = math.pi * i / RINGS
        for j in range(SEGS + 1):
            ph = 2 * math.pi * j / SEGS
            p = np.array([rx * math.sin(th) * math.cos(ph),
                          ry * math.sin(th) * math.sin(ph),
                          c + rz * math.cos(th)])
            n = np.array([p[0] / rx ** 2, p[1] / ry ** 2, (p[2] - c) / rz ** 2])
            n /= np.linalg.norm(n)
            P.append(p + n * offset)
            N.append(n)
    return np.array(P), np.array(N)

def grid_tris(rings, segs, ring0=0):
    T = []
    w = segs + 1
    for i in range(ring0, ring0 + rings):
        for j in range(segs):
            a, b = i * w + j, i * w + j + 1
            cc, d = (i + 1) * w + j, (i + 1) * w + j + 1
            T += [(a, cc, b), (b, cc, d)]
    return np.array(T)

def mass_weight(shape, z):
    rx, ry, rz, c = shape
    return smoothstep(0.0, c + 0.25 * rz, z)

def vertex_normals(P, T):
    N = np.zeros_like(P)
    fn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    for k in range(3):
        np.add.at(N, T[:, k], fn)
    w = SEGS + 1
    for r in range(len(N) // w):             # seam: first/last column are the same point
        a, b = r * w, r * w + SEGS
        N[a] = N[b] = N[a] + N[b]
    for r in (0, RINGS):                     # poles: coincident verts share one normal
        a, b = r * w, r * w + w
        if b <= len(N):
            N[a:b] = N[a:b].sum(0)
    ln = np.linalg.norm(N, axis=1, keepdims=True)
    return N / np.maximum(ln, 1e-12)

class MassMesh:
    def __init__(self, bone, t):
        self.bone = bone
        self.shape = SHAPE[bone]
        Pl, Nl = ellipsoid_grid(self.shape)
        self.local = Pl
        self.w = mass_weight(self.shape, Pl[:, 2])
        jr = global_rest(bone)
        self.rest = (jr[0] @ Pl.T).T + jr[1]          # skeleton space
        self.tris = grid_tris(RINGS, SEGS)
        # cloth shell = same topology rings 0..SHELL_RINGS, offset along normal
        nsh = (SHELL_RINGS + 1) * (SEGS + 1)
        Cl, _ = ellipsoid_grid(self.shape, offset=t)
        Cl = Cl[:nsh]
        self.cloth_w = self.w[:nsh].copy()
        # band rings onto the torso (parent bone only)
        rx, ry, rz, c = self.shape
        thb = math.pi * SHELL_RINGS / RINGS
        band = []
        for r in range(1, BAND_RINGS + 1):
            for j in range(SEGS + 1):
                ph = 2 * math.pi * j / SEGS
                f = 1 + 0.2 * r
                band.append([rx * math.sin(thb) * math.cos(ph) * f,
                             ry * math.sin(thb) * math.sin(ph) * f, t])
        self.cloth_local = np.vstack([Cl, np.array(band)])
        self.cloth_w = np.concatenate([self.cloth_w, np.zeros(BAND_RINGS * (SEGS + 1))])
        self.cloth_rest = (jr[0] @ self.cloth_local.T).T + jr[1]
        self.cloth_tris = grid_tris(SHELL_RINGS + BAND_RINGS, SEGS)
        self.nsh = nsh

def skin(rest, w, Mj, Mp):
    """LBS with two influences: jiggle bone (w) and its parent (1-w)."""
    pj = (Mj[0] @ rest.T).T + Mj[1]
    pp = (Mp[0] @ rest.T).T + Mp[1]
    return pj * w[:, None] + pp * (1 - w[:, None])

# ---------------------------------------------------------------- frill
class Frill:
    """Loose strands: Verlet + distance (PBD) + max-distance + proxy colliders."""
    def __init__(self, mm, t):
        self.mm = mm
        self.t = t
        w = SEGS + 1
        self.root_idx = [FRILL_RING * w + j for j in FRILL_SEGS]
        roots_local = mm.cloth_local[self.root_idx]
        self.root_w = mm.cloth_w[self.root_idx]
        jr = global_rest(mm.bone)
        down_local = jr[0].T @ np.array([0, -1.0, 0])
        self.rest_local = np.array([[r + down_local * FRILL_SEG_LEN * k for k in range(FRILL_N + 1)]
                                    for r in roots_local])          # (S, N+1, 3) bone-local
        self.p = None
        self.pp = None

    def skinned_rest(self, Mj, Mp, jr):
        out = np.zeros_like(self.rest_local)
        for s in range(len(self.root_idx)):
            rl = (jr[0] @ self.rest_local[s].T).T + jr[1]
            out[s] = skin(rl, np.full(FRILL_N + 1, self.root_w[s]), Mj, Mp)
        return out

    def reset(self, Mj, Mp, jr):
        self.p = self.skinned_rest(Mj, Mp, jr)
        self.pp = self.p.copy()

    def step(self, Mj, Mp, jr, Jworld, Aworld, h, damping=0.06, iters=3, max_dist=0.03):
        target = self.skinned_rest(Mj, Mp, jr)
        vel = (self.p - self.pp) * (1 - damping)
        self.pp = self.p.copy()
        self.p = self.p + vel + G * h * h
        self.p[:, 0] = target[:, 0]          # pinned roots
        rx, ry, rz, c = self.mm.shape
        Ji = inv(Jworld); Ai = inv(Aworld)
        infl = self.t + 0.002
        for _ in range(iters):
            for k in range(1, FRILL_N + 1):
                d = self.p[:, k] - self.p[:, k - 1]
                ln = np.linalg.norm(d, axis=1, keepdims=True)
                corr = (ln - FRILL_SEG_LEN) / np.maximum(ln, 1e-9) * d
                self.p[:, k] -= corr        # parent is treated as heavier (FTL style)
            # max distance from skinned pose
            d = self.p - target
            ln = np.linalg.norm(d, axis=2, keepdims=True)
            over = ln > max_dist
            self.p = np.where(over, target + d / np.maximum(ln, 1e-9) * max_dist, self.p)
            self.p[:, 0] = target[:, 0]
            # proxy colliders: mass ellipsoid (jiggle-bone space) + torso plane (anchor space)
            flat = self.p.reshape(-1, 3)
            q = (Ji[0] @ flat.T).T + Ji[1]
            e = np.stack([q[:, 0] / (rx + infl), q[:, 1] / (ry + infl), (q[:, 2] - c) / (rz + infl)], 1)
            en = np.linalg.norm(e, axis=1)
            inside = en < 1.0
            e[inside] /= en[inside, None]
            q2 = np.stack([e[:, 0] * (rx + infl), e[:, 1] * (ry + infl), e[:, 2] * (rz + infl) + c], 1)
            flat = np.where(inside[:, None], (Jworld[0] @ q2.T).T + Jworld[1], flat)
            a = (Ai[0] @ flat.T).T + Ai[1]
            a[:, 2] = np.maximum(a[:, 2], self.t)
            flat = (Aworld[0] @ a.T).T + Aworld[1]
            self.p = flat.reshape(self.p.shape)
            self.p[:, 0] = target[:, 0]

# ---------------------------------------------------------------- metrics
def signed_dist_to_mesh(points, P, N, cand):
    """Sign/distance of points vs. surface (P, N) using nearest candidate vertex.
    cand: (npts, k) candidate vertex indices (neighbourhood) or None = all."""
    if cand is None:
        d2 = ((points[:, None, :] - P[None, :, :]) ** 2).sum(2)
        nn = d2.argmin(1)
    else:
        Pc = P[cand]
        d2 = ((points[:, None, :] - Pc) ** 2).sum(2)
        nn = cand[np.arange(len(points)), d2.argmin(1)]
    return ((points - P[nn]) * N[nn]).sum(1)

def neighbourhood(n_rings_pts, ring_of, seg_of, rad=2):
    """Candidate mass vertices around (ring, seg) of each cloth vertex."""
    w = SEGS + 1
    out = []
    for r, s in zip(ring_of, seg_of):
        c = []
        for dr in range(-rad, rad + 1):
            rr = min(max(r + dr, 0), RINGS)
            for ds in range(-rad, rad + 1):
                ss = (s + ds) % SEGS
                c.append(rr * w + ss)
        out.append(c)
    return np.array(out)

# ---------------------------------------------------------------- body motion scripts
def motion(test, t):
    """Returns root (position, yaw) at time t.  Event time = 1.0 s."""
    T0 = 1.0
    pos = np.zeros(3); yaw = 0.0
    if test in ("stop_x", "stop_z", "stop_x_hard"):
        vmax, ramp, cruise = (0.25, 0.5, 0.3) if test != "stop_x_hard" else (1.5, 0.3, 0.5)
        ax = 2 if test == "stop_z" else 0
        tt = t - T0
        if tt > 0:
            # integral of smoothstep ramp: v = vmax*smoothstep(0,ramp,tt)
            def x_of(tt):
                if tt < ramp:
                    u = tt / ramp
                    return vmax * ramp * (u ** 3 - 0.5 * u ** 4)
                return vmax * ramp * 0.5 + vmax * (tt - ramp)
            tstop = ramp + cruise
            pos[ax] = x_of(min(tt, tstop))
    elif test in ("twist", "twist_hard"):
        wmax, ramp, hold = (1.5, 0.4, 0.4) if test == "twist" else (4.0, 0.25, 0.35)
        tt = t - T0
        if tt > 0:
            def a_of(tt):
                if tt < ramp:
                    u = tt / ramp
                    return wmax * ramp * (u ** 3 - 0.5 * u ** 4)
                return wmax * ramp * 0.5 + wmax * (tt - ramp)
            yaw = a_of(min(tt, ramp + hold))
    elif test == "hop":
        tt = t - T0
        f, hgt = 2.2, 0.06
        if 0 < tt < 3 / f:
            pos[1] = hgt * abs(math.sin(math.pi * f * tt))
    elif test == "shake":
        tt = t - T0
        if 0 < tt < 4.0:
            pos[1] = 0.03 * math.sin(2 * math.pi * 1.75 * tt)
    return pos, yaw

TEST_LEN = {"impulse": 6.0, "stop_x": 4.8, "stop_z": 4.8, "twist": 4.8, "hop": 4.5, "shake": 6.0,
            "stop_x_hard": 4.8, "twist_hard": 4.6}
EVENT = {"impulse": 1.0, "stop_x": 1.8, "stop_z": 1.8, "twist": 1.8, "hop": 1.0, "shake": 1.0,
         "stop_x_hard": 1.8, "twist_hard": 1.6}
TESTS = ["impulse", "stop_x", "stop_z", "twist", "hop", "shake", "stop_x_hard", "twist_hard"]

# ---------------------------------------------------------------- runner
def run_test(test, params, full_metrics=True, verbose=False):
    t_cl = params["cloth_thickness"]
    masses = {b: MassMesh(b, t_cl) for b in JIGGLE}
    frill = Frill(masses[4], t_cl)
    springs = {b: SpringPoint(SHAPE[b][3] + 0.5 * SHAPE[b][2], params) for b in JIGGLE}
    bind_basis = {b: global_rest(b)[0] for b in JIGGLE}
    binds = [inv(global_rest(i)) for i in range(len(BONES))]
    # cloth neighbourhoods (shell part only) for the fast in-engine-equivalent test
    mmL = masses[4]
    nsh = mmL.nsh
    ring_of = np.repeat(np.arange(SHELL_RINGS + 1), SEGS + 1)
    seg_of = np.tile(np.arange(SEGS + 1), SHELL_RINGS + 1) % SEGS
    cand = neighbourhood(nsh, ring_of, seg_of, 2)
    # mass verts that are covered by cloth (rings 1..SHELL_RINGS-1), for skin-out test
    covered = np.arange((SEGS + 1), (SHELL_RINGS) * (SEGS + 1))

    dt = 1.0 / PHYS_HZ
    h = dt / SUBSTEPS
    n_frames = int(TEST_LEN[test] * PHYS_HZ)
    poses = list(REST)

    def anchors(poses):
        g = globals_from_poses(poses)
        return {b: mul(g[PARENT[b]], REST[b]) for b in JIGGLE}, g

    def set_root(t):
        pos, yaw = motion(test, t)
        poses[0] = xf(rot_y(yaw), pos)

    set_root(0.0)
    A_prev, _ = anchors(poses)
    for b in JIGGLE:
        springs[b].reset(A_prev[b])
    frill_init = False

    rec = {b: [] for b in JIGGLE}
    clip = dict(cloth_in_mass_fast=0, cloth_in_mass_full=0, mass_out_cloth=0,
                frill_in_mass=0, frill_in_torso=0, band_in_torso=0,
                mass_in_torso=0, pair_overlap=0, inversions=0, frames=0)
    clip_worst = dict(cloth_min_gap_mm=1e9, frill_min_gap_mm=1e9)
    limit_frames = {b: 0 for b in JIGGLE}
    wall = 0.0
    torso_half_chest = np.array([0.17, 0.15, 0.10])

    for f in range(n_frames):
        t = f * dt
        set_root(t + dt)
        A_now, g = anchors(poses)
        tic = time.perf_counter()
        if test == "impulse" and f == int(EVENT["impulse"] * PHYS_HZ):
            for b in JIGGLE:
                springs[b].v = springs[b].v + np.array([0, 0.35, 0])
        for s in range(SUBSTEPS):
            a = (s + 1) / SUBSTEPS
            a0 = s / SUBSTEPS
            for b in JIGGLE:
                Ai = lerp_xf(A_prev[b], A_now[b], a)
                Ap = lerp_xf(A_prev[b], A_now[b], a0)
                springs[b].step(Ai, Ap, h, bind_basis[b])
        # write jiggle poses
        for b in JIGGLE:
            RS, o = springs[b].pose(A_now[b])
            poses[b] = (REST[b][0] @ RS, REST[b][1] + REST[b][0] @ o)
            if springs[b].limit_hit:
                limit_frames[b] += 1
        g = globals_from_poses(poses)
        skinM = [mul(g[i], binds[i]) for i in range(len(BONES))]
        # frill
        Mj, Mp = skinM[4], skinM[3]
        jr = global_rest(4)
        if not frill_init:
            frill.reset(Mj, Mp, jr); frill_init = True
        for s in range(SUBSTEPS):
            frill.step(Mj, Mp, jr, g[4], A_now[4], h)
        wall += time.perf_counter() - tic

        # record
        for b in JIGGLE:
            pl = apply(inv(A_now[b]), springs[b].p)
            L = springs[b].L
            ang = math.degrees(math.acos(max(-1, min(1, pl[2] / np.linalg.norm(pl)))))
            rec[b].append((t, *(pl - np.array([0, 0, L])), ang))
            if pl[2] <= 0 or ang > 90:
                clip["inversions"] += 1

        if full_metrics:
            clip["frames"] += 1
            # deformed masses
            defm = {}
            for b in JIGGLE:
                mm = masses[b]
                P = skin(mm.rest, mm.w, skinM[b], skinM[PARENT[b]])
                N = vertex_normals(P, mm.tris)
                defm[b] = (P, N)
                # mass vs torso plane: verts authored above the plane must stay above it
                A = A_now[b]
                al = (inv(A)[0] @ P.T).T + inv(A)[1]
                clip["mass_in_torso"] += int(((mm.local[:, 2] > 0.005) & (al[:, 2] < 0.0)).sum())
            # pair overlap (L vs R), using full deformed meshes
            for bl, br in ((4, 5), (6, 7)):
                Pl_, _ = defm[bl]; Pr_, Nr_ = defm[br]
                sd = signed_dist_to_mesh(Pl_, Pr_, Nr_, None)
                clip["pair_overlap"] += int((sd < 0).sum())
            # cloth on chest.L
            C = skin(mmL.cloth_rest, mmL.cloth_w, skinM[4], skinM[3])
            P, N = defm[4]
            shell = C[:nsh]
            sd_fast = signed_dist_to_mesh(shell, P, N, cand)
            sd_full = signed_dist_to_mesh(shell, P, N, None)
            clip["cloth_in_mass_fast"] += int((sd_fast < 0).sum())
            clip["cloth_in_mass_full"] += int((sd_full < 0).sum())
            clip_worst["cloth_min_gap_mm"] = min(clip_worst["cloth_min_gap_mm"], float(sd_full.min() * 1000))
            # skin-out: mass verts under the shell that poke outside the cloth
            CN = vertex_normals(C, mmL.cloth_tris)
            so = signed_dist_to_mesh(P[covered], shell, CN[:nsh], None)
            clip["mass_out_cloth"] += int((so > 0).sum())
            # band vs torso plane
            A = A_now[4]
            band = C[nsh:]
            bl_ = (inv(A)[0] @ band.T).T + inv(A)[1]
            clip["band_in_torso"] += int((bl_[:, 2] < 0).sum())
            # frill vs true deformed mass and torso plane
            fp = frill.p[:, 1:].reshape(-1, 3)
            sdf = signed_dist_to_mesh(fp, P, N, None)
            clip["frill_in_mass"] += int((sdf < 0).sum())
            clip_worst["frill_min_gap_mm"] = min(clip_worst["frill_min_gap_mm"], float(sdf.min() * 1000))
            fl = (inv(A)[0] @ fp.T).T + inv(A)[1]
            clip["frill_in_torso"] += int((fl[:, 2] < 0).sum())
        A_prev = A_now

    return dict(rec={b: np.array(v) for b, v in rec.items()}, clip=clip, worst=clip_worst,
                limit_frames=limit_frames, wall_ms_per_frame=wall / n_frames * 1000)

# ---------------------------------------------------------------- analysis
def analyse_impulse(rec, b, t_event):
    r = rec[b]
    t, y = r[:, 0], r[:, 2]
    m = t > t_event + 0.02
    t, y = t[m], y[m]
    # upward zero crossings (linear interp)
    zc = []
    for i in range(1, len(y)):
        if y[i - 1] < 0 <= y[i]:
            zc.append(t[i - 1] + (0 - y[i - 1]) * (t[i] - t[i - 1]) / (y[i] - y[i - 1]))
    zc_all = []
    for i in range(1, len(y)):
        if (y[i - 1] < 0) != (y[i] < 0):
            zc_all.append(t[i - 1] + (0 - y[i - 1]) * (t[i] - t[i - 1]) / (y[i] - y[i - 1]))
    per = np.diff(zc_all[:7]) * 2 if len(zc_all) > 2 else []
    f = 1.0 / np.mean(per) if len(per) else float("nan")
    # peaks for log decrement
    pk = [abs(y[i]) for i in range(1, len(y) - 1) if abs(y[i]) >= abs(y[i - 1]) and abs(y[i]) > abs(y[i + 1])]
    zeta = float("nan")
    if len(pk) >= 3:
        d = math.log(pk[0] / pk[2])  # two half-cycles = one full cycle
        zeta = d / math.sqrt(4 * math.pi ** 2 + d * d)
    peak = max(abs(y))
    def settle(th):
        idx = np.where(abs(y) > th)[0]
        return float(t[idx[-1]] - t_event) if len(idx) else 0.0
    return dict(freq_hz=f, zeta_est=zeta, peak_mm=peak * 1000,
                settle_1mm_s=settle(0.001), settle_5pct_s=settle(0.05 * peak))

def analyse_event(rec, b, t_event):
    r = rec[b]
    t = r[:, 0]
    disp = np.linalg.norm(r[:, 1:4], axis=1)
    ang = r[:, 4]
    pre = (t >= t_event - 0.8) & (t < t_event)
    post = t >= t_event
    return dict(lag_mm=float(disp[pre].max() * 1000) if pre.any() else 0.0,
                lag_deg=float(ang[pre].max()) if pre.any() else 0.0,
                overshoot_mm=float(disp[post].max() * 1000),
                overshoot_deg=float(ang[post].max()))

def main():
    params = dict(DEFAULT)
    if len(sys.argv) > 1:
        params.update(json.loads(sys.argv[1]))
    out = {"params": params, "tests": {}}
    names = {4: "chest.L", 5: "chest.R", 6: "pelvis.L", 7: "pelvis.R"}
    for test in (sys.argv[2].split(",") if len(sys.argv) > 2 else TESTS):
        res = run_test(test, params)
        entry = {"clip": res["clip"], "worst": res["worst"],
                 "limit_frames": {names[b]: v for b, v in res["limit_frames"].items()},
                 "py_ms_per_frame_solver+frill": res["wall_ms_per_frame"], "masses": {}}
        for b in JIGGLE:
            if test == "impulse":
                entry["masses"][names[b]] = analyse_impulse(res["rec"], b, EVENT[test])
            else:
                entry["masses"][names[b]] = analyse_event(res["rec"], b, EVENT[test])
        out["tests"][test] = entry
        print(test, {k: v for k, v in entry["clip"].items() if v}, entry["worst"], entry["limit_frames"], flush=True)
        for m, v in entry["masses"].items():
            print("   ", m, {k: round(x, 3) for k, x in v.items()}, flush=True)
    with open(sys.argv[3] if len(sys.argv) > 3 else "results.json", "w") as fh:
        json.dump(out, fh, indent=1, default=float)

if __name__ == "__main__":
    main()
