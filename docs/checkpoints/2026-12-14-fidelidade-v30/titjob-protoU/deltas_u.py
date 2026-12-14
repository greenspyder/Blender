"""Deltas U (posed, sobre T bd1 np1 th1, malha subdividida no patch):
protoU_nipdense: bico DEFINIDO sobre o blob T - redistribui a protrusao
do vertice unico (ponta achatada leve, ombro do bico sobe, sulco de
pescoco recua, areola levanta leve), projecao total preservada
(frontz nao vira torpedo), polegar protegido (lift da areola
amortecido perto do contato Q10). So le com a densidade nova do patch
(arestas ~4mm no centro vs ~30mm no T).
protoU_valleyfill: custo do vale do T (parede medial recuou, prof
y0.72 30->72mm) - massa medial volta p/ centro+frente em volta da
peca (aperto), com teto por distancia a peca (nao atravessa: desloca
<=70% de (dpen-2mm)); bico/areola/polegar fora da mascara.
Doses udose/vdose provisorias p/ Lucas; bdose/npdose/thdose do T e
ndose/sdose/rdose/qdose/thigh/groin/grip/volume/D2 nao decididos."""
import numpy as np
from deltas_p import ss, smoother
from harness import pen_posed
from scipy.spatial import cKDTree

NIP = {1: np.array([0.082,0.664,0.257]), -1: np.array([-0.083,0.669,0.257])}
THUMB = {1: np.array([0.066,0.695]), -1: np.array([-0.066,0.695])}

def make_deltas_u(posed, rest, idx):
    breast_rest = (rest[:,1]>1.20)&(rest[:,1]<1.52)&(np.abs(rest[:,0])<0.16)
    graph_smooth = smoother(idx, len(posed))

    def nipdense():
        delta = np.zeros_like(posed)
        for side in (1,-1):
            C = NIP[side]
            direction = np.array([side*0.38,-0.18,0.91]); direction /= np.linalg.norm(direction)
            rel = posed - C
            along = rel @ direction
            r = np.linalg.norm(rel - np.outer(along, direction), axis=1)
            sel = breast_rest & (np.sign(rest[:,0])==side) & (r<0.055) & (posed[:,2]>0.17)
            tip   = -0.0030*np.exp(-0.5*(r/0.006)**2)
            should= +0.0050*np.exp(-0.5*((r-0.008)/0.006)**2)
            groove= -0.0032*np.exp(-0.5*((r-0.017)/0.0055)**2)
            dthumb = np.linalg.norm(posed[:,:2]-THUMB[side], axis=1)
            lift  = +0.0016*np.exp(-0.5*((r-0.026)/0.008)**2)*(0.3+0.7*ss(0.012,0.028,dthumb))
            f = (tip+should+groove+lift) * ss(0.19,0.225,posed[:,2])
            delta[sel] += direction[None,:]*f[sel,None]
        return graph_smooth(delta,2,0.3)

    def valleyfill():
        pen = cKDTree(np.vstack(pen_posed('proj/penis_hibana.glb')))
        dpen = pen.query(posed)[0]
        delta = np.zeros_like(posed)
        for side in (1,-1):
            dnip = np.linalg.norm(posed[:,:2]-NIP[side][:2],axis=1)
            w = (np.exp(-0.5*((np.abs(posed[:,0])-0.030)/0.016)**2)
                 *np.exp(-0.5*((posed[:,1]-0.72)/0.06)**2)
                 *ss(0.12,0.17,posed[:,2])*ss(0.035,0.055,dnip))
            sel = breast_rest&(np.sign(rest[:,0])==side)&(posed[:,1]>0.60)&(posed[:,1]<0.84) \
                  &(np.abs(posed[:,0])<0.08)&(posed[:,2]>0.10)
            want = np.array([-side*0.006,-0.001,0.010])[None,:]*w[:,None]
            # teto anti-peca: |delta| <= 70% de (dpen-2mm)
            cap = 0.7*np.maximum(dpen-0.002,0.0)
            n = np.linalg.norm(want,axis=1)
            scale = np.minimum(1.0, cap/np.maximum(n,1e-9))
            delta[sel] += want[sel]*scale[sel,None]
        return graph_smooth(delta,3,0.3)

    return {'protoU_nipdense': nipdense(), 'protoU_valleyfill': valleyfill()}
