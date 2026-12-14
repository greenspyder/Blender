from PIL import Image, ImageDraw, ImageFont
import os, json, hashlib, sys
ROOT = os.path.expanduser("~/workspace/scratch/boca-blow-v19-2026-12-14")
FINAL = sys.argv[1] if len(sys.argv) > 1 else "v19final_"
FLABEL = sys.argv[2] if len(sys.argv) > 2 else "V19F"
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
R, V, S = f"{ROOT}/renders", f"{ROOT}/v30", f"{ROOT}/sheets"
os.makedirs(S, exist_ok=True)
font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 22)
small = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 17)
def cell(path, w, h, label):
    c = Image.new("RGB", (w, h), (18, 18, 22))
    if os.path.exists(path):
        im = Image.open(path).convert("RGB"); im.thumbnail((w, h-30))
        c.paste(im, ((w-im.width)//2, 30+(h-30-im.height)//2))
    else:
        ImageDraw.Draw(c).text((6,40), "AUSENTE: "+os.path.basename(path), fill=(255,80,80), font=small)
    ImageDraw.Draw(c).text((6,4), label, fill=(255,255,120), font=small)
    return c
def sheet(rows, cols_w, row_h, title, out):
    W = sum(cols_w); H = 70+row_h*len(rows)
    im = Image.new("RGB",(W,H),(10,10,12)); d = ImageDraw.Draw(im)
    d.text((8,6), title, fill=(255,255,255), font=font)
    d.text((8,38), CLAUSE, fill=(255,220,120), font=small)
    for r,row in enumerate(rows):
        x=0
        for (path,label),w in zip(row,cols_w):
            im.paste(cell(path,w,row_h,label),(x,70+r*row_h)); x+=w
    im.save(f"{S}/{out}"); print(out, im.size)
phases=["1_antecipacao","2_contato","3_retirada_succao","4_bloqueio","5_limite"]
labels=["1 antecipacao","2 contato/selo","3 retirada/succao","4 bloqueio a=45mm","5 limite clamp"]
rows=[[(f"{R}/antes_v18final_depois_wide_2_contato.png","ANTES V18F wide contato (flutua, sem equiv. V30)"),
       (f"{R}/{FINAL}depois_wide_2_contato.png",f"{FLABEL} wide contato (chao/sombra staging, sem equiv. V30)"),
       (f"{R}/{FINAL}depois_wide3_2_contato.png",f"{FLABEL} wide3 contato conexao pelve (sem equiv. V30)"),
       (f"{V}/v30_t36.5.png","V30 t=36,5 close (sem equiv. wide)")],
      [(f"{R}/antes_v18final_depois_v30roll_5_limite.png","ANTES V18F v30roll limite (camera no corpo)"),
       (f"{R}/{FINAL}depois_v30roll_5_limite.png",f"{FLABEL} v30roll limite camera corrigida"),
       (f"{R}/{FINAL}depois_close2_2_contato.png",f"{FLABEL} close2 contato haste no anel"),
       (f"{V}/v30_t36.0.png","V30 t=36,0")],
      [(f"{R}/antes_v18final_depois_close2_5_limite.png","ANTES V18F close2 limite"),
       (f"{R}/{FINAL}depois_close2_5_limite.png",f"{FLABEL} close2 limite"),
       (f"{R}/{FINAL}diag_ringoff_close2_2_contato.png",f"DIAG separado {FLABEL} ring-off close2 contato"),
       (f"{V}/v30_t37.0.png","V30 t=37,0")]]
for ph,lb in zip(phases,labels):
    rows.append([(f"{R}/{FINAL}depois_wide3_{ph}.png",f"{FLABEL} wide3 {lb} (sem equiv. V30)"),
                 (f"{R}/{FINAL}depois_v30roll_{ph}.png",f"{FLABEL} v30roll {lb}"),
                 (f"{R}/{FINAL}depois_close2_{ph}.png",f"{FLABEL} close2 {lb}"),
                 (f"{V}/v30_t36.5.png","V30 t=36,5")])
sheet(rows,[560]*4,590,
 "BLOW v19 conexao peca-pelve wide3 + camera limite + max_local/colo | V18F x final x V30 | hide dress_001*+panties_001* (panties 0 ausente; body_010* mantido; DIAG ring-off separado)",
 "folha_blow_v19_v30.png")
def sha(p): return hashlib.sha256(open(p,'rb').read()).hexdigest() if os.path.exists(p) else None
v18=os.path.expanduser("~/workspace/scratch/boca-blow-v18-2026-12-14")
out={"clausula":CLAUSE,
 "base_v18":{"relatorio":sha(f"{v18}/RELATORIO.md"),"folha":sha(f"{v18}/sheets/folha_blow_v18_v30.png"),"manifesto":sha(f"{v18}/MANIFESTO.sha256"),"metricas":sha(f"{v18}/metricas.json"),"checkpoint":sha(f"{v18}/checkpoint.json"),"done":sha(f"{v18}/DONE")},
 "final_prefix":FINAL,"variantes":{}}
for name,log in [("V19DIAG","v19_diag.log"),("V19A","v19_A.log"),("V19B","v19_B.log"),("V19C","v19_C.log"),("V19FINAL","v19_final.log")]:
    path=f"{ROOT}/logs/{log}"
    if not os.path.exists(path): continue
    d={"diag":[],"fases":[],"solver":[]}
    for line in open(path,errors="ignore"):
        for tag,key in [("[diag] ","diag"),("[measure] ","fases"),("[solver-v11] ","solver")]:
            if line.startswith(tag):
                try: d[key].append(json.loads(line[len(tag):]))
                except Exception: pass
        if line.startswith(("[slit-","[proj","[anchor-v11]","[canal]","[quadro]","[solver-v11-final]","[hide]","[cand-v19]","[colo-rebirth-v14]","[mini-solver-v14]","[v19]","[piece-antes]","[piece-depois]","[bridge-v18]","[wide3-v19]","[ground-v19]","[lip-morph-v18]","[centerline-v18]")):
            d.setdefault("ancora",[]).append(line.strip())
    out["variantes"][name]=d
    print(name,"diag",len(d["diag"]),"fases",len(d["fases"]),"solver",len(d["solver"]))
json.dump(out,open(f"{ROOT}/metricas.json","w"),indent=1,ensure_ascii=False)
print("metricas.json ok")
