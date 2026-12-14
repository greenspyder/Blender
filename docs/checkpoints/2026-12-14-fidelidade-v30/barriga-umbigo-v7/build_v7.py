#!/usr/bin/env python3
"""Barriga/umbigo v7 (scratch, sem commit/integracao/decidir dose/D2).
Residuos v6 atacados: (1) vale/cintura ainda concavos no DIAG, (2) circulo
fraco residual no close da titjob, (3) xE lendo maior/mais escuro (medido:
bbox escuro 40x73px vs xD 32x58, darkpx +60% no belly), (4) ganho visual
corpo-inteiro modesto / casaco cobre no normativo.
yD = herdeira media de xD; yE = herdeira forte de xE com fenda/vc/tint
reduzidos (forte em profundidade/campo, nao em mancha). Dose yD x yE
(herdeiras xD/xE) NAO decidida; D2 (casaco) NAO decidida.
Preservado: pontinho fechado (piso de clearance v6, gap<=0 medido),
peito grande/forte H14/H15 (deslocamento ZERO no domo y>1.24 z>105mm,
apice identico, morphs do peito intocados).

Arco v7 (sobre campo v5+vale v6, roupa junto p/ ganho normativo sem
esconder casaco): frontal pico +4.6mm*dose em y1.22 (vale), +3.4 y1.20,
taper y1.28, z-gate anti-domo, xfac mais largo (borda do casaco move);
lateral cintura +4.0mm*dose/lado em y1.20 (meia-largura), taper
y1.12/y1.27, fade anti-braco ax>0.145; domo de barriga suave +0.8mm
y1.06-1.10.
Circulo titjob: anel do patch era crista circular (ring 1.2/1.8mm em
r=1.3) + plato de clearance 0.30mm + elipse 84x100. v7: ring 0.5/0.7mm
sigma 0.55, clearance 0.14mm (borda 0.01), elipse 68x84mm, base exata
mais cedo (w_exact 0.35-0.85), laplaciano 12 it, normais do corpo mais
cedo (w_body 0.70-1.55).
"""
import json, hashlib, sys
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
from glblib import Cage, acc_data, append_accessor, save_glb

HERE = Path(__file__).resolve().parent
NY = 1.102
DICT = '/home/hatch/workspace/scratch/corpo-unificado-v5-2026-12-14/proj/dicts931/base.json'
VARIANTS = {
 'yD': dict(src='uB', dose=1.00, depth=0.007, hood=0.0022, ring=0.0005, slit_x=0.007, slit_y=0.013, pinch=0.18, vc=0.36),
 'yE': dict(src='uC', dose=1.15, depth=0.0090, hood=0.0026, ring=0.0007, slit_x=0.0072, slit_y=0.0135, pinch=0.20, vc=0.42),
}
# nos do campo (mm) em y: frontal B (centro) e lateral A (borda)
KNOT_Y = np.array([0.94,1.02,1.06,1.10,1.12,1.14,1.16,1.18,1.20,1.22,1.24,1.26])
KNOT_B = np.array([0,0,0,-1.0,-2.5,-1.5,6.0,7.5,7.0,3.5,0,0], float)
KNOT_A = np.array([0,0,0,-1.0,-2.0,-3.0,6.0,9.0,9.0,4.5,0,0], float)

def smooth_curve(y, knots, sigma=0.011):
    ys = np.linspace(0.90, 1.30, 801)
    v = np.interp(ys, KNOT_Y, knots)
    k = np.exp(-0.5*((ys-ys[len(ys)//2])/sigma)**2); k /= k.sum()
    vs = np.convolve(np.pad(v, len(k)//2, mode='edge'), k, mode='valid')[:len(ys)]
    vs = np.where(ys >= 1.24, 0.0, vs)          # peito aprovado intocado
    vs = np.where(ys <= 0.98, 0.0, vs)
    return np.interp(y, ys, vs) / 1000.0

def ss(a, b, x):
    t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)

# vale sob o peito (mm): pico y1.22, taper y1.28; so underbust (z gate)
VALE_Y = np.array([1.14,1.16,1.18,1.20,1.22,1.235,1.25,1.265,1.28,1.30])
VALE_B = np.array([0,0,0.8,2.2,5.0,4.2,2.0,0.6,0,0], float)
def vale_curve(y):
    ys = np.linspace(1.10, 1.34, 481)
    v = np.interp(ys, VALE_Y, VALE_B)
    sigma = 0.008
    k = np.exp(-0.5*((ys-ys[len(ys)//2])/sigma)**2); k /= k.sum()
    vs = np.convolve(np.pad(v, len(k)//2, mode='edge'), k, mode='valid')[:len(ys)]
    vs = np.where(ys >= 1.28, 0.0, vs)
    return np.interp(y, ys, vs) / 1000.0

# arco v7: frontal (vale+barriga suave) e lateral (cintura), mm
ARCO_Y = np.array([1.00,1.04,1.06,1.10,1.14,1.16,1.18,1.20,1.22,1.24,1.26,1.28,1.30])
ARCO_B = np.array([0,0.3,0.8,1.0,0.7,1.3,2.3,3.5,4.6,3.4,1.3,0,0], float)
LAT_Y = np.array([1.10,1.14,1.16,1.18,1.20,1.22,1.24,1.27,1.30])
LAT_A = np.array([0,0.8,2.0,3.2,4.0,3.6,2.0,0,0], float)
def _curve(y, ky, kv, sigma=0.008):
    ys = np.linspace(0.96, 1.34, 761)
    v = np.interp(ys, ky, kv)
    k = np.exp(-0.5*((ys-ys[len(ys)//2])/sigma)**2); k /= k.sum()
    vs = np.convolve(np.pad(v, len(k)//2, mode='edge'), k, mode='valid')[:len(ys)]
    vs = np.where(ys >= 1.28, 0.0, vs); vs = np.where(ys <= 0.99, 0.0, vs)
    return np.interp(y, ys, vs) / 1000.0

def profile_field(P, dose):
    x, y, z = P[:,0], P[:,1], P[:,2]; ax = np.abs(x)
    d = np.zeros_like(P)
    front = ss(0.0, 0.05, z)
    B = smooth_curve(y, KNOT_B) * dose
    center = 1 - ss(0.045, 0.125, ax)
    d[:,2] += B * (0.30 + 0.70*center) * front * (1-ss(0.16, 0.22, ax))
    A = smooth_curve(y, KNOT_A) * dose
    edge = ss(0.035, 0.095, ax) * (1-ss(0.145, 0.19, ax))
    # lateral vale p/ frente e lado do torso; exclui bracos pelo fade em ax
    d[:,0] += np.sign(x) * A * edge * ss(-0.06, 0.0, z)
    # --- v6 vale sob o peito: underbust/ribcage, nunca o domo H14 ---
    V = vale_curve(y) * dose
    xfac = (1 - 0.45*ss(0.05, 0.12, ax)) * (1 - ss(0.13, 0.18, ax))
    zgate = ss(0.0, 0.045, z) * (1 - ss(0.085, 0.105, z))  # domo z>0.105: ZERO
    d[:,2] += V * xfac * zgate
    # --- v7 arco: vale frontal + cintura lateral (roupa junto) ---
    AB = _curve(y, ARCO_Y, ARCO_B) * dose
    xfac7 = (1 - 0.35*ss(0.06, 0.14, ax)) * (1 - ss(0.15, 0.20, ax))
    d[:,2] += AB * xfac7 * zgate
    LA = _curve(y, LAT_Y, LAT_A) * dose
    edge7 = ss(0.035, 0.095, ax) * (1 - ss(0.145, 0.19, ax))
    d[:,0] += np.sign(x) * LA * edge7 * ss(-0.06, 0.0, z) * (1-ss(0.075, 0.105, z))  # domo z>105: ZERO
    return d

def smooth_normals(P, idx):
    tri = P[idx.reshape(-1,3)]
    n = np.cross(tri[:,1]-tri[:,0], tri[:,2]-tri[:,0])
    out = np.zeros_like(P)
    for k in range(3): np.add.at(out, idx.reshape(-1,3)[:,k], n)
    return out/np.maximum(np.linalg.norm(out,axis=1,keepdims=True),1e-12)

def flips(P0, P1, idx):
    def fn(P):
        t = P[idx.reshape(-1,3)]; return np.cross(t[:,1]-t[:,0], t[:,2]-t[:,0])
    return int((np.einsum('ij,ij->i', fn(P0), fn(P1)) < 0).sum())

def arc_metrics(P):
    out = {}
    for y in [1.02,1.06,1.10,1.12,1.14,1.16,1.18,1.20,1.22,1.24,1.26]:
        cen = P[(np.abs(P[:,0])<0.008)&(np.abs(P[:,1]-y)<0.008)]
        tor = P[(np.abs(P[:,1]-y)<0.008)&(np.abs(P[:,0])<0.22)]
        band = P[(np.abs(P[:,1]-y)<0.008)&(np.abs(P[:,0])>=0.04)&(np.abs(P[:,0])<0.08)]
        out[f'y{y}'] = {'z_centro_mm': round(float(cen[:,2].max())*1000,1),
                        'z_banda_x40_80_mm': round(float(band[:,2].max())*1000,1) if len(band) else None,
                        'meia_largura_torso_mm': round(float(np.abs(tor[:,0]).max())*1000,1)}
    ch = P[(P[:,1]>1.20)&(P[:,1]<1.50)&(np.abs(P[:,0])<0.17)]
    out['apice_peito_mm'] = [round(float(v)*1000,2) for v in ch[np.argmax(ch[:,2])]]
    return out

def build(name, prm):
    src = HERE/'src'/f"{prm['src']}.glb"
    c = Cage(str(src)); js, binbuf = c.js, c.bin
    sm = c.skin_mats(json.load(open(DICT)))
    rep = {'src': prm['src'], 'src_sha256': hashlib.sha256(src.read_bytes()).hexdigest(),
           'params': {k: v for k, v in prm.items() if k != 'src'}, 'nodes': {}}
    body = None
    # --- passo 1: campo de perfil/cintura ---
    for ni, n, pi, prim, mesh in c.meshes():
        is_body = (n == 'body.011')
        is_cloth = n.startswith(('dress.001', 'body.010', 'panties.001'))
        if not (is_body or is_cloth): continue
        prim['_names'] = mesh.get('extras', {}).get('targetNames')
        P = c.posed(prim, sm, {'protoV3_volume': 1.0})
        pos, idx, j, w = c.prim_arrays(prim)
        if is_body: rep['arco_antes'] = arc_metrics(P)
        d = profile_field(P, prm['dose'])
        moved = np.linalg.norm(d, axis=1) > 0.0002
        if is_body:
            rep['disp_peito_y_gt_1.24_max_mm'] = round(float(np.linalg.norm(d[P[:,1]>1.24],axis=1).max())*1000,4)
            dome = (P[:,1]>1.24)&(P[:,2]>0.105)
            rep['disp_domo_H14_y_gt_1.24_z_gt_105mm_max_mm'] = round(float(np.linalg.norm(d[dome],axis=1).max())*1000,4) if dome.any() else 0.0
            rep['disp_y_gt_1.28_max_mm'] = round(float(np.linalg.norm(d[P[:,1]>1.28],axis=1).max())*1000,4)
            rep['vale_disp_max_mm'] = round(float(np.linalg.norm(d[(P[:,1]>1.18)&(P[:,1]<1.28)],axis=1).max())*1000,2)
            body = dict(ni=ni, prim=prim, mesh=mesh, P=P+d, d=d)
        if not moved.any(): continue
        d_bind = c.delta_to_rest(prim, sm, d)
        prim['attributes']['POSITION'] = append_accessor(js, binbuf, (pos+d_bind).astype(np.float32), 'VEC3')
        if 'NORMAL' in prim['attributes']:
            A = np.einsum('nk,nkij->nij', w, sm[j][:,:,:3,:3])
            n_posed = smooth_normals(P+d, idx)
            if is_body:  # preserva sombra autorada do umbigo (v4)
                r2n = (P[:,0]/0.011)**2 + ((P[:,1]-NY)/0.016)**2
                tint = 0.26 if name == 'yD' else 0.32
                kn = np.clip(tint*1.7*np.exp(-r2n), 0, 0.65)*ss(0.02, 0.06, P[:,2])
                target = np.array([0.0,-0.62,0.78]); target /= np.linalg.norm(target)
                n_posed = n_posed*(1-kn[:,None]) + target[None,:]*kn[:,None]
                n_posed /= np.maximum(np.linalg.norm(n_posed,axis=1,keepdims=True),1e-12)
            n_bind = np.einsum('nij,nj->ni', np.linalg.inv(A), n_posed)
            n_bind /= np.maximum(np.linalg.norm(n_bind,axis=1,keepdims=True),1e-12)
            old = acc_data(js, binbuf, prim['attributes']['NORMAL']).astype(np.float64)
            ring = moved.copy()
            ring[idx.reshape(-1,3)[np.any(moved[idx.reshape(-1,3)],axis=1)].ravel()] = True
            old[ring] = n_bind[ring]
            prim['attributes']['NORMAL'] = append_accessor(js, binbuf, old.astype(np.float32), 'VEC3')
        rep['nodes'][f'{n}#{pi}'] = {'moved': int(moved.sum()),
            'max_disp_mm': round(float(np.linalg.norm(d,axis=1).max())*1000,2),
            'flips_base': flips(P, P+d, idx)}
    P = body['P']; prim = body['prim']; mesh = body['mesh']
    rep['arco_depois'] = arc_metrics(P)
    ad = rep['arco_depois']
    rep['concavidade'] = {
      'queda_centro_y1.14_para_y1.22_mm': round(ad['y1.14']['z_centro_mm']-ad['y1.22']['z_centro_mm'],1),
      'queda_centro_y1.18_para_y1.22_mm': round(ad['y1.18']['z_centro_mm']-ad['y1.22']['z_centro_mm'],1),
      'pinca_cintura_meia_largura_y1.20_vs_y1.14_mm': round(ad['y1.14']['meia_largura_torso_mm']-ad['y1.2']['meia_largura_torso_mm'],1)}
    names = mesh.get('extras', {}).get('targetNames', [])
    pos, idx, joints, weights = c.prim_arrays(prim)   # pos ja com perfil (accessor novo)
    morph_deltas = [acc_data(js, binbuf, t['POSITION']).astype(np.float64)
                    if 'POSITION' in t else np.zeros_like(pos) for t in prim.get('targets', [])]
    # normais ARMAZENADAS do corpo (autoradas) levadas ao posed: usar as
    # recomputadas gerava disco de shading na borda do patch (v5 1a rodada)
    n_bind_body = acc_data(js, binbuf, prim['attributes']['NORMAL']).astype(np.float64)
    for ti, t in enumerate(prim.get('targets', [])):
        if names[ti] == 'protoV3_volume' and 'NORMAL' in t:
            n_bind_body = n_bind_body + acc_data(js, binbuf, t['NORMAL']).astype(np.float64)
    A_body = np.einsum('nk,nkij->nij', weights, sm[joints][:,:,:3,:3])
    n_body_posed = np.einsum('nij,nj->ni', A_body, n_bind_body)
    n_body_posed /= np.maximum(np.linalg.norm(n_body_posed,axis=1,keepdims=True),1e-12)
    uv_body = acc_data(js, binbuf, prim['attributes']['TEXCOORD_0']).astype(np.float64)

    # --- passo 2: patch por raycast nos triangulos frontais reais ---
    tris = idx.reshape(-1,3)
    T = P[tris]
    cen = T.mean(axis=1)
    front_tri = (cen[:,2] > 0.03) & (np.abs(cen[:,0]) < 0.075) & (cen[:,1] > 1.0) & (cen[:,1] < 1.21)
    tris_f = tris[front_tri]; Tf = T[front_tri]
    rx, ry, step = 0.034, 0.042, 0.00175
    xs = np.arange(-rx, rx+1e-9, step); ys = np.arange(NY-ry, NY+ry+1e-9, step)
    grid = {}; pts = []
    for jj, y in enumerate(ys):
        for ii, x in enumerate(xs):
            if (x/rx)**2 + ((y-NY)/ry)**2 <= 1.0:
                grid[(ii,jj)] = len(pts); pts.append((x,y))
    pts = np.array(pts); x, y = pts[:,0], pts[:,1]
    # raycast +z: triangulo cujo projecao xy contem (x,y), maior z baricentrico
    hit_tri = np.full(len(pts), -1); hit_bary = np.zeros((len(pts),3)); hit_z = np.full(len(pts), -1e9)
    A2, B2, C2 = Tf[:,0,:2], Tf[:,1,:2], Tf[:,2,:2]
    den = (B2[:,1]-C2[:,1])*(A2[:,0]-C2[:,0]) + (C2[:,0]-B2[:,0])*(A2[:,1]-C2[:,1])
    ok = np.abs(den) > 1e-12
    for s in range(0, len(pts), 256):
        q = pts[s:s+256]
        a = ((B2[None,:,1]-C2[None,:,1])*(q[:,None,0]-C2[None,:,0]) +
             (C2[None,:,0]-B2[None,:,0])*(q[:,None,1]-C2[None,:,1])) / np.where(ok, den, 1)[None,:]
        b = ((C2[None,:,1]-A2[None,:,1])*(q[:,None,0]-C2[None,:,0]) +
             (A2[None,:,0]-C2[None,:,0])*(q[:,None,1]-C2[None,:,1])) / np.where(ok, den, 1)[None,:]
        cc = 1-a-b
        inside = ok[None,:] & (a >= -0.02) & (b >= -0.02) & (cc >= -0.02)
        z = a*Tf[None,:,0,2] + b*Tf[None,:,1,2] + cc*Tf[None,:,2,2]
        z = np.where(inside, z, -1e9)
        best = np.argmax(z, axis=1)
        hit_tri[s:s+256] = best; hit_z[s:s+256] = z[np.arange(len(q)), best]
        hit_bary[s:s+256] = np.column_stack([a[np.arange(len(q)),best],
                                             b[np.arange(len(q)),best],
                                             cc[np.arange(len(q)),best]])
    assert (hit_z > -1e8).all(), f"sem hit: {(hit_z<=-1e8).sum()}"
    hit_bary = np.clip(hit_bary, 0, 1); hit_bary /= hit_bary.sum(axis=1, keepdims=True)
    src_verts = tris_f[hit_tri]                      # (N,3) vertices do corpo
    n_surf = np.einsum('nk,nkj->nj', hit_bary, n_body_posed[src_verts])
    n_surf /= np.maximum(np.linalg.norm(n_surf,axis=1,keepdims=True),1e-12)
    # base: exata na borda, suavizada no centro (blur da grade ignora depressao)
    zgrid = np.full((len(ys), len(xs)), np.nan)
    for (ii,jj), vi in grid.items(): zgrid[jj,ii] = hit_z[vi]
    from scipy.ndimage import gaussian_filter
    filled = np.where(np.isnan(zgrid), np.nanmean(zgrid), zgrid)
    blur = gaussian_filter(filled, sigma=0.009/step, mode='nearest')
    edge = np.sqrt((x/rx)**2 + ((y-NY)/ry)**2)
    w_exact = ss(0.35, 0.85, edge)
    z_base = np.empty(len(pts))
    for (ii,jj), vi in grid.items():
        z_base[vi] = blur[jj,ii]*(1-w_exact[vi]) + hit_z[vi]*w_exact[vi]
    r = np.sqrt((x/prm['slit_x'])**2 + ((y-NY)/prm['slit_y'])**2)
    offset = 0.00001 + 0.00005*(1-edge**2)
    dz = (-prm['depth']*np.exp(-r**2)
          + prm['hood']*np.exp(-((y-(NY+0.013))/0.006)**2)*np.exp(-(x/0.010)**2)
          + prm['ring']*np.exp(-((r-1.3)/0.55)**2))
    xp = x*(1-prm['pinch']*np.exp(-r**2))
    Q = np.column_stack([xp, y, z_base+offset+dz])
    # v6 piso de clearance: patch nunca abaixo do corpo fora da fenda
    # (pontinho wE: blur ficava 2.66mm sob vertices esparsos do flanco).
    # Dip permitido so dentro da fenda, onde o corpo e aprofundado.
    allow_below = (prm['depth']+0.003)*np.exp(-(r/0.95)**2)
    clear = 0.00014*(1-ss(0.62,0.90,edge)) + 0.00001*ss(0.62,0.90,edge)
    z_floor = hit_z + clear - allow_below
    Q[:,2] = np.maximum(Q[:,2], z_floor)
    # suavizacao laplaciana fora da fenda (borda fixa exata, fenda intacta)
    nbr = {}
    for (ii,jj), vi in grid.items():
        nbr[vi] = [grid[(ii+di,jj+dj)] for di,dj in [(1,0),(-1,0),(0,1),(0,-1)]
                   if (ii+di,jj+dj) in grid]
    w_smooth = ss(0.8, 1.8, r) * (1-ss(0.55, 0.85, edge))
    for _ in range(12):
        avg = Q.copy()
        for vi, ns in nbr.items():
            if ns: avg[vi] = Q[ns].mean(axis=0)
        Q[:,2] += 0.35*w_smooth*(avg[:,2]-Q[:,2])
        Q[:,2] = np.maximum(Q[:,2], z_floor)   # piso sobrevive a suavizacao
    zones = {'fenda': [], 'sombra': [], 'soft': [], 'pele': []}
    def zone(cx, cy):
        rr = np.sqrt((cx/prm['slit_x'])**2 + ((cy-NY)/prm['slit_y'])**2)
        return 'fenda' if rr < 0.62 else 'sombra' if rr < 1.05 else 'soft' if rr < 1.5 else 'pele'
    for (ii,jj), vi in list(grid.items()):
        if all((ii+di,jj+dj) in grid for di,dj in [(1,0),(0,1),(1,1)]):
            quad = [grid[(ii,jj)], grid[(ii+1,jj)], grid[(ii+1,jj+1)], grid[(ii,jj+1)]]
            cx, cy = pts[quad].mean(axis=0)
            zones[zone(cx,cy)] += [quad[0],quad[1],quad[2], quad[0],quad[2],quad[3]]
    # skin/morph baricentricos do triangulo atingido
    patch_joints = np.zeros((len(Q),4), dtype=np.uint16)
    patch_weights = np.zeros((len(Q),4), dtype=np.float32)
    patch_morph = [np.einsum('nk,nkj->nj', hit_bary, md[src_verts]) for md in morph_deltas]
    bind = np.zeros_like(Q)
    vol_i = names.index('protoV3_volume')
    for vi in range(len(Q)):
        agg = {}
        for k in range(3):
            si = src_verts[vi,k]
            for jj_, ww in zip(joints[si], weights[si]):
                agg[int(jj_)] = agg.get(int(jj_),0) + hit_bary[vi,k]*ww
        top = sorted(agg.items(), key=lambda kv: -kv[1])[:4]
        tot = sum(v for _, v in top)
        for k,(jj_,v) in enumerate(top):
            patch_joints[vi,k] = jj_; patch_weights[vi,k] = v/tot
        Am = np.einsum('k,kij->ij', patch_weights[vi].astype(float),
                       sm[patch_joints[vi].astype(int)][:,:3,:3])
        t = np.einsum('k,ki->i', patch_weights[vi].astype(float),
                      sm[patch_joints[vi].astype(int)][:,:3,3])
        bind[vi] = np.linalg.solve(Am, Q[vi]-t) - patch_morph[vol_i][vi]
    # normais: geometricas na fenda, do corpo fora (mata o oval de shading)
    all_idx = np.array(zones['fenda']+zones['sombra']+zones['soft']+zones['pele'])
    n_geo = smooth_normals(Q, all_idx)
    if n_geo[:,2].mean() < 0:
        for zname in zones:
            zones[zname] = np.array(zones[zname]).reshape(-1,3)[:,::-1].ravel().tolist()
        n_geo = -n_geo
    w_body = ss(0.70, 1.55, r)[:,None]
    n_posed = n_geo*(1-w_body) + n_surf*w_body
    n_posed /= np.maximum(np.linalg.norm(n_posed,axis=1,keepdims=True),1e-12)
    n_bind = np.zeros_like(Q)
    for vi in range(len(Q)):
        Am = np.einsum('k,kij->ij', patch_weights[vi].astype(float),
                       sm[patch_joints[vi].astype(int)][:,:3,:3])
        n_bind[vi] = np.linalg.solve(Am, n_posed[vi])
    n_bind /= np.maximum(np.linalg.norm(n_bind,axis=1,keepdims=True),1e-12)
    vc_dark = np.array([1-prm['vc'], 1-prm['vc']*1.25, 1-prm['vc']*1.15])
    col = 1 - np.exp(-r**2)[:,None]*(1-vc_dark[None,:])
    colors_u8 = np.clip(np.column_stack([col, np.ones(len(Q))])*255, 0, 255).astype(np.uint8)
    a_pos = append_accessor(js, binbuf, bind.astype(np.float32), 'VEC3')
    a_nor = append_accessor(js, binbuf, n_bind.astype(np.float32), 'VEC3')
    patch_uv = np.einsum('nk,nkj->nj', hit_bary, uv_body[src_verts])
    a_uv = append_accessor(js, binbuf, patch_uv.astype(np.float32), 'VEC2')
    a_j = append_accessor(js, binbuf, patch_joints, 'VEC4')
    a_w = append_accessor(js, binbuf, patch_weights, 'VEC4')
    a_c = append_accessor(js, binbuf, colors_u8, 'VEC4', normalized=True)
    targets = [{'POSITION': append_accessor(js, binbuf, dm.astype(np.float32), 'VEC3')}
               for dm in patch_morph]
    prims = []
    for zname in ['pele','soft','sombra','fenda']:
        if not zones[zname]: continue
        a_idx = append_accessor(js, binbuf, np.array(zones[zname],dtype=np.uint32), 'SCALAR')
        prims.append({'attributes': {'POSITION': a_pos, 'NORMAL': a_nor, 'TEXCOORD_0': a_uv,
                                     'JOINTS_0': a_j, 'WEIGHTS_0': a_w, 'COLOR_0': a_c},
                      'indices': a_idx, 'material': 5, 'targets': targets})
    js['meshes'].append({'name': 'umbigo_patch_v7', 'primitives': prims,
                         'extras': {'targetNames': names}, 'weights': [0.0]*len(names)})
    node_i = len(js['nodes'])
    js['nodes'].append({'name': 'umbigo_patch_v7', 'mesh': len(js['meshes'])-1, 'skin': 0})
    parent = c.parent.get(body['ni'])
    if parent is not None: js['nodes'][parent].setdefault('children', []).append(node_i)
    else: js['scenes'][js.get('scene',0)]['nodes'].append(node_i)
    # aprofunda corpo sob o patch (senao a superficie fura a fenda);
    # v6 mais fundo/largo que v5 (-9mm, escala 1.0) p/ casar com o piso
    rr_body = np.sqrt((P[:,0]/prm['slit_x'])**2 + ((P[:,1]-NY)/prm['slit_y'])**2)
    d_body = np.zeros_like(P)
    d_body[:,2] = -(prm['depth']+0.004)*np.exp(-(rr_body/1.25)**2)*(P[:,2]>0.04)
    # gap corpo x patch apos correcao (positivo = corpo furando o patch)
    sel = (np.abs(P[:,0])<0.035)&(np.abs(P[:,1]-NY)<0.045)&(P[:,2]>0.03)
    Pb = P[sel] + d_body[sel]
    # gap verdadeiro: interpola z do patch no triangulo xy que contem o vertice
    Tq = Q[all_idx.reshape(-1,3)]
    A2,B2,C2 = Tq[:,0,:2],Tq[:,1,:2],Tq[:,2,:2]
    den = (B2[:,1]-C2[:,1])*(A2[:,0]-C2[:,0]) + (C2[:,0]-B2[:,0])*(A2[:,1]-C2[:,1])
    ok = np.abs(den) > 1e-12
    gap = np.full(len(Pb), -999.0)
    for i,q in enumerate(Pb):
        a = ((B2[:,1]-C2[:,1])*(q[0]-C2[:,0]) + (C2[:,0]-B2[:,0])*(q[1]-C2[:,1]))/np.where(ok,den,1)
        b = ((C2[:,1]-A2[:,1])*(q[0]-C2[:,0]) + (A2[:,0]-C2[:,0])*(q[1]-C2[:,1]))/np.where(ok,den,1)
        cc = 1-a-b
        inside = ok & (a>=-0.01)&(b>=-0.01)&(cc>=-0.01)
        if inside.any():
            zq = a*Tq[:,0,2]+b*Tq[:,1,2]+cc*Tq[:,2,2]
            gap[i] = (q[2]-zq[inside].max())*1000
    rep['gap_corpo_menos_patch_mm'] = {'max': round(float(gap.max()),3),
        'n_positivo': int((gap>0).sum()), 'n_total': int(len(gap)),
        'piso_clearance_mm': 0.14}
    d_bind = c.delta_to_rest(prim, sm, d_body)
    prim['attributes']['POSITION'] = append_accessor(js, binbuf, (pos+d_bind).astype(np.float32), 'VEC3')
    out = HERE/'proj'/f'{name}.glb'
    save_glb(str(out), js, binbuf)
    rep.update({'patch_verts': int(len(Q)), 'patch_grade_mm': step*1000,
                'patch_elipse_mm': [rx*2000, ry*2000],
                'faces_por_zona': {z: len(v)//3 for z, v in zones.items()},
                'borda_offset_mm': 0.01,
                'borda_gap_vs_corpo_mm_max': round(float(np.abs(Q[:,2]-hit_z)[edge>0.9].max())*1000,3),
                'profundidade_centro_vs_base_mm': round(float(-dz.min()*1000),2),
                'morph_max_mm': {names[i]: round(float(np.linalg.norm(patch_morph[i],axis=1).max()*1000),2)
                                 for i in range(len(names)) if np.linalg.norm(patch_morph[i],axis=1).max()>0.0005},
                'sha256': hashlib.sha256(out.read_bytes()).hexdigest(), 'bytes': out.stat().st_size})
    print(name, rep['sha256'], rep['arco_depois'])
    return rep

if __name__ == '__main__':
    allrep = {name: build(name, prm) for name, prm in VARIANTS.items()}
    (HERE/'metricas_build_v7.json').write_text(json.dumps(allrep, indent=1, ensure_ascii=False))
