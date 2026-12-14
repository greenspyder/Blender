#!/usr/bin/env python3
"""Medicoes H12: base (novo) + titjob (defs H11) + disp vs fonte H11 +
driver 8 poses (tipdist H11xH12) + custo/orfaos. LBS+morph offline."""
import json, math, glob, sys
import numpy as np
import helper_common as hc
from scipy.spatial import cKDTree
sys.path.insert(0, str(hc.ROOT / "helper-domo-h10-2026-12-14"))
import gerar_h10 as g10
# reusa dome_metrics/body010_metrics do medir_h11 sem executar o corpo
src_txt = (hc.ROOT / "helper-domo-h11-2026-12-14/medir_h11.py").read_text()
head = src_txt.split("res = {")[0]
# remove FILES/prims_h3 carregamento pesado: mantem defs apos prims_h3
defs = head[head.index("def dome_metrics"):]
g = {"np": np, "hc": hc, "cKDTree": cKDTree, "json": json}
# body010_metrics usa prims_h3/idxs globais: fornece via cache H11A tit0
cacheA = np.load(hc.HERE / "cache_H11A.npz")
g["prims_h3"] = [cacheA[f"b010_tit0_{i}"] for i in range(4)]
g["idxs"] = [cacheA[f"b010_idx_{i}"] for i in range(4)]
exec(defs, g)
dome_metrics, body010_metrics = g["dome_metrics"], g["body010_metrics"]

H11 = hc.ROOT / "helper-domo-h11-2026-12-14"
FILES = {"H11A_moderado_perfil": H11 / "hibana_H11A_moderado_perfil.glb",
         "H11D_underside_arco": H11 / "hibana_H11D_underside_arco.glb",
         "H12A_mod_base_crease_cunha": hc.HERE / "hibana_H12A_mod_base_crease_cunha.glb",
         "H12B_forte_base_crease_cunha": hc.HERE / "hibana_H12B_forte_base_crease_cunha.glb",
         "H12C_mod_base_puro": hc.HERE / "hibana_H12C_mod_base_puro.glb",
         "H12D_forte_base_puro": hc.HERE / "hibana_H12D_forte_base_puro.glb"}
SRC_OF = {"H12A_mod_base_crease_cunha": "H11A_moderado_perfil",
          "H12C_mod_base_puro": "H11A_moderado_perfil",
          "H12B_forte_base_crease_cunha": "H11D_underside_arco",
          "H12D_forte_base_puro": "H11D_underside_arco"}

def base_metrics(B, caps):
    tips = np.array([c[0] for c in caps]); ty = tips[:, 1].mean()
    out = {"tips_mm": [[round(float(x*1000),1) for x in t] for t in tips],
           "tipdist_mm": round(float(np.linalg.norm(tips[0]-tips[1])*1000),1)}
    for zmin in (0.13, 0.15):
        m = (B[:,2]>zmin)&(np.abs(B[:,1]-ty)<0.07)&(np.abs(B[:,0])<0.2); P = B[m]
        gaps = [float(np.abs(P[np.sign(P[:,0])==s,0]).min()*1000) for s in (1,-1)]
        out[f"vao_z{int(zmin*1000)}_mm"] = round(sum(gaps),1)
        out[f"largura_z{int(zmin*1000)}_mm"] = round(float((P[:,0].max()-P[:,0].min())*1000),1)
    band = B[(np.abs(B[:,1]-ty)<0.07)&(np.abs(B[:,0])<0.2)]
    out["pico_z_mm"] = round(float(band[:,2].max()*1000),1)
    valley = B[(np.abs(B[:,0])<0.01)&(np.abs(B[:,1]-ty)<0.05)]
    out["vale_z_mm"] = round(float(valley[:,2].max()*1000),1)
    out["vale_profundidade_mm"] = round(out["pico_z_mm"]-out["vale_z_mm"],1)
    S = B[(np.abs(B[:,0])>0.025)&(np.abs(B[:,0])<0.14)&(B[:,1]>1.1)&(B[:,1]<1.55)]
    out["perfil_zmax_por_y1240_1420_mm"] = [round(float(S[(S[:,1]>=y)&(S[:,1]<y+0.02),2].max()*1000),1) for y in np.arange(1.24,1.44,0.02)]
    ymin = []
    for z0 in np.arange(0.08,0.20,0.02):
        m = (S[:,2]>=z0)&(S[:,2]<z0+0.02)
        ymin.append(round(float(S[m,1].min()*1000),1) if m.sum()>20 else None)
    out["perfil_ymin_por_z80_180_mm"] = ymin
    out["prateleira_subida_mm"] = round(ymin[4]-min(v for v in ymin[1:5] if v),1)
    c = caps[0]; r = np.linalg.norm(c[:,:2]-c[0,:2],axis=1)*1000
    out["cap_bbox_mm"] = [round(float(x*1000),1) for x in (c.max(0)-c.min(0))]
    res = []
    for lo in range(4,18,2):
        m = (r>=lo)&(r<lo+2)
        if m.sum()>=3: res.extend(((c[m,2]-np.median(c[m,2]))*1000).tolist())
    out["cap_zresid_anel_std_mm"] = round(float(np.std(res)),2)
    out["cap_ruga"] = g10.wrinkle_stats(c, hc.acc(*hc.load_raw(FILES["H11A_moderado_perfil"]),
        hc.pc.prims_of(hc.load_raw(FILES["H11A_moderado_perfil"])[0],'areola_bico_autorado')[0]['indices']).astype(int).ravel())
    d,_ = cKDTree(B).query(c[r>16])
    out["cap_saia_dist_p10_mm"] = round(float(np.percentile(d,10)*1000),1)
    out["cap_saia_dist_med_mm"] = round(float(np.median(d)*1000),1)
    ring = c[(r>10)&(r<15)]
    out["bico_protrusao_sobre_anel_mm"] = round(float((c[0,2]-np.median(ring[:,2]))*1000),1)
    return out

res = {"base": {}, "titjob_domo": {}, "body010_titjob": {}, "disp_vs_fonte_mm": {},
       "driver_8poses_tipdist": {}, "custo": {}}
posed = {}
for name, path in FILES.items():
    Bb = hc.posed(path,'base','body.011_nova',helper_w=0.0)[0]
    caps_b = hc.posed(path,'base','areola_bico_autorado',helper_w=0.0)
    B = hc.posed(path,'titjob','body.011_nova',helper_w=1.0)[0]
    caps = hc.posed(path,'titjob','areola_bico_autorado',helper_w=1.0)
    prims010 = hc.posed(path,'titjob','body.010',helper_w=1.0)
    posed[name] = (Bb, caps_b, B, caps, prims010)
    res["base"][name] = base_metrics(Bb, caps_b)
    dm = dome_metrics(B, caps, path)
    dm["torpedo_pico_sobre_largura260"] = round(dm["pico_domo_mm"][2]/dm["largura_frontal_z260_mm"],3)
    res["titjob_domo"][name] = dm
    res["body010_titjob"][name] = body010_metrics(name, prims010, B)
    print(name, "base tipdist", res["base"][name]["tipdist_mm"], "pico", res["base"][name]["pico_z_mm"],
          "tit crease", dm["crease_p95_deg"], "torpedo", dm["torpedo_pico_sobre_largura260"],
          "exposto", res["body010_titjob"][name]["exposto_frontal_celulas"],
          "flips", res["body010_titjob"][name]["flips_zona"], flush=True)

for name, src_name in SRC_OF.items():
    Bb, caps_b, B, caps, p010 = posed[name]
    Bb0, caps_b0, B0, caps0, p010_0 = posed[src_name]
    def dmax(a,b): return round(float(np.linalg.norm(a-b,axis=1).max()*1000),3)
    def dmed(a,b): return round(float(np.median(np.linalg.norm(a-b,axis=1))*1000),3)
    head = hc.posed(FILES[name],'titjob','head.002',helper_w=1.0)
    head0 = hc.posed(FILES[src_name],'titjob','head.002',helper_w=1.0)
    res["disp_vs_fonte_mm"][name] = {
        "base_corpo_max": dmax(Bb,Bb0), "base_cap_max": max(dmax(a,b) for a,b in zip(caps_b,caps_b0)),
        "titjob_corpo_max": dmax(B,B0), "titjob_corpo_med": dmed(B,B0),
        "titjob_cap_max": max(dmax(a,b) for a,b in zip(caps,caps0)),
        "titjob_body010_max": max(dmax(a,b) for a,b in zip(p010,p010_0)),
        "cabeca_titjob_max": max(dmax(a,b) for a,b in zip(head,head0))}
    print(name, res["disp_vs_fonte_mm"][name], flush=True)

# driver 8 poses: helper w driver (titjob 1, outras 0 - tabela H11) tipdist
POSES = ["base","ride","amazon","blow","boner","ass","cum","titjob"]
for name in FILES:
    res["driver_8poses_tipdist"][name] = {}
    for pose in POSES:
        w = 1.0 if pose == "titjob" else 0.0
        caps = hc.posed(FILES[name], pose, 'areola_bico_autorado', helper_w=w)
        res["driver_8poses_tipdist"][name][pose] = {
            "helper_w_driver": w,
            "tipdist_mm": round(float(np.linalg.norm(caps[0][0]-caps[1][0])*1000),1)}
    print(name, {p: res["driver_8poses_tipdist"][name][p]["tipdist_mm"] for p in POSES}, flush=True)

for name, path in FILES.items():
    gg, buf = hc.load_raw(path)
    acc_ref = set()
    for mesh in gg['meshes']:
        for pr in mesh['primitives']:
            for v in pr.get('attributes',{}).values(): acc_ref.add(v)
            if 'indices' in pr: acc_ref.add(pr['indices'])
            for t in pr.get('targets',[]):
                for v in t.values(): acc_ref.add(v)
    for sk in gg.get('skins',[]):
        if 'inverseBindMatrices' in sk: acc_ref.add(sk['inverseBindMatrices'])
    for an in gg.get('animations',[]):
        for sm in an.get('samplers',[]): acc_ref.add(sm['input']); acc_ref.add(sm['output'])
    bv_ref = set()
    for i in acc_ref:
        a = gg['accessors'][i]
        if 'bufferView' in a: bv_ref.add(a['bufferView'])
        if 'sparse' in a:
            bv_ref.add(a['sparse']['indices']['bufferView']); bv_ref.add(a['sparse']['values']['bufferView'])
    for im in gg.get('images',[]):
        if 'bufferView' in im: bv_ref.add(im['bufferView'])
    res["custo"][name] = {"glb_bytes": path.stat().st_size,
        "accessors_orfaos": len(gg['accessors'])-len(acc_ref),
        "bufferViews_orfaos": len(gg['bufferViews'])-len(bv_ref)}
(hc.HERE/"medicoes_h12.json").write_text(json.dumps(res,indent=1,ensure_ascii=False))
print("done")
