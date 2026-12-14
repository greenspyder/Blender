import numpy as np
from scipy import sparse
from glblib import Cage, acc_data
from base_v import sim, dO, mwV
rest, idx = sim.rest, sim.idx
c = Cage('proj/cage_perna_p4.glb')
for ni,name,pi,prim,m in c.meshes():
    if name=='body.011': break
jn=c.joint_names
J=acc_data(c.js,c.bin,prim['attributes']['JOINTS_0']).astype(np.int64)
W=acc_data(c.js,c.bin,prim['attributes']['WEIGHTS_0']).astype(float)
names_t=m['extras']['targetNames']
morphs={names_t[i]:acc_data(c.js,c.bin,t['POSITION']).astype(float) for i,t in enumerate(prim['targets'])}
STACK=['protoD_groin','protoG_thigh','protoH_thigh2','protoI_thigh3','protoJ_thigh4','protoM_thigh6a','protoQ_thighslim','protoR_groinread','protoS_thighpose']
def shaped(stack=0.0,rotula=1.0,legfix=0.0,extra=None):
    mw=mwV()
    for k in STACK: mw[k]=mw.get(k,1)*stack
    mw['protoPerna_rotula']=rotula; mw['protoPerna_legfix']=legfix
    p=rest.copy()
    for k,w in mw.items():
        if w and k in morphs: p=p+w*morphs[k]
    if extra is not None: p=p+extra
    return p
sm=c.skin_mats(dO)
dom0=sim.joints[np.arange(len(rest)),np.argmax(sim.weights,axis=1)]
domname0=np.array([jn[j] for j in dom0])
LEG=('DEF-thigh','DEF-shin','DEF-foot','DEF-toe','DEF-ass','DEF-pelvis')
legmask=np.array([d.startswith(LEG) for d in domname0])
virilha=(rest[:,1]>.95)&(rest[:,1]<1.12)&(np.abs(rest[:,0])<.12)
joelho=(rest[:,1]>.52)&(rest[:,1]<.80)&legmask
canela=np.array([d.startswith('DEF-shin') for d in domname0])
coxa=np.array([d.startswith('DEF-thigh') for d in domname0])
pe=np.array([d.startswith(('DEF-foot','DEF-toe')) for d in domname0])
tri=idx.reshape(-1,3)
edges=np.unique(np.sort(np.vstack([tri[:,[0,1]],tri[:,[1,2]],tri[:,[2,0]]]),axis=1),axis=0)
def posed_of(Jn,Wn,ref):
    ph=np.concatenate([ref,np.ones((len(ref),1))],axis=1)
    return np.einsum('nk,nkij,nj->ni',Wn,sm[Jn],ph)[:,:3]
def measure(posed,ref):
    rl=np.linalg.norm(ref[edges[:,0]]-ref[edges[:,1]],axis=1)
    cl=np.linalg.norm(posed[edges[:,0]]-posed[edges[:,1]],axis=1)
    st=cl/np.maximum(rl,1e-9); out={}
    for nm,mk in [('virilha',virilha),('perna',legmask),('coxa',coxa),('joelho',joelho),('canela',canela),('pe',pe)]:
        e=mk[edges[:,0]]&mk[edges[:,1]]; a=st[e]
        out[nm]=(round(float(np.percentile(a,99)),4),round(float(a.max()),4),int((a>1.65).sum()))
    out['larg']=round(float(posed[legmask,0].max()-posed[legmask,0].min()),3)
    return out
def sstep(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def bump(y,y0,y1,f=0.06): return sstep(y0-f,y0+f,y)*(1-sstep(y1-f,y1+f,y))
REF0=shaped(); posed_base=posed_of(J,W,REF0)
print('P4 base gate',measure(posed_base,REF0))
A=sparse.coo_matrix((np.ones(len(tri)*6),(np.concatenate([tri[:,0],tri[:,1],tri[:,1],tri[:,2],tri[:,2],tri[:,0]]),np.concatenate([tri[:,1],tri[:,0],tri[:,2],tri[:,1],tri[:,0],tri[:,2]]))),shape=(len(rest),len(rest))).tocsr()
A.data[:]=1; A=A.maximum(A.T); An=sparse.diags(1/np.maximum(np.asarray(A.sum(1)).ravel(),1))@A

# --- calf/ankle morph: radial expansion around shin centerline (rest), ankle taper
def calf_delta(amp=0.20,ankle=-0.08):
    d=np.zeros_like(rest)
    for sgn in (1,-1):
        cx=sgn*0.082; cz=-0.008
        prof=amp*bump(rest[:,1],0.30,0.56,0.10)+ankle*bump(rest[:,1],0.06,0.20,0.05)
        sel=canela&(np.sign(rest[:,0])==sgn)
        d[sel,0]=(rest[sel,0]-cx)*prof[sel]
        d[sel,2]=(rest[sel,2]-cz)*prof[sel]*1.15  # depth a bit more (gastrocnemius posterior)
        # posterior bias: shift back where z<cz in calf band
        post=sel&(rest[:,2]<cz)
        d[post,2]-=0.004*bump(rest[post,1],0.34,0.54,0.08)
    # fair delta
    mw=np.where(canela,1.0,0.0)*bump(rest[:,1],0.04,0.62,0.05)
    for _ in range(2):
        avg=An@d; d=d+0.5*mw[:,None]*(avg-d)
    return d*mw[:,None]
for amp in (0.12,0.20,0.28):
    dr=calf_delta(amp)
    ref=shaped(extra=dr); print(f'calf amp{amp} maxdisp_mm',round(float(np.linalg.norm(dr,axis=1).max()*1000),1),
          'gate',measure(posed_of(J,W,ref),ref),'refOrig',measure(posed_of(J,W,ref),REF0))

# --- thigh tail: weight transfer posterior fold thigh -> ass/pelvis
cols=[i for i,n in enumerate(jn) if n.startswith(('DEF-spine','DEF-pelvis','DEF-ass','DEF-thigh','DEF-shin','DEF-foot','DEF-toe','AUX-'))]
cidx={cc:i for i,cc in enumerate(cols)}
def dense(Jn,Wn):
    Wd=np.zeros((len(rest),len(cols)))
    for k in range(4):
        mk=np.array([j in cidx for j in Jn[:,k]])
        Wd[np.arange(len(rest))[mk],[cidx[j] for j in Jn[mk,k]]]+=Wn[mk,k]
    return Wd
def top4(Wd,mask):
    Jn,Wn=J.copy(),W.copy()
    for i in np.where(mask)[0]:
        cand=[(Wd[i,cc],cols[cc]) for cc in np.where(Wd[i]>1e-6)[0]]
        cand+=[(W[i,k],J[i,k]) for k in range(4) if J[i,k] not in cidx and W[i,k]>1e-6]
        cand.sort(reverse=True); cand=cand[:4]; s=sum(x[0] for x in cand) or 1.0
        Jn[i]=0; Wn[i]=0
        for k,(w,j) in enumerate(cand): Jn[i,k]=j; Wn[i,k]=w/s
    return Jn,Wn
def tail_transfer(peak,dst_prefixes,y0=0.86,y1=1.02,zmax=-0.02):
    Wd=dense(J,W); mask=np.zeros(len(rest),bool)
    ax=np.abs(rest[:,0])
    prof=peak*bump(rest[:,1],y0,y1,0.05)*(1-sstep(zmax,zmax+0.05,rest[:,2]))*sstep(0.015,0.04,ax)*(1-sstep(0.13,0.18,ax))
    for side in 'LR':
        dst=[cidx[jn.index(n)] for n in jn if n.startswith(dst_prefixes) and (n.endswith('.'+side) or f'.{side}.' in n)]
        src=[cidx[jn.index(n)] for n in jn if n.startswith('DEF-thigh') and (n.endswith('.'+side) or f'.{side}.' in n)]
        side_m=(rest[:,0]>0) if side=='L' else (rest[:,0]<0)
        sel=side_m&(prof>0.01)&coxa
        add=np.where(sel,prof,0)
        src_tot=Wd[:,src].sum(1)
        frac=np.where(src_tot>1e-6,np.minimum(add/np.maximum(src_tot,1e-9),0.9),0)
        for s_ in src: Wd[:,s_]*=(1-frac)
        for dd in dst: Wd[:,dd]+=add/len(dst)
        mask|=sel
    Jn,Wn=top4(Wd,mask); return Jn,Wn,mask
for dst in (('DEF-ass',),('DEF-pelvis',),('DEF-ass','DEF-pelvis')):
    for peak in (0.10,0.20,0.30):
        Jn,Wn,mk=tail_transfer(peak,dst)
        print('tailW',dst,peak,'mask',int(mk.sum()),measure(posed_of(Jn,Wn,REF0),REF0))

# --- thigh tail corrective smooth targeted posterior
def tail_corrective(iters=3,lam=0.35,cap_mm=10.0,y0=0.84,y1=1.04,zmax=-0.01,ax0=0.01,ax1=0.17):
    ax=np.abs(rest[:,0])
    maskw=bump(rest[:,1],y0,y1,0.04)*(1-sstep(zmax,zmax+0.06,rest[:,2]))*sstep(ax0,ax0+0.03,ax)*(1-sstep(ax1-0.04,ax1,ax))
    maskw=maskw*np.where(legmask,1.0,0.0)
    p=posed_base.copy()
    for _ in range(iters):
        avg=An@p; p=p+(lam*maskw)[:,None]*(avg-p)
    Amat=np.einsum('nk,nkij->nij',W,sm[J][:,:,:3,:3])
    drest=np.linalg.solve(Amat,(p-posed_base)[:,:,None])[:,:,0]
    n=np.linalg.norm(drest,axis=1,keepdims=True)
    drest=drest*np.minimum(1,(cap_mm/1000)/np.maximum(n,1e-9)); drest=drest*maskw[:,None]
    for _ in range(2):
        avg=An@drest; drest=drest+0.5*maskw[:,None]*(avg-drest)
    return drest
for kw in [dict(),dict(iters=5,lam=0.4,cap_mm=14),dict(iters=2,lam=0.25,cap_mm=6),dict(zmax=0.03,ax0=0.0)]:
    dr=tail_corrective(**kw); ref=shaped(extra=dr)
    print('tailCorr',kw,'maxdisp',round(float(np.linalg.norm(dr,axis=1).max()*1000),1),
          'gate',measure(posed_of(J,W,ref),ref),'refOrig',measure(posed_of(J,W,ref),REF0))

print('--- combos/doses')
dr_calf=calf_delta(0.16); dr_tail=tail_corrective()
for lab,extra,kw in [
 ('calf16',dr_calf,{}),('calf16+tail0.25',dr_calf+0.25*dr_tail,{}),
 ('calf16+tail0.5',dr_calf+0.5*dr_tail,{}),('calf16+tail0.75',dr_calf+0.75*dr_tail,{}),
 ('calf16+tail1',dr_calf+dr_tail,{}),
 ('calf16+tail0.5+legfix1',dr_calf+0.5*dr_tail,{'legfix':1.0}),
 ('calf16+tail1+legfix1',dr_calf+dr_tail,{'legfix':1.0}),
 ('calf16+tail0.5 rotula0',dr_calf+0.5*dr_tail,{'rotula':0.0}),
 ('calf16+tail0.5 stack0.5',dr_calf+0.5*dr_tail,{'stack':0.5}),
 ('calf16+tail0.5 stack1',dr_calf+0.5*dr_tail,{'stack':1.0}),
 ('P4 stack0.5',None,{'stack':0.5}),('P4 stack1',None,{'stack':1.0}),
 ('P4 legfix1',None,{'legfix':1.0}),('P4 rotula0',None,{'rotula':0.0})]:
    ref=shaped(extra=extra,**kw); ref0=shaped(**{k:v for k,v in kw.items() if k=='stack'})
    print(lab,'gate',measure(posed_of(J,W,ref),ref),'refOrig',measure(posed_of(J,W,ref),ref0))
# calf width posed: shin band extents L
for lab,extra in [('base',None),('calf16',dr_calf)]:
    p=posed_of(J,W,shaped(extra=extra)); shinL=np.array([d.startswith('DEF-shin.L') for d in domname0])
    for y0 in (0.15,0.35,0.45,0.50):
        mk=shinL&(rest[:,1]>=y0)&(rest[:,1]<y0+0.05)
        print(lab,'band',y0,'n',int(mk.sum()),'ext',np.round(p[mk].max(0)-p[mk].min(0),3) if mk.sum() else None)

print('--- margin hunt: AUX-knee extra / tail dose fina')
def aux_extra(addpeak,y0,y1):
    Wd=dense(J,W); mask=np.zeros(len(rest),bool)
    for side in 'LR':
        ai=cidx[jn.index(f'AUX-knee.{side}')]
        src=[cidx[jn.index(n)] for n in jn if n.startswith(('DEF-thigh','DEF-shin')) and (n.endswith('.'+side) or f'.{side}.' in n)]
        prof=addpeak*bump(rest[:,1],y0,y1)
        side_m=(rest[:,0]>0) if side=='L' else (rest[:,0]<0)
        sel=side_m&(prof>0.005)&legmask
        add=np.where(sel,prof,0); src_tot=Wd[:,src].sum(1)
        frac=np.where(src_tot>1e-6,np.minimum(add/np.maximum(src_tot,1e-9),0.9),0)
        for s_ in src: Wd[:,s_]*=(1-frac)
        Wd[:,ai]+=add; mask|=sel
    return top4(Wd,mask)
for ap,y0,y1 in [(0.03,0.55,0.78),(0.05,0.55,0.78),(0.08,0.55,0.78),(0.05,0.50,0.84),(0.05,0.60,0.72),(-0.03,0.55,0.78)]:
    Jn,Wn=aux_extra(ap,y0,y1)
    print('auxextra',ap,y0,y1,measure(posed_of(Jn,Wn,REF0),REF0))
    ref=shaped(extra=dr_calf+0.5*dr_tail)
    print('  +calf+tail0.5 gate',measure(posed_of(Jn,Wn,ref),ref))
for dose in (0.05,0.1,0.15,0.2):
    ref=shaped(extra=dr_calf+dose*dr_tail)
    print('tail dose',dose,'gate',measure(posed_of(J,W,ref),ref))

print('--- tail+expansao compensatoria / refForma')
ax=np.abs(rest[:,0])
maskw=bump(rest[:,1],0.84,1.04,0.04)*(1-sstep(-0.01,0.05,rest[:,2]))*sstep(0.01,0.04,ax)*(1-sstep(0.13,0.17,ax))*np.where(legmask,1.0,0.0)
for exp in (0.005,0.01,0.02,0.03):
    cen=np.array([0,0.94,-0.02]); cenx=np.sign(rest[:,0])*0.08
    expand=np.zeros_like(rest); expand[:,0]=(rest[:,0]-cenx)*exp*maskw; expand[:,2]=(rest[:,2]-cen[2])*exp*maskw; expand[:,1]=(rest[:,1]-cen[1])*exp*0.5*maskw
    for dose in (0.5,1.0):
        ref=shaped(extra=dr_calf+dose*(dr_tail+expand)); refF=shaped(extra=dr_calf)
        print('exp',exp,'dose',dose,'gate',measure(posed_of(J,W,ref),ref),'refForma',measure(posed_of(J,W,ref),refF))
for dose in (0.5,1.0):
    ref=shaped(extra=dr_calf+dose*dr_tail); refF=shaped(extra=dr_calf)
    print('tail puro dose',dose,'refForma',measure(posed_of(J,W,ref),refF))

print('--- FINAL combo auxextra+calf+tailExp')
Jn,Wn=aux_extra(0.05,0.50,0.84)
expand=np.zeros_like(rest); cenx=np.sign(rest[:,0])*0.08
expand[:,0]=(rest[:,0]-cenx)*0.03*maskw; expand[:,2]=(rest[:,2]+0.02)*0.03*maskw; expand[:,1]=(rest[:,1]-0.94)*0.015*maskw
dr_cauda=dr_tail+expand
for lab,extra,kw in [('p5 principal',dr_calf+dr_cauda,{}),('p5 canela0',dr_cauda,{}),
 ('p5 cauda0',dr_calf,{}),('p5 legfix1',dr_calf+dr_cauda,{'legfix':1.0}),
 ('p5 rotula0',dr_calf+dr_cauda,{'rotula':0.0}),('p5 stack05',dr_calf+dr_cauda,{'stack':0.5}),
 ('p5 stack1',dr_calf+dr_cauda,{'stack':1.0}),('p5 cauda05',dr_calf+0.5*dr_cauda,{})]:
    ref=shaped(extra=extra,**kw); refF=shaped(extra=dr_calf,**{k:v for k,v in kw.items() if k=='stack'})
    print(lab,'gate',measure(posed_of(Jn,Wn,ref),ref),'refForma',measure(posed_of(Jn,Wn,ref),refF))
print('disp calf max mm',round(float(np.linalg.norm(dr_calf,axis=1).max()*1000),1),
      'cauda max mm',round(float(np.linalg.norm(dr_cauda,axis=1).max()*1000),1))
