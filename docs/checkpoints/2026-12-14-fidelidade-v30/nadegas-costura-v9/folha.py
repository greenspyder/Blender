from PIL import Image, ImageDraw
import hashlib, os
import numpy as np
OUT="/home/hatch/workspace/scratch/nadegas-costura-v9-2026-12-14/out"
V7="/home/hatch/workspace/scratch/nadegas-costura-v7-2026-12-14/out"
V8="/home/hatch/workspace/scratch/nadegas-costura-v8-2026-12-14/out"
V2="/home/hatch/workspace/scratch/nadegas-costura-separavel-proto-2026-12-13/out"
V30="/home/hatch/workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main/f_077.png"
cells=[("V30 f077 dois domos redondos (SEM equivalente enquadramento)",V30),("ass V9 fairA close sem roupa",f"{OUT}/ass_ablfairA_close.png"),("ass V9 fairB close sem roupa",f"{OUT}/ass_ablfairB_close.png"),("ass V9 var2 flap forte close sem roupa",f"{OUT}/ass_ablvar2_close.png")]
for pose in ["ass","ride"]:
    for view in ["costas","close","perfil"]:
        cells.append((f"{pose} V8 d55 {view} sem roupa",f"{V8}/{pose}_v8_{view}.png"))
        cells.append((f"{pose} V9 d55 {view} sem roupa subdiv",f"{OUT}/{pose}_v9_{view}.png"))
    cells.append((f"{pose} V9 d40 close sweep",f"{OUT}/{pose}_v9d40_close.png"))
    cells.append((f"{pose} V9 d70 close sweep",f"{OUT}/{pose}_v9d70_close.png"))
    cells.append((f"{pose} V8 DIAG close (body_010 oculto, so diag)",f"{V8}/{pose}_v8_diag_close.png"))
    cells.append((f"{pose} V9 DIAG perfil (body_010 oculto, so diag)",f"{OUT}/{pose}_v9_diag_perfil.png"))
    cells.append((f"{pose} V9 DIAG close (body_010 oculto, so diag)",f"{OUT}/{pose}_v9_diag_close.png"))
    cells.append((f"{pose} V9base blend0 fechado costas",f"{OUT}/{pose}_v9base_costas.png"))
    cells.append((f"{pose} V9base blend0 fechado rosto",f"{OUT}/{pose}_v9base_rosto.png"))
    cells.append((f"{pose} ANTES rosto",f"{V2}/{pose}_antes_rosto.png"))
    cells.append((f"{pose} V9 rosto regressao",f"{OUT}/{pose}_v9_rosto.png"))
W=440; imgs=[]
for label,p in cells:
    if not os.path.exists(p): print("missing",p); continue
    im=Image.open(p).convert("RGB"); im.thumbnail((W,W)); imgs.append((label,im))
cols=4; rh=max(i.height for _,i in imgs)+26; nrow=(len(imgs)+cols-1)//cols
sheet=Image.new("RGB",(cols*W,nrow*rh),(18,18,18)); d=ImageDraw.Draw(sheet)
for k,(label,im) in enumerate(imgs):
    x,y=(k%cols)*W,(k//cols)*rh; sheet.paste(im,(x,y+26)); d.text((x+6,y+7),label,fill=(255,255,120))
path=f"{OUT}/folha_costura_v9.png"; sheet.save(path)
print(path,sheet.size,hashlib.sha256(open(path,'rb').read()).hexdigest())
for pose in ["ass","ride"]:
    a=np.asarray(Image.open(f"{V2}/{pose}_antes_rosto.png").convert("RGB"),dtype=int)
    b=np.asarray(Image.open(f"{OUT}/{pose}_v9_rosto.png").convert("RGB"),dtype=int)
    print(pose,"rosto antes x v9 diff max",np.abs(a-b).max(),"mean",round(float(np.abs(a-b).mean()),4))
    a=np.asarray(Image.open(f"{V2}/{pose}_antes_costas.png").convert("RGB"),dtype=int)
    b=np.asarray(Image.open(f"{OUT}/{pose}_v9base_costas.png").convert("RGB"),dtype=int)
    print(pose,"costas antes x v9base(blend0) diff max",np.abs(a-b).max(),"mean",round(float(np.abs(a-b).mean()),4),
          "frac>8",round(float((np.abs(a-b).max(2)>8).mean()),4))
    a=np.asarray(Image.open(f"{V8}/{pose}_v8_close.png").convert("RGB"),dtype=int)
    b=np.asarray(Image.open(f"{OUT}/{pose}_v9_close.png").convert("RGB"),dtype=int)
    print(pose,"close v8 x v9 diff mean",round(float(np.abs(a-b).mean()),4),
          "frac>8",round(float((np.abs(a-b).max(2)>8).mean()),4))
def dark(path,box):
    a=np.asarray(Image.open(path).convert("L"),dtype=int)
    x0,y0,x1,y1=box; return int((a[y0:y1,x0:x1]<40).sum())
for tag,p in [("v8",f"{V8}/ride_v8_close.png"),("v9",f"{OUT}/ride_v9_close.png")]:
    if os.path.exists(p): print("espinho darkpx caixa(420,30,560,210)",tag,dark(p,(420,30,560,210)))
