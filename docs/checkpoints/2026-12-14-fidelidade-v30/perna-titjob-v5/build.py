#!/usr/bin/env python3
"""Perna titjob v5: dict mix EXATO v4 (F5 raiz7,9mm F10 raiz30,1mm tor-8,
hashes pinados) aplicado na fusao P3+P5 (receita aplicacao-v4, GLB P5),
re-medindo pe_y_min/portoes/diamante por cauda0/0,5/1. Delta vs
aplicacao-v5 viva (quadril/tor/mixraiz-ref): externos peca/maos fixos vs
acompanhando dy + diamante sob mix. Sem presumir dose P3/cauda/stack/
rotula/legfix/comp (stack0 rotula1 legfix0 canela1 fixados p/ medir).
Portoes max_local: perna p99<=1,65 virilha max<3 aresta<=6 pe nao penetra."""
import hashlib, json
import numpy as np
from glblib import Cage, acc_data
from base_v import sim, mwV
rest, idx = sim.rest, sim.idx
c = Cage('proj/cage_perna_p5.glb')
for ni, name, pi, prim, m in c.meshes():
    if name == 'body.011': break
J = acc_data(c.js, c.bin, prim['attributes']['JOINTS_0']).astype(np.int64)
W = acc_data(c.js, c.bin, prim['attributes']['WEIGHTS_0']).astype(float)
names_t = m['extras']['targetNames']
morphs = {names_t[i]: acc_data(c.js, c.bin, t['POSITION']).astype(float)
          for i, t in enumerate(prim['targets'])}
STACK = ['protoD_groin','protoG_thigh','protoH_thigh2','protoI_thigh3','protoJ_thigh4',
         'protoM_thigh6a','protoQ_thighslim','protoR_groinread','protoS_thighpose']
def shaped(cauda):
    mw = mwV()
    for k in STACK: mw[k] = mw.get(k, 1) * 0.0
    mw.update({'protoPerna_rotula':1.0,'protoPerna_legfix':0.0,
               'protoPerna_canela':1.0,'protoPerna_coxacauda':cauda})
    p = rest.copy()
    for k,w in mw.items():
        if w and k in morphs: p = p + w*morphs[k]
    return p
dom0 = sim.joints[np.arange(len(rest)), np.argmax(sim.weights,axis=1)]
domname0 = np.array([c.joint_names[j] for j in dom0])
LEG = ('DEF-thigh','DEF-shin','DEF-foot','DEF-toe','DEF-ass','DEF-pelvis')
legmask = np.array([d.startswith(LEG) for d in domname0])
virilha = (rest[:,1]>.95)&(rest[:,1]<1.12)&(np.abs(rest[:,0])<.12)
pe = np.array([d.startswith(('DEF-foot','DEF-toe')) for d in domname0])
breast = (rest[:,1]>1.24)&(rest[:,1]<1.48)&(np.abs(rest[:,0])<0.13)
tri = idx.reshape(-1,3)
edges = np.unique(np.sort(np.vstack([tri[:,[0,1]],tri[:,[1,2]],tri[:,[2,0]]]),axis=1),axis=0)
def posed(ref,d):
    sm = c.skin_mats(d)
    ph = np.concatenate([ref,np.ones((len(ref),1))],axis=1)
    return np.einsum('nk,nkij,nj->ni',W,sm[J],ph)[:,:3]
def measure(ref,p,d):
    rl = np.linalg.norm(ref[edges[:,0]]-ref[edges[:,1]],axis=1)
    st = np.linalg.norm(p[edges[:,0]]-p[edges[:,1]],axis=1)/np.maximum(rl,1e-9)
    out={}
    for nm,mk in [('virilha',virilha),('perna',legmask)]:
        a = st[mk[edges[:,0]]&mk[edges[:,1]]]
        out[nm]={'p99':round(float(np.percentile(a,99)),4),'max':round(float(a.max()),4)}
    out['largura_perna_m']=round(float(p[legmask,0].max()-p[legmask,0].min()),3)
    out['margem_p99']=round(1.65-out['perna']['p99'],4)
    out['pe_y_min']=round(float(p[pe,1].min()),4)
    out['pe_n_y_lt0']=int((p[pe,1]<0).sum())
    sole = pe&(rest[:,1]<0.03)
    out['calcanhar_y_min']=round(float(p[sole&(rest[:,2]<0),1].min()),4)
    out['dedos_y_min']=round(float(p[sole&(rest[:,2]>0.08),1].min()),4)
    g=c.global_mats(d); out['juntas_L']={}
    for nm,bone in [('quadril','DEF-thigh.L'),('joelho','DEF-shin.L'),
                    ('tornozelo','DEF-foot.L'),('dedo','DEF-toe.L')]:
        out['juntas_L'][nm]=[round(float(v),3) for v in g[c.name2node[bone]][:3,3]]
    a=np.array(out['juntas_L']['tornozelo']); t=np.array(out['juntas_L']['dedo'])
    out['pitch_pe_deg']=round(float(np.degrees(np.arctan2(t[1]-a[1],np.hypot(t[0]-a[0],t[2]-a[2])))),1)
    # diamante: vao por faixa fina + centro fundido (def v4)
    dd={}
    for lo in (0.80,0.85,0.90,0.95,1.00,1.05):
        band=(rest[:,1]>lo)&(rest[:,1]<lo+0.05)&legmask
        L=p[band&(rest[:,0]>0)]; R=p[band&(rest[:,0]<0)]
        if len(L) and len(R):
            dd[f'vao_yrest_{lo:.2f}']=round(float(np.percentile(L[:,0],5)-np.percentile(R[:,0],95)),3)
    for lab,band in [('vao_085_095',(rest[:,1]>.85)&(rest[:,1]<.95)),
                     ('vao_095_105',(rest[:,1]>.95)&(rest[:,1]<1.05))]:
        sel=band&legmask; L=p[sel&(rest[:,0]>0)]; R=p[sel&(rest[:,0]<0)]
        dd[lab]=round(float(np.percentile(L[:,0],5)-np.percentile(R[:,0],95)),3)
    cx,cy=rest[tri,0],rest[tri,1]
    cross=(cx.min(axis=1)<-0.002)&(cx.max(axis=1)>0.002)&(cy.mean(axis=1)>0.80)&(cy.mean(axis=1)<1.12)
    dd['tris_cruzando_linha_media_virilha']=int(cross.sum())
    if cross.sum():
        pw=p[tri[cross],0]
        dd['largura_x_tris_cruzando_p99_m']=round(float(np.percentile(pw.max(axis=1)-pw.min(axis=1),99)),3)
    centro=(np.abs(rest[:,0])<0.01)&(rest[:,1]>0.80)&(rest[:,1]<1.12)
    dd['verts_centro_absx_lt10mm']=int(centro.sum())
    if centro.sum():
        dd['centro_posed_x_range']=[round(float(p[centro,0].min()),3),round(float(p[centro,0].max()),3)]
        dd['centro_posed_y_range']=[round(float(p[centro,1].min()),3),round(float(p[centro,1].max()),3)]
    out['diamante']=dd
    return out

base=json.load(open('proj/dicts/depoisO1.json'))
refs={ca:shaped(ca) for ca in (0.0,0.5,1.0)}
p_base=posed(refs[0.0],base); ALVO=float(p_base[pe,1].min())
res={'alvo_pe_y_min_baseP5_m':round(ALVO,4),
 'glb_p5_sha256':hashlib.sha256(open('proj/cage_perna_p5.glb','rb').read()).hexdigest(),
 'nota':'dict mix exato v4 pinado; stack0 rotula1 legfix0 canela1; doses Lucas nao presumidas',
 'coordenacao':'aplicacao-v5 viva nao duplicada (quadril/tor); delta=externos fixo-vs-acompanha+diamante sob mix; nadegas-domo/pelve vivas nao empilhadas'}
res['P5base_cauda0']=measure(refs[0.0],p_base,base)
print('P5base pe_y_min',res['P5base_cauda0']['pe_y_min'],'p99',res['P5base_cauda0']['perna']['p99'],flush=True)
for dose,fn in [('F5','depoisO1_p3long5'),('F10','depoisO1_p3long10')]:
    d0=json.load(open(f'proj/dicts/{fn}.json'))
    dm=json.load(open(f'proj/dicts/{fn}_mix.json'))
    dy=dm['root']['pos'][1]-d0['root']['pos'][1]
    dy2=dm['MCH-torso.parent']['pos'][1]-d0['MCH-torso.parent']['pos'][1]
    res[f'{dose}_mix_dict']={'arquivo':f'proj/dicts/{fn}_mix.json',
      'sha256':hashlib.sha256(open(f'proj/dicts/{fn}_mix.json','rb').read()).hexdigest(),
      'dy_raiz_m':round(float(dy),6),'dy_mch_m':round(float(dy2),6),
      'bones_diferem_do_sem':[k for k in d0 if d0[k]!=dm.get(k)],
      'externos_acompanham_dy_m':round(float(dy),6),
      'externos_fixos_desalinhamento_mm':round(float(dy*1000),1)}
    for ca in (0.0,0.5,1.0):
        lab=f'{dose}_cauda{ca}'
        p0=posed(refs[ca],d0); pm=posed(refs[ca],dm)
        res[lab+'_sem']=measure(refs[ca],p0,d0)
        res[lab+'_mix']=measure(refs[ca],pm,dm)
        disp=np.linalg.norm(pm[breast]-p0[breast],axis=1)
        res[lab+'_mix']['disp_peito_vs_sem_mm']=round(float(disp.max()*1000),1)
        res[lab+'_mix']['residuo_pe_vs_alvo_mm']=round(float((pm[pe,1].min()-ALVO)*1000),2)
        print(lab,'sem pe',res[lab+'_sem']['pe_y_min'],'mix pe',res[lab+'_mix']['pe_y_min'],
              'resid_mm',res[lab+'_mix']['residuo_pe_vs_alvo_mm'],'n<0',res[lab+'_mix']['pe_n_y_lt0'],
              'p99',res[lab+'_mix']['perna']['p99'],'vir_max',res[lab+'_mix']['virilha']['max'],
              'vao085',res[lab+'_mix']['diamante']['vao_085_095'],
              'centro',res[lab+'_mix']['diamante']['verts_centro_absx_lt10mm'],flush=True)
res['portoes']={lab:{'perna_p99_le165':v['perna']['p99']<=1.65,
  'virilha_max_lt3':v['virilha']['max']<3,'nenhuma_aresta_perna_gt6':v['perna']['max']<=6,
  'pe_sem_penetrar':v['pe_n_y_lt0']==0}
  for lab,v in res.items() if isinstance(v,dict) and 'perna' in v}
json.dump(res,open('out/metricas.json','w'),indent=1,ensure_ascii=False)
print(json.dumps(res['portoes'],indent=1))
