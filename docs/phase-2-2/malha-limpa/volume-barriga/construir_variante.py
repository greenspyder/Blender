#!/usr/bin/env python3
"""Volume nádegas/quadril + babado ride/boner sobre a malha limpa v2 (scratch).

Diagnóstico que motiva (medido, ver RELATORIO.md):
- Volume só posterior (-z) não muda a leitura de trás (Grok: 19mm, diff pixel
  0,23). A silhueta magra é lateral + fundo: largura máx 0,403 em y=0,95,
  pico posterior -0,117 em y=1,05 mas só -0,079 em y=0,95 (massa alta,
  fundo recua -> prateleira de fundo reto).
- Babado: a nádega posterior é ~0,8-0,9 DEF-thigh; em ride/boner a coxa
  gira 80-88deg e a massa gira junto (prateleira/panqueca), enquanto
  pelve/spine ficam -> fileira y~0,982 estica 10-15x em área e flipa.
  DEF-ass.L/R existe, tem a mesma transformada da pelve em todas as poses
  e quase nenhum vértice o usa.

Campo (suave, espelhado, só |x|<0,215 p/ não tocar braços em repouso):
1. Alargamento lateral x *= 1+a(y), a pico no quadril/coxa alta, 0 na cintura.
2. Massa baixa: deslocamento -z gaussiano por banda (centro |x|~0,085),
   pico em y~0,96, sulco preservado (centro desloca pouco).
3. (opcional) Transferência de peso DEF-thigh(.001) -> DEF-ass do mesmo lado
   na nádega posterior, gradiente até a dobra; lateral da coxa fica na coxa.
Aplicado igual a body.011/body.010/dress.001 (roupa acompanha).
Normais pela jacobiana numérica do campo (inversa-transposta).
Só POSITION/NORMAL/JOINTS/WEIGHTS dos vértices tocados mudam; prova no fim.

Uso: construir_variante.py <entrada.glb> <saida.glb> --preset v1|v2|v3
  v1 = volume moderado, sem transferência
  v2 = volume moderado + transferência DEF-ass
  v3 = volume forte + transferência DEF-ass
"""
import argparse, hashlib, os, struct, sys
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'dobra'))
from reparar_dobra import Glb, smoothstep

PRESETS = {
    # a(y): controle (y, fração de alargamento lateral)
    'v1': dict(lat=[(0.60,0.0),(0.72,0.030),(0.80,0.070),(0.88,0.110),
                    (0.95,0.135),(1.02,0.125),(1.08,0.080),(1.14,0.020),(1.20,0.0)],
               z_amp=0.026, z_y=0.96, z_sig_y=0.075, transfer=0.0),
    'v2': dict(lat=[(0.60,0.0),(0.72,0.030),(0.80,0.070),(0.88,0.110),
                    (0.95,0.135),(1.02,0.125),(1.08,0.080),(1.14,0.020),(1.20,0.0)],
               z_amp=0.026, z_y=0.96, z_sig_y=0.075, transfer=0.85),
    'v3': dict(lat=[(0.60,0.0),(0.72,0.045),(0.80,0.100),(0.88,0.155),
                    (0.95,0.190),(1.02,0.175),(1.08,0.110),(1.14,0.030),(1.20,0.0)],
               z_amp=0.036, z_y=0.955, z_sig_y=0.080, transfer=0.85),
    # v4: refino da v2 apos leitura da folha (v3 boxy; fundo reto na dobra)
    'v4': dict(lat=[(0.60,0.0),(0.72,0.025),(0.80,0.060),(0.88,0.090),
                    (0.95,0.125),(1.02,0.120),(1.08,0.075),(1.14,0.020),(1.20,0.0)],
               z_amp=0.031, z_y=0.945, z_sig_y=0.088, transfer=0.90, down=0.019),
    # v5: v4 + transferencia alcanca lateral posterior (pontinha do babado)
    'v5': dict(lat=[(0.60,0.0),(0.72,0.025),(0.80,0.060),(0.88,0.090),
                    (0.95,0.125),(1.02,0.120),(1.08,0.075),(1.14,0.020),(1.20,0.0)],
               z_amp=0.031, z_y=0.945, z_sig_y=0.088, transfer=0.90, down=0.019,
               transfer_lat=True),
}
MESHES = ('body.011', 'body.010', 'dress.001')

def lat_a(y, ctrl):
    ys = np.array([c[0] for c in ctrl]); vs = np.array([c[1] for c in ctrl])
    # interpolação suave (smoothstep entre controles)
    out = np.zeros_like(y)
    for i in range(len(ctrl)-1):
        m = (y >= ys[i]) & (y <= ys[i+1])
        t = smoothstep(ys[i], ys[i+1], y[m])
        out[m] = vs[i] + (vs[i+1]-vs[i]) * t
    return out

def field(pos, nrm, P):
    """Deslocamento do campo de volume (sem transferência de peso)."""
    x, y, z = pos[:,0], pos[:,1], pos[:,2]
    guard = 1 - smoothstep(0.205, 0.225, np.abs(x))          # braços fora
    d = np.zeros_like(pos)
    d[:,0] = x * lat_a(y, P['lat']) * guard
    # massa baixa por banda: gaussiana em y e em |x| (sulco preservado),
    # só casca posterior (normal -z ou z bem negativo)
    post = np.clip((-nrm[:,2]-0.05)/0.45, 0, 1)
    post = np.maximum(post, 1-smoothstep(-0.08, -0.03, z))
    banda = np.exp(-0.5*((np.abs(x)-0.088)/0.058)**2)
    alt = np.exp(-0.5*((y-P['z_y'])/P['z_sig_y'])**2)
    d[:,2] = -P['z_amp'] * banda * alt * post * guard
    # leve descida da massa baixa (fundo redondo, sem cunha)
    d[:,1] = -P.get('down', 0.010) * banda * alt * post * guard * (P['z_amp']/0.026 if 'down' not in P else 1.0)
    return d

def transfer_mask(pos, nrm, lat_ext=False):
    x, y, z = pos[:,0], pos[:,1], pos[:,2]
    post = np.clip((-nrm[:,2]-0.02)/0.40, 0, 1)
    post = np.maximum(post, 1-smoothstep(-0.075, -0.035, z))
    yy = smoothstep(0.885, 0.965, y) * (1-smoothstep(1.10, 1.17, y))
    if lat_ext:
        # lateral posterior tambem e nadega; lateral frontal continua coxa
        limite = 0.150 + 0.055*post
        lat = 1-smoothstep(limite, limite+0.045, np.abs(x))
    else:
        lat = 1-smoothstep(0.150, 0.195, np.abs(x))          # lateral = coxa
    sulco = 0.55 + 0.45*smoothstep(0.008, 0.045, np.abs(x))  # centro já é pelve
    return post * yy * lat * sulco

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('entrada'); ap.add_argument('saida')
    ap.add_argument('--preset', default='v2', choices=list(PRESETS))
    args = ap.parse_args()
    assert os.path.abspath(args.entrada) != os.path.abspath(args.saida)
    P = PRESETS[args.preset]
    glb = Glb(args.entrada)
    data = bytearray(glb.data)
    ji = {n: glb.joint_names.index(n) for n in
          ('DEF-thigh.L','DEF-thigh.R','DEF-thigh.L.001','DEF-thigh.R.001',
           'DEF-ass.L','DEF-ass.R')}
    tot_pos = tot_w = 0
    for mi, pi, prim in glb.prims():
        nome = glb.mesh_node.get(mi)
        if nome not in MESHES:
            continue
        pos, nrm, joints, weights, idx = glb.prim_arrays(prim)
        d = field(pos, nrm, P)
        tocados = np.linalg.norm(d, axis=1) > 1e-5
        if tocados.any():
            # jacobiana numérica por vértice tocado (eps 1mm)
            eps = 1e-3
            J = np.tile(np.eye(3), (len(pos),1,1))
            for ax in range(3):
                pp = pos.copy(); pp[:,ax] += eps
                pm = pos.copy(); pm[:,ax] -= eps
                J[:,:,ax] += (field(pp,nrm,P)-field(pm,nrm,P))/(2*eps)
            novo_pos = pos + d
            inv_t = np.linalg.inv(J).transpose(0,2,1)
            novo_nrm = np.einsum('nij,nj->ni', inv_t, nrm)
            novo_nrm /= np.linalg.norm(novo_nrm, axis=1, keepdims=True)
            a = prim['attributes']
            for attr, arr in (('POSITION', novo_pos), ('NORMAL', novo_nrm)):
                off, nb = glb.acc_range(a[attr])
                orig = np.frombuffer(bytes(data[off:off+nb]), dtype='<f4').reshape(-1,3)
                out = orig.copy(); out[tocados] = arr[tocados].astype('<f4')
                data[off:off+nb] = out.tobytes()
            tot_pos += int(tocados.sum())
            print(f'{nome} prim{pi}: pos tocados {tocados.sum()} '
                  f'dmax {np.linalg.norm(d,axis=1).max()*1000:.1f}mm '
                  f'dx max {np.abs(d[:,0]).max()*1000:.1f} dz min {d[:,2].min()*1000:.1f}')
        if P['transfer'] > 0:
            mask = transfer_mask(pos, nrm, P.get('transfer_lat', False)) * P['transfer']
            nj, nw = joints.copy(), weights.copy()
            toc_w = 0
            for i in np.where(mask > 0.01)[0]:
                lado = 'L' if pos[i,0] >= 0 else 'R'
                # nota: x>0 = lado L do esqueleto (conferido nos pesos dominantes)
                dicionario = {}
                for k in range(4):
                    if weights[i,k] > 0:
                        dicionario[int(joints[i,k])] = dicionario.get(int(joints[i,k]),0)+float(weights[i,k])
                mover = 0.0
                for nome_j in (f'DEF-thigh.{lado}', f'DEF-thigh.{lado}.001'):
                    wj = dicionario.get(ji[nome_j], 0.0)
                    mv = wj * mask[i]
                    if mv > 0:
                        dicionario[ji[nome_j]] = wj - mv; mover += mv
                if mover <= 0.005:
                    continue
                alvo = ji[f'DEF-ass.{lado}']
                dicionario[alvo] = dicionario.get(alvo,0)+mover
                top = sorted(((j,w) for j,w in dicionario.items() if w>1e-5),
                             key=lambda kv:-kv[1])[:4]
                s = sum(w for _,w in top)
                for k in range(4):
                    if k < len(top): nj[i,k], nw[i,k] = top[k][0], top[k][1]/s
                    else: nj[i,k], nw[i,k] = 0, 0.0
                toc_w += 1
            if toc_w:
                a = prim['attributes']
                for attr, arr, dt in (('JOINTS_0', nj, None), ('WEIGHTS_0', nw, '<f4')):
                    off, nb = glb.acc_range(a[attr])
                    if dt is None:  # mantém dtype original das juntas
                        orig = np.frombuffer(bytes(data[off:off+nb]),
                                             dtype=glb.acc(a[attr]).dtype).reshape(-1,4)
                        out = orig.copy(); out[:] = arr.astype(orig.dtype)
                    else:
                        out = arr.astype(dt)
                    data[off:off+nb] = out.tobytes()
                tot_w += toc_w
                print(f'{nome} prim{pi}: pesos transferidos {toc_w} verts')
    open(args.saida,'wb').write(bytes(data))
    print(f'preset {args.preset}: pos {tot_pos} verts, pesos {tot_w} verts')
    print('saida', args.saida, len(data), 'bytes sha256',
          hashlib.sha256(bytes(data)).hexdigest())
    print('entrada sha256', hashlib.sha256(glb.data).hexdigest())

if __name__ == '__main__':
    main()
