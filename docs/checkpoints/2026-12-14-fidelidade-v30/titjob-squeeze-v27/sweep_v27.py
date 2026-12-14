#!/usr/bin/env python3
"""v27 sweep canal topo + feather; portao max_local<=10 clip0 folga>=1."""
import json, itertools, medir_v27 as M
import numpy as np
def canal_sup(dose=1.0):
    # min|x| body.011 y760-820 z>150 apos campo completo D1 (replica eval)
    for nm,V,wl,wr,e in M.meshes:
        if not nm.startswith('body.011'): continue
        disp=np.zeros_like(V)
        for w,org,sgn in [(wl,M.BL,-1),(wr,M.BR,1)]:
            disp+=w[:,None]*1.0*(np.array([sgn*0.009,0.002,0.007])+0.03*(V-org))
        t=np.clip(((V-M.A0)@M.AB)/(M.AB@M.AB),0,1); dist=np.linalg.norm(V-(M.A0+t[:,None]*M.AB),axis=1)
        g=np.exp(-0.5*(dist/0.052)**2)*np.clip(1-np.abs(V[:,0])/0.09,0,1)*M.smoothstep(0.60,0.68,V[:,1])*(1-M.smoothstep(0.90,0.98,V[:,1]))*M.smoothstep(0.0,0.08,V[:,2])
        disp[:,0]+=-np.tanh(V[:,0]/0.016)*0.006*g
        disp+=M.shelf_disp(V)*max(0.08,1-1.4-0.5*dose)
        if dose: disp+=M.indent_disp(V,dose)+M.squeeze_extra(V,dose,1.0,M.A0,M.AB)
        P=V+disp; m=(P[:,1]>0.76)&(P[:,1]<0.82)&(P[:,2]>0.15)
        return round(float(np.abs(P[m,0]).min())*1000,1)
res=[]
for udx,udz,udy,tanh,uax,ucy in [
 (0.0070,0.016,0.006,0.080,(0.030,0.055),0.805),
 (0.0080,0.017,0.0065,0.095,(0.024,0.048),0.815),
 (0.0085,0.018,0.007,0.095,(0.024,0.048),0.815),
 (0.0090,0.018,0.007,0.110,(0.020,0.045),0.820),
 (0.0080,0.017,0.0065,0.110,(0.024,0.048),0.815),
 (0.0075,0.0165,0.006,0.095,(0.026,0.050),0.810)]:
    M.UDX,M.UDZ,M.UDY,M.UTANH,M.UAX0,M.UAX1,M.UCY=udx,udz,udy,tanh,uax[0],uax[1],ucy
    st={k:M.eval_cycle(s,r,amount=a,indent=d) for k,s,r,a,d in
        [("D1",0,21,1.0,1.0),("f0",-35,19,1.22,1.0),("f05",35,24,0.55,0.55),("OFF",0,21,0.0,0.0)]}
    row={"udx":udx*1000,"udz":udz*1000,"udy":udy*1000,"tanh":tanh*1000,"uax":uax,"ucy":ucy,
         "canal_sup_min_ax_mm":canal_sup(),"canal_sup_OFF_mm":canal_sup(0.0),
         **{k:{"max":v["max_local_mm"],"folga":v["folga_mm"],"clip":v["clipping_verts"]} for k,v in st.items()}}
    res.append(row); print(json.dumps(row))
json.dump(res,open("out/sweep_v27.json","w"),indent=1)
