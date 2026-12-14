#!/usr/bin/env python3
import numpy as np
exec(open('explore.py').read().split("for peak in (0.35")[0])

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

for peak in (0.30,0.32,0.34,0.35,0.36,0.38,0.40):
    Jn,Wn,mk = aux_widen('AUX-knee',0.55,0.78,peak,('DEF-thigh','DEF-shin'))
    posed = posed_of(Jn,Wn,REF0)
    disp = np.linalg.norm(posed-posed_base,axis=1)*1000
    print(f'peak{peak} disp med{np.median(disp[mk]):.1f} p95{np.percentile(disp[mk],95):.1f} max{disp.max():.1f} peito{disp[breast].max():.3f}')
    measure(posed, REF0, f' AUX-knee peak{peak}')
for (y0,y1) in [(0.52,0.80),(0.58,0.75),(0.50,0.82)]:
    Jn,Wn,mk = aux_widen('AUX-knee',y0,y1,0.35,('DEF-thigh','DEF-shin'))
    measure(posed_of(Jn,Wn,REF0), REF0, f'AUX-knee y{y0}-{y1} peak0.35')

# combo AUX-knee 0.35 + rotula 6mm
Jn,Wn,mk = aux_widen('AUX-knee',0.55,0.78,0.35,('DEF-thigh','DEF-shin'))
dr = rotula_delta(0.006)
ref = REF0+dr; posed = posed_of(Jn,Wn,ref)
disp = np.linalg.norm(posed-posed_base,axis=1)*1000
print(f'combo disp med{np.median(disp[legmask]):.1f} p95{np.percentile(disp[legmask],95):.1f} max{disp.max():.1f} peito{disp[breast].max():.3f}')
measure(posed, ref, 'combo gate'); measure(posed, REF0, 'combo ref-orig')

# legfix restrito: fora do centro, cap, suaviza drest na mascara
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
    for _ in range(2):  # fairing do delta (nao dos pesos)
        avg = An@drest; drest = drest + 0.5*maskw[:,None]*(avg-drest)
    return drest, maskw
for args in [(0.84,1.02,2,0.4),(0.84,1.02,3,0.5),(0.86,1.00,2,0.5),(0.82,1.04,2,0.3)]:
    drest,mw_ = legfix2(*args)
    ref = REF0+drest; posed = posed_of(J,W,ref)
    disp = np.linalg.norm(posed-posed_base,axis=1)*1000
    print(f'-- legfix2 {args} disp p95{np.percentile(disp[mw_>0.5],95):.1f} max{disp.max():.1f}')
    measure(posed, ref, '   gate'); measure(posed, REF0, '   ref-orig')
    # combo com AUX-knee
    ref2 = REF0+drest+dr; posed2 = posed_of(Jn,Wn,ref2)
    measure(posed2, ref2, '   combo+AUX+rot gate'); measure(posed2, REF0, '   combo ref-orig')
