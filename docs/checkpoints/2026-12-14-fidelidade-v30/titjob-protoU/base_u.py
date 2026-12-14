"""Base U = T bd1 np1 th1 (cage_T20 posed dictO1, b2, Q10 maos) como
referencia; mwU estende mwT (base_t.py) com doses U abertas:
udose=protoU_nipdense (0=T blob, 1=bico definido denso sobre T),
vdose=protoU_valleyfill (0=vale T, 1=parede medial avanca parcial).
Nenhuma dose decidida; bdose/npdose/thdose seguem provisorios do T."""
import json, numpy as np
from harness import Sim, MW

sim = Sim('base_cage_T20.glb')
breast = (sim.rest[:,1]>1.24)&(sim.rest[:,1]<1.48)&(np.abs(sim.rest[:,0])<0.13)

def mwU(var='b2', thigh='a', qdose=1.0, thighslim=1.0, rdose=1.0, rthigh=1.0,
        ndose=1.0, sdose=1.0, groin=1.0, fvol=1.0, fshort=1.0, tuck=1.0, pdose=1.0,
        bdose=1.0, npdose=1.0, thdose=1.0, udose=0.0, vdose=0.0):
    mw = dict(MW)
    mw.update({'protoG_thigh':1,'protoH_cap':1,'protoH_thigh2':1,
      'protoI_squeeze':1,'protoI_thigh3':1,'protoJ_capdome':1,'protoJ_squeeze2':1,
      'protoJ_thigh4':1,'protoK_capdome2':1,'protoM_fingervol':fvol,'protoM_indent':0,
      'protoG_breast_a':1 if var=='a' else 0,'protoG_breast_b':1 if var=='b' else 0,
      'protoH_breast_b2':1 if var=='b2' else 0,'protoG_breast_c':1 if var=='c' else 0,
      'protoM_thigh6a':1 if thigh=='a' else 0,'protoM_thigh6b':1 if thigh=='b' else 0,
      'protoN_grointopo_a':groin if thigh=='a' else 0,
      'protoN_grointopo_b':groin if thigh=='b' else 0,
      'protoN_fingershort':fshort,'protoN_indent2':0,'protoO_thumbtuck':tuck,
      'protoO_indent3':0,'protoO_underbulge':0,
      'protoP_indent4':pdose,'protoP_underbulge2':pdose,'protoP_medialchannel':pdose,
      'protoQ_sidewall':qdose,'protoQ_topsep':qdose,'protoQ_thighslim':thighslim,
      'protoR_tophump':rdose,'protoR_volume':rdose,'protoR_groinread':rthigh,
      'protoS_nipcap':ndose,'protoS_thighpose':sdose,
      'protoT_bigbreast':bdose,'protoT_nipprotrude':npdose,'protoT_thumbdent':thdose,
      'protoU_nipdense':udose,'protoU_valleyfill':vdose})
    return mw

dO = json.load(open('proj/dicts/depoisO1.json'))
dO2 = json.load(open('proj/dicts/depoisO2.json'))
dK = json.load(open('proj/dicts/depoisK1.json'))
pT, _ = sim.posed(dO, mwU())  # T bd1 np1 th1 (udose=vdose=0)

if __name__ == '__main__':
    from glblib import acc_data
    uv = acc_data(sim.c.js, sim.c.bin, sim.prim['attributes']['TEXCOORD_0']).astype(float)
    for cx in (0.059, 0.941):
        d = ((uv[:,0]-cx)/0.020)**2 + ((uv[:,1]-0.716)/0.029)**2
        print('areola centro', np.round(pT[np.argmin(d)],3), 'verts d<1', int((d<1).sum()), 'd<2.25', int((d<2.25).sum()))
    tris = sim.idx.reshape(-1,3)
    for side in (1,-1):
        nip = np.array([side*0.082,0.664,0.257])
        d = np.linalg.norm(pT-nip,axis=1)
        for r in (0.01,0.02,0.03,0.045,0.06):
            print(f's{side} verts<{int(r*1000)}mm do bico: {int((d<r).sum())}')
        sel = np.where(d<0.045)[0]
        print(f's{side} dists mm ordenadas', np.round(np.sort(d)[:20]*1000,1))
    # arestas no patch
    edges = np.unique(np.sort(np.vstack([tris[:,[0,1]],tris[:,[1,2]],tris[:,[2,0]]]),axis=1),axis=0)
    el = np.linalg.norm(pT[edges[:,0]]-pT[edges[:,1]],axis=1)
    for side in (1,-1):
        nip = np.array([side*0.082,0.664,0.257])
        mid = (pT[edges[:,0]]+pT[edges[:,1]])/2
        dm = np.linalg.norm(mid-nip,axis=1)
        for r in (0.02,0.035,0.05):
            e = el[dm<r]
            print(f's{side} arestas mid<{int(r*1000)}mm n{len(e)} med{np.median(e)*1000:.1f}mm max{e.max()*1000:.1f}mm')
    print('verts body.011', len(sim.rest), 'tris', len(tris))
    for k,v in sim.prim['attributes'].items():
        a = sim.c.js['accessors'][v]; print('attr',k,a)
    print('indices acc', sim.c.js['accessors'][sim.prim['indices']])
    print('targets', len(sim.prim['targets']), sim.prim['targets'][-1])
