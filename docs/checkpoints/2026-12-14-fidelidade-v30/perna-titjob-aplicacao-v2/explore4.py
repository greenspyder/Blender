#!/usr/bin/env python3
import numpy as np
exec(open('explore3.py').read().split("# onde disp")[0])

def rotula_delta(amp=0.006):
    drest = np.zeros_like(rest)
    for side,sgn in [('L',1),('R',-1)]:
        sel = legmask & (np.sign(rest[:,0])==sgn) & (rest[:,1]>0.58)&(rest[:,1]<0.74)
        cand = np.where(sel)[0]; front = cand[np.argsort(-rest[cand,2])[:30]]
        cen = rest[front].mean(0)
        d = np.linalg.norm((rest-cen)*np.array([1.4,1.0,0.6]),axis=1)
        g = np.exp(-(d/0.045)**2)
        drest[:,2] += amp*g; drest[:,0] += sgn*amp*0.25*g
    return drest
def legfix2(y0,y1,iters,lam,cap_mm=8.0):
    ax = np.abs(rest[:,0])
    maskw = bump(rest[:,1],y0,y1,0.04)*sstep(0.025,0.055,ax)*(1-sstep(0.16,0.21,ax))
    maskw = maskw*np.where(legmask,1.0,0.0)
    p = posed_base.copy()
    for _ in range(iters):
        avg = An@p; p = p + (lam*maskw)[:,None]*(avg-p)
    drest = delta_to_rest(p-posed_base, J, W)
    n = np.linalg.norm(drest,axis=1,keepdims=True)
    drest = drest*np.minimum(1,(cap_mm/1000)/np.maximum(n,1e-9))
    drest = drest*maskw[:,None]
    for _ in range(2):
        avg = An@drest; drest = drest + 0.5*maskw[:,None]*(avg-drest)
    return drest

dr_rot = rotula_delta()
dr_leg = legfix2(0.82,1.04,2,0.3)
for (y0,y1,peak,cap) in [(0.55,0.78,0.35,None),(0.52,0.80,0.35,None),(0.55,0.78,0.38,None),
                          (0.55,0.78,0.35,0.15),(0.55,0.78,0.40,None)]:
    Jn,Wn,mk = aux_widen2(y0,y1,peak,add_cap=cap)
    for lab,dr in [('AUX+rot',dr_rot),('AUX+rot+legfix',dr_rot+dr_leg)]:
        ref = REF0+dr; posed = posed_of(Jn,Wn,ref)
        disp = np.linalg.norm(posed-posed_base,axis=1)*1000
        print(f'-- y{y0}-{y1} peak{peak} cap{cap} {lab} disp p95leg{np.percentile(disp[legmask],95):.1f} max{disp.max():.1f} peito{disp[breast].max():.3f}')
        measure(posed, ref, '   gate'); measure(posed, REF0, '   ref-orig')

# P0 re-blend pequeno na coxa alta (transferencia autorada, nao suavizacao)
def merge_pelvis(Wd):
    Wd = Wd.copy(); src=[cidx[jn.index('DEF-pelvis.L')],cidx[jn.index('DEF-pelvis.R')]]
    Wd[:,cidx[jn.index('DEF-spine')]] += Wd[:,src].sum(1); Wd[:,src]=0; return Wd
def profile_p0(Wd,xw=0.12,y0=0.86,y1=1.16,pelv_lo=0.05,pelv_hi=0.80,back=0.25,ass_share=0.35,xsplit=0.05):
    Wd = merge_pelvis(Wd)
    fx = np.clip(1-np.abs(rest[:,0])/xw,0,1); fx = fx*fx*(3-2*fx)
    fy = np.clip((rest[:,1]-y0)/0.05,0,1)*np.clip((y1-rest[:,1])/0.05,0,1)
    t = (fx*fy)[:,None]
    s = np.clip((rest[:,1]-0.90)/0.24,0,1); s = s*s*(3-2*s)
    pelv = np.clip(pelv_lo+(pelv_hi-pelv_lo)*s+back/(1+np.exp(rest[:,2]/0.02))-back/2,0.02,0.92)
    split = 0.5+0.5*np.tanh(rest[:,0]/xsplit)
    total = Wd.sum(1); target = np.zeros_like(Wd); central = total*pelv
    target[:,cidx[jn.index('DEF-spine')]] = central*(1-ass_share)
    target[:,cidx[jn.index('DEF-ass.L')]] = central*ass_share*split
    target[:,cidx[jn.index('DEF-ass.R')]] = central*ass_share*(1-split)
    th = total*(1-pelv)
    target[:,cidx[jn.index('DEF-thigh.L')]] = th*split
    target[:,cidx[jn.index('DEF-thigh.R')]] = th*(1-split)
    return Wd*(1-t)+target*t
Wd0 = dense(J,W)
for alpha in (0.15,0.3,0.5,1.0):
    Wd = (1-alpha)*Wd0 + alpha*profile_p0(Wd0)
    mask = (np.abs(rest[:,0])<0.13)&(rest[:,1]>0.84)&(rest[:,1]<1.18)
    Jn,Wn = top4(Wd, mask)
    posed = posed_of(Jn,Wn,REF0)
    disp = np.linalg.norm(posed-posed_base,axis=1)*1000
    print(f'-- P0reblend alpha{alpha} disp p95mask{np.percentile(disp[mask],95):.1f} max{disp.max():.1f}')
    measure(posed, REF0, '   ->')
