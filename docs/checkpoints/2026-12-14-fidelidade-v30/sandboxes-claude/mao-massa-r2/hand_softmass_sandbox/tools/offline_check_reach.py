# Conferência offline (NÃO é Godot): alcance dos dígitos e varredura da geometria do polegar oposto.
# Porta Python da cinemática r2: para cada massa sob a palma (topo tocando a palma),
# em que flexão cada dígito toca a superfície (distância ponta/falange-centro < R + r_falange)?
import math
def norm(v): l=math.sqrt(sum(c*c for c in v)); return tuple(c/l for c in v)
def add(a,b): return tuple(x+y for x,y in zip(a,b))
def mul(a,s): return tuple(x*s for x in a)
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def seg_pt_dist(p,a,b):
    ab=tuple(y-x for x,y in zip(a,b)); t=max(0,min(1,dot(tuple(y-x for x,y in zip(a,p)),ab)/dot(ab,ab)))
    q=add(a,mul(ab,t)); return math.dist(p,q)
side=1
d0=norm((side*-0.30,-0.85,0.20)); tt=norm((side*0.25,-0.30,-0.92)); u=norm(add(tt,mul(d0,-dot(tt,d0))))
digits={"polegar":((side*-0.028,-0.012,0.030),d0,u,[0.040,0.032,0.028],[0.010,0.009,0.0085],[0.7,0.7,0.6])}
FX=[-0.027,-0.009,0.009,0.027]; SPL=[-0.08,-0.02,0.03,0.09]
FL=[[0.040,0.024,0.020],[0.044,0.028,0.022],[0.041,0.026,0.021],[0.033,0.019,0.018]]
FR=[[0.0085,0.008,0.0075]]*3+[[0.0075,0.007,0.0065]]
for f,nm in enumerate(["indicador","médio","anelar","mínimo"]):
    ps=side*SPL[f]; digits[nm]=((side*FX[f],-0.002,-0.045),(math.sin(ps),0,-math.cos(ps)),(0,-1,0),FL[f],FR[f],[1.5,1.7,1.2])
def caps(base,d0,bend,L,th):
    p=base;phi=0;out=[]
    for j in range(3):
        phi+=th[j]; d=add(mul(d0,math.cos(phi)),mul(bend,math.sin(phi))); q=add(p,mul(d,L[j])); out.append((p,q)); p=q
    return out
import itertools
def contact(base,d0_,bend,L,rr,mx,R):
    C=(0,-0.016-R,0.0)
    for i in range(0,101):
        s=i/100; th=[0.12+s*(m-0.12) for m in mx]
        cs=caps(base,d0_,bend,L,th)
        for j,(a,b) in enumerate(cs):
            if seg_pt_dist(C,a,b) < R+rr[j]:
                # ponto de contato ~ ponto do segmento mais próximo do centro
                ab=tuple(y-x for x,y in zip(a,b)); t=max(0,min(1,dot(tuple(y-x for x,y in zip(a,C)),ab)/dot(ab,ab)))
                q=add(a,mul(ab,t)); return s,j,q
    return None
best=[]
L=[0.040,0.032,0.028]; rr=[0.010,0.009,0.0085]; mx=[0.8,0.8,0.7]
for bx,bz in itertools.product([-0.035,-0.040,-0.045],[0.030,0.040,0.050]):
  for dx,dy,dz in itertools.product([-0.7,-0.5,-0.3],[-0.7,-0.5,-0.3],[0.2,0.4,0.6]):
    d0=norm((dx,dy,dz)); tt=norm((0.25,-0.35,-0.90)); u=norm(add(tt,mul(d0,-dot(tt,d0))))
    base=(bx,-0.010,bz); res=[]
    ok=True
    for R in [0.035,0.050,0.065]:
        c=contact(base,d0,u,L,rr,mx,R)
        if c is None or c[0]<0.15 or c[2][2]<=0.0: ok=False; break   # tocar após 15% e pelo lado de trás (z>0)
        res.append(c)
    if ok:
        # preferir contato baixo (y mais negativo relativo ao centro) => mais abaixo do topo
        score=sum((c[2][1]-(-0.016-R)) for c,R in zip(res,[0.035,0.05,0.065]))
        best.append((score,base,(dx,dy,dz),[(round(c[0],2),c[1],tuple(round(v,3) for v in c[2])) for c in res]))
best.sort()
print(len(best),"configurações válidas")
for b in best[:5]: print(b)
