"""Núcleo do sandbox de referência: rasterização, geometria procedural, normais, skinning,
bake, amostragem de textura, cor e métricas. Tudo genérico, sem assets externos."""
import ctypes, os, subprocess, math
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
_BUILD = os.path.join(HERE, "build")
_LIB = None


def _lib():
    global _LIB
    if _LIB is None:
        os.makedirs(_BUILD, exist_ok=True)
        so = os.path.join(_BUILD, "libraster.so")
        src = os.path.join(HERE, "raster.c")
        if not os.path.exists(so) or os.path.getmtime(so) < os.path.getmtime(src):
            subprocess.check_call(["gcc", "-O3", "-march=native", "-ffast-math", "-shared", "-fPIC",
                                   src, "-o", so, "-lm"])
        _LIB = ctypes.CDLL(so)
        f = _LIB.rasterize
        P = ctypes.c_void_p
        f.argtypes = [P, ctypes.c_int, P, ctypes.c_int, P, ctypes.c_int, ctypes.c_int, ctypes.c_int,
                      ctypes.c_int, P, P, P]
    return _LIB


def raster(v, attr, tris, W, H, cull=0):
    """v: (N,3) pixels+depth, attr: (N,K), tris: (T,3). Retorna depth(H,W), out(H,W,K), triid(H,W)."""
    v = np.ascontiguousarray(v, np.float32)
    attr = np.ascontiguousarray(attr, np.float32)
    tris = np.ascontiguousarray(tris, np.int32)
    K = attr.shape[1]
    depth = np.empty((H, W), np.float32)
    out = np.zeros((H, W, K), np.float32)
    tid = np.empty((H, W), np.int32)
    _lib().rasterize(v.ctypes.data, len(v), attr.ctypes.data, K, tris.ctypes.data, len(tris), W, H, cull,
                     depth.ctypes.data, out.ctypes.data, tid.ctypes.data)
    return depth, out, tid


# ----------------------------------------------------------------------------- cor
def srgb_encode(x):
    x = np.clip(x, 0.0, 1.0)
    return np.where(x <= 0.0031308, 12.92 * x, 1.055 * np.power(x, 1 / 2.4) - 0.055)


def srgb_decode(y):
    y = np.clip(y, 0.0, 1.0)
    return np.where(y <= 0.04045, y / 12.92, np.power((y + 0.055) / 1.055, 2.4))


def to8(x):
    return np.clip(np.round(x * 255.0), 0, 255).astype(np.uint8)


def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def normalize(v, axis=-1):
    n = np.linalg.norm(v, axis=axis, keepdims=True)
    return v / np.maximum(n, 1e-20)


# ----------------------------------------------------------------------------- geometria
MASS_TC = (-0.42, 0.42)   # theta dos centros das massas (rad)
MASS_HC = 0.64
MASS_AT = 0.55
MASS_AH = 0.13
AMP = 0.06
R_ARC = 0.13              # raio aproximado para converter theta em comprimento de arco (m)


def ellipse_r(h):
    rx = 0.155 * (1 - 0.08 * np.exp(-((h - 0.35) / 0.12) ** 2))
    rz = 0.105 * np.ones_like(h)
    return rx, rz


def mass_rho(theta, h):
    return [np.sqrt(((theta - tc) / MASS_AT) ** 2 + ((h - MASS_HC) / MASS_AH) ** 2) for tc in MASS_TC]


def displacement(theta, h, shape="round", groove=0.01, morph=0.0):
    amp = AMP * (1 + 0.3 * morph)
    ps = []
    for rho in mass_rho(theta, h):
        if shape == "round":     # domo de inclinação finita na borda (tesselável)
            p = np.clip(1 - rho ** 2, 0, None) ** 1.2
        elif shape == "shelf":   # topo achatado, borda íngreme = "prateleira"
            p = np.clip(1 - rho ** 6, 0, None) ** 1.2
        else:
            raise ValueError(shape)
        ps.append(amp * p)
    k = 0.004
    a, b = ps
    m = np.maximum(a, b)
    d = m + k * np.log(np.exp((a - m) / k) + np.exp((b - m) / k)) - k * math.log(2)  # smooth max
    d = np.maximum(d, 0)
    env = np.exp(-((h - MASS_HC) / (MASS_AH * 0.9)) ** 2)
    d = d - groove * np.exp(-(theta / 0.07) ** 2) * env
    return d


def surface(theta, h, shape="round", groove=0.01, morph=0.0):
    rx, rz = ellipse_r(h)
    s, c = np.sin(theta), np.cos(theta)
    nb = normalize(np.stack([s / rx, np.zeros_like(s), c / rz], -1))
    base = np.stack([rx * s, h, rz * c], -1)
    d = displacement(theta, h, shape, groove, morph)
    return base + d[..., None] * nb


class Torso:
    """Malha em grade periódica (soldada) + ilhas de UV (frente/costas) + materiais + esqueleto."""

    def __init__(self, n_theta=192, n_h=96, shape="round", groove=0.01, h_range=(0.0, 1.0)):
        assert n_theta % 4 == 0
        self.n_theta, self.n_h, self.shape, self.groove = n_theta, n_h, shape, groove
        th = -math.pi + 2 * math.pi * np.arange(n_theta) / n_theta
        hh = np.linspace(h_range[0], h_range[1], n_h + 1)
        TH, HH = np.meshgrid(th, hh)          # (n_h+1, n_theta)
        self.theta = TH.ravel()
        self.h = HH.ravel()
        self.pos = surface(self.theta, self.h, shape, groove)
        self.pos_morph = surface(self.theta, self.h, shape, groove, morph=1.0)
        tris = []
        for i in range(n_h):
            for j in range(n_theta):
                a = i * n_theta + j
                b = i * n_theta + (j + 1) % n_theta
                c = (i + 1) * n_theta + j
                d = (i + 1) * n_theta + (j + 1) % n_theta
                tris.append((a, b, d))
                tris.append((a, d, c))
        self.tris = np.array(tris, np.int32)
        self._orient()
        # pesos de massa (para máscaras/regiões)
        rhos = mass_rho(self.theta, self.h)
        self.rho = np.stack(rhos, -1)
        self.mass_id = np.argmin(self.rho, -1)
        self.mass_w = smoothstep(1.0, 0.7, np.min(self.rho, -1))
        # material por face (centroide em h)
        hc = self.h[self.tris].mean(1)
        self.face_mat = np.where(hc < 0.2, 1, np.where(hc > 0.9, 2, 0))
        self.material_names = ["Pele_Procedural", "Detalhe_Rampa", "Acessorio_Plano"]
        self.material_kind = ["shader", "shader", "standard"]
        self.skeleton = make_skeleton()
        self.joints, self.weights = skin_weights(self.h)

    def _orient(self):
        fn = face_normals(self.pos, self.tris)
        cen = self.pos[self.tris].mean(1)
        out = cen.copy(); out[:, 1] = 0
        if np.mean(np.sum(fn * out, -1)) < 0:
            self.tris = self.tris[:, ::-1].copy()

    # ilhas de UV: frente theta in [-pi/2, pi/2], costas theta' in [pi/2, 3pi/2]
    def face_island(self):
        th = self.theta[self.tris]
        # theta contínuo por face (evita salto em +-pi)
        ref = th[:, :1]
        thc = ref + np.angle(np.exp(1j * (th - ref)))
        cen = thc.mean(1)
        cen = np.angle(np.exp(1j * cen))
        return np.where(np.abs(cen) < math.pi / 2, 0, 1).astype(np.int32)

    def corner_theta_h(self):
        """theta desembrulhado por ilha para cada canto (T,3)."""
        isl = self.face_island()
        th = self.theta[self.tris].copy()
        front = isl == 0
        thb = np.mod(th, 2 * math.pi)                 # costas: [0, 2pi)
        # costas devem ficar em [pi/2, 3pi/2]
        th = np.where(front[:, None], th, thb)
        return th, self.h[self.tris], isl


def face_normals(pos, tris):
    p0, p1, p2 = pos[tris[:, 0]], pos[tris[:, 1]], pos[tris[:, 2]]
    return normalize(np.cross(p1 - p0, p2 - p0))


def vertex_normals_angle_weighted(pos, tris):
    p = pos[tris]
    n = np.zeros_like(pos)
    fn = face_normals(pos, tris)
    for k in range(3):
        a = p[:, (k + 1) % 3] - p[:, k]
        b = p[:, (k + 2) % 3] - p[:, k]
        ang = np.arccos(np.clip(np.sum(normalize(a) * normalize(b), -1), -1, 1))
        np.add.at(n, tris[:, k], fn * ang[:, None])
    return normalize(n)


# UV layout (fração do atlas): frente ocupa ~62% da largura => maior densidade na região das massas
UV_GAP_PX_AT_1024 = 32


def uv_layout(theta_c, h_c, island, res=1024):
    g = UV_GAP_PX_AT_1024 / 1024.0
    split = 0.62
    v = g / 2 + (1 - g) * h_c
    u_front = g / 2 + (split - g) * (theta_c + math.pi / 2) / math.pi
    u_back = split + g / 2 + (1 - split - g) * (theta_c - math.pi / 2) / math.pi
    u = np.where(island[:, None] == 0, u_front, u_back)
    return np.stack([u, v], -1)


# ----------------------------------------------------------------------------- shader procedural
DOT_SIZES_MM = [1, 2, 3, 4, 6, 8, 12, 16]
LINE_WIDTHS_MM = [1, 2, 4]


def albedo_procedural(theta, h):
    """Albedo linear (…,3). Rampa vertical + faixa de gradiente + região escura + detalhes pequenos."""
    theta = np.angle(np.exp(1j * theta))
    t = smoothstep(0.2, 0.95, h)[..., None]
    c_top = np.array([0.62, 0.42, 0.33]); c_bot = np.array([0.45, 0.28, 0.22])
    col = c_bot * (1 - t) + c_top * t
    band = (0.6 * np.exp(-((h - 0.5) / 0.03) ** 2))[..., None]
    col = col * (1 - band) + np.array([0.55, 0.30, 0.35]) * band
    dark = (h < 0.2)[..., None]
    ramp = (np.clip(h / 0.2, 0, 1) * 0.2)[..., None] * np.array([1.0, 0.9, 0.8])
    col = np.where(dark, ramp, col)
    # pontos (diâmetro em mm) numa fileira em h=0.47, frente
    s_arc = theta * R_ARC
    xs = np.linspace(-0.16, 0.16, len(DOT_SIZES_MM))
    dotc = np.array([0.08, 0.05, 0.05])
    for x0, d in zip(xs, DOT_SIZES_MM):
        r = d / 2000.0
        inside = ((s_arc - x0) ** 2 + (h - 0.47) ** 2) <= r * r
        col = np.where(inside[..., None], dotc, col)
    # linhas finas horizontais
    for hy, wmm in zip([0.30, 0.32, 0.34], LINE_WIDTHS_MM):
        inside = (np.abs(h - hy) <= wmm / 2000.0) & (np.abs(s_arc) < 0.12)
        col = np.where(inside[..., None], dotc, col)
    return col


ACC_COLOR = (0.2, 0.3, 0.6)   # material padrão (não procedural) do acessório


# ----------------------------------------------------------------------------- esqueleto/skin
def make_skeleton():
    # (nome, pai, posição de repouso)
    return [("raiz", -1, np.array([0, 0.0, 0])),
            ("coluna", 0, np.array([0, 0.35, 0])),
            ("peito", 1, np.array([0, 0.58, 0])),
            ("pescoco", 2, np.array([0, 0.9, 0]))]


def skin_weights(h):
    centers = np.array([0.0, 0.35, 0.58, 0.9])
    w = np.stack([np.exp(-((h - c) / 0.12) ** 2) for c in centers], -1)
    w = w / w.sum(-1, keepdims=True)
    idx = np.argsort(-w, -1)[:, :4]
    ww = np.take_along_axis(w, idx, -1)
    ww = ww / ww.sum(-1, keepdims=True)
    return idx.astype(np.int32), ww.astype(np.float64)


def rot(axis, deg):
    a = math.radians(deg)
    x, y, z = normalize(np.array(axis, float))
    c, s = math.cos(a), math.sin(a)
    C = 1 - c
    return np.array([[c + x * x * C, x * y * C - z * s, x * z * C + y * s],
                     [y * x * C + z * s, c + y * y * C, y * z * C - x * s],
                     [z * x * C - y * s, z * y * C + x * s, c + z * z * C]])


POSES = {
    "repouso": {},
    "flexao_45": {"coluna": ("x", 45)},
    "flexao_90": {"coluna": ("x", 90)},
    "torcao_45": {"peito": ("y", 45)},
    "torcao_90": {"peito": ("y", 90)},
    "extrema_combinada": {"coluna": ("x", 70), "peito": ("y", 80)},
}
AX = {"x": (1, 0, 0), "y": (0, 1, 0), "z": (0, 0, 1)}


def bone_matrices(skel, pose):
    """Retorna lista de (R, t) de skinning: p' = R p + t, para cada osso."""
    world = []
    for i, (name, parent, rest) in enumerate(skel):
        R = np.eye(3)
        if name in pose:
            ax, deg = pose[name]
            R = rot(AX[ax], deg)
        if parent < 0:
            Rw, tw = R, rest - R @ rest
        else:
            Rp, tp = world[parent]
            # rotação local em torno do pivô do osso (no espaço já posado do pai)
            Rw = Rp @ R
            pivot = Rp @ rest + tp
            tw = pivot - Rw @ rest
        world.append((Rw, tw))
    return world


def lbs(pos, nrm, joints, weights, mats):
    P = np.zeros_like(pos); N = np.zeros_like(nrm)
    for k in range(joints.shape[1]):
        w = weights[:, k:k + 1]
        Rs = np.stack([mats[j][0] for j in joints[:, k]])
        ts = np.stack([mats[j][1] for j in joints[:, k]])
        P += w * (np.einsum("nij,nj->ni", Rs, pos) + ts)
        if nrm is not None:
            N += w * np.einsum("nij,nj->ni", Rs, nrm)
    return P, (normalize(N) if nrm is not None else None)


# ----------------------------------------------------------------------------- octaedro / quantização
def oct_encode(n):
    n = n / np.sum(np.abs(n), -1, keepdims=True)
    x, y, z = n[..., 0], n[..., 1], n[..., 2]
    ox = np.where(z >= 0, x, (1 - np.abs(y)) * np.sign(np.where(x == 0, 1, x)))
    oy = np.where(z >= 0, y, (1 - np.abs(x)) * np.sign(np.where(y == 0, 1, y)))
    return np.stack([ox, oy], -1)


def oct_decode(e):
    x, y = e[..., 0], e[..., 1]
    z = 1 - np.abs(x) - np.abs(y)
    t = np.clip(-z, 0, None)
    x = x + np.where(x >= 0, -t, t)
    y = y + np.where(y >= 0, -t, t)
    return normalize(np.stack([x, y, z], -1))


def quant_unorm(x, bits):
    q = (1 << bits) - 1
    return np.round(np.clip(x, 0, 1) * q) / q


def quant_normal_oct(n, bits=16):
    e = oct_encode(n) * 0.5 + 0.5
    return oct_decode(quant_unorm(e, bits) * 2 - 1)


def quant_normal_snorm(n, bits=8):
    q = (1 << (bits - 1)) - 1
    return normalize(np.round(np.clip(n, -1, 1) * q) / q)


def quant_pos_aabb(p, bits=16, box=None):
    lo, hi = (p.min(0), p.max(0)) if box is None else (np.asarray(box[0], float), np.asarray(box[1], float))
    span = np.maximum(hi - lo, 1e-12)
    return quant_unorm((p - lo) / span, bits) * span + lo


def angle_deg(a, b):
    return np.degrees(np.arccos(np.clip(np.sum(normalize(a) * normalize(b), -1), -1, 1)))


# ----------------------------------------------------------------------------- render
VIEWS = {
    "frente": dict(center=(0.0, 0.62), half=0.24, axis="front"),
    "lado": dict(center=(0.0, 0.62), half=0.24, axis="side"),
    "corpo": dict(center=(0.0, 0.5), half=0.52, axis="front"),
}


def project(pos, view, res):
    cx, cy = view["center"]; s = view["half"] * 2 / res
    if view["axis"] == "front":       # olhando -z, câmera em +z
        x = (pos[:, 0] - cx) / s + res / 2
        y = (cy - pos[:, 1]) / s + res / 2
        z = -pos[:, 2]
    else:                             # lado: câmera em +x olhando -x; tela x = -z
        x = (-pos[:, 2] - cx) / s + res / 2
        y = (cy - pos[:, 1]) / s + res / 2
        z = -pos[:, 0]
    return np.stack([x, y, z], -1)


def render_corners(pos, tris, corner_attr, view, res, cull=0):
    """corner_attr: (T,3,K). Desindexa para permitir normais por canto."""
    T = len(tris)
    V = pos[tris].reshape(-1, 3)
    A = corner_attr.reshape(T * 3, -1)
    sv = project(V, view, res)
    return raster(sv, A, np.arange(T * 3, dtype=np.int32).reshape(T, 3), res, res, cull)


def lambert(n, L):
    return np.clip(np.sum(n * normalize(np.asarray(L, float)), -1), 0, None)


KEY_LIGHT = (-0.4, 0.5, 0.75)
LIGHTS8 = [(-0.4, 0.5, 0.75), (0.4, 0.5, 0.75), (0, 0, 1), (-0.7, 0.1, 0.7), (0.7, 0.1, 0.7),
           (0, 0.7, 0.7), (0, -0.4, 0.9), (-0.3, -0.2, 0.93)]


def shade(albedo_lin, n, L=KEY_LIGHT, ambient=0.25):
    return albedo_lin * (ambient + (1 - ambient) * lambert(n, L))[..., None]


def downsample(img, f):
    H, W = img.shape[:2]
    return img.reshape(H // f, f, W // f, f, *img.shape[2:]).mean((1, 3))


# ----------------------------------------------------------------------------- textura
def mip_chain(tex_lin):
    """tex_lin: (R,R,C) float linear. Média 2x2 (mips gerados em espaço linear)."""
    m = [tex_lin]
    while m[-1].shape[0] > 1:
        t = m[-1]
        m.append(0.25 * (t[0::2, 0::2] + t[1::2, 0::2] + t[0::2, 1::2] + t[1::2, 1::2]))
    return m


def sample_bilinear(tex, uv):
    R = tex.shape[0]
    x = uv[..., 0] * R - 0.5
    y = uv[..., 1] * R - 0.5
    x0 = np.floor(x).astype(int); y0 = np.floor(y).astype(int)
    fx = (x - x0)[..., None]; fy = (y - y0)[..., None]
    def g(yy, xx):
        return tex[np.clip(yy, 0, R - 1), np.clip(xx, 0, R - 1)]
    return (g(y0, x0) * (1 - fx) * (1 - fy) + g(y0, x0 + 1) * fx * (1 - fy) +
            g(y0 + 1, x0) * (1 - fx) * fy + g(y0 + 1, x0 + 1) * fx * fy)


def sample_trilinear(mips, uv, lod):
    lod = np.clip(lod, 0, len(mips) - 1)
    l0 = np.floor(lod).astype(int)
    f = (lod - l0)[..., None]
    out = np.zeros(uv.shape[:-1] + (mips[0].shape[2],))
    for L in np.unique(l0):
        m = l0 == L
        a = sample_bilinear(mips[L], uv[m])
        b = sample_bilinear(mips[min(L + 1, len(mips) - 1)], uv[m])
        out[m] = a * (1 - f[m]) + b * f[m]
    return out


def uv_lod(uv, covered, R):
    du = np.zeros(uv.shape[:2]); dv = np.zeros(uv.shape[:2])
    gx = np.diff(uv, axis=1, append=uv[:, -1:]); gy = np.diff(uv, axis=0, append=uv[-1:])
    okx = covered & np.roll(covered, -1, 1); oky = covered & np.roll(covered, -1, 0)
    lx = np.where(okx, np.linalg.norm(gx, axis=-1), 0) * R
    ly = np.where(oky, np.linalg.norm(gy, axis=-1), 0) * R
    rho = np.maximum(lx, ly)
    rho = np.where(rho > 0, rho, 1.0)
    return np.log2(np.maximum(rho, 1e-6))


# ----------------------------------------------------------------------------- métricas de imagem
def err_stats(a8, b8, mask=None, win=8):
    d = np.abs(a8.astype(np.int16) - b8.astype(np.int16)).max(-1).astype(np.float64)
    if mask is not None:
        d = np.where(mask, d, 0)
    vals = d[mask] if mask is not None else d.ravel()
    p99 = float(np.percentile(vals, 99)) if vals.size else 0.0
    H, W = d.shape
    best = 0.0; where = (0, 0)
    for y in range(0, H - win + 1, win // 2):
        for x in range(0, W - win + 1, win // 2):
            v = d[y:y + win, x:x + win].mean()
            if v > best:
                best, where = v, (x, y)
    return {"p99_abs": p99, "max_abs": float(vals.max()) if vals.size else 0.0,
            "max_local8": float(best), "max_local8_at_px": where, "diff": d}


def iou(a, b):
    return float(np.logical_and(a, b).sum() / max(np.logical_or(a, b).sum(), 1))
