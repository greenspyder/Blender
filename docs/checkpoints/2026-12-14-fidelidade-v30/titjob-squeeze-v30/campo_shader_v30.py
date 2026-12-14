#!/usr/bin/env python3
"""v30: equivalencia offline campo Python v29 x shader squeeze_v30.
- Lint de sintaxe offline do .gdshader (sem Godot: fila de render das
  prioridades ocupada; compilar no Godot fica p/ rodada de render).
- Constantes/uniforms extraidos do texto do shader e conferidos.
- Espelho float32 da semantica do shader comparado ao campo Python v29
  (indent_v29+extra_v29*0.7, strip_ao_v29) nos verts posados body.011
  (GLB v11, titjob_OH, morph->skinning) + grade aleatoria semeada.
- max_local/folga/clip PROVISORIOS (eixo v29 nao validado, sem claim
  de peca real). Dose/Q18/tdose nao decididos. Sem render."""
import hashlib, importlib.util, json, re
from pathlib import Path
import numpy as np

BASE = Path(__file__).resolve().parent
SCR = BASE.parent
CLAUSULA = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma "
            "pose/enquadramento do vídeo ou declarar sem equivalente direto; "
            "print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.")
spec = importlib.util.spec_from_file_location(
    "campo_v29", SCR/"titjob-squeeze-v29-2026-12-14/campo_v29.py")
v29 = importlib.util.module_from_spec(spec); spec.loader.exec_module(v29)

SH = (BASE/"squeeze_v30.gdshader").read_text()

def lint_shader():
    erros = []
    for a,b in [("{","}"),("(",")"),("[","]")]:
        if SH.count(a) != SH.count(b): erros.append(f"desbalanceado {a}{b}")
    for fn in ["indent_disp","squeeze_extra","strip_ao","disp_of","vertex","fragment"]:
        if not re.search(rf"\b{fn}\s*\(", SH): erros.append(f"funcao ausente {fn}")
    if not SH.startswith("shader_type spatial;"): erros.append("shader_type")
    # nao empilhar shelf/bulge/canal/contact_ao v25 sobre helper H16
    codigo = "\n".join(l for l in SH.splitlines() if not l.strip().startswith("//"))
    for proibido in ["shelf_amount","contact_ao","valley","crease","belly"]:
        if proibido in codigo: erros.append(f"termo proibido empilhado: {proibido}")
    # literais da receita v29 que tem de estar no texto do shader
    literais = ["0.0943","0.6478","0.2760","-0.0890","0.6553","0.2780",
      "0.010 * sgn","-0.070","-0.011","-0.022 * sgn","-0.050","0.004",
      "tanh(wp.x / 0.055)","smoothstep(0.140, 0.280, wp.z)","0.0085",
      "vec3(0.82, 1.22, 1.0)","d1 / 0.060","vec3(0.85, 1.25, 1.0)","d2 / 0.045",
      "vec3(-0.50 * th, 0.28, -0.82)","vec3(-0.32 * th, 0.48, -0.82)",
      "(d1 - 0.070) / 0.035","smoothstep(0.032, 0.060, dcap)",
      "vec3(-0.35 * th, 0.55, 0.76)","0.80 * g2","0.90 * ring",
      "ap.y + 0.020","ap.y + 0.120","ap.y - 0.220","ap.y - 0.100",
      "ap.y + 0.080","ap.y + 0.180","ap.y - 0.180","ap.y - 0.080",
      "smoothstep(0.040, 0.160, wp.z)",
      "-0.0018","0.5729","0.1651","0.0056","0.7875","0.1711",
      "dist / 0.090","ax / 0.180","smoothstep(0.500, 0.600, wp.y)",
      "smoothstep(0.820, 0.940, wp.y)","tanh(wp.x / 0.095)","0.008 * dose",
      "(ax - 0.054) / 0.060","(wp.y - 0.673) / 0.150","smoothstep(0.180, 0.320, wp.z)",
      "smoothstep(0.020, 0.075, ax)","(wp.y - 0.753) / 0.160",
      "(ax - 0.059) / 0.060","0.0075 * dose","ax / 0.170",
      "0.003 * dose * pil","0.0065 * dose * upil","0.016 * dose * pil","0.017 * dose * upil",
      "escala_extra = 0.7","0.6 * indent_amount","(ax - 0.032) / 0.026",
      "smoothstep(0.558, 0.638, wp.y)","smoothstep(0.818, 0.898, wp.y)",
      "smoothstep(0.100, 0.240, wp.z)"]
    faltando = [l for l in literais if l not in SH]
    if faltando: erros.append(f"literais ausentes: {faltando}")
    # gate estreito 120-210 (estoura 10.25) nao pode voltar
    if "0.120, 0.210" in SH: erros.append("gate estreito presente")
    return erros

def uniforms():
    out = {}
    for nome in ["apex_l","apex_r","axis_a","axis_b"]:
        m = re.search(rf"uniform vec3 {nome} = vec3\(([^)]+)\)", SH)
        out[nome] = [float(x) for x in m.group(1).split(",")]
    out["escala_extra"] = float(re.search(r"escala_extra = ([0-9.]+)", SH).group(1))
    return out

F = np.float32
def ss(a,b,x):
    t = np.clip((x-F(a))/(F(b)-F(a)),F(0),F(1)); return t*t*(F(3)-F(2)*t)
def shader_mirror(Vin, dose, amount, U):
    """Semantica do squeeze_v30.gdshader em float32 (GPU-like)."""
    V = Vin.astype(F); dose=F(dose)
    sgn = np.where(V[:,0]>=0,F(1),F(-1))
    ap = np.where((sgn>0)[:,None], np.array(U["apex_l"],F), np.array(U["apex_r"],F))
    palma = ap + np.stack([F(0.010)*sgn, np.full(len(V),F(-0.070)), np.full(len(V),F(-0.011))],1)
    dedos = ap + np.stack([F(-0.022)*sgn, np.full(len(V),F(-0.050)), np.full(len(V),F(0.004))],1)
    th = np.tanh(V[:,0]/F(0.055))*ss(0.140,0.280,V[:,2])
    mask = (1-ss(ap[:,1]+F(0.020),ap[:,1]+F(0.120),V[:,1]))*ss(0.040,0.160,V[:,2]) \
           *ss(ap[:,1]-F(0.220),ap[:,1]-F(0.100),V[:,1])
    d1 = np.linalg.norm((V-palma)*np.array([0.82,1.22,1.0],F),axis=1)
    g1 = np.exp(F(-0.5)*(d1/F(0.060))**2)
    d2 = np.linalg.norm((V-dedos)*np.array([0.85,1.25,1.0],F),axis=1)
    g2 = np.exp(F(-0.5)*(d2/F(0.045))**2)
    def nrm(a): return a/np.linalg.norm(a,axis=1,keepdims=True)
    in1 = nrm(np.stack([F(-0.50)*th,np.full(len(V),F(0.28)),np.full(len(V),F(-0.82))],1))
    in2 = nrm(np.stack([F(-0.32)*th,np.full(len(V),F(0.48)),np.full(len(V),F(-0.82))],1))
    ring = np.exp(F(-0.5)*((d1-F(0.070))/F(0.035))**2)
    dcap = np.linalg.norm(V[:,:2]-ap[:,:2],axis=1)
    mask_b = (1-ss(ap[:,1]+F(0.080),ap[:,1]+F(0.180),V[:,1]))*ss(0.040,0.160,V[:,2]) \
             *ss(ap[:,1]-F(0.180),ap[:,1]-F(0.080),V[:,1])*ss(0.032,0.060,dcap)
    outw = nrm(np.stack([F(-0.35)*th,np.full(len(V),F(0.55)),np.full(len(V),F(0.76))],1))
    depth = F(0.0085)*dose
    disp = mask[:,None]*depth*(g1[:,None]*in1+F(0.80)*g2[:,None]*in2) \
           + mask_b[:,None]*depth*F(0.90)*ring[:,None]*outw
    if dose > 0 and amount > 0:
        A0 = np.array(U["axis_a"],F); AB = np.array(U["axis_b"],F)-A0
        ax = np.abs(V[:,0])
        t = np.clip(((V-A0)@AB)/(AB@AB),F(0),F(1))
        dist = np.linalg.norm(V-(A0+t[:,None]*AB),axis=1)
        g = np.exp(F(-0.5)*(dist/F(0.090))**2)*np.clip(1-ax/F(0.180),F(0),F(1))
        g = g*ss(0.500,0.600,V[:,1])*(1-ss(0.820,0.940,V[:,1]))*ss(0.040,0.160,V[:,2])
        dx = -np.tanh(V[:,0]/F(0.095))*F(0.008)*dose*g*ss(0.140,0.280,V[:,2])
        pil = np.exp(F(-0.5)*((ax-F(0.054))/F(0.060))**2) \
              *np.exp(F(-0.5)*((V[:,1]-F(0.673))/F(0.150))**2)*ss(0.180,0.320,V[:,2])
        ugate = ss(0.020,0.075,ax)*ss(0.140,0.280,V[:,2])
        uy = np.exp(F(-0.5)*((V[:,1]-F(0.753))/F(0.160))**2)
        upil = np.exp(F(-0.5)*((ax-F(0.059))/F(0.060))**2)*uy*ugate
        udx = -np.tanh(V[:,0]/F(0.095))*F(0.0075)*dose*uy*ugate*np.clip(1-ax/F(0.170),F(0),F(1))
        disp = disp + F(U["escala_extra"])*np.stack(
            [dx+udx, F(0.003)*dose*pil+F(0.0065)*dose*upil,
             F(0.016)*dose*pil+F(0.017)*dose*upil],1)
    ax = np.abs(V[:,0])
    strip = F(0.6)*dose*np.exp(F(-0.5)*((ax-F(0.032))/F(0.026))**2) \
        *ss(0.558,0.638,V[:,1])*(1-ss(0.818,0.898,V[:,1]))*ss(0.100,0.240,V[:,2])
    return disp.astype(float), strip.astype(float)

def main():
    erros = lint_shader(); U = uniforms()
    assert not erros, erros
    pose = json.load(open(v29.V11/"proj/dicts931/titjob_OH.json"))
    w = v29.driver_weights(pose)
    w.update({"protoV3_volume":0.0,"protoV6_sulco":1.0,"helper_domo_titjob":1.0,"protoG_thigh":1.0})
    meshes,h,_ = v29.posed_meshes(v29.V11/"proj/v11_unificado.glb",pose,w)
    eixo,A0,B0 = v29.penis_axis(); AB = B0-A0
    # eixo do shader = eixo provisorio v29 arredondado a 0.1mm (uniform)
    eixo_diff_mm = [round(float(np.linalg.norm(np.array(U[k])-p)*1000),3)
                    for k,p in [("axis_a",A0),("axis_b",B0)]]
    Vb = [v for nm,v,wl,wr,e in meshes if nm.startswith("body.011")][0]
    Eb = [e for nm,v,wl,wr,e in meshes if nm.startswith("body.011")][0]
    rng = np.random.default_rng(30)
    grade = np.stack([rng.uniform(-0.16,0.16,20000),rng.uniform(0.40,0.95,20000),
                      rng.uniform(-0.05,0.35,20000)],1)
    equiv = {}
    for nome,V in [("verts_body011",Vb),("grade_aleatoria",grade)]:
        for dose,amount in [(0.0,1.0),(0.5,1.0),(1.0,1.0),(1.0,0.0)]:
            py = v29.indent_v29(V,dose) + v29.extra_v29(V,dose,amount,A0,AB,escala=0.7)
            sh,strip_sh = shader_mirror(V,dose,amount,U)
            strip_py = v29.strip_ao_v29(V,dose)
            equiv[f"{nome}_dose{dose}_amount{amount}"] = {
              "n": int(len(V)),
              "disp_diff_max_mm": round(float(np.abs(py-sh).max()*1000),5),
              "disp_diff_p99_mm": round(float(np.percentile(np.abs(py-sh),99)*1000),5),
              "strip_diff_max": round(float(np.abs(strip_py-strip_sh).max()),6)}
    # max_local / folga / clip provisorios com o espelho do shader
    def metricas(dose,r_mm):
        worst=0.0; fol=1e9; clip=0
        for nm,V,wl,wr,edges in meshes:
            disp = shader_mirror(V,dose,1.0,U)[0] if nm.startswith("body.011") else np.zeros_like(V)
            if len(edges):
                dd = np.linalg.norm(disp[edges[:,0]]-disp[edges[:,1]],axis=1)
                worst = max(worst,float(dd.max()))
            P = V+disp
            sel = (wl+wr>0.3)&(P[:,1]>0.56)&(P[:,1]<0.86)
            if sel.any():
                t = np.clip(((P[sel]-A0)@AB)/(AB@AB),0,1)
                d = np.linalg.norm(P[sel]-(A0+t[:,None]*AB),axis=1)-r_mm/1000.0
                fol = min(fol,float(d.min())); clip += int((d<0).sum())
        return {"max_local_mm": round(worst*1000,2),
                "folga_eixo_provisorio_mm": round(fol*1000,1),
                "clipping_verts": clip}
    # disp no vertice do apice body.011 (confere receita v29)
    disp1 = shader_mirror(Vb,1.0,1.0,U)[0]; apice = {}
    for sgn,lab in [(1,"L"),(-1,"R")]:
        m = (np.sign(Vb[:,0])==sgn)&(np.abs(Vb[:,0])>0.03)&(np.abs(Vb[:,0])<0.13) \
            &(Vb[:,1]>0.56)&(Vb[:,1]<0.80)
        i = np.where(m)[0][np.argmax(Vb[m,2])]
        apice[lab] = {"vert_mm": np.round(Vb[i]*1000,1).tolist(),
                      "disp_dose1_mm": np.round(disp1[i]*1000,1).tolist()}
    out = {"clausula": CLAUSULA,
      "metodo": "offline: lint sintaxe .gdshader + equivalencia float32 espelho shader x campo Python v29; SEM Godot/render (prioridades perna/bracos/maos/rosto/circulo + trio nao fechado por hash)",
      "shader_sha256": hashlib.sha256((BASE/"squeeze_v30.gdshader").read_bytes()).hexdigest(),
      "glb_v11_sha256": h, "dict": "titjob_OH",
      "lint_erros": erros, "uniforms_extraidos": U,
      "eixo_shader_vs_v29_diff_mm": eixo_diff_mm,
      "equivalencia": equiv,
      "apice_body011_shader": apice,
      "metricas_provisorias": {
        "dose1_r23.8": metricas(1.0,23.8), "dose0.5_r23.8": metricas(0.5,23.8),
        "dose0_r23.8": metricas(0.0,23.8), "dose1_r21": metricas(1.0,21.0),
        "nota": "max_local/folga/clip provisorios: eixo v29 nao validado em render titjob v11, sem claim de peca real; dose/Q18/tdose nao decididos"},
      "trio_estado_ao_conferir": v29.trio_estado(),
      "contrato": "shader so body.011 no frame titjob_OH; areola/bico pre-tL sem campo; trio fechar por hash -> re-medir indent palma/dedos reais frame H16 antes de empilhar GLB/decurl; render futuro sem roupa hide so dress_001*+panties_001*, body_010 visivel normativo/DIAG rotulado, V30 lado a lado mesma pose ou declarar sem equivalente direto, perfil, reimport/mtime, um Godot/projeto via /proc"}
    (BASE/"out").mkdir(exist_ok=True)
    json.dump(out,open(BASE/"out/metricas_v30.json","w"),indent=1,ensure_ascii=False)
    print(json.dumps(out,indent=1,ensure_ascii=False))

if __name__ == "__main__":
    main()
