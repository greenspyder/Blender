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
 fr,eq=V30[pose]; rows.append((f'{pose} frontal v8 x v7 | V30: {eq}',[(f'v8 {pose} front',R/f'v8_{pose}_front.png'),(f'v7 {pose} front',H.parent/'corpo-unificado-v7-2026-12-14/renders'/f'v7_{pose}_front.png'),(f'V30 {fr or ""}',(V30D/fr) if fr else None)]))
sheet(rows,'CORPO UNIFICADO v8 frontal 8 poses x v7 x V30','folha_frontal_8poses_v8.png')
rows=[]
for pose in POSES:
 fr,eq=V30[pose]; rows.append((f'{pose} perfil+rosto v8 | V30: {eq}',[(f'v8 {pose} profile',R/f'v8_{pose}_profile.png'),(f'v8 {pose} face',R/f'v8_{pose}_face.png'),(f'V30 {fr or ""}',(V30D/fr) if fr else None)]))
sheet(rows,'CORPO UNIFICADO v8 perfil + close rosto 8 poses x V30','folha_perfil_rosto_8poses_v8.png')
rows=[]
for pose in ['base','ass','ride']:
 fr,eq=V30[pose]; rows.append((f'{pose} pelve rear/below/rearwide v8 (decal existente, NAO reaplicado) | V30: {eq}',[(f'v8 {pose} rear',R/f'v8_{pose}_rear.png'),(f'v8 {pose} rearwide',R/f'v8_{pose}_rearwide.png'),(f'v7 {pose} rearwide',H.parent/'corpo-unificado-v7-2026-12-14/renders'/f'v7_{pose}_rearwide.png'),(f'V30 {fr or ""}',(V30D/fr) if fr else None)]))
sheet(rows,'CORPO UNIFICADO v8 pelve-rear base/ass/ride x v7 x V30','folha_pelve_rear_v8.png')
rows=[('titjob torso v8 OH provisorio x OJ (H/J NAO decidido) x V30 f083 PARCIAL FORTE',[('v8 titjob torso OH',R/'v8_titjob_torso.png'),('v8 titjob torso OJ',R/'oj_titjob_torso.png'),('V30 f_083',V30D/'f_083.png')]),
('titjob front v8 OH x OJ x v7 ISO x V30 f080 aprox',[('v8 titjob front OH',R/'v8_titjob_front.png'),('v8 titjob front OJ',R/'oj_titjob_front.png'),('v7 titjob front',H.parent/'corpo-unificado-v7-2026-12-14/renders/v7_titjob_front.png'),('V30 f_080',V30D/'f_080.png')]),
('titjob profile v8 OH x OJ x V30 f080 aprox perfil/close',[('v8 titjob profile OH',R/'v8_titjob_profile.png'),('v8 titjob profile OJ',R/'oj_titjob_profile.png'),('V30 f_080',V30D/'f_080.png')])]
sheet(rows,'CORPO UNIFICADO v8 titjob bracos/pernas x V30','folha_titjob_v8.png')
rows=[('DIAG body_010 oculto NAO normativo D2 pendente - base',[('DIAG base front',R/'diag_base_front.png'),('DIAG base profile',R/'diag_base_profile.png'),('DIAG base rearwide',R/'diag_base_rearwide.png')]),
('DIAG titjob/ass NAO normativo',[('DIAG titjob front',R/'diag_titjob_front.png'),('DIAG titjob torso',R/'diag_titjob_torso.png'),('DIAG ass rear',R/'diag_ass_rear.png'),('DIAG ass rearwide',R/'diag_ass_rearwide.png')])]
sheet(rows,'DIAG SEPARADO/ROTULADO body_010 oculto - NAO e validacao normativa, D2 nao decidida','folha_DIAG_separado_v8.png')
# max_local imagem
def err(pa,pb):
 A=np.asarray(Image.open(pa).convert('RGB'),float)/255; B=np.asarray(Image.open(pb).convert('RGB'),float)/255
 E=np.abs(A-B).mean(2); bg=np.array([0.16,0.16,0.18]); fg=(np.abs(A-bg).max(2)>0.05)&(np.abs(B-bg).max(2)>0.05); return np.where(fg,E,0.0)
def ml(E):
 P=np.pad(E,((2,2),(2,2)),mode='edge'); I=np.pad(P.cumsum(0).cumsum(1),((1,0),(1,0)))
 S=(I[5:,5:]-I[:-5,5:]-I[5:,:-5]+I[:-5,:-5])/25.0
 return {'max_local':round(float(S.max()),4),'media_fg':round(float(E[E>0].mean()) if (E>0).any() else 0,4)}
V7R=H.parent/'corpo-unificado-v7-2026-12-14/renders'
pairs={'v8_x_v7_diag_titjob_torso':(V7R/'diag_titjob_torso.png','diag_titjob_torso.png'),'v8_x_v7_diag_base_rearwide':(V7R/'diag_base_rearwide.png','diag_base_rearwide.png'),'v8_x_v7_titjob_front':(V7R/'v7_titjob_front.png','v8_titjob_front.png'),'v8_x_v7_base_front':(V7R/'v7_base_front.png','v8_base_front.png'),'v8_x_v7_base_rearwide':(V7R/'v7_base_rearwide.png','v8_base_rearwide.png'),'v8_x_v7_ass_rear':(V7R/'v7_ass_rear.png','v8_ass_rear.png'),'v8_x_v7_amazon_front':(V7R/'v7_amazon_front.png','v8_amazon_front.png'),'v8_x_v7_ride_face':(V7R/'v7_ride_face.png','v8_ride_face.png'),'v8OH_x_v7OH_titjob_torso':(V7R/'v7_titjob_torso.png','v8_titjob_torso.png'),'normativo_x_DIAG_base_front':('v8_base_front.png','diag_base_front.png'),'normativo_x_DIAG_base_profile':('v8_base_profile.png','diag_base_profile.png')}
out={'gate':0.30,'clausula':CLAUSE,'nota':'max_local imagem mede mudanca entre renders, nao fidelidade V30; mudanca intencional concentrada nao e PASS','pares':{k:ml(err(a if Path(a).is_absolute() else R/a,R/b)) for k,(a,b) in pairs.items()}}
(H/'metricas.json').write_text(json.dumps(out,indent=1,ensure_ascii=False)); print(json.dumps(out,indent=1))
