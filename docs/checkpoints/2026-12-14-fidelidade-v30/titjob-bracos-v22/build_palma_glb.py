"""Build v21 GLBs palma/dorso: nos GLBs dedos o slot
protoO_thumbtuck esta ZERADO (bakeado no rest, max 0,0) - mesmo
achado da v20 p/ fingershort/fingervol. Palma/dorso na fonte =
autorar delta novo nesse slot, renomeado protoP_palmadorso (peso
herdado thumbtuck=1 do MW/render NAO pode contaminar controles
BB/BC/BD; dose explicita palma=). Sem empilhar retopo maos20/21.

Delta (rest, por lado): eixos da mao - longitudinal punho
DEF-hand -> base dedo medio DEF-f_middle.01, largura
index.01 -> pinky.01 ortogonalizada, normal = cross.
- alargar: +ALARGAR * t * eixo_largura (t = dist. assinada a
  linha central punho->medio; palma mais larga = dorso plano
  amplo p/ camera como V30)
- achatar: -ACHATAR * n * normal (n = dist. assinada ao plano
  central; espessura menor, plano central preservado p/ nao
  deslocar contato palma x peca)
Peso w continuo = soma pesos DEF-hand/DEF-palm do lado x janela
suave em s (0 punho, 1 nos nos): sobe 0->0,35, platô, desce
1,0->1,45 (base dos dedos acompanha, ponta nao). Polegar entra
so pelo peso palm que tiver (sem gate duro: gate duro explodiu
armMorph na v20). Dose na sonda/render = palma (0 = controle
dedos identico)."""
from glblib import load_glb, save_glb, append_accessor
from harness import Sim
import numpy as np, hashlib, json

ALARGAR, ACHATAR = 0.38, 0.32

def _smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3 - 2 * t)

def delta(sim):
    g = sim.c.global_mats(None)
    names = sim.c.joint_names
    d = np.zeros_like(sim.rest)
    info = {}
    for side in 'LR':
        wrist = g[sim.c.name2node[f'DEF-hand.{side}']][:3, 3]
        mid = g[sim.c.name2node[f'DEF-f_middle.01.{side}']][:3, 3]
        idx = g[sim.c.name2node[f'DEF-f_index.01.{side}']][:3, 3]
        pnk = g[sim.c.name2node[f'DEF-f_pinky.01.{side}']][:3, 3]
        longi = mid - wrist; L = np.linalg.norm(longi); u_long = longi / L
        u_wid = (pnk - idx) - ((pnk - idx) @ u_long) * u_long
        u_wid /= np.linalg.norm(u_wid)
        u_nor = np.cross(u_long, u_wid)
        rel = sim.rest - wrist
        s = (rel @ u_long) / L
        t = rel @ u_wid
        n = rel @ u_nor
        cols = [k for k, nm in enumerate(names)
                if (nm.startswith('DEF-hand.') or nm.startswith('DEF-palm.'))
                and nm.endswith('.' + side)]
        w = np.zeros(len(sim.rest))
        for ci in cols:
            w += np.where(sim.joints == ci, sim.weights, 0).sum(axis=1)
        janela = _smooth(-0.15, 0.35, s) * (1 - _smooth(1.0, 1.45, s))
        # longe da mao no plano largura/normal nao entra (falloff suave)
        fall = np.exp(-((np.maximum(np.abs(t) - 0.045, 0) / 0.030) ** 2)
                      - ((np.maximum(np.abs(n) - 0.030, 0) / 0.030) ** 2))
        ww = w * janela * fall
        d += ww[:, None] * (ALARGAR * t[:, None] * u_wid[None, :]
                            - ACHATAR * n[:, None] * u_nor[None, :])
        info[side] = {'L_mm': round(float(L * 1000), 1),
                      'w_max': round(float(ww.max()), 3),
                      'nz': int((ww > 1e-3).sum())}
    return d, info

def build(src, dst):
    sim = Sim(src)
    d, info = delta(sim)
    js, binb = load_glb(src)
    for node in js['nodes']:
        if node.get('name') != 'body.011':
            continue
        m = js['meshes'][node['mesh']]
        tnames = m['extras']['targetNames']
        prim = m['primitives'][0]
        ti = tnames.index('protoO_thumbtuck')
        tnames[ti] = 'protoP_palmadorso'
        prim['targets'][ti]['POSITION'] = append_accessor(
            js, binb, d.astype(np.float32))
        print(dst, 'protoP_palmadorso (slot protoO_thumbtuck zerado)',
              'max_mm', round(float(np.linalg.norm(d, axis=1).max() * 1000), 2),
              'nz', int((np.linalg.norm(d, axis=1) > 1e-6).sum()), info)
    save_glb(dst, js, binb)
    h = hashlib.sha256(open(dst, 'rb').read()).hexdigest()
    print(dst, h)
    return h

if __name__ == '__main__':
    out = {}
    out['prop_massa_dedos_palma'] = build(
        'proj/cage_fundido_prop_massa_dedos.glb',
        'proj/cage_fundido_prop_massa_dedos_palma.glb')
    out['comb_massa_dedos_palma'] = build(
        'proj/cage_fundido_comb_massa_dedos.glb',
        'proj/cage_fundido_comb_massa_dedos_palma.glb')
    json.dump(out, open('glbs_palma_v21.json', 'w'), indent=1)
