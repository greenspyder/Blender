#!/usr/bin/env python3
"""Migracao Hibana fonte: base hibana.base.glb intacta + funcional transplantado
do GLB vigente (boca.fonte/anel reposicionados, morphs cabeca/nadega/opening
por NN, delta de repouso peito H16/nadega mascarado). Env MIGRA_* variantes."""
import json, struct, os, sys, copy
import numpy as np
from scipy.spatial import cKDTree

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.environ.get("MIGRA_SRC", os.path.join(HERE, "hibana.base.glb"))
CUR = os.environ["MIGRA_CUR"]  # GLB vigente (saida do bake pre-migracao)
OUT = sys.argv[1]
E = lambda k, d: float(os.environ.get(k, d))

def load(p):
    d = open(p, 'rb').read(); ln = struct.unpack('<I', d[12:16])[0]
    g = json.loads(d[20:20+ln]); bo = 20+ln
    bl = struct.unpack('<I', d[bo:bo+4])[0]
    return g, bytearray(d[bo+8:bo+8+bl])

DT = {5126:'f4',5123:'u2',5125:'u4',5121:'u1',5120:'i1',5122:'i2'}
NC = {'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def acc(g, b, i):
    a = g['accessors'][i]; bv = g['bufferViews'][a['bufferView']]
    return np.frombuffer(bytes(b), dtype=DT[a['componentType']],
        count=a['count']*NC[a['type']],
        offset=bv.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1, NC[a['type']]).copy()

g, binb = load(SRC)
cg, cbin = load(CUR)

def add_acc(values, typ):
    values = np.ascontiguousarray(values, dtype='f4')
    off = len(binb); binb.extend(values.tobytes())
    while len(binb) % 4: binb.append(0)
    g['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':values.nbytes})
    a = {'bufferView':len(g['bufferViews'])-1,'componentType':5126,'count':len(values),'type':typ}
    if typ == 'VEC3':
        a['min'] = [float(x) for x in values.min(0)]; a['max'] = [float(x) for x in values.max(0)]
    g['accessors'].append(a)
    return len(g['accessors'])-1

def add_idx(values):
    values = np.ascontiguousarray(values.reshape(-1), dtype='u4')
    off = len(binb); binb.extend(values.tobytes())
    while len(binb) % 4: binb.append(0)
    g['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':values.nbytes})
    g['accessors'].append({'bufferView':len(g['bufferViews'])-1,'componentType':5125,
                           'count':len(values),'type':'SCALAR'})
    return len(g['accessors'])-1

def write_pos(mesh_i, prim_j, pos):
    """substitui POSITION por novo accessor (min/max certos)"""
    g['meshes'][mesh_i]['primitives'][prim_j]['attributes']['POSITION'] = add_acc(pos, 'VEC3')

def pool(cmesh, morph=None):
    """verts (e delta do morph) de todas as prims do mesh vigente"""
    names = cg['meshes'][cmesh].get('extras',{}).get('targetNames',[])
    P, D = [], []
    for pr in cg['meshes'][cmesh]['primitives']:
        P.append(acc(cg, cbin, pr['attributes']['POSITION']))
        if morph:
            D.append(acc(cg, cbin, pr['targets'][names.index(morph)]['POSITION']))
    return np.vstack(P), (np.vstack(D) if morph else None)

def transfer(cmesh, morph, smesh, cap=0.06):
    """delta do morph vigente -> prims da fonte por NN; devolve lista por prim"""
    P, D = pool(cmesh, morph)
    tree = cKDTree(P)
    out = []
    for pr in g['meshes'][smesh]['primitives']:
        pos = acc(g, binb, pr['attributes']['POSITION'])
        dist, idx = tree.query(pos)
        d = D[idx].copy()
        d[dist > cap] = 0
        out.append(d)
    return out

def set_morphs(smesh, morph_deltas):
    """morph_deltas: {nome: [delta por prim]}; substitui targets do mesh"""
    names = list(morph_deltas)
    for j, pr in enumerate(g['meshes'][smesh]['primitives']):
        pr['targets'] = [{'POSITION': add_acc(morph_deltas[n][j], 'VEC3')} for n in names]
    g['meshes'][smesh].setdefault('extras', {})['targetNames'] = names
    # weights default zero no node
    for n in g['nodes']:
        if n.get('mesh') == smesh:
            n['weights'] = [0.0]*len(names)

# ---- 1. morphs cabeca (mesh7) ----
if E('MIGRA_HEAD_MORPH', 1):
    md = {m: transfer(7, m, 7) for m in
          ['palpebra_semicerrada','bochecha_contato','sorriso','boca_abre','boca_haste']}
    # MIGRA_V2: Lucas 12:30 boca abrindo demais na migrada; morphs de
    # abertura transferidos por NN abrem a boca fonte alem do selo.
    v2 = E('MIGRA_V2', 1)
    for m, f in [('boca_abre', E('MIGRA_ABRE', 0.55)),
                 ('boca_haste', E('MIGRA_HASTE', 0.70))]:
        md[m] = [d*((1-v2)+v2*f) for d in md[m]]
    # MIGRA_V45 selo na pele da fonte (Lucas 2026-12-29: por que o
    # modelo nao abre a boca nessa largura por si, se modelos
    # Blender abrem?). Medido: boca_haste transferido por NN movia
    # no maximo 7,1mm na pele (prim0) e 7,3mm nos labios (prim8)
    # contra raio de haste 34-39mm -- nunca foi autorado na fonte,
    # por isso a placa boca.fonte + anel boca.anel compensavam.
    # Rota fonte: morph corretivo radial no loop labial da propria
    # pele (prim0 skin.face, prim8 skin.lips, prim6 mouth): alvo
    # eliptico Rx27/Ry31mm no peso 1 (Lucas 2026-12-29 escolheu
    # peca 70% do diametro: raio labial ~24mm; dose runtime ~0,84
    # poe o loop em ~27mm abraçando a haste), bojo
    # gaussiano fora do alvo p/ a massa deslocada nao virar cratera,
    # z recolhe p/ o labio enrolar na haste, nariz protegido por
    # janela de z. Anel/folha aposentados no morph (delta haste
    # zerado no transplante, repouso/lip_c intactos). MIGRA_V45=0
    # volta byte-identico.
    _v45 = E('MIGRA_V45', 0.5) # folha v45: 1,0 morph pele sozinho le W rosa sem furo (pele sem topologia de abertura) + espetos perfil; 0,5 julgada (pele abre meio, anel meio), 0 volta
    # MIGRA_V46 circulo labial completo sem topologia de abertura
    # (residual v45: tick rosa a direita, sem circulo). Medido no
    # GLB c146f1d: morph cheio poe labio (prim8) x+-26,2mm mas
    # y so +-18,1mm do centro -- arcos topo/base ficam DENTRO da
    # haste 70% (raio 24 media/27 funda), so o tick lateral
    # emerge. Pele (prim0) em dose cheia le W sem furo, entao a
    # rota nao e dose global. Folha v46a/b/c: labio prim8 dose
    # 1,0/0,8/0,65 com Ry36/34/40 vira fita rosa rasgada no
    # perfil/retirada (tira fina esticada radial) -- rejeitado.
    # Anel em elipse alta Rx28/Ry31 (v46d/e) vira halo rosa
    # solto na bochecha -- rejeitado. Rota julgada (v46k): anel
    # aposentado de vez (delta zerado + repouso recuado, sonda
    # hide provou dono do loop rosa do perfil), folha meio como
    # na v45, selo so no morph radial da pele/labio. Circulo
    # completo nao fecha sem topologia de abertura: arcos
    # topo/base seguem dentro da haste, residual nomeado.
    # MIGRA_V46=0 volta.
    _v46 = E('MIGRA_V46', 1)
    def _s45(a, b, x):
        t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)
    _C45 = np.array([E('MIGRA_V45_CX', 0.0), E('MIGRA_V45_CY', 1.583)])
    for _pj in (0, 6, 8):
        _RX45 = E('MIGRA_V45_RX', 0.032); _RY45 = E('MIGRA_V45_RY', 0.042) # migra-v62 Lucas: boca nem parece abrir; loop maior le abertura frente/perfil (gate RX27/RY31/LIP0,5/SKIN0,5/MOUTH0,5/ZWRAP0,45/BULGE0,006 volta)
        _dose45 = _v45
        if _v46 and _pj == 8:
            _RX45 = E('MIGRA_V46_RX', 0.032); _RY45 = E('MIGRA_V46_RY', 0.042)
            _dose45 = E('MIGRA_V46_LIP', 0.9)
        elif _v46 and _pj == 6:
            _dose45 = E('MIGRA_V46_MOUTH', 0.9)
        elif _v46 and _pj == 0:
            _dose45 = E('MIGRA_V46_SKIN', 0.7)
        _pos = acc(g, binb, g['meshes'][7]['primitives'][_pj]
                   ['attributes']['POSITION'])
        _rel = _pos[:, :2] - _C45
        _r = np.maximum(np.linalg.norm(_rel, axis=1), 1e-6)
        _u = _rel / _r[:, None]
        _rt = 1.0/np.sqrt((_u[:, 0]/_RX45)**2 + (_u[:, 1]/_RY45)**2)
        _inner = np.clip(_rt - _r, 0.0, None)
        _bulge = (E('MIGRA_V45_BULGE', 0.010)
                  * np.exp(-((_r-_rt)/E('MIGRA_V45_SIGMA', 0.022))**2)
                  * _s45(0.0, 0.012, _r-_rt))
        _dr = _inner + _bulge
        _gate = (1 - _s45(0.085, 0.115, _r)) \
            * _s45(0.035, 0.085, _pos[:, 2]) \
            * (1 - 0.75*_s45(0.160, 0.175, _pos[:, 2]))
        if _pj == 8:
            _gate = np.ones(len(_pos))
        _rad = np.zeros_like(_pos)
        _rad[:, :2] = _u * (_dr*_gate)[:, None]
        _rad[:, 2] = (-(_pos[:, 2]-E('MIGRA_V45_ZC', 0.130))
                      * E('MIGRA_V45_ZWRAP', 1.2)
                      * np.clip(_inner/_rt, 0, 1) * _gate)
        if _pj == 8: # v63: labio na frente do cilindro (borda da haste)
            _rad[:, 2] += (E('MIGRA_V63_LIPZFWD', 0.020) # v63 julgada folha_combo; =0 volta
                           * np.clip(_inner/_rt, 0, 1))
        _old = md['boca_haste'][_pj]
        md['boca_haste'][_pj] = _old*(1-_dose45) + _rad*_dose45
        print(f"v45 prim{_pj} maxrad={np.linalg.norm(_rad,axis=1).max()*1000:.1f}mm "
              f"moved={int((np.linalg.norm(_rad,axis=1)>0.001).sum())}")
    set_morphs(7, md)
    print("head morphs ok")

# ---- 2. morphs corpo mesh3 (opening vigente + nadega_massa) e dress mesh4 ----
if E('MIGRA_BODY_MORPH', 1):
    md = {'opening': transfer(3, 'opening', 3, cap=0.08),
          'nadega_massa': transfer(3, 'nadega_massa', 3, cap=0.08)}
    set_morphs(3, md)
    set_morphs(4, {'nadega_massa': transfer(4, 'nadega_massa', 4, cap=0.08)})
    print("body morphs ok")

# ---- 3. delta de repouso mascarado: peitos H16 + nadega ----
def rest_delta(smesh, mask_fn, dose, cap=0.05):
    P, _ = pool(smesh)
    tree = cKDTree(P)
    for j, pr in enumerate(g['meshes'][smesh]['primitives']):
        pos = acc(g, binb, pr['attributes']['POSITION'])
        dist, idx = tree.query(pos)
        delta = (P[idx] - pos)
        m = mask_fn(pos) * dose
        m[dist > cap] = 0
        if m.max() > 0:
            write_pos(smesh, j, pos + delta * m[:, None])
            print(f"rest_delta mesh{smesh} prim{j} maxmask={m.max():.2f} moved={int((m>0.01).sum())}")

def smooth(a, b, x):
    t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)

if E('MIGRA_BREAST', 1):
    # peito: y1.22-1.45, frente z>0.02, |x|<0.17
    rest_delta(3, lambda p: smooth(1.20,1.30,p[:,1])*(1-smooth(1.42,1.50,p[:,1]))
               * smooth(0.0,0.05,p[:,2])*(1-smooth(0.15,0.20,np.abs(p[:,0]))),
               E('MIGRA_BREAST', 1))
if E('MIGRA_BUTT', 1):
    # nadega: y0.72-1.08, tras z<-0.02
    rest_delta(3, lambda p: smooth(0.70,0.82,p[:,1])*(1-smooth(1.02,1.12,p[:,1]))
               * smooth(0.0,0.05,-p[:,2]),
               E('MIGRA_BUTT', 1))

# ---- 4. transplante boca.fonte/anel reposicionados na boca da fonte ----
# boca fonte: labios z max 0.156, centro y~1.580; boca vigente centro z~0.11
DZ = E('MIGRA_BOCA_DZ', 0.048)
# MIGRA_V58: SX1,95 da migracao alargava a folha labial p/ placa
# rosa larga na neutra (boca de pato, folha v58); sonda
# hidesurf=skin.lips provou o dono. SX1,6/1,3/1,0 bakeadas e
# renderizadas: 1,3 julgada (boca estreita de fonte, media/
# funda iguais, abertura 0,000%); 1,0 estreita demais c/ cantos
# brancos. MIGRA_BOCA_SX=1.95 volta byte-identico.
SX = E('MIGRA_BOCA_SX', 1.3)
DY = E('MIGRA_BOCA_DY', 0.005); SY = E('MIGRA_BOCA_SY', 1.0)
mat_map = {}
def copy_mat(ci):
    if ci in mat_map: return mat_map[ci]
    g['materials'].append(copy.deepcopy(cg['materials'][ci]))
    mat_map[ci] = len(g['materials'])-1
    return mat_map[ci]

for cmesh in (11, 12):
    cm = cg['meshes'][cmesh]
    names = cm.get('extras',{}).get('targetNames',[])
    prims = []
    for pj, pr in enumerate(cm['primitives']):
        attrs = {}
        rest_pos = None
        for k, ai in pr['attributes'].items():
            v = acc(cg, cbin, ai)
            if k == 'POSITION':
                v = v.copy(); v[:,0] *= SX; v[:,1] = 1.586 + (v[:,1]-1.586)*SY + DY; v[:,2] += DZ
                # MIGRA_V4: anel cheio centrado x+5,5mm (77mm) lia oval
                # rosa deslocado do selo; recentra na boca sem estreitar.
                # MIGRA_V8 espinhos rosas do perfil: sonda hide
                # pos-drive provou o dono = folha skin.lips da
                # boca.fonte (prim0, z164-171, ~10mm a frente do
                # plano labial z156; sem ela as lascas somem e o
                # arco do anel sela limpo; sem boca.anel/bolsa
                # ficam). A folha cruza a haste e emerge em lascas.
                # Recua o delta do morph ao plano labial (repouso e
                # lip_c/mira intactos); anel da o selo.
                # MIGRA_V8=0 volta.
                if cmesh == 12:
                    v[:,0] -= E('MIGRA_V4', 1)*E('MIGRA_ANEL_DX', 0.0055)
                    # Lucas 13:11 boca nao selando: anel z107-118 atras
                    # dos labios fonte z138-156 = vao entre labio e
                    # haste; avanca o anel ao plano labial.
                    v[:,2] += E('MIGRA_V4', 1)*E('MIGRA_ANEL_DZ', 0.008)
                    # MIGRA_V24 selo arcos sem anel completo: centro
                    # do anel y1590 acima do eixo da haste no plano
                    # labial = halo em cima, base enterrada. Desce
                    # o repouso (delta intacto) p/ fechar em volta.
                    v[:,1] -= E('MIGRA_V24', 1)*E('MIGRA_V24_DY', 0.004)
                # MIGRA_V46: anel/folha aposentados de vez -- delta
                # zerado nao basta, o repouso emerge rosa ao lado da
                # haste (folha v46h); recua o repouso p/ dentro da
                # cabeca. So o anel: lip_c/mira vem do repouso da
                # folha boca.fonte (SEAL_SRC), recuar ela move a
                # mira/camera (folha v46i, rejeitada).
                if E('MIGRA_V46', 1) and cmesh == 12:
                    v[:, 2] -= E('MIGRA_V46_RECEDE', 0.060)
                # MIGRA_V57 espinho rosa no perfil neutro: sonda
                # hide=boca_fonte provou o dono = folha labial
                # (prim0, labio superior); medido z max 0,182
                # contra plano facial ~0,156 = protrui 26mm, de
                # perfil vira espinho horizontal. Recuar a folha
                # inteira (DZ38/28 renderizadas) move
                # lip_c/mira/camera; curvar bordas (wrap6/12)
                # nao move o espinho (ele e o centro). Comprime
                # so a profundidade da folha em volta do plano
                # labial: z = zc + (z-zc)*ZK. ZK0,6 julgada
                # (espinho cai pela metade no perfil neutro,
                # labio de frente intacto, funda integra);
                # ZK0,55/0,5/0,35 apagam o espinho mas cruzam
                # um limiar de mira e a funda vira fita oca
                # (folha v57, rejeitadas). MIGRA_V57_ZK=1 volta.
                if cmesh == 11 and pj == 0:
                    _zc57 = E('MIGRA_V57_ZC', 0.156)
                    v[:, 2] = _zc57 + (v[:, 2] - _zc57) \
                        * E('MIGRA_V57_ZK', 0.6)
                rest_pos = v.copy()
                attrs[k] = add_acc(v, 'VEC3')
            elif k in ('NORMAL','COLOR_0'):
                # MIGRA_V4: COLOR_0 do anel (0,79/0,55/0,51) e dos labios
                # da boca.fonte saturados contra pele creme = oval rosa;
                # dessatura pra tom de pele/labio palido, forma intacta.
                v4 = E('MIGRA_V4', 1)
                if k == 'COLOR_0' and v4:
                    tgt = np.array([0.99,0.90,0.85,1.0]) if cmesh == 12 \
                        else np.array([0.96,0.72,0.66,1.0])
                    # MIGRA_V5: anel palido demais lia arco de pele,
                    # nao labio selando; devolve saturacao labial.
                    _pale = 0.35*(1-0.55*E('MIGRA_V5', 1)) if cmesh == 12 else 0.40
                    f = v4*(E('MIGRA_ANEL_PALE', _pale) if cmesh == 12
                            else E('MIGRA_LIP_PALE', 0.40))
                    v = v*(1-f) + tgt*f
                    # MIGRA_V24: anel palido lia halo de pele/donut
                    # quando a dose fecha o topo; satura p/ labio
                    # p/ o circulo ler selo, nao argola de pele.
                    if cmesh == 12:
                        _v24 = E('MIGRA_V24', 1)
                        _lip = np.array([0.84,0.44,0.42,1.0])[:v.shape[1]]
                        # MIGRA_V44 parenteses rosa na bochecha
                        # (maior estranho folha v43): sonda hide
                        # dono=boca_anel; R0/cor sozinhos nao movem,
                        # faixa larga (RK0,55) punha a borda externa
                        # longe da haste = arco rosa solto. RK0,15 +
                        # R0 36mm + labio 0,20: arco vira linha
                        # labial fina abracando a haste media/funda/
                        # retirada, perfil igual. MIGRA_V44=0 volta.
                        _v44 = E('MIGRA_V44', 1)
                        _f24 = _v24*E('MIGRA_V24_LIP',
                                      0.38 - 0.18*_v44)
                        v = v*(1-_f24) + _lip*_f24
                attrs[k] = add_acc(v, 'VEC3' if v.shape[1]==3 else 'VEC4')
            elif k == 'JOINTS_0':
                off = len(binb); raw = np.ascontiguousarray(v, dtype='u1')
                binb.extend(raw.tobytes())
                while len(binb) % 4: binb.append(0)
                g['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':raw.nbytes})
                g['accessors'].append({'bufferView':len(g['bufferViews'])-1,'componentType':5121,
                                       'count':len(v),'type':'VEC4'})
                attrs[k] = len(g['accessors'])-1
            elif k == 'WEIGHTS_0':
                attrs[k] = add_acc(v, 'VEC4')
        targets = []
        for _ti, t in enumerate(pr.get('targets', [])):
            d = acc(cg, cbin, t['POSITION']).copy(); d[:,0] *= SX; d[:,1] *= SY
            # MIGRA_V2 selo/anel: morph do anel abria 132mm de largura
            # (SX1,95 sobre delta ja largo) = boca oval larga sem anel
            # fechado na boca nova; estreita o delta, centro intacto.
            v2 = E('MIGRA_V2', 1)
            if cmesh == 12:
                # MIGRA_V3: anel cheio media 94,6x54,8mm contra haste
                # ~71,6mm = oval horizontal sem selo redondo; delta
                # estreita em x e abre em y pra ~77x70mm.
                v3 = E('MIGRA_V3', 1)
                d[:,0] *= (1-v2) + v2*E('MIGRA_ANEL_SX', 0.55-0.21*v3)
                d[:,1] *= (1-v2) + v2*E('MIGRA_ANEL_SY', 0.82+0.40*v3)
                # MIGRA_V4 selo: morph abria pra cima (centro y1598 vs
                # labio y1580) = oval acima da haste com vao em cima;
                # topo recolhe, base desce, centro volta ao labio.
                v4 = E('MIGRA_V4', 1)
                d[d[:,1] > 0, 1] *= 1 - 0.45*v4
                d[d[:,1] < 0, 1] *= 1 + 0.10*v4
                # MIGRA_V5 selo completo (Lucas: boca nao selando):
                # anel cheio media 77x59mm contra haste ~71,6mm --
                # topo/base dentro da peca, so arco lateral lia.
                # Delta maior fecha circulo ~82x78mm ao redor da
                # haste original, centro intacto, sem afinar peca.
                v5 = E('MIGRA_V5', 1)
                d[:,0] *= 1 + E('MIGRA_V5_DX', 0.35)*v5
                d[:,1] *= 1 + E('MIGRA_V5_DY', 1.0)*v5
                # MIGRA_V7 placa rosa do perfil: sonda hide pos-drive
                # provou o dono = boca_anel (sem ele a placa some e o
                # perfil limpa; sem boca_fonte fica). O delta z do
                # morph (+82mm) era calibrado p/ emergir do repouso
                # pre-migracao; na fonte o repouso ja esta z115-126
                # (DZ48) e a dose ~0,85 punha o anel z~190, ~34mm a
                # frente dos labios z156 = placa/donut flutuando.
                # Escala o delta z p/ o anel cheio pousar no plano
                # labial, abertura x/y intacta. Doses 0,6/0,8/1,0/1,4
                # na folha: 0,6 julgada (placa some, arco labial frontal
                # segue selando; 0,8+ enterra o anel e sobra espinho
                # rosa ao lado do nariz). Coeficiente ja e a dose 0,6.
                # MIGRA_V7=0 volta.
                v7 = E('MIGRA_V7', 1)
                d[:,2] *= 1 - E('MIGRA_V7_DZ', 0.348)*v7
                # MIGRA_V24: raio mediano do anel na dose real
                # (media 0,744: 32,5mm; funda 0,679: 31mm) ficava
                # dentro da haste (34,2/38,7mm) = so arcos laterais
                # emergiam. Delta radial maior fecha o circulo sem
                # subir dose da pele/fonte. MIGRA_V24=0 volta.
                _v24 = E('MIGRA_V24', 1)
                d[:,0] *= 1 + E('MIGRA_V24_DX', 0.10)*_v24
                d[:,1] *= 1 + E('MIGRA_V24_DY2', 0.14)*_v24
                # MIGRA_V25 base do anel coberta (residual v24): topo/
                # laterais leem selo, arco inferior fica atras do toco
                # externo (plano do anel atras da haste na base).
                # Avanca so o arco inferior do delta ao plano labial
                # e abre a base p/ baixo, sem donut (topo intacto).
                # Doses 0,6/1,0/1,4 na folha: 1,4 julgada (base emerge
                # funda, perfil sem placa); coeficientes ja sao a dose.
                # MIGRA_V25=0 volta.
                _v25 = E('MIGRA_V25', 1)
                _low = np.clip(-d[:,1]/0.040, 0.0, 1.0)
                d[:,2] += _v25*E('MIGRA_V25_DZ', 0.0196)*_low
                d[d[:,1] < 0, 1] *= 1 + E('MIGRA_V25_DY', 0.14)*_v25
                # MIGRA_V27 placa rosa do perfil (maior estranho
                # folha v26): sonda hide pos-drive dono=boca_anel
                # (sem ele perfil limpa, sem boca_fonte placa fica).
                # Recuar so o arco inferior (doses 0,6/1,0/1,4)
                # nao moveu: placa e o delta z inteiro do anel.
                # MIGRA_V7_DZ 0,43 julgada (placa afina, selo
                # frontal media preservado; 0,55 perfil limpo mas
                # anel enterrado/selo some, rejeitada). Equivale a
                # escalar o delta z restante x0,874. MIGRA_V27=0 volta.
                _v27 = E('MIGRA_V27', 1)
                d[:,2] *= 1 - _v27*E('MIGRA_V27_DZ', 0.126)
                # MIGRA_V28 placa perfil/base anel (residual v27):
                # faixa do anel em dose real media/funda tinha
                # espessura radial ~20mm e profundidade ~30mm
                # (r27-49, z129-167 em dose 0,8) = placa rosa
                # vertical no perfil, nao labio. Remapeia o morph
                # cheio p/ faixa radial estreita ao redor da haste
                # original e conforma z por angulo: laterais no
                # plano labial, topo/base recuados junto ao rosto.
                # Quadrante inferior-esquerdo (base coberta pelo
                # toco na frente) expande/avanca so ele. Repouso,
                # mira e dose runtime intactos. MIGRA_V28=0 volta.
                _v28 = E('MIGRA_V28', 1)
                if _v28 and rest_pos is not None:
                    _q = rest_pos + d
                    _c = np.array([E('MIGRA_V28_CX', 0.0004),
                                   E('MIGRA_V28_CY', 1.585)])
                    _rel = _q[:, :2] - _c
                    _r = np.maximum(np.linalg.norm(_rel, axis=1), 1e-6)
                    _u = _rel / _r[:, None]
                    _ll = (np.clip(-_u[:, 0], 0.0, 1.0)
                           * np.clip(-_u[:, 1], 0.0, 1.0) * 4.0)
                    _v44 = E('MIGRA_V44', 1)  # ver MIGRA_V44 acima
                    _rt = (E('MIGRA_V28_R0', 0.038 - 0.002*_v44)
                           + (_r - E('MIGRA_V28_RIN', 0.030))
                           * E('MIGRA_V28_RK', 0.55 - 0.40*_v44)
                           + _ll * E('MIGRA_V28_LL_R', 0.006))
                    if E('MIGRA_V46', 1):
                        # elipse alta: topo/base fora da haste 70%
                        _ell = 1.0/np.sqrt(
                            (_u[:, 0]/E('MIGRA_V46_RING_RX', 0.028))**2
                            + (_u[:, 1]/E('MIGRA_V46_RING_RY', 0.031))**2)
                        _rt = (_ell + (_r - E('MIGRA_V28_RIN', 0.030))
                               * E('MIGRA_V28_RK', 0.55 - 0.40*_v44)
                               + _ll * E('MIGRA_V28_LL_R', 0.006))
                    _qt = _q.copy()
                    _qt[:, :2] = _c + _u * _rt[:, None]
                    _outer = np.clip((_rt - 0.040) / 0.008, 0.0, 1.0)
                    # MIGRA_V29 base esquerda/arco fino (residual
                    # v28): so o arco direito lia selo; esquerda/
                    # base atras do toco diagonal. Expandir so o
                    # quadrante LL (LL_R 12/18) nao descobria e
                    # LL18 virava loop rosa sob o queixo no perfil;
                    # R0 42 engrossava o arco. Avancar o plano do
                    # anel z161->169 emerge esquerda/topo/base e
                    # fecha o circulo; z175 traz linha rosa no
                    # perfil, rejeitada. MIGRA_V29=0 volta z161.
                    _z29 = 0.161 + E('MIGRA_V29', 1) * 0.008
                    _qt[:, 2] = (E('MIGRA_V28_Z', _z29)
                                 - E('MIGRA_V28_ZVERT', 0.013)
                                 * np.abs(_u[:, 1]) ** 2
                                 - E('MIGRA_V28_ZOUT', 0.004) * _outer
                                 + _ll * E('MIGRA_V28_LL_Z', 0.008))
                    d = (_q + _v28 * (_qt - _q)) - rest_pos
            elif cmesh == 11:
                d[:,0] *= (1-v2) + v2*E('MIGRA_BOCA_MORPH_SX', 0.85)
                d[:,1] *= (1-v2) + v2*E('MIGRA_BOCA_MORPH_SY', 0.75)
                if pj == 0:
                    d[:,2] -= E('MIGRA_V8', 1)*E('MIGRA_V8_DZ', 0.014)
                    # MIGRA_V10 linhas rosas na media (2026-12-28):
                    # sonda hide pos-drive provou o dono = folha
                    # skin.lips da boca.fonte (sem ela somem, sem
                    # anel/lingua/lips ficam). Morph cheio punha a
                    # folha z170/x+37 assimetrico, a frente do plano
                    # labial z156 e fora da haste = linhas rosas ao
                    # lado. Recua o delta z e estreita o delta x da
                    # folha (repouso/lip_c/mira intactos); anel sela.
                    # Bolsa (prim1) idem: ticks rosas a direita eram dela.
                    # MIGRA_V10=0 volta.
                    _v10 = E('MIGRA_V10', 1)
                    d[:,2] -= _v10*E('MIGRA_V10_DZ', 0.024)
                    d[:,0] *= 1 - _v10*E('MIGRA_V10_SX', 0.45)
                elif pj == 1 and E('MIGRA_V10_BOLSA', 1):
                    _v10b = E('MIGRA_V10', 1)*E('MIGRA_V10_BOLSA', 1)
                    d[:,2] -= _v10b*E('MIGRA_V10_DZ', 0.024)
                    d[:,0] *= 1 - _v10b*E('MIGRA_V10_SX', 0.45)
            # MIGRA_V45: selo migrou p/ pele da fonte (morph radial
            # acima); anel (mesh12) e folha boca.fonte (mesh11 prim0)
            # aposentados -- delta boca_haste zerado, repouso intacto
            # (lip_c/mira vem do repouso da folha). MIGRA_V45=0 volta.
            if _ti < len(names) and names[_ti] == 'boca_haste' \
                    and (cmesh == 12 or (cmesh == 11 and pj == 0)):
                # MIGRA_V46: folha aposenta de vez; anel fica e
                # fecha o circulo pela elipse alta abaixo.
                if E('MIGRA_V46', 1):
                    _ret = E('MIGRA_V46_RING_RETIRE', 1.0) if cmesh == 12 \
                        else E('MIGRA_V46_RETIRE', 0.5)
                else:
                    _ret = E('MIGRA_V45', 0.5)
                d = d * (1 - _ret)
            targets.append({'POSITION': add_acc(d, 'VEC3')})
        prims.append({'attributes':attrs,'indices':add_idx(acc(cg,cbin,pr['indices'])),
                      'material':copy_mat(pr['material']),'targets':targets})
    g['meshes'].append({'name':cm['name'],'primitives':prims,
                        'extras':{'targetNames':names}})
    node = {'name':cm['name'],'mesh':len(g['meshes'])-1,'skin':0,
            'weights':[0.0]*len(names)}
    g['nodes'].append(node)
    # pendura no mesmo pai dos nodes com mesh da fonte (raiz chars)
    root = g['scenes'][0]['nodes'][0]
    g['nodes'][root].setdefault('children', []).append(len(g['nodes'])-1)
    print("transplant", cm['name'])

# ---- 5. MIGRA_V2 cabelo longo: hair.front.004 (mesh5) e folha plana
# z~0,165 em toda altura (franja+mechas frontais num plano); no perfil
# do blow vira placa preta sobre bochecha/boca. Curva a folha em volta
# da cabeca: z recua com |x| e abaixo do queixo as mechas recuam e
# abrem pra fora, liberando bochecha/selo no perfil sem encurtar o
# cabelo nem mexer na franja central. MIGRA_V2=0 reproduz 80851fa.
if E('MIGRA_V2', 1):
    v2 = E('MIGRA_V2', 1)
    for j, pr in enumerate(g['meshes'][5]['primitives']):
        pos = acc(g, binb, pr['attributes']['POSITION'])
        ax = np.abs(pos[:,0])
        below = smooth(1.62, 1.44, 1.62+1.44-pos[:,1])  # 0 no queixo, 1 embaixo
        topfade = 1 - smooth(1.66, 1.74, pos[:,1])  # franja/topo intactos
        pos[:,2] -= v2*topfade*(E('MIGRA_HAIR_CURVE', 0.060)*(ax/0.14)**2
                         + E('MIGRA_HAIR_BACK', 0.050)*below*(0.35+0.65*np.clip(ax/0.10,0,1)))
        pos[:,0] *= 1 + v2*E('MIGRA_HAIR_OUT', 0.10)*below
        write_pos(5, j, pos)
    print("hair curve ok")
    # Rosto branco (Lucas 12:30): runtime usa COLOR_0 como albedo em
    # skin.face.*/skin.lips e a fonte nao tem COLOR_0 (branco default).
    # Pinta a pele no tom da malha anterior (mediana 0,985/0,879/0,838)
    # com blush oval e labio rosa; forma fonte intacta.
    def paint(mesh_i, prim_j, fn):
        pr = g['meshes'][mesh_i]['primitives'][prim_j]
        pos = acc(g, binb, pr['attributes']['POSITION'])
        col = fn(pos).astype('f4')
        pr['attributes']['COLOR_0'] = add_acc(col, 'VEC4')
    def face_col(pos):
        # MIGRA_V3: rosto rosado vs corpo creme; base menos rosa.
        v3 = E('MIGRA_V3', 1)
        base = np.tile(np.array([0.950+0.040*v3,0.870+0.060*v3,
                                 0.840+0.050*v3,1.0]), (len(pos),1))
        bl = np.exp(-0.5*(((np.abs(pos[:,0])-0.040)/0.030)**2
                           + ((pos[:,1]-1.617)/0.022)**2))
        bl *= smooth(0.08, 0.13, pos[:,2])
        pink = np.array([0.96,0.62,0.60,1.0])
        bs = v2*(0.20-0.08*E('MIGRA_V3',1))
        return base*(1-bs*bl[:,None]) + pink*(bs*bl[:,None])
    paint(7, 0, face_col)
    paint(7, 11, lambda p: np.tile(np.array([0.95,0.83,0.78,1.0]), (len(p),1)))
    def lip_col(pos):
        # MIGRA_V4: labio fonte pintado rosa plano 50x11mm = boca
        # mancha no neutro; linha central escura + bordas pele.
        v4 = E('MIGRA_V4', 1)
        flat = np.tile(np.array([0.94,0.62,0.58,1.0]), (len(pos),1))
        if not v4:
            return flat
        line = np.exp(-0.5*((pos[:,1]-1.5805)/0.0018)**2)
        edge = smooth(0.016, 0.025, np.abs(pos[:,0]))
        col = np.tile(np.array([0.97,0.78,0.72,1.0]), (len(pos),1))
        col = col*(1-0.75*line[:,None]) + np.array([0.72,0.38,0.36,1.0])*(0.75*line[:,None])
        col = col*(1-0.8*edge[:,None]) + np.array([0.99,0.91,0.86,1.0])*(0.8*edge[:,None])
        return flat*(1-v4) + col*v4
    paint(7, 8, lip_col)
    paint(7, 9, lambda p: np.ones((len(p),4)))
    print("face color ok")
    # Olho verde claro na esclera (Lucas): texturas emit_eye_white/
    # emit_eyes sao verdes; recolorir verde->marrom na iris e
    # dessaturar/clarear na esclera, factor branco nos dois.
    import io
    from PIL import Image
    for m in g['materials']:
        if m.get('name') in ('eyes.002','eye.white.002'):
            m.setdefault('pbrMetallicRoughness',{})['baseColorFactor'] = [1.0,1.0,1.0,1.0]
    for img_i, mode in [(0,'sclera'), (3,'iris')]:
        im = g['images'][img_i]; bv = g['bufferViews'][im['bufferView']]
        raw = bytes(binb[bv.get('byteOffset',0):bv.get('byteOffset',0)+bv['byteLength']])
        a = np.asarray(Image.open(io.BytesIO(raw)).convert('RGBA')).astype('f4')
        r, gg, bb = a[...,0], a[...,1], a[...,2]
        mx = np.maximum(np.maximum(r,gg),bb); mn = np.minimum(np.minimum(r,gg),bb)
        sat = (mx-mn > 28) & (mx > 35)  # textura azul-esverdeada da fonte
        if mode == 'iris':
            lum = 0.35*r+0.45*gg+0.20*bb
            # MIGRA_V3: iris ambar -> marrom escuro Hibana.
            v3 = E('MIGRA_V3', 1)
            a[...,0] = np.where(sat, np.clip(lum*(1.05-0.33*v3),0,255), r)
            a[...,1] = np.where(sat, lum*(0.52-0.14*v3), gg)
            a[...,2] = np.where(sat, lum*(0.28-0.08*v3), bb)
        else:
            white = np.clip(mx*1.15+18, 0, 255)
            a[...,0] = np.where(sat, white, r)
            a[...,1] = np.where(sat, white*0.98, gg)
            a[...,2] = np.where(sat, white*0.96, bb)
        out = io.BytesIO(); Image.fromarray(a.astype('uint8')).save(out, 'PNG')
        data = out.getvalue(); off = len(binb); binb.extend(data)
        while len(binb) % 4: binb.append(0)
        g['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':len(data)})
        im['bufferView'] = len(g['bufferViews'])-1
    print("eye recolor ok")
    # maos: tint bakeado vira faixa preta no opening (COLOR_0 e
    # mascara do overlay); tint runtime _tint_hand_vertex_color fica.
# MIGRA_V9 lasca rosa ao lado da haste (2026-12-28): sonda hide
# pos-drive provou o dono = lingua da cabeca (mesh7 prim7 tongue,
# 82mm de largura contra haste ~72mm; hide boca.fonte/anel/skin.lips
# a lasca fica, hidesurf=tongue some na funda de frente). Lingua
# fonte larga demais p/ a boca migrada: estreita em x, recua e
# desce p/ ficar sob a haste sem vazar lateral. Mira/selo/baba
# intactos (lip_c vem da folha boca.fonte). MIGRA_V9=0 volta.
if E('MIGRA_V9', 1):
    v9 = E('MIGRA_V9', 1)
    _tp = acc(g, binb, g['meshes'][7]['primitives'][7]['attributes']['POSITION'])
    _tp[:,0] *= 1 - E('MIGRA_V9_SX', 0.30)*v9
    _tp[:,1] -= E('MIGRA_V9_DY', 0.004)*v9
    _tp[:,2] -= E('MIGRA_V9_DZ', 0.010)*v9
    write_pos(7, 7, _tp)
    print("tongue v9 ok")
# MIGRA_V30 glare deslocado (2026-12-28): sonda hidesurf=glare
# provou os pontos amarelos sob os olhos e no queixo. O glare da
# cabeca (mesh7 prim1) mora y1,637, 25mm abaixo da iris y1,662;
# mesh8 e um ponto solto no queixo y1,577. Sobe o brilho p/
# p/ dentro da iris nao moveu na folha (skinning puxa de
# volta, doses dy18/25/32 renderizadas); iris ja tem brilho
# proprio, entao recua o glare atras da pele junto do queixo.
# MIGRA_V30=0 volta.
if E('MIGRA_V30', 1):
    v30 = E('MIGRA_V30', 1)
    _gp = acc(g, binb, g['meshes'][7]['primitives'][1]['attributes']['POSITION'])
    _gp[:,2] -= E('MIGRA_V30_DZ', 0.030)*v30
    write_pos(7, 1, _gp)
    _g8 = acc(g, binb, g['meshes'][8]['primitives'][0]['attributes']['POSITION'])
    _g8[:,2] -= E('MIGRA_V30_DZ8', 0.030)*v30
    write_pos(8, 0, _g8)
    print("glare v30 ok")
# MIGRA_V31 lingua pendurada no perfil (2026-12-28): toco/aba
# esquerda e teto de dose (clamp/fan/lift/bend/cut/rhide
# renderizados sem ganho ou piores); maior estranho tratavel =
# blob rosa da lingua sob o queixo no perfil funda, dono provado
# hidesurf=tongue. Recua/sobe/estreita a lingua p/ dentro da
# boca sob a haste. MIGRA_V31=0 volta.
if E('MIGRA_V31', 1):
    v31 = E('MIGRA_V31', 1)
    _tp = acc(g, binb, g['meshes'][7]['primitives'][7]['attributes']['POSITION'])
    _tp[:,0] *= 1 - E('MIGRA_V31_SX', 0.2143)*v31
    _tp[:,1] += E('MIGRA_V31_DY', 0.010)*v31
    _tp[:,2] -= E('MIGRA_V31_DZ', 0.025)*v31
    write_pos(7, 7, _tp)
    print("tongue v31 ok")
# MIGRA_V62 abertura de verdade (2026-12-29, Lucas: a boca nem
# parece abrir; topo e base do labio enterrados porque a pele nao
# tem topologia de abertura). A fenda corta so os triangulos que
# cruzam a linha da boca (48, altura <6mm): repouso continua uma
# linha. O morph boca_haste leva a borda da fenda pra DENTRO da
# haste (Rx22/Ry24, haste ~24-26mm) e o anel seguinte rola 10mm
# pra frente em r~31mm, o labio visivel em volta. Nao e placa,
# anel desenhado nem caverna (a fenda fica tampada pela haste).
# Queixo nao avanca. MIGRA_V62=0 volta byte-identico.
if E('MIGRA_V62', 1):
    def _ss62(a, b, x):
        t = np.clip((x - a) / max(b - a, 1e-9), 0.0, 1.0)
        return t * t * (3.0 - 2.0 * t)
    _cy62 = E('MIGRA_V62_CY', 1.583)
    _rx62 = E('MIGRA_V62_RX', 0.022)
    _ry62 = E('MIGRA_V62_RY', 0.024)
    _m62 = g['meshes'][7]
    _hi62 = _m62['extras']['targetNames'].index('boca_haste')
    _pr62 = _m62['primitives'][0]
    _pos62 = acc(g, binb, _pr62['attributes']['POSITION']).astype(np.float64)
    _idx62 = acc(g, binb, _pr62['indices']).ravel().astype(np.int64).reshape(-1, 3)
    _ys62, _xs62, _zs62 = _pos62[_idx62, 1], _pos62[_idx62, 0], _pos62[_idx62, 2]
    _cross62 = ((_ys62.min(1) < _cy62) & (_ys62.max(1) > _cy62)
                & (np.abs(_xs62).max(1) < 0.020) & (_zs62.mean(1) > 0.10)
                & ((_ys62.max(1) - _ys62.min(1)) < 0.006))
    _keep62 = _idx62[~_cross62].reshape(-1).astype(np.uint32)
    _pr62['indices'] = add_idx(_keep62)
    _rel62 = _pos62[:, :2] - np.array([0.0, _cy62])
    _r62 = np.linalg.norm(_rel62, axis=1)
    _u62 = _rel62 / np.maximum(_r62, 1e-6)[:, None]
    _rt62 = 1.0 / np.sqrt((_u62[:, 0] / _rx62) ** 2 + (_u62[:, 1] / _ry62) ** 2)
    _rim62 = _ss62(0.002, 0.010, _r62) * (1.0 - _ss62(0.010, 0.018, _r62))
    _roll62 = _ss62(0.008, 0.016, _r62) * (1.0 - _ss62(0.028, 0.042, _r62))
    _dr62 = (np.clip(_rt62 - _r62, 0.0, 0.024) * _rim62
             + np.clip(E('MIGRA_V63_ROLL_R', 0.031) - _r62, 0.0, 0.020) * _roll62)
    _gate62 = _ss62(0.08, 0.11, _pos62[:, 2]) * (1.0 - _ss62(0.160, 0.172, _pos62[:, 2]))
    _gate62 *= (1.0 - _ss62(1.608, 1.626, _pos62[:, 1])) * _ss62(1.550, 1.562, _pos62[:, 1])
    _dz62 = E('MIGRA_V63_ROLLZ', 0.025) * _roll62 * _gate62 # v63; =0.010 volta
    _d62 = np.zeros_like(_pos62)
    _d62[:, 0] = _u62[:, 0] * _dr62 * _gate62
    _d62[:, 1] = _u62[:, 1] * _dr62 * _gate62
    _d62[:, 2] = np.where(_pos62[:, 1] < 1.560, np.minimum(_dz62, 0.0), _dz62)
    _pr62['targets'][_hi62]['POSITION'] = add_acc(_d62.astype(np.float32), 'VEC3')
    print("v62 slit", int(_cross62.sum()), "moved", int((np.linalg.norm(_d62, axis=1) > 0.002).sum()))
# MIGRA_V65 manga curta (2026-12-29). O anel no plano da boca
# nao aparece no centro da funda: a haste cobre. A manga anda
# 4mm ao longo da haste, para a camera, e fecha o raio em 34mm
# so na borda labial. 9mm no perfil virava tubo; 4mm fica labio.
# Peso runtime pela profundidade: funda/media 1, retirada e
# neutra 0. Queixo abaixo de y 1,545 nao avanca.
# MIGRA_V65=0 reproduz 32bad0f1.
if E('MIGRA_V65', 1):
    def _ss65(a, b, x):
        t = np.clip((x - a) / max(b - a, 1e-9), 0.0, 1.0)
        return t * t * (3.0 - 2.0 * t)
    _m65 = g['meshes'][7]
    _pr65 = _m65['primitives'][0]
    _p65 = acc(g, binb, _pr65['attributes']['POSITION']).astype(np.float64)
    _rel65 = _p65[:, :2] - np.array([0.0, 1.583])
    _r65 = np.linalg.norm(_rel65, axis=1)
    _u65 = _rel65 / np.maximum(_r65, 1e-6)[:, None]
    _w65 = _ss65(0.006, 0.014, _r65) * (1.0 - _ss65(0.032, 0.046, _r65))
    _w65 *= _ss65(0.07, 0.11, _p65[:, 2]) * (1.0 - _ss65(0.168, 0.188, _p65[:, 2]))
    _w65 *= _ss65(1.546, 1.556, _p65[:, 1]) * (1.0 - _ss65(1.616, 1.634, _p65[:, 1]))
    _dr65 = np.clip(0.034 - _r65, -0.002, 0.006) * _w65
    _dz65 = np.where(_p65[:, 1] < 1.545, 0.0, 0.004 * _w65)
    _d65 = np.zeros_like(_p65)
    _d65[:, 0] = _u65[:, 0] * _dr65
    _d65[:, 1] = _u65[:, 1] * _dr65
    _d65[:, 2] = _dz65
    for _j65, _prim65 in enumerate(_m65['primitives']):
        if _j65 == 0:
            _dj = _d65
        else:
            _n65 = acc(g, binb, _prim65['attributes']['POSITION']).shape[0]
            _dj = np.zeros((_n65, 3), np.float32)
        _prim65['targets'].append({'POSITION': add_acc(_dj.astype(np.float32), 'VEC3')})
    _m65.setdefault('extras', {}).setdefault('targetNames', []).append('boca_manga')
    for _n65 in g['nodes']:
        if _n65.get('mesh') == 7 and 'weights' in _n65:
            _n65['weights'].append(0.0)
    print("v65 manga", int((_w65 > 0.4).sum()), "zmax", round(float(_dz65.max()) * 1000, 1))
# MIGRA_V76 olho perfil (2026-12-29): sonda esconder provou a
# lasca branca do perfil media/funda = prim eye.white exposta
# lateralmente atras da iris (branco x +-73mm x iris +-63mm);
# dose palpebra/cull/recess runtime nao moveu (v75). Rota fonte
# julgada na folha: recuar o branco 10mm em z (DZ) some a ponta
# da lasca no perfil sem tocar frente/neutra; encolher x (SX
# 0,65) matava os cantos brancos de frente e a lasca ficava --
# rejeitado. MIGRA_V76=0 volta byte-identico.
if E('MIGRA_V76', 1):
    _pr76 = g['meshes'][7]['primitives'][2]
    _p76 = acc(g, binb, _pr76['attributes']['POSITION']).astype(np.float64)
    _sx76 = E('MIGRA_V76_SX', 1.0)
    _cen76 = np.sign(_p76[:, 0]) * 0.050
    _p76[:, 0] = _cen76 + (_p76[:, 0] - _cen76) * _sx76
    _lat76 = np.clip(np.abs(_p76[:, 0]) - 0.052, 0.0, None)
    _p76[:, 2] -= E('MIGRA_V76_ZK', 0.35) * _lat76 + E('MIGRA_V76_DZ', 0.010)
    write_pos(7, 2, _p76.astype(np.float32))
    print("v76 eye.white sx", _sx76, "xmax", round(float(np.abs(_p76[:, 0]).max()) * 1000, 1))
# identidade opcional: cabelo preto / olho marrom sobre forma fonte
if E('MIGRA_HAIR_DARK',1):
    for m in g['materials']:
        if m.get('name','').startswith('hair.sam'):
            m.setdefault('pbrMetallicRoughness',{})['baseColorFactor']=[0.015,0.013,0.02,1.0]
if E('MIGRA_EYE_BROWN',1) and not E('MIGRA_V2',1):
    for m in g['materials']:
        if m.get('name') in ('eyes.002','eye.white.002'):
            m.setdefault('pbrMetallicRoughness',{})['baseColorFactor']=[0.45,0.22,0.08,1.0]
g['buffers'][0]['byteLength'] = len(binb)
js = json.dumps(g, separators=(',',':')).encode()
js += b' ' * ((-len(js)) % 4)
with open(OUT,'wb') as f:
    f.write(b'glTF' + struct.pack('<II',2,12+8+len(js)+8+len(binb)))
    f.write(struct.pack('<I',len(js)) + b'JSON' + js)
    f.write(struct.pack('<I',len(binb)) + b'BIN\x00' + bytes(binb))
print("OUT", OUT, len(binb))
