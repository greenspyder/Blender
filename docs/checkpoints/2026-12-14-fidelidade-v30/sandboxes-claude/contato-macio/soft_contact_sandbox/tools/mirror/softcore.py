"""Núcleo matemático do sandbox (espelho Python do código GDScript/shader).

Tudo aqui tem equivalente 1:1 em scripts/soft_math.gd e nos shaders.
Convenções: y para cima, objeto avança em -z (de frente para dentro da costura).
"""
import numpy as np

# ----------------------------------------------------------------------------
# Geometria procedural
# ----------------------------------------------------------------------------

def icosphere(level):
    t = (1.0 + 5 ** 0.5) / 2.0
    v = [(-1, t, 0), (1, t, 0), (-1, -t, 0), (1, -t, 0),
         (0, -1, t), (0, 1, t), (0, -1, -t), (0, 1, -t),
         (t, 0, -1), (t, 0, 1), (-t, 0, -1), (-t, 0, 1)]
    verts = [np.array(p, float) / np.linalg.norm(p) for p in v]
    faces = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11),
             (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8),
             (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9),
             (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)]
    for _ in range(level):
        cache = {}
        def mid(a, b):
            key = (a, b) if a < b else (b, a)
            if key in cache:
                return cache[key]
            p = verts[a] + verts[b]
            verts.append(p / np.linalg.norm(p))
            cache[key] = len(verts) - 1
            return cache[key]
        nf = []
        for a, b, c in faces:
            ab, bc, ca = mid(a, b), mid(b, c), mid(c, a)
            nf += [(a, ab, ca), (b, bc, ab), (c, ca, bc), (ab, bc, ca)]
        faces = nf
    return np.array(verts), np.array(faces, dtype=np.int64)


def ellipsoid(level, radii, center):
    u, f = icosphere(level)
    radii = np.asarray(radii, float)
    p = u * radii + center
    n = u / radii
    n /= np.linalg.norm(n, axis=1, keepdims=True)
    return p, n, f


def mesh_volume(p, f):
    a, b, c = p[f[:, 0]], p[f[:, 1]], p[f[:, 2]]
    return np.einsum('ij,ij->i', a, np.cross(b, c)).sum() / 6.0


def vertex_area_vectors(p, f):
    a, b, c = p[f[:, 0]], p[f[:, 1]], p[f[:, 2]]
    av = 0.5 * np.cross(b - a, c - a) / 3.0
    out = np.zeros_like(p)
    for k in range(3):
        np.add.at(out, f[:, k], av)
    return out


def face_normals(p, f):
    a, b, c = p[f[:, 0]], p[f[:, 1]], p[f[:, 2]]
    n = np.cross(b - a, c - a)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-20)


def vertex_normals(p, f):
    a, b, c = p[f[:, 0]], p[f[:, 1]], p[f[:, 2]]
    n = np.cross(b - a, c - a)
    out = np.zeros_like(p)
    for k in range(3):
        np.add.at(out, f[:, k], n)
    return out / np.maximum(np.linalg.norm(out, axis=1, keepdims=True), 1e-20)


def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def softplus(x):
    # estável numericamente
    return np.where(x > 20.0, x, np.log1p(np.exp(np.minimum(x, 20.0))))

# ----------------------------------------------------------------------------
# Campo de abertura lateral (canal) — método proposto
# ----------------------------------------------------------------------------

class Canal:
    """Núcleo do canal = paralelogramo varrido pelo eixo do objeto (a_hat, meia-altura h)
    desde o ponto de partida S0 ao longo da direção de avanço ph, comprimento Lp.
    w = meia-largura de abertura = r*(1+margin); k = suavidade (softplus); Le = queda à frente/além das pontas."""

    def __init__(self, S0, a_hat, h, ph, Lp, w, k, Le):
        self.S0 = np.asarray(S0, float)
        self.a = np.asarray(a_hat, float) / np.linalg.norm(a_hat)
        ph = np.asarray(ph, float)
        ph = ph - (ph @ self.a) * self.a  # garante ph ⟂ a
        self.ph = ph / np.linalg.norm(ph)
        self.h, self.Lp, self.w, self.k, self.Le = h, max(Lp, 0.0), w, k, Le
        n = np.cross(self.a, self.ph)
        self.n = n / np.linalg.norm(n)

    def side_sign(self, center):
        return 1.0 if (np.asarray(center) - self.S0) @ self.n >= 0.0 else -1.0

    def coords(self, P, sgn):
        v = P - self.S0
        u_raw = v @ self.a
        u = np.clip(u_raw, -self.h, self.h)
        tl_raw = v @ self.ph
        tl = np.clip(tl_raw, 0.0, self.Lp)
        e = np.sqrt((u_raw - u) ** 2 + (tl_raw - tl) ** 2)
        s = (v @ self.n) * sgn
        return s, e

    def parting(self, P, sgn):
        s, e = self.coords(P, sgn)
        m = self.k * softplus((self.w - s) / self.k)
        alpha = 1.0 - smoothstep(0.0, self.Le, e)
        mag = m * alpha
        return (self.n * sgn)[None, :] * mag[:, None], s, e

    def bulge_weight(self, P, N, sgn, u_nb, mask):
        s, e = self.coords(P, sgn)
        rho = np.sqrt(np.maximum(s, 0.0) ** 2 + e ** 2)
        x = np.clip((rho - self.w) / (3.0 * self.w), 0.0, 1.0)
        bump = 16.0 * x * x * (1.0 - x) ** 2
        mu = np.clip(1.0 - 2.0 * np.maximum(0.0, N @ u_nb), 0.0, 1.0)
        return bump * mu * mask

# ----------------------------------------------------------------------------
# Linhas de base de contato
# ----------------------------------------------------------------------------

def seg_closest(P, A, B):
    d = B - A
    t = np.clip(((P - A) @ d) / (d @ d), 0.0, 1.0)
    return A[None, :] + t[:, None] * d[None, :]


def baseline_radial_project(P, A, B, r, margin):
    """B1: resposta de colisão clássica: vértice dentro do objeto é projetado radialmente para a superfície."""
    q = seg_closest(P, A, B)
    l = P - q
    d = np.linalg.norm(l, axis=1)
    rr = r * (1 + margin)
    push = np.where(d < rr, rr - d, 0.0)
    dirv = l / np.maximum(d, 1e-9)[:, None]
    return dirv * push[:, None]


def baseline_radial_soft(P, A, B, w, k):
    """B2: empurrão radial suave a partir do eixo ATUAL (mesmo perfil softplus do método, sem canal e sem direção lateral)."""
    q = seg_closest(P, A, B)
    l = P - q
    d = np.linalg.norm(l, axis=1)
    m = k * softplus((w - d) / k)
    dirv = l / np.maximum(d, 1e-9)[:, None]
    return dirv * m[:, None]

# ----------------------------------------------------------------------------
# Jiggle acoplado (afim com det=1 => volume exato)
# ----------------------------------------------------------------------------

def squash_matrix(oy, R0, sigma=1.0):
    s = float(np.clip(1.0 + sigma * oy / R0, 0.85, 1.15))
    q = 1.0 / np.sqrt(s)
    return np.diag([q, s, q]), s, q

# ----------------------------------------------------------------------------
# Membro (silhueta): malha tubo + tampas
# ----------------------------------------------------------------------------

def limb_mesh(R, L1, L2, density, nseg=32, joint_density=None, joint_zone=1.5, tilt_deg=0.0, cap_rings=6):
    """Tubo ao longo de y (de +L1 a -L2) com tampas hemisféricas.
    density = anéis por comprimento R no trecho reto; joint_density = densidade na zona |y|<joint_zone*R.
    tilt_deg = inclinação dos laços (variante de direção de topologia)."""
    ys = []
    y = L1
    while y > -L2 + 1e-9:
        ys.append(y)
        dens = density
        if joint_density is not None and abs(y) < joint_zone * R:
            dens = joint_density
        y -= R / dens
    ys.append(-L2)
    ys = np.array(ys)
    phis = np.linspace(0, 2 * np.pi, nseg, endpoint=False)
    rings = []  # lista de arrays (nseg,3)
    # tampa superior
    for i in range(cap_rings, 0, -1):
        a = (np.pi / 2) * i / (cap_rings + 0.0)
        rr = R * np.cos(a)
        yy = L1 + R * np.sin(a)
        if i == cap_rings:
            continue
        rings.append(np.stack([rr * np.cos(phis), np.full(nseg, yy), rr * np.sin(phis)], 1))
    tan_t = np.tan(np.radians(tilt_deg))
    for y in ys:
        fade = smoothstep(L1, L1 - 2 * R, y) * smoothstep(-L2, -L2 + 2 * R, y) if tilt_deg else 1.0
        yy = y + tan_t * R * np.cos(phis) * fade
        rings.append(np.stack([R * np.cos(phis), yy, R * np.sin(phis)], 1))
    for i in range(1, cap_rings):
        a = (np.pi / 2) * i / cap_rings
        rr = R * np.cos(a)
        yy = -L2 - R * np.sin(a)
        rings.append(np.stack([rr * np.cos(phis), np.full(nseg, yy), rr * np.sin(phis)], 1))
    P = np.concatenate(rings, 0)
    nr = len(rings)
    top = len(P)
    bot = len(P) + 1
    P = np.concatenate([P, [[0, L1 + R, 0], [0, -L2 - R, 0]]], 0)
    F = []
    for i in range(nr - 1):
        for j in range(nseg):
            a = i * nseg + j
            b = i * nseg + (j + 1) % nseg
            c = (i + 1) * nseg + j
            d = (i + 1) * nseg + (j + 1) % nseg
            F += [(a, b, c), (b, d, c)]
    for j in range(nseg):
        F.append((top, (j + 1) % nseg, j))
        o = (nr - 1) * nseg
        F.append((bot, o + j, o + (j + 1) % nseg))
    F = np.array(F, dtype=np.int64)
    # garantir orientação para fora (volume positivo)
    if mesh_volume(P, F) < 0:
        F = F[:, [0, 2, 1]]
    return P, F


def rotz(theta):
    c, s = np.cos(theta), np.sin(theta)
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1.0]])


def lbs_weight(y, R):
    return 1.0 - smoothstep(-R, R, y)


def deform_lbs(P, theta, R):
    w = lbs_weight(P[:, 1], R)
    Rm = rotz(theta)
    return (1 - w)[:, None] * P + w[:, None] * (P @ Rm.T), w


def dqs_angle(w, theta):
    return 2.0 * np.arctan2(w * np.sin(theta / 2), (1 - w) + w * np.cos(theta / 2))


def deform_dqs(P, theta, R):
    w = lbs_weight(P[:, 1], R)
    phi = dqs_angle(w, theta)
    c, s = np.cos(phi), np.sin(phi)
    x = c * P[:, 0] - s * P[:, 1]
    y = s * P[:, 0] + c * P[:, 1]
    return np.stack([x, y, P[:, 2]], 1)


def bone_dirs(theta):
    return np.array([0, 1.0, 0]), np.array([np.sin(theta), -np.cos(theta), 0.0])


def seg_dist_grad(P, A, B):
    q = seg_closest(P, A, B)
    l = P - q
    d = np.linalg.norm(l, axis=1)
    return d, l / np.maximum(d, 1e-12)[:, None]


def smin_field(P, theta, L1, L2, k0R):
    d1u, d2u = bone_dirs(theta)
    O = np.zeros(3)
    a, ga = seg_dist_grad(P, O, O + d1u * L1)
    b, gb = seg_dist_grad(P, O, O + d2u * L2)
    k = k0R * (1 - np.cos(theta)) / 2.0
    if k < 1e-9:
        F = np.minimum(a, b)
        g = np.where((a <= b)[:, None], ga, gb)
        return F, g
    h = np.maximum(k - np.abs(a - b), 0.0) / k
    F = np.minimum(a, b) - h * h * k / 4.0
    wa = np.where(a <= b, 1 - h / 2, h / 2)
    wb = 1 - wa
    g = wa[:, None] * ga + wb[:, None] * gb
    return F, g


def deform_implicit(P_rest, theta, R, L1, L2, k0R, iso_eps=0.0, iters=3):
    """DQS + reprojeção na iso-superfície smin (skinning implícito simplificado, primitivas analíticas)."""
    Pd = deform_dqs(P_rest, theta, R)
    zeta = 1.0 - smoothstep(1.5 * R, 2.5 * R, np.abs(P_rest[:, 1]))
    target = R + iso_eps * zeta
    Q = Pd.copy()
    for _ in range(iters):
        F, g = smin_field(Q, theta, L1, L2, k0R)
        gg = np.maximum((g * g).sum(1), 1e-6)
        Q = Q - ((F - target) / gg)[:, None] * g
    Pout = Pd + zeta[:, None] * (Q - Pd)
    return Pout


def ref_field_2d(X, Y, theta, L1, L2, k0R):
    P = np.stack([X.ravel(), Y.ravel(), np.zeros(X.size)], 1)
    F, _ = smin_field(P, theta, L1, L2, k0R)
    return F.reshape(X.shape)
