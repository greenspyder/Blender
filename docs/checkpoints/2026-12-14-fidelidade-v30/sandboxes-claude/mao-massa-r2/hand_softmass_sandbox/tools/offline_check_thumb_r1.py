# Porta Python da cinemática da rodada 1 (ProcHand) — NÃO é execução Godot.
import math
def norm(v): l=math.sqrt(sum(c*c for c in v)); return tuple(c/l for c in v)
def add(a,b): return tuple(x+y for x,y in zip(a,b))
def mul(a,s): return tuple(x*s for x in a)
def dot(a,b): return sum(x*y for x,y in zip(a,b))
side=1.0
# polegar r1
d0=norm((side*-0.62,-0.30,-0.72)); tt=norm((side*0.55,-0.80,-0.25))
u=norm(add(tt,mul(d0,-dot(tt,d0))))
base=(side*-0.032,-0.006,0.010); L=[0.040,0.032,0.028]
def tip(dirs0,bend,base,L,th):
    p=base;phi=0
    for j in range(3):
        phi+=th[j]; d=add(mul(dirs0,math.cos(phi)),mul(bend,math.sin(phi))); p=add(p,mul(d,L[j]))
    return p
for f in [0.12,0.4,0.9]:
    print("polegar r1 θ=%.2f ponta="%f, tuple(round(c,3) for c in tip(d0,u,base,L,[f]*3)))
# velocidade da ponta do polegar ao fechar (direção do aperto)
a=tip(d0,u,base,L,[0.5]*3); b=tip(d0,u,base,L,[0.52]*3)
vt=norm(add(b,mul(a,-1)))
# dedo médio: base (x,−0.002,−0.045), dir0 (0,0,−1), flexiona para −Y
fa=tip((0,0,-1),(0,-1,0),(0.009,-0.002,-0.045),[0.044,0.028,0.022],[0.9]*3)
fb=tip((0,0,-1),(0,-1,0),(0.009,-0.002,-0.045),[0.044,0.028,0.022],[0.92]*3)
vf=norm(add(fb,mul(fa,-1)))
print("dir. de fechamento polegar r1:",tuple(round(c,2) for c in vt))
print("dir. de fechamento dedo médio:",tuple(round(c,2) for c in vf))
print("componente Z (frente/trás): polegar %.2f, dedo %.2f -> oposição em Z? %s"%(vt[2],vf[2], vt[2]*vf[2]<0))
# empurrão máximo da resposta 'atrás da face' r1 em um subpasso
h=1/240
for r in [0.0065,0.0085,0.010,0.012]:
    print("r=%.1f mm: empurrão até 2r=%.1f mm num subpasso -> velocidade injetada até %.1f m/s"%(r*1e3,2*r*1e3,2*r/h))
