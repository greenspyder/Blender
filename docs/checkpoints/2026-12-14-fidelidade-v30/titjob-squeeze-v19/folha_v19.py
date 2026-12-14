#!/usr/bin/env python3
from PIL import Image, ImageDraw
from pathlib import Path
import numpy as np, json
B=Path(__file__).parent; R=B/"renders"; V18=B/"renders_v18ref"
panels=[
 ("V30 f083 (equiv parcial, sem squeeze direto)", B/"v30_f083_crop.png"),
 ("v18 SQUEEZE D1 close ref (polegar curto/grosso, x- plana)", V18/"v18_SQUEEZE_close.png"),
 ("v19 SQUEEZE D1.0 close sem roupa (polegar alongado/afino+fill simetrico)", R/"v19_SQUEEZE_close.png"),
 ("v19 SQUEEZE D0.75 close (Lucas julga dose)", R/"v19_SQUEEZE_D075_close.png"),
 ("v19 SQUEEZE D0 sem indent/AO", R/"v19_SQUEEZE_D0_close.png"),
 ("v18 SQUEEZE maos D1 ref", V18/"v18_SQUEEZE_maos.png"),
 ("v19 SQUEEZE maos D1 (polegar natural sobre domo)", R/"v19_SQUEEZE_maos.png"),
 ("v19 SQUEEZE maos D0.75", R/"v19_SQUEEZE_D075_maos.png"),
 ("v19 OFF close", R/"v19_OFF_close.png"),
 ("v19 CONTACT dose0.35", R/"v19_CONTACT_close.png"),
 ("v19 CICLO f0 baixo amount CAP1.22 dose1.0", R/"v19_CICLO_f0_baixo_close.png"),
 ("v18 CICLO f0 baixo ref", V18/"v18_CICLO_f0_baixo_close.png"),
 ("v19 CICLO f05 alto dose0.55", R/"v19_CICLO_f05_alto_close.png"),
 ("v19 DIAG perfil_close D1 (casaco nao escondido)", R/"v19_SQUEEZE_perfil_close.png"),
 ("v18 DIAG perfil_close D1 ref", V18/"v18_SQUEEZE_perfil_close.png"),
 ("v19 DIAG perfil_close D0.75", R/"v19_SQUEEZE_D075_perfil_close.png"),
 ("v19 DIAG perfil_close D0", R/"v19_SQUEEZE_D0_perfil_close.png"),
 ("v19 DIAG perfil_baixo_close D1", R/"v19_SQUEEZE_perfil_baixo_close.png"),
 ("v19 DIAG perfil_baixo_close D0.75", R/"v19_SQUEEZE_D075_perfil_baixo_close.png"),
 ("v19 SQUEEZE perfil inteiro", R/"v19_SQUEEZE_perfil.png"),
 ("v19 SQUEEZE frontal", R/"v19_SQUEEZE_frontal.png"),
 ("v19 SQUEEZE areola D1", R/"v19_SQUEEZE_areola.png"),
 ("v19 SQUEEZE areola D0.75", R/"v19_SQUEEZE_D075_areola.png"),
 ("v19 SQUEEZE rosto", R/"v19_SQUEEZE_rosto.png"),
 ("EQUIV OFF shader", R/"v19_EQUIV_OFF_SHADER_close.png"),
 ("EQUIV OFF cpu", R/"v19_EQUIV_OFF_CPU_close.png"),
 ("EQUIV SQUEEZE+indent shader", R/"v19_EQUIV_SQUEEZE_SHADER_close.png"),
 ("EQUIV SQUEEZE+indent cpu", R/"v19_EQUIV_SQUEEZE_CPU_close.png"),
 ("v19 OFF maos", R/"v19_OFF_maos.png"),
 ("v19 CONTACT maos", R/"v19_CONTACT_maos.png"),
]
COLS=3; W,H,LAB=560,700,30
rows=(len(panels)+COLS-1)//COLS
sheet=Image.new("RGB",(W*COLS,(H+LAB)*rows),(20,20,22))
d=ImageDraw.Draw(sheet)
for i,(lab,path) in enumerate(panels):
    x,y=(i%COLS)*W,(i//COLS)*(H+LAB)
    im=Image.open(path).convert("RGB"); im.thumbnail((W,H))
    sheet.paste(im,(x+(W-im.width)//2,y+LAB+(H-im.height)//2))
    d.text((x+8,y+8),lab,fill=(255,255,255))
out=B/"folha_v19_V30_v18_OFF_CONTACT_SQUEEZE_D0_D075_D1_MAOS_PERFILDIAG_CICLOCAP_grade.png"
sheet.save(out); print(out,sheet.size)
def pixdiff(pa,pb):
    a=np.asarray(Image.open(pa).convert("RGB"),dtype=float); b=np.asarray(Image.open(pb).convert("RGB"),dtype=float)
    dd=np.abs(a-b)
    return {"mean_abs_diff":round(float(dd.mean()),4),"max_abs_diff":int(dd.max()),
            "pixels_diff_gt10_pct":round(float((dd.max(axis=2)>10).mean()*100),4)}
def roi_darkening(pa,pb,box):
    a=np.asarray(Image.open(pa).convert("RGB"),dtype=float); b=np.asarray(Image.open(pb).convert("RGB"),dtype=float)
    x0,y0,x1,y1=box
    la=a[y0:y1,x0:x1].mean(axis=2); lb=b[y0:y1,x0:x1].mean(axis=2)
    return {"darkening_mean_255":round(float((la-lb).mean()),3),
            "pixels_darkened_gt10_pct":round(float(((la-lb)>10).mean()*100),3),"roi_xyxy":box}
res={}
res["rosto_OFF_vs_SQUEEZE"]=pixdiff(R/"v19_OFF_rosto.png",R/"v19_SQUEEZE_rosto.png")
res["equiv_cpu_x_shader_pixel"]={
 "OFF":pixdiff(R/"v19_EQUIV_OFF_SHADER_close.png",R/"v19_EQUIV_OFF_CPU_close.png"),
 "SQUEEZE":pixdiff(R/"v19_EQUIV_SQUEEZE_SHADER_close.png",R/"v19_EQUIV_SQUEEZE_CPU_close.png"),
 "nota":"body.011 posed LBS SUBDIVIDIDA midpoint 1 nivel DIAG; debug_encode AO fora; shader v19 byte-identico v18/v17 indent dose1"}
def dark_hand_px(path):
    im=np.asarray(Image.open(path).convert("RGB"),dtype=float)/255.0
    h,w,_=im.shape; r,g,bl=im[:,:,0],im[:,:,1],im[:,:,2]
    mask=(r>0.10)&(r<0.55)&(g<r*0.85)&(bl<g*1.05)&(r-bl>0.05)
    yy,xx=np.mgrid[0:h,0:w]
    region=(yy>h*0.45)&(np.abs(xx/w-0.5)>0.09)
    return {"esq_img_px":int((mask&region&(xx<w/2)).sum()),"dir_img_px":int((mask&region&(xx>=w/2)).sum()),
            "total_px":int((mask&region).sum())}
res["oclusao_mao_dele_close_inferior"]={
 "v18_SQUEEZE_D1_ref":dark_hand_px(V18/"v18_SQUEEZE_close.png"),
 "v19_CONTACT":dark_hand_px(R/"v19_CONTACT_close.png"),
 "v19_SQUEEZE_D0":dark_hand_px(R/"v19_SQUEEZE_D0_close.png"),
 "v19_SQUEEZE_D075":dark_hand_px(R/"v19_SQUEEZE_D075_close.png"),
 "v19_SQUEEZE_D1":dark_hand_px(R/"v19_SQUEEZE_close.png"),
 "nota":"marrom escuro fora faixa central metade inferior; esq_img=x- dir_img=x+; simetria = razao esq/dir perto de 1"}
for k in ["v18_SQUEEZE_D1_ref","v19_SQUEEZE_D1","v19_SQUEEZE_D075"]:
    e=res["oclusao_mao_dele_close_inferior"][k]
    e["razao_esq_sobre_dir"]=round(e["esq_img_px"]/max(1,e["dir_img_px"]),3)
res["close_D0_vs_D075_pixdiff"]=pixdiff(R/"v19_SQUEEZE_D0_close.png",R/"v19_SQUEEZE_D075_close.png")
res["close_D0_vs_D1_pixdiff"]=pixdiff(R/"v19_SQUEEZE_D0_close.png",R/"v19_SQUEEZE_close.png")
res["close_v18D1_vs_v19D1_pixdiff"]=pixdiff(V18/"v18_SQUEEZE_close.png",R/"v19_SQUEEZE_close.png")
res["maos_v18D1_vs_v19D1_pixdiff"]=pixdiff(V18/"v18_SQUEEZE_maos.png",R/"v19_SQUEEZE_maos.png")
for tag,d0,d1 in [("v19",R/"v19_SQUEEZE_D0_close.png",R/"v19_SQUEEZE_close.png"),
                  ("v18ref",V18/"v18_SQUEEZE_D0_close.png",V18/"v18_SQUEEZE_close.png")]:
    lat_l=roi_darkening(d0,d1,(40,420,130,620)); lat_r=roi_darkening(d0,d1,(590,420,680,620))
    edge_l=roi_darkening(d0,d1,(150,500,260,640)); edge_r=roi_darkening(d0,d1,(460,500,570,640))
    res[f"ao_lateral_limpeza_{tag}"]={"lateral_externa_esq":lat_l,"lateral_externa_dir":lat_r,
      "borda_contato_esq":edge_l,"borda_contato_dir":edge_r,
      "lateral_media":round((lat_l["darkening_mean_255"]+lat_r["darkening_mean_255"])/2,3),
      "borda_media":round((edge_l["darkening_mean_255"]+edge_r["darkening_mean_255"])/2,3),
      "razao_lateral_sobre_borda":round(((lat_l["darkening_mean_255"]+lat_r["darkening_mean_255"])/2)/
        max(0.001,(edge_l["darkening_mean_255"]+edge_r["darkening_mean_255"])/2),3)}
res["perfil_diag_D0_vs_D1_pixdiff"]={
 "perfil_close":pixdiff(R/"v19_SQUEEZE_D0_perfil_close.png",R/"v19_SQUEEZE_perfil_close.png"),
 "perfil_baixo_close":pixdiff(R/"v19_SQUEEZE_D0_perfil_baixo_close.png",R/"v19_SQUEEZE_perfil_baixo_close.png"),
 "nota":"diagnostico apertado; body_010 nao escondido, so borda do quadro"}
res["ciclo_f0_v18_vs_v19_pixdiff"]=pixdiff(V18/"v18_CICLO_f0_baixo_close.png",R/"v19_CICLO_f0_baixo_close.png")

def lum_maos(path):
    im=np.asarray(Image.open(path).convert("RGB"),dtype=float); h,w,_=im.shape
    m=(im[:,:,0]>50)&(im[:,:,0]<185)&(im[:,:,1]<120)&(im[:,:,2]<100)&(im[:,:,0]>im[:,:,1]+15)
    yy=np.zeros_like(m); yy[int(h*.35):int(h*.85),:]=True; m&=yy
    out={}
    for name,sl in [("esq_xminus",slice(0,w//2)),("dir_xplus",slice(w//2,w))]:
        mm=m[:,sl]; lumv=im[:,sl].mean(axis=2)[mm]
        out[name]={"n":int(mm.sum()),"lum_media":round(float(lumv.mean()),2),
                   "iqr":round(float(np.percentile(lumv,75)-np.percentile(lumv,25)),2)}
    out["razao_lum_esq_dir"]=round(out["esq_xminus"]["lum_media"]/out["dir_xplus"]["lum_media"],3)
    out["razao_iqr_esq_dir"]=round(out["esq_xminus"]["iqr"]/max(0.01,out["dir_xplus"]["iqr"]),3)
    out["razao_n_esq_dir"]=round(out["esq_xminus"]["n"]/max(1,out["dir_xplus"]["n"]),3)
    return out
res["luminancia_maos_close"]={"v18ref":lum_maos(V18/"v18_SQUEEZE_close.png"),"v19_D1":lum_maos(R/"v19_SQUEEZE_close.png"),
 "v19_D075":lum_maos(R/"v19_SQUEEZE_D075_close.png"),"nota":"marrom mao y35-85%; razao perto de 1 = leitura igual L/R"}
res["luminancia_maos_maos"]={"v18ref":lum_maos(V18/"v18_SQUEEZE_maos.png"),"v19_D1":lum_maos(R/"v19_SQUEEZE_maos.png")}
print(json.dumps(res,indent=1,ensure_ascii=False))
(B/"rosto_oclusao.json").write_text(json.dumps(res,indent=1,ensure_ascii=False))
