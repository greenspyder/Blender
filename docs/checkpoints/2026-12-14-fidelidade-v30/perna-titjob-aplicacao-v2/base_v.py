"""Base V = U (cage_U20 denso, bd1 np1 th1 ud/vd abertos) + xdose
protoV_nipprofile (perfil extra do bico, provisorio). Textura spot
desenhada vai bakada no GLB (variantes cage_V20_t06/t10/t14.glb,
geometria identica, so imagem skin_areola_K20 muda). Nenhuma dose
decidida: tdose/xdose/udose/vdose/bdose/npdose/thdose provisorios."""
import json, numpy as np
from harness import Sim, MW

sim = Sim('../titjob-protoV-2026-12-14/proj/cage_V20_t10.glb')
breast = (sim.rest[:,1]>1.24)&(sim.rest[:,1]<1.48)&(np.abs(sim.rest[:,0])<0.13)

def mwV(var='b2', thigh='a', qdose=1.0, thighslim=1.0, rdose=1.0, rthigh=1.0,
        ndose=1.0, sdose=1.0, groin=1.0, fvol=1.0, fshort=1.0, tuck=1.0, pdose=1.0,
        bdose=1.0, npdose=1.0, thdose=1.0, udose=1.0, vdose=1.0, xdose=0.0):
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
      'protoU_nipdense':udose,'protoU_valleyfill':vdose,
      'protoV_nipprofile':xdose})
    return mw

dO = json.load(open('proj/dicts/depoisO1.json'))
dO2 = json.load(open('proj/dicts/depoisO2.json'))
dK = json.load(open('proj/dicts/depoisK1.json'))
pU, _ = sim.posed(dO, mwV())  # U ud1 vd1 (xdose=0)
