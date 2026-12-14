#!/usr/bin/env python3
import numpy as np
exec(open('explore.py').read().split("for peak in (0.35")[0])
def delta_to_rest(posed_delta, Jn, Wn):
    Amat = np.einsum('nk,nkij->nij',Wn,sm[Jn][:,:,:3,:3])
    return np.linalg.solve(Amat, posed_delta[:,:,None])[:,:,0]

def aux_widen2(y0,y1,peak,add_cap=None,alpha=1.0):
    Wd = dense(J,W); mask = np.zeros(len(rest),bool)
    for side in 'LR':
        ai = cidx[jn.index(f'AUX-knee.{side}')]
        src = [cidx[jn.index(n)] for n in jn if n.startswith(('DEF-thigh','DEF-shin')) and (n.endswith('.'+side) or f'.{side}.' in n)]
        prof = peak*bump(rest[:,1],y0,y1)
        side_m = (rest[:,0]>0) if side=='L' else (rest[:,0]<0)
        sel = side_m & (prof>0.01) & legmask
        cur = Wd[:,ai]
        add = np.where(sel, np.maximum(prof-cur,0)*alpha, 0)
        if add_cap: add = np.minimum(add, add_cap*bump(rest[:,1],y0,y1))
        src_tot = Wd[:,src].sum(1)
        frac = np.where(src_tot>1e-6, np.minimum(add/np.maximum(src_tot,1e-9),0.9), 0)
        for s_ in src: Wd[:,s_] *= (1-frac)
        Wd[:,ai] += add; mask |= sel
    Jn,Wn = top4(Wd, mask)
    return Jn,Wn,mask

# onde disp grande no peak0.35?
Jn,Wn,mk = aux_widen2(0.55,0.78,0.35)
posed = posed_of(Jn,Wn,REF0); disp = np.linalg.norm(posed-posed_base,axis=1)*1000
big = mk & (disp>15)
print(f'disp>15mm: {big.sum()} verts y[{rest[big,1].min():.2f},{rest[big,1].max():.2f}] '
      f'x[{rest[big,0].min():.2f},{rest[big,0].max():.2f}] z[{rest[big,2].min():.2f},{rest[big,2].max():.2f}] dom={set(domname0[big])}')
for cap in (0.06,0.08,0.10,0.12,0.15,0.20):
    Jn,Wn,mk = aux_widen2(0.55,0.78,0.35,add_cap=cap)
    posed = posed_of(Jn,Wn,REF0); disp = np.linalg.norm(posed-posed_base,axis=1)*1000
    print(f'addcap{cap} disp med{np.median(disp[mk]):.1f} p95{np.percentile(disp[mk],95):.1f} max{disp.max():.1f}')
    measure(posed, REF0, f' AUX-knee peak.35 cap{cap}')
for alpha in (0.3,0.5,0.7):
    Jn,Wn,mk = aux_widen2(0.55,0.78,0.35,alpha=alpha)
    posed = posed_of(Jn,Wn,REF0); disp = np.linalg.norm(posed-posed_base,axis=1)*1000
    print(f'alpha{alpha} disp med{np.median(disp[mk]):.1f} p95{np.percentile(disp[mk],95):.1f} max{disp.max():.1f}')
    measure(posed, REF0, f' AUX-knee peak.35 alpha{alpha}')
# faixa receita y0.60-0.72 com cap
for (y0,y1,cap) in [(0.60,0.72,0.12),(0.58,0.75,0.12),(0.55,0.78,0.12),(0.52,0.80,0.10)]:
    Jn,Wn,mk = aux_widen2(y0,y1,0.35,add_cap=cap)
    posed = posed_of(Jn,Wn,REF0); disp = np.linalg.norm(posed-posed_base,axis=1)*1000
    print(f'y{y0}-{y1} cap{cap} disp p95{np.percentile(disp[mk],95):.1f} max{disp.max():.1f}')
    measure(posed, REF0, '  ->')

# legfix2 restrito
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
    return drest, maskw
for args in [(0.84,1.02,2,0.4),(0.84,1.02,3,0.5),(0.86,1.00,2,0.5),(0.82,1.04,2,0.3)]:
    drest,mw_ = legfix2(*args)
    ref = REF0+drest; posed = posed_of(J,W,ref)
    disp = np.linalg.norm(posed-posed_base,axis=1)*1000
    print(f'-- legfix2 {args} disp p95{np.percentile(disp[mw_>0.5],95):.1f} max{disp.max():.1f}')
    measure(posed, ref, '   gate'); measure(posed, REF0, '   ref-orig')
