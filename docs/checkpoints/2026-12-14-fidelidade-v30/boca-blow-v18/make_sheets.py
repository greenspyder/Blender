from PIL import Image, ImageDraw, ImageFont
import os, json, hashlib, sys
ROOT = os.path.expanduser("~/workspace/scratch/boca-blow-v18-2026-12-14")
FINAL = sys.argv[1] if len(sys.argv) > 1 else "v18final_"
FLABEL = sys.argv[2] if len(sys.argv) > 2 else "V18F"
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
rows=[[(f"{R}/antes_v17final_depois_close2_2_contato.png","ANTES V17F close2 contato (haste esquerda do anel)"),
       (f"{R}/{FINAL}depois_close2_2_contato.png",f"{FLABEL} close2 contato"),
       (f"{R}/{FINAL}diag_ringoff_close2_2_contato.png",f"DIAG separado {FLABEL} ring-off close2 contato"),
       (f"{V}/v30_t36.0.png","V30 t=36,0")],
      [(f"{R}/antes_v17final_depois_close2_5_limite.png","ANTES V17F close2 limite"),
       (f"{R}/{FINAL}depois_close2_5_limite.png",f"{FLABEL} close2 limite"),
       (f"{R}/{FINAL}depois_v30roll_2_contato.png",f"{FLABEL} v30roll contato"),
       (f"{V}/v30_t36.5.png","V30 t=36,5 close (sem equiv. wide)")],
      [(f"{R}/antes_v17final_depois_wide_2_contato.png","ANTES V17F wide contato (sem equiv. V30)"),
       (f"{R}/{FINAL}depois_wide_2_contato.png",f"{FLABEL} wide contato (sem equiv. V30)"),
       (f"{R}/{FINAL}depois_wide2_2_contato.png",f"{FLABEL} wide2 contato (sem equiv. V30)"),
       (f"{V}/v30_t37.0.png","V30 t=37,0")]]
for ph,lb in zip(phases,labels):
    rows.append([(f"{R}/{FINAL}depois_wide_{ph}.png",f"{FLABEL} wide {lb} (sem equiv. V30)"),
                 (f"{R}/{FINAL}depois_v30roll_{ph}.png",f"{FLABEL} v30roll {lb}"),
                 (f"{R}/{FINAL}depois_close2_{ph}.png",f"{FLABEL} close2 {lb}"),
                 (f"{V}/v30_t36.5.png","V30 t=36,5")])
sheet(rows,[560]*4,590,
 "BLOW v18 haste sobre anel (centerline+staging) + hug maioria + conexao pelve dele | V17F x final x V30 | hide dress_001*+panties_001* (panties 0 ausente; body_010* mantido; DIAG ring-off separado)",
 "folha_blow_v18_v30.png")
def sha(p): return hashlib.sha256(open(p,'rb').read()).hexdigest() if os.path.exists(p) else None
v17=os.path.expanduser("~/workspace/scratch/boca-blow-v17-2026-12-14")
out={"clausula":CLAUSE,
 "base_v17":{"relatorio":sha(f"{v17}/RELATORIO.md"),"folha":sha(f"{v17}/sheets/folha_blow_v17_v30.png"),"manifesto":sha(f"{v17}/MANIFESTO.sha256")},
 "final_prefix":FINAL,"variantes":{}}
for name,log in [("V18DIAG","v18_diag.log"),("V18A","v18_A.log"),("V18B","v18_B.log"),("V18C","v18_C.log"),("V18D","v18_D.log"),("V18FINAL","v18_final.log")]:
    path=f"{ROOT}/logs/{log}"
    if not os.path.exists(path): continue
    d={"diag":[],"fases":[],"solver":[]}
    for line in open(path,errors="ignore"):
        for tag,key in [("[diag] ","diag"),("[measure] ","fases"),("[solver-v11] ","solver")]:
            if line.startswith(tag):
                try: d[key].append(json.loads(line[len(tag):]))
                except Exception: pass
        if line.startswith(("[slit-","[proj","[anchor-v11]","[canal]","[quadro]","[solver-v11-final]","[hide]","[cand-v18]","[colo-rebirth-v14]","[mini-solver-v14]","[v18]","[piece-antes]","[piece-depois]","[bridge-v18]")):
            d.setdefault("ancora",[]).append(line.strip())
    out["variantes"][name]=d
    print(name,"diag",len(d["diag"]),"fases",len(d["fases"]),"solver",len(d["solver"]))
json.dump(out,open(f"{ROOT}/metricas.json","w"),indent=1,ensure_ascii=False)
print("metricas.json ok")
