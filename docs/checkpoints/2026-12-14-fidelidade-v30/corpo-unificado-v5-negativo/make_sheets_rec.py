import json,hashlib
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFont
H=Path(__file__).resolve().parent; R=H/'renders'; S=H/'sheets'; S.mkdir(exist_ok=True)
V30D=Path.home()/'workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main'
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
POSES=['base','ride','blow','amazon','ass','boner','cum','titjob']
V30={'base':(None,'SEM equivalente direto'),'ride':('f_020.png','aprox ato2; enquadramento diferente'),'blow':('f_040.png','close rosto ato3 aprox; corpo sem equiv.'),'amazon':('f_077.png','aprox ato4 traseiro; enquadramento diferente'),'ass':('f_077.png','aprox f077; close sem mesmo enquadramento'),'boner':('f_020.png','SEM equivalente direto (ato2 so ref.)'),'cum':(None,'SEM equivalente direto'),'titjob':('f_083.png','PARCIAL FORTE f083/f080 close torso')}
def font(sz,b=False):
 try: return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{'-Bold' if b else ''}.ttf",sz)
 except: return ImageFont.load_default()
FB,F=font(20,True),font(16)
def thumb(p,w=360,h=480):
 im=Image.open(p).convert('RGB'); im.thumbnail((w,h)); o=Image.new('RGB',(w,h),(40,40,46)); o.paste(im,((w-im.width)//2,(h-im.height)//2)); return o
def sheet(rows,title,out):
 nc=max(len(r[1]) for r in rows); W=nc*360+10; Hh=78+len(rows)*510
 img=Image.new('RGB',(W,Hh),'white'); dr=ImageDraw.Draw(img); dr.text((10,8),title,font=FB,fill='black')
 sz=20
 while sz>5 and dr.textlength(CLAUSE,font=font(sz))>W-20: sz-=1
 dr.text((10,38),CLAUSE,font=font(sz),fill='darkred'); y=78
 for label,cells in rows:
  dr.text((10,y+4),label,font=F,fill='black')
  for i,(cap,p) in enumerate(cells):
   x=5+i*360
   if p and Path(p).exists(): img.paste(thumb(p,354,480),(x,y+28))
   else:
    dr.rectangle([x,y+28,x+354,y+508],fill=(60,60,66)); dr.text((x+12,y+268),'SEM EQUIVALENTE\nDIRETO V30',font=FB,fill='white')
   dr.text((x+4,y+484),cap,font=F,fill='yellow')
  y+=510
 img.save(S/out); print(out,hashlib.sha256((S/out).read_bytes()).hexdigest(),(S/out).stat().st_size)
rows=[]
for pose in POSES:
 fr,eq=V30[pose]; rows.append((f'{pose} frontal v5rec (57033150) | V30: {eq}',[(f'v5rec {pose} front',R/f'v5rec_{pose}_front.png'),(f'V30 {fr or ""}',(V30D/fr) if fr else None)]))
sheet(rows,'RECUPERACAO v5 frontal 8 poses x V30 (sem roupa normativo)','folha_frontal_8poses_rec.png')
rows=[]
for pose in POSES:
 fr,eq=V30[pose]; rows.append((f'{pose} perfil+rosto v5rec | V30: {eq}',[(f'v5rec {pose} profile',R/f'v5rec_{pose}_profile.png'),(f'v5rec {pose} face',R/f'v5rec_{pose}_face.png'),(f'V30 {fr or ""}',(V30D/fr) if fr else None)]))
sheet(rows,'RECUPERACAO v5 perfil + close rosto 8 poses x V30','folha_perfil_rosto_8poses_rec.png')
rows=[]
for pose in ['base','ass','ride']:
 fr,eq=V30[pose]; rows.append((f'{pose} pelve rear/below/rearwide v5rec (decal existente, NAO reaplicado) | V30: {eq}',[(f'v5rec {pose} rear',R/f'v5rec_{pose}_rear.png'),(f'v5rec {pose} below',R/f'v5rec_{pose}_below.png'),(f'v5rec {pose} rearwide',R/f'v5rec_{pose}_rearwide.png'),(f'V30 {fr or ""}',(V30D/fr) if fr else None)]))
sheet(rows,'RECUPERACAO v5 pelve-rear base/ass/ride x V30','folha_pelve_rear_rec.png')
rows=[('titjob torso v5rec G x titI x V30 f083 PARCIAL FORTE',[('v5rec titjob torso',R/'v5rec_titjob_torso.png'),('titI titjob torso',R/'titI_titjob_torso.png'),('V30 f_083',V30D/'f_083.png')]),
('titjob front/profile v5rec x V30 f080 aprox perfil/close',[('v5rec titjob front',R/'v5rec_titjob_front.png'),('v5rec titjob profile',R/'v5rec_titjob_profile.png'),('V30 f_080',V30D/'f_080.png')])]
sheet(rows,'RECUPERACAO v5 titjob x V30','folha_titjob_rec.png')
rows=[('DIAG body_010 oculto NAO normativo D2 pendente - base',[('DIAG base front',R/'diag_base_front.png'),('DIAG base profile',R/'diag_base_profile.png'),('DIAG base rearwide',R/'diag_base_rearwide.png')]),
('DIAG titjob/ass NAO normativo',[('DIAG titjob front',R/'diag_titjob_front.png'),('DIAG titjob torso',R/'diag_titjob_torso.png'),('DIAG ass rear',R/'diag_ass_rear.png'),('DIAG ass rearwide',R/'diag_ass_rearwide.png')])]
sheet(rows,'DIAG SEPARADO/ROTULADO body_010 oculto - NAO e validacao normativa, D2 nao decidida','folha_DIAG_separado_rec.png')
rows=[('dial protoV3_volume 1,0 x 1,3 base rearwide (nadega) SEM equiv V30',[('v5rec dial1,0 base rearwide',R/'v5rec_base_rearwide.png'),('dial13 base rearwide',R/'dial13_base_rearwide.png')]),
('dial ass rear/rearwide x V30 f077 aprox enquadramento diferente',[('v5rec ass rear',R/'v5rec_ass_rear.png'),('dial13 ass rear',R/'dial13_ass_rear.png'),('v5rec ass rearwide',R/'v5rec_ass_rearwide.png'),('dial13 ass rearwide',R/'dial13_ass_rearwide.png'),('V30 f_077 aprox',V30D/'f_077.png')]),
('dial base front/profile (cap/casaco) SEM equiv V30',[('v5rec base front',R/'v5rec_base_front.png'),('dial13 base front',R/'dial13_base_front.png'),('v5rec base profile',R/'v5rec_base_profile.png'),('dial13 base profile',R/'dial13_base_profile.png')])]
sheet(rows,'RECUPERACAO v5 dial domo 1,0x1,3 nadega/cap/casaco (sem decidir dial)','folha_dial_nadega_cap_rec.png')
# max_local imagem
def err(pa,pb):
 A=np.asarray(Image.open(pa).convert('RGB'),float)/255; B=np.asarray(Image.open(pb).convert('RGB'),float)/255
 E=np.abs(A-B).mean(2); bg=np.array([0.16,0.16,0.18]); fg=(np.abs(A-bg).max(2)>0.05)&(np.abs(B-bg).max(2)>0.05); return np.where(fg,E,0.0)
def ml(E):
 P=np.pad(E,((2,2),(2,2)),mode='edge'); I=np.pad(P.cumsum(0).cumsum(1),((1,0),(1,0)))
 S=(I[5:,5:]-I[:-5,5:]-I[5:,:-5]+I[:-5,:-5])/25.0
 return {'max_local':round(float(S.max()),4),'media_fg':round(float(E[E>0].mean()) if (E>0).any() else 0,4)}
pairs={'dial10_x_dial13_base_rearwide':('v5rec_base_rearwide.png','dial13_base_rearwide.png'),'dial10_x_dial13_ass_rear':('v5rec_ass_rear.png','dial13_ass_rear.png'),'dial10_x_dial13_ass_rearwide':('v5rec_ass_rearwide.png','dial13_ass_rearwide.png'),'dial10_x_dial13_base_front':('v5rec_base_front.png','dial13_base_front.png'),'normativo_x_DIAG_base_front':('v5rec_base_front.png','diag_base_front.png'),'normativo_x_DIAG_base_profile':('v5rec_base_profile.png','diag_base_profile.png'),'v5recG_x_titI_titjob_torso':('v5rec_titjob_torso.png','titI_titjob_torso.png')}
out={'gate':0.30,'clausula':CLAUSE,'nota':'max_local imagem mede mudanca entre renders, nao fidelidade V30; mudanca intencional concentrada nao e PASS','pares':{k:ml(err(R/a,R/b)) for k,(a,b) in pairs.items()}}
(H/'metricas_rec.json').write_text(json.dumps(out,indent=1,ensure_ascii=False)); print(json.dumps(out,indent=1))
