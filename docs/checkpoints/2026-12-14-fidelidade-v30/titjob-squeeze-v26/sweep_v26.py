#!/usr/bin/env python3
"""v26 sweep: feathering tanh (close/udx/canal) + gates z largos c/ axshift
anti-clip, financiando dz/udx maiores p/ fechar canal superior, margem f0.
Replica parametrizada de medir_v26 (mesmas meshes/arestas/folga)."""
import itertools, json, numpy as np
from pathlib import Path
import medir_v26 as M
B=Path(__file__).parent
BASE=dict(close=0.008,pillow=0.016,dz=0.0135,dy=0.0055,udx=0.0058,cax=0.055,cy=0.805,sax=0.045,sy=0.120,
 zg=(0.12,0.21),pg=(0.14,0.22),axlo=0.030,tanh_close=0.060,tanh_canal=0.016,canal=0.006,depth=0.0085)
def extra(V,dose,amount,Ac,abc,p):
    if dose<=0 or amount<=0: return np.zeros_like(V)
    t=np.clip(((V-Ac)@abc)/(abc@abc),0,1); dist=np.linalg.norm(V-(Ac+t[:,None]*abc),axis=1)
    g=np.exp(-0.5*(dist/0.090)**2)*np.clip(1-np.abs(V[:,0])/0.18,0,1)
    g*=M.smoothstep(0.58,0.66,V[:,1])*(1-M.smoothstep(0.88,0.96,V[:,1]))*M.smoothstep(0.0,0.08,V[:,2])
    dx=-np.tanh(V[:,0]/p['tanh_close'])*p['close']*dose*g*M.smoothstep(0.12,0.21,V[:,2])
    ax=np.abs(V[:,0])
    pil=np.exp(-0.5*((ax-0.050)/0.045)**2)*np.exp(-0.5*((V[:,1]-0.735)/0.120)**2)*M.smoothstep(p['pg'][0],p['pg'][1],V[:,2])
    axmin=p['axlo']+(0.030-p['axlo'])*M.smoothstep(0.08,0.20,V[:,2])
    ugate=M.smoothstep(axmin,axmin+0.025,ax)*M.smoothstep(p['zg'][0],p['zg'][1],V[:,2])
    uy=np.exp(-0.5*((V[:,1]-p['cy'])/p['sy'])**2)
    upil=np.exp(-0.5*((ax-p['cax'])/p['sax'])**2)*uy*ugate
    ud=-np.tanh(V[:,0]/p['tanh_close'])*p['udx']*dose*uy*ugate*np.clip(1-ax/0.17,0,1)
    return np.stack([dx+ud,0.003*dose*pil+p['dy']*dose*upil,p['pillow']*dose*pil+p['dz']*dose*upil],1)
def indent(V,dose,p):
    ax=np.abs(V[:,0]); th=np.tanh(V[:,0]/0.055)*M.smoothstep(0.12,0.21,V[:,2])
    mask=(1-M.smoothstep(0.70,0.78,V[:,1]))*M.smoothstep(0.0,0.08,V[:,2])*M.smoothstep(0.46,0.58,V[:,1])
    d1=np.linalg.norm(np.stack([(ax-0.100)*0.82,(V[:,1]-0.640)*1.22,V[:,2]-0.195],1),axis=1)
    d2=np.linalg.norm(np.stack([(ax-0.068)*0.85,(V[:,1]-0.660)*1.25,V[:,2]-0.210],1),axis=1)
    g1=np.exp(-0.5*(d1/0.060)**2); g2=np.exp(-0.5*(d2/0.045)**2); depth=p['depth']*dose
    in1=np.stack([-0.50*th,np.full(len(V),0.28),np.full(len(V),-0.82)],1); in1/=np.linalg.norm(in1,axis=1,keepdims=True)
    in2=np.stack([-0.32*th,np.full(len(V),0.48),np.full(len(V),-0.82)],1); in2/=np.linalg.norm(in2,axis=1,keepdims=True)
    ring=np.exp(-0.5*((d1-0.070)/0.035)**2)
    dcap=np.linalg.norm(np.stack([ax-0.080,V[:,1]-0.717],1),axis=1)
    mask_b=(1-M.smoothstep(0.76,0.84,V[:,1]))*M.smoothstep(0.0,0.08,V[:,2])*M.smoothstep(0.50,0.60,V[:,1])*M.smoothstep(0.032,0.060,dcap)
    outw=np.stack([-0.35*th,np.full(len(V),0.55),np.full(len(V),0.76)],1); outw/=np.linalg.norm(outw,axis=1,keepdims=True)
    return mask[:,None]*depth*(g1[:,None]*in1+0.80*g2[:,None]*in2)+mask_b[:,None]*depth*0.90*ring[:,None]*outw
def ev(stroke,r,p,amount=None,ind=0.0):
    if amount is None: amount=min(1.22,max(0.55,1-0.15*(r-21)))
    off=M.AXIS*(stroke/1000.0); A=M.A0+off; ab=M.AB
    worst=0.0; fol=1e9; clip=0; canal_n=0
    for nm,V,wl,wr,edges in M.meshes:
        d=np.zeros_like(V)
        for w,org,sgn in [(wl,M.BL,-1),(wr,M.BR,1)]:
            d+=w[:,None]*amount*(np.array([sgn*0.009,0.002,0.007])+0.03*(V-org))
        t=np.clip(((V-A)@ab)/(ab@ab),0,1); dist=np.linalg.norm(V-(A+t[:,None]*ab),axis=1)
        g=np.exp(-0.5*(dist/0.052)**2)*np.clip(1-np.abs(V[:,0])/0.09,0,1)
        g*=M.smoothstep(0.60,0.68,V[:,1])*(1-M.smoothstep(0.90,0.98,V[:,1]))*M.smoothstep(0.0,0.08,V[:,2])
        if nm.startswith('body.011'):
            d[:,0]+=-np.tanh(V[:,0]/p['tanh_canal'])*p['canal']*g*amount
            d+=M.shelf_disp(V)*max(0.08,1-1.4*amount-0.5*ind)
            if ind: d+=indent(V,ind,p)+extra(V,ind,amount,A,ab,p)
            P=V+d; m=(P[:,1]>=0.76)&(P[:,1]<0.84)&(P[:,2]>0.15)
            canal_n=int((np.abs(P[m,0])<0.045).sum()) if m.any() else 0
        dd=np.linalg.norm(d[edges[:,0]]-d[edges[:,1]],axis=1)
        if len(dd): worst=max(worst,float(dd.max()))
        P=V+d; sel=(wl+wr>0.3)&(P[:,1]>0.64)&(P[:,1]<0.90)
        if sel.any():
            tt=np.clip(((P[sel]-A)@ab)/(ab@ab),0,1)
            dd2=np.linalg.norm(P[sel]-(A+tt[:,None]*ab),axis=1)-r/1000.0
            fol=min(fol,float(dd2.min())); clip+=int((dd2<0).sum())
    return {"max_local_mm":round(worst*1000,3),"folga_mm":round(fol*1000,2),"clipping":clip,"canal_sup_n_ax45":canal_n,"amount":round(amount,3)}
def states(p):
    return {"OFF":ev(0,21,p,amount=0.0),"CONTACT":ev(0,21,p,amount=0.0,ind=0.35),
     "D0":ev(0,21,p,amount=1.0),"D075":ev(0,21,p,amount=1.0,ind=0.75),"D1":ev(0,21,p,amount=1.0,ind=1.0),
     "f0":ev(-35,19,p,ind=1.0),"f025":ev(0,21,p,ind=0.9),"f05":ev(35,24,p,ind=0.55),"f075":ev(0,21,p,ind=0.9)}
print("v25base",states(BASE))
rows=[]
grid=[]
for tanh_close,tanh_canal in [(0.060,0.016),(0.080,0.016),(0.080,0.024),(0.100,0.024),(0.090,0.028)]:
 for dz,udx in [(0.0135,0.0058),(0.015,0.0065),(0.016,0.007),(0.017,0.0075)]:
  for zg,axlo in [((0.12,0.21),0.030),((0.10,0.22),0.055),((0.08,0.23),0.070)]:
   grid.append(dict(BASE,tanh_close=tanh_close,tanh_canal=tanh_canal,dz=dz,udx=udx,zg=zg,axlo=axlo,dy=0.006))
for p in grid:
    d1=ev(0,21,p,amount=1.0,ind=1.0); f0=ev(-35,19,p,ind=1.0)
    ok=d1["max_local_mm"]<=10 and f0["max_local_mm"]<=9.85 and d1["clipping"]==0 and f0["clipping"]==0 and d1["folga_mm"]>=1.0 and f0["folga_mm"]>=1.0
    print({k:p[k] for k in ("tanh_close","tanh_canal","dz","udx","zg","axlo")},"D1",d1,"f0",f0,"OK" if ok else "")
    if ok: rows.append({"params":{k:(list(v) if isinstance(v,tuple) else v) for k,v in p.items()},"D1":d1,"f0":f0})
rows.sort(key=lambda r:(-r["D1"]["canal_sup_n_ax45"],r["f0"]["max_local_mm"]))
(B/"out").mkdir(exist_ok=True)
(B/"out/sweep_v26.json").write_text(json.dumps({"base_v25":states(BASE),"ok":rows},indent=1))
print("OK",len(rows)); print(json.dumps(rows[:3],indent=1))
