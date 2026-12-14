# Verificação da MATEMÁTICA (não é o harness; não gera resultados reportáveis).
import numpy as np
def rot(axis, ang):
    a=np.asarray(axis,float); a=a/np.linalg.norm(a); x,y,z=a; c,s=np.cos(ang),np.sin(ang); C=1-c
    return np.array([[c+x*x*C,x*y*C-z*s,x*z*C+y*s],[y*x*C+z*s,c+y*y*C,y*z*C-x*s],[z*x*C-y*s,z*y*C+x*s,c+z*z*C]])
X=np.array([1.,0,0]); Z=np.array([0,0,1.])
def ref(S,Q,d,sh,theta,alpha=0,tau=0):
    k=rot(X,alpha)@Z; din=np.cross(k,X); R=rot(k,theta); uB=R@X
    bent=abs(theta)>1e-5
    if bent:
        rho=d/np.tan(theta/2); C=np.array([-d,0,0])+din*rho; ell=rho*theta; rr=2*d/ell
        kap=(-1+np.sqrt(max(0,1+1.5*(rr-1))))/0.75; npl=(uB+X)/np.linalg.norm(uB+X)
    out=[]
    for s,q in zip(S,Q):
        ts=tau*np.clip(s/sh,0,1) if s>0 else 0
        q1=rot(X,ts)@q if ts!=0 else q
        if (not bent) or s<=-d: p=np.array([s,0,0])+q1
        elif s>=d: p=uB*s+R@q1
        else:
            f=(s+d)/(2*d); Rf=rot(k,theta*f); c=C+Rf@(np.array([-d,0,0])-C); sig=1+kap*np.sin(np.pi*f)**2; p=c+Rf@(q1*sig)
        if bent:
            sd=p@npl
            if (s<0 and sd>0) or (s>=0 and sd<0): p=p-npl*sd
        out.append(p)
    return np.array(out)
a=0.055; d=0.11; sh=0.34
S=np.linspace(-0.4,0.4,801); ph=np.linspace(0,2*np.pi,96,endpoint=False)
SS,PP=np.meshgrid(S,ph,indexing='ij'); SS=SS.ravel(); PP=PP.ravel()
Q=np.stack([0*SS,a*np.cos(PP),a*np.sin(PP)],1)
r0=ref(SS,Q,d,sh,0); print("theta=0 == rest:",np.abs(r0-(np.stack([SS,0*SS,0*SS],1)+Q)).max())
# continuidade nas bordas da zona
for th in [60,120,160]:
    t=np.radians(th)
    for sb in [-d,d]:
        e=1e-6; a1=ref(np.array([sb-e]),np.array([[0,0,a]]),d,sh,t); a2=ref(np.array([sb+e]),np.array([[0,0,a]]),d,sh,t)
        print(f"th={th} s={sb:+.2f} salto={np.abs(a1-a2).max():.2e}")
# volume por Pappus da zona (sem contato) via fatias: area seção * comprimento da linha central
for th in [45,90,120]:
    t=np.radians(th); rho=d/np.tan(t/2); ell=rho*t; rr=2*d/ell; kap=(-1+np.sqrt(1+1.5*(rr-1)))/0.75
    f=np.linspace(0,1,20001); sig=1+kap*np.sin(np.pi*f)**2
    print(f"th={th} vol_zona/vol_rest = {np.trapezoid(sig**2,f)*ell/(2*d):.6f}  contato a partir de {np.degrees(2*np.arctan(d/a)):.1f}°")
# LBS + helper + PSD inverso exato na amostra
def lbs(P,wts,mats):
    out=np.zeros_like(P)
    for b,(Rm,o) in enumerate(mats): out+=wts[:,b:b+1]*(P@Rm.T+o)
    return out
P=np.stack([SS,0*SS,0*SS],1)+Q
def sm(x): x=np.clip(x,0,1); return x*x*(3-2*x)
wB=sm((SS+d)/(2*d)); f=(SS+d)/(2*d); wH=np.where((f>0)&(f<1),0.85*np.sin(np.pi*f)**2,0)
W=np.stack([(1-wB)*(1-wH),wB*(1-wH),wH],1)
th=np.radians(150); k=Z; R=rot(k,th); Rh=rot(k,th/2)
T=ref(SS,Q,d,sh,th)
mats=[(np.eye(3),np.zeros(3)),(R,np.zeros(3)),(Rh,np.zeros(3))]
S0=lbs(P,W,mats); t=((T-S0)*W[:,2:3]).sum(0)/(W[:,2]**2).sum()
mats[2]=(Rh,t); S1=lbs(P,W,mats)
A=np.einsum('vb,bij->vij',W,np.stack([m[0] for m in mats]))
D=np.linalg.solve(A,(T-S1)[...,None])[...,0]
S2=lbs(P+D,W,mats)
print("LBS puro max err mm:",1000*np.abs(lbs(P,W,[mats[0],mats[1],(Rh,np.zeros(3))])-T).max())
print("com helper max err mm:",1000*np.linalg.norm(S1-T,axis=1).max(), " t=",t)
print("com helper+PSD (amostra) max err mm:",1000*np.linalg.norm(S2-T,axis=1).max())
# swing-twist
def q_from(Rm):
    w=np.sqrt(max(0,1+np.trace(Rm)))/2; x=(Rm[2,1]-Rm[1,2])/(4*w); y=(Rm[0,2]-Rm[2,0])/(4*w); z=(Rm[1,0]-Rm[0,1])/(4*w); return np.array([x,y,z,w])
al=np.radians(30); kk=rot(X,al)@Z; q=q_from(rot(kk,np.radians(70)))
ax=q[:3]/np.linalg.norm(q[:3]); print("alpha lido:",np.degrees(np.arctan2(-ax[1],ax[2])))
